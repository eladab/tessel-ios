import Foundation

/// One in-flight 60° spin. Angles are stored in 60° steps so `1` is one clockwise tap.
public struct HexSpin: Equatable, Sendable {
    public var from: Double
    public var to: Double
    public var startedAt: Double

    public init(from: Double, to: Double, startedAt: Double) {
        self.from = from
        self.to = to
        self.startedAt = startedAt
    }
}

/// Visual rotation that always settles on the logical 60° lattice.
///
/// The puzzle engine stores discrete orientations `0...5`. The renderer may
/// interrupt a spin, start another, or rotate a linked partner the opposite
/// way. Targets are chosen so a finished (or interrupted-then-finished) tile
/// is congruent to the logical orientation modulo 6, never a leftover fraction.
public enum RotationAnimator {
    public static let duration: Double = 0.38

    public static func normalize(_ orientation: Int) -> Int {
        ((orientation % 6) + 6) % 6
    }

    /// Shortest signed step from `previous` to `next` on the 6-cycle.
    /// Clockwise taps yield `+1`; opposing gears yield `-1`.
    public static func wrappedDelta(from previous: Int, to next: Int) -> Int {
        var delta = normalize(next) - normalize(previous)
        if delta > 3 { delta -= 6 }
        if delta < -3 { delta += 6 }
        return delta
    }

    /// Angle congruent to `logical` (mod 6) reached from `visual` in the
    /// direction of `delta`. A zero delta snaps to the nearest congruent angle.
    public static func targetAngle(visual: Double, logical: Int, delta: Int) -> Double {
        var target = Double(normalize(logical))
        while target - visual > 3 { target -= 6 }
        while visual - target > 3 { target += 6 }
        if delta > 0 {
            while target < visual - 1e-9 { target += 6 }
        } else if delta < 0 {
            while target > visual + 1e-9 { target -= 6 }
        }
        return target
    }

    public static func easeOutCubic(_ t: Double) -> Double {
        let x = min(1, max(0, t))
        return 1 - pow(1 - x, 3)
    }

    public static func interpolate(
        from: Double,
        to: Double,
        startedAt: Double,
        now: Double,
        duration: Double = duration
    ) -> Double {
        if duration <= 0 { return to }
        let t = (now - startedAt) / duration
        if t >= 1 { return to }
        if t <= 0 { return from }
        return from + (to - from) * easeOutCubic(t)
    }

    /// True when `visual` lands on the same 60° spoke as `logical`.
    public static func isCongruent(_ visual: Double, logical: Int, epsilon: Double = 1e-6) -> Bool {
        var delta = visual - Double(normalize(logical))
        delta = delta.truncatingRemainder(dividingBy: 6)
        if delta > 3 { delta -= 6 }
        if delta < -3 { delta += 6 }
        return abs(delta) <= epsilon
    }

    /// Resting angle in `0..<6` that matches `logical`.
    public static func restingAngle(logical: Int) -> Double {
        Double(normalize(logical))
    }
}

/// Per-hex visual state for the board renderer.
public struct BoardMotion: Equatable, Sendable {
    public private(set) var settled: [HexCoord: Double]
    public private(set) var spins: [HexCoord: HexSpin]

    public init(hexes: [HexCoord], orientations: [HexCoord: Int]) {
        var settled: [HexCoord: Double] = [:]
        for hex in hexes {
            settled[hex] = RotationAnimator.restingAngle(logical: orientations[hex] ?? 0)
        }
        self.settled = settled
        self.spins = [:]
    }

    public var isAnimating: Bool { !spins.isEmpty }

    public func orientation(of hex: HexCoord, at time: Double) -> Double {
        if let spin = spins[hex] {
            return RotationAnimator.interpolate(
                from: spin.from,
                to: spin.to,
                startedAt: spin.startedAt,
                now: time
            )
        }
        return settled[hex] ?? 0
    }

    public func orientations(at time: Double, hexes: [HexCoord]) -> [HexCoord: Double] {
        var result: [HexCoord: Double] = [:]
        result.reserveCapacity(hexes.count)
        for hex in hexes {
            result[hex] = orientation(of: hex, at: time)
        }
        return result
    }

    /// Jump every tile onto the logical lattice. Used for undo, reset, level
    /// changes, Reduce Motion, and UI tests.
    public mutating func snap(hexes: [HexCoord], orientations: [HexCoord: Int]) {
        spins = [:]
        for hex in hexes {
            settled[hex] = RotationAnimator.restingAngle(logical: orientations[hex] ?? 0)
        }
    }

    /// Start or retarget spins after a logical state change.
    /// Tiles that did not turn keep any in-flight spin instead of freezing
    /// at a partial angle.
    public mutating func applyRotation(
        hexes: [HexCoord],
        before: [HexCoord: Int],
        after: [HexCoord: Int],
        at time: Double
    ) {
        finishIfNeeded(hexes: hexes, orientations: after, at: time)
        for hex in hexes {
            let previous = before[hex] ?? 0
            let next = after[hex] ?? 0
            let delta = RotationAnimator.wrappedDelta(from: previous, to: next)
            let visual = orientation(of: hex, at: time)
            if delta != 0 {
                let target = RotationAnimator.targetAngle(visual: visual, logical: next, delta: delta)
                spins[hex] = HexSpin(from: visual, to: target, startedAt: time)
                settled[hex] = target
            } else if let spin = spins[hex], time < spin.startedAt + RotationAnimator.duration {
                continue
            } else {
                spins[hex] = nil
                settled[hex] = RotationAnimator.restingAngle(logical: next)
            }
        }
    }

    /// Clear completed spins and park each tile on its logical spoke.
    public mutating func finishIfNeeded(hexes: [HexCoord], orientations: [HexCoord: Int], at time: Double) {
        for hex in hexes {
            guard let spin = spins[hex] else { continue }
            if time >= spin.startedAt + RotationAnimator.duration {
                spins[hex] = nil
                settled[hex] = RotationAnimator.restingAngle(logical: orientations[hex] ?? 0)
            }
        }
    }

    public func allSettledCongruent(hexes: [HexCoord], orientations: [HexCoord: Int], at time: Double) -> Bool {
        hexes.allSatisfy { hex in
            let visual = orientation(of: hex, at: time)
            let logical = orientations[hex] ?? 0
            if let spin = spins[hex], time < spin.startedAt + RotationAnimator.duration {
                return true
            }
            return RotationAnimator.isCongruent(visual, logical: logical)
        }
    }
}
