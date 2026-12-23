import Foundation

public enum Scrambler {
    public struct Result: Equatable, Sendable {
        public var orientations: [HexCoord: Int]
        public var taps: [HexCoord]
        public var par: Int
    }

    /// Scramble from the solved state using only legal player taps.
    public static func scramble(playfieldSolved engine: PuzzleEngine, seed: UInt64, moves: Int) -> Result {
        var generator = SeededGenerator(seed: seed)
        var puzzle = engine
        puzzle.resetToSolved()

        let candidates = puzzle.playfield.hexes.filter { !puzzle.isLocked($0) }
        precondition(!candidates.isEmpty, "A level needs at least one rotatable hex")

        var taps: [HexCoord] = []
        var attempts = 0
        let target = max(1, moves)

        while (taps.count < target || puzzle.isSolved) && attempts < target * 40 {
            attempts += 1
            let hex = candidates[Int(generator.next() % UInt64(candidates.count))]
            if let last = taps.last, last == hex, candidates.count > 1 {
                continue
            }
            _ = puzzle.tap(hex)
            taps.append(hex)
        }

        if puzzle.isSolved {
            // Deterministic fallback: rotate the first free hex once.
            if let hex = candidates.first {
                _ = puzzle.tap(hex)
                taps.append(hex)
            }
        }

        return Result(orientations: puzzle.orientations, taps: taps, par: taps.count)
    }
}
