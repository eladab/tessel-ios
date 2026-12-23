import Foundation

/// Mutable puzzle state: orientations, undo history, locks, and couplings.
public struct PuzzleEngine: Equatable, Sendable {
    public let playfield: Playfield
    public private(set) var orientations: [HexCoord: Int]
    public private(set) var moves: Int
    public private(set) var history: [HexCoord]
    public private(set) var hasMoved: Bool

    public init(playfield: Playfield) {
        self.playfield = playfield
        self.orientations = playfield.startOrientations
        self.moves = 0
        self.history = []
        self.hasMoved = false
    }

    public var level: LevelDefinition { playfield.level }
    public var par: Int { playfield.par }

    public var isSolved: Bool {
        playfield.hexes.allSatisfy { isVisuallySolved($0) }
    }

    public func orientation(of hex: HexCoord) -> Int {
        orientations[hex] ?? 0
    }

    public func isLocked(_ hex: HexCoord) -> Bool {
        playfield.level.lockedSet.contains(hex)
    }

    public func coupling(containing hex: HexCoord) -> Coupling? {
        playfield.level.couplings.first { $0.contains(hex) }
    }

    public func isVisuallySolved(_ hex: HexCoord) -> Bool {
        guard let tile = playfield.tiles[hex] else { return false }
        return tile.isSolved(orientation: orientation(of: hex))
    }

    public func neighborsAreSeamLocked(_ a: HexCoord, _ b: HexCoord) -> Bool {
        a.distance(to: b) == 1 && isVisuallySolved(a) && isVisuallySolved(b)
    }

    public func seamLockCount() -> Int {
        var count = 0
        for hex in playfield.hexes {
            for neighbor in hex.neighbors where neighbor > hex && playfield.tiles[neighbor] != nil {
                if neighborsAreSeamLocked(hex, neighbor) {
                    count += 1
                }
            }
        }
        return count
    }

    public func hintHex() -> HexCoord? {
        playfield.hexes.first { hex in
            !isLocked(hex) && !isVisuallySolved(hex)
        }
    }

    @discardableResult
    public mutating func tap(_ hex: HexCoord) -> TapOutcome {
        guard playfield.tiles[hex] != nil else { return .ignored }
        if isLocked(hex) {
            return .locked(hex)
        }
        let beforeSeams = seamLockCount()
        let affected = applyRotation(from: hex)
        history.append(hex)
        moves += 1
        hasMoved = true
        let afterSeams = seamLockCount()
        return .rotated(
            hex: hex,
            affected: affected,
            seamLocks: max(0, afterSeams - beforeSeams),
            solved: isSolved
        )
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let last = history.popLast() else { return false }
        applyInverse(of: last)
        moves = max(0, moves - 1)
        if history.isEmpty {
            hasMoved = false
            orientations = playfield.startOrientations
            moves = 0
        }
        return true
    }

    public mutating func reset() {
        orientations = playfield.startOrientations
        history = []
        moves = 0
        hasMoved = false
    }

    mutating func resetToSolved() {
        for hex in playfield.hexes {
            orientations[hex] = 0
        }
        history = []
        moves = 0
        hasMoved = false
    }

    /// Inverse tap that undoes a single recorded player move.
    public func inverseTap(of hex: HexCoord) -> HexCoord {
        if let coupling = coupling(containing: hex), coupling.opposing, coupling.members.count == 2 {
            return coupling.members.first { $0 != hex } ?? hex
        }
        return hex
    }

    public mutating func applyInverse(of hex: HexCoord) {
        if let coupling = coupling(containing: hex), coupling.opposing, coupling.members.count == 2 {
            let partner = coupling.members.first { $0 != hex } ?? hex
            _ = applyRotation(from: partner)
            return
        }
        for _ in 0..<5 {
            _ = applyRotation(from: hex)
        }
    }

    @discardableResult
    private mutating func applyRotation(from hex: HexCoord) -> [HexCoord] {
        var deltas: [HexCoord: Int] = [hex: 1]
        if let coupling = coupling(containing: hex) {
            if coupling.opposing {
                for member in coupling.members {
                    deltas[member] = member == hex ? 1 : -1
                }
            } else {
                for member in coupling.members {
                    deltas[member] = 1
                }
            }
        }

        var affected: [HexCoord] = []
        for (member, delta) in deltas {
            guard !isLocked(member) else { continue }
            let current = orientation(of: member)
            orientations[member] = ((current + delta) % 6 + 6) % 6
            affected.append(member)
        }
        return affected.sorted()
    }
}

extension PuzzleEngine {
    public static func == (lhs: PuzzleEngine, rhs: PuzzleEngine) -> Bool {
        lhs.playfield.level.id == rhs.playfield.level.id
            && lhs.orientations == rhs.orientations
            && lhs.moves == rhs.moves
            && lhs.history == rhs.history
    }
}
