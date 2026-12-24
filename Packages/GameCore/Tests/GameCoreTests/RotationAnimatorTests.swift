import XCTest
@testable import GameCore

final class RotationAnimatorTests: XCTestCase {
    func testWrappedDeltaTakesTheShortArc() {
        XCTAssertEqual(RotationAnimator.wrappedDelta(from: 0, to: 1), 1)
        XCTAssertEqual(RotationAnimator.wrappedDelta(from: 5, to: 0), 1)
        XCTAssertEqual(RotationAnimator.wrappedDelta(from: 0, to: 5), -1)
        XCTAssertEqual(RotationAnimator.wrappedDelta(from: 2, to: 2), 0)
    }

    func testTargetAngleLandsOnTheLogicalSpoke() {
        let target = RotationAnimator.targetAngle(visual: 0.42, logical: 2, delta: 1)
        XCTAssertTrue(RotationAnimator.isCongruent(target, logical: 2))
        XCTAssertGreaterThan(target, 0.42)
    }

    func testInterruptedClockwiseSpinStillSettlesOnTheLattice() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 1))
        var motion = BoardMotion(hexes: engine.playfield.hexes, orientations: engine.orientations)
        let hex = HexCoord(1, 0)
        var time = 0.0

        for step in 0..<12 {
            let before = engine.orientations
            _ = engine.tap(hex)
            motion.applyRotation(hexes: engine.playfield.hexes, before: before, after: engine.orientations, at: time)
            // Interrupt well before the 0.38s spin completes.
            time += 0.07 + Double(step % 3) * 0.03
            let visual = motion.orientation(of: hex, at: time)
            XCTAssertFalse(
                visual.isNaN,
                "Visual angle became NaN on rapid tap \(step)"
            )
        }

        time += RotationAnimator.duration + 0.01
        motion.finishIfNeeded(hexes: engine.playfield.hexes, orientations: engine.orientations, at: time)
        assertBoardSettled(motion, engine: engine, at: time)
        XCTAssertEqual(engine.orientation(of: hex), (PuzzleEngine(playfield: engine.playfield).orientation(of: hex) + 12) % 6)
    }

    func testTappingAnotherHexDoesNotFreezeAPartialSpin() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 2))
        var motion = BoardMotion(hexes: engine.playfield.hexes, orientations: engine.orientations)
        let first = HexCoord(1, 0)
        let second = HexCoord(0, 1)

        let beforeFirst = engine.orientations
        _ = engine.tap(first)
        motion.applyRotation(hexes: engine.playfield.hexes, before: beforeFirst, after: engine.orientations, at: 0)

        let mid = motion.orientation(of: first, at: 0.12)
        XCTAssertFalse(RotationAnimator.isCongruent(mid, logical: engine.orientation(of: first), epsilon: 0.02))

        let beforeSecond = engine.orientations
        _ = engine.tap(second)
        motion.applyRotation(hexes: engine.playfield.hexes, before: beforeSecond, after: engine.orientations, at: 0.12)

        // The first tile must keep moving toward its own target, not freeze at 0.12s.
        let later = motion.orientation(of: first, at: 0.30)
        XCTAssertNotEqual(later, mid, accuracy: 0.0001)

        motion.finishIfNeeded(hexes: engine.playfield.hexes, orientations: engine.orientations, at: 0.12 + RotationAnimator.duration + 0.01)
        assertBoardSettled(motion, engine: engine, at: 1.0)
    }

    func testLinkedAndOpposingGearsStayOnTheLatticeUnderBursts() {
        for levelID in [9, 10, 11, 16, 18] {
            var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: levelID))
            var motion = BoardMotion(hexes: engine.playfield.hexes, orientations: engine.orientations)
            let tappable = engine.playfield.hexes.filter { !engine.isLocked($0) }
            var time = 0.0

            for i in 0..<24 {
                let hex = tappable[i % tappable.count]
                let before = engine.orientations
                _ = engine.tap(hex)
                motion.applyRotation(
                    hexes: engine.playfield.hexes,
                    before: before,
                    after: engine.orientations,
                    at: time
                )
                time += 0.05
            }

            time += RotationAnimator.duration + 0.02
            motion.finishIfNeeded(hexes: engine.playfield.hexes, orientations: engine.orientations, at: time)
            assertBoardSettled(motion, engine: engine, at: time)
        }
    }

    func testSixInterruptedTapsReturnToTheOpeningSpoke() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 3))
        var motion = BoardMotion(hexes: engine.playfield.hexes, orientations: engine.orientations)
        let hex = HexCoord(1, -1)
        let startLogical = engine.orientation(of: hex)
        var time = 0.0

        for _ in 0..<6 {
            let before = engine.orientations
            _ = engine.tap(hex)
            motion.applyRotation(hexes: engine.playfield.hexes, before: before, after: engine.orientations, at: time)
            time += 0.09
        }

        time += RotationAnimator.duration
        motion.finishIfNeeded(hexes: engine.playfield.hexes, orientations: engine.orientations, at: time)
        XCTAssertEqual(engine.orientation(of: hex), startLogical)
        XCTAssertTrue(RotationAnimator.isCongruent(motion.orientation(of: hex, at: time), logical: startLogical))
        assertBoardSettled(motion, engine: engine, at: time)
    }

    func testSnapAfterUndoAndResetRestoresExactSpokes() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 13))
        var motion = BoardMotion(hexes: engine.playfield.hexes, orientations: engine.orientations)
        let hex = engine.playfield.hexes.first { !engine.isLocked($0) }!

        let before = engine.orientations
        _ = engine.tap(hex)
        motion.applyRotation(hexes: engine.playfield.hexes, before: before, after: engine.orientations, at: 0)
        XCTAssertTrue(engine.undo())
        motion.snap(hexes: engine.playfield.hexes, orientations: engine.orientations)
        assertBoardSettled(motion, engine: engine, at: 0)

        _ = engine.tap(hex)
        engine.reset()
        motion.snap(hexes: engine.playfield.hexes, orientations: engine.orientations)
        assertBoardSettled(motion, engine: engine, at: 0)
        XCTAssertFalse(motion.isAnimating)
    }

    func testLevelTransitionSnapClearsInFlightSpins() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 1))
        var motion = BoardMotion(hexes: engine.playfield.hexes, orientations: engine.orientations)
        let hex = HexCoord(1, 0)
        let before = engine.orientations
        _ = engine.tap(hex)
        motion.applyRotation(hexes: engine.playfield.hexes, before: before, after: engine.orientations, at: 0)
        XCTAssertTrue(motion.isAnimating)

        engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 13))
        motion.snap(hexes: engine.playfield.hexes, orientations: engine.orientations)
        XCTAssertFalse(motion.isAnimating)
        assertBoardSettled(motion, engine: engine, at: 0)
    }

    private func assertBoardSettled(_ motion: BoardMotion, engine: PuzzleEngine, at time: Double) {
        XCTAssertFalse(motion.isAnimating)
        for hex in engine.playfield.hexes {
            let visual = motion.orientation(of: hex, at: time)
            XCTAssertTrue(
                RotationAnimator.isCongruent(visual, logical: engine.orientation(of: hex)),
                "Hex \(hex.q),\(hex.r) settled at \(visual) but logical is \(engine.orientation(of: hex))"
            )
            XCTAssertEqual(visual, RotationAnimator.restingAngle(logical: engine.orientation(of: hex)), accuracy: 1e-9)
        }
    }
}
