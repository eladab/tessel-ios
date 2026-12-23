import XCTest
@testable import GameCore

final class PuzzleEngineTests: XCTestCase {
    func testTapRotatesUnlockedHexClockwise() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 1))
        let hex = HexCoord(1, 0)
        XCTAssertFalse(engine.isLocked(hex))
        let before = engine.orientation(of: hex)
        let outcome = engine.tap(hex)
        guard case .rotated = outcome else {
            return XCTFail("Expected a rotation")
        }
        XCTAssertEqual(engine.orientation(of: hex), (before + 1) % 6)
        XCTAssertEqual(engine.moves, 1)
    }

    func testLockedKeystoneDoesNotRotate() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 5))
        let locked = HexCoord.origin
        XCTAssertTrue(engine.isLocked(locked))
        let before = engine.orientation(of: locked)
        XCTAssertEqual(engine.tap(locked), .locked(locked))
        XCTAssertEqual(engine.orientation(of: locked), before)
        XCTAssertEqual(engine.moves, 0)
    }

    func testCoupledPairTurnsTogether() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 9))
        let a = HexCoord(-1, 0)
        let b = HexCoord(1, 0)
        let beforeA = engine.orientation(of: a)
        let beforeB = engine.orientation(of: b)
        _ = engine.tap(a)
        XCTAssertEqual(engine.orientation(of: a), (beforeA + 1) % 6)
        XCTAssertEqual(engine.orientation(of: b), (beforeB + 1) % 6)
        XCTAssertEqual(engine.moves, 1)
    }

    func testOpposingPairTurnsOppositeWays() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 10))
        let a = HexCoord(-2, 1)
        let b = HexCoord(2, -1)
        let beforeA = engine.orientation(of: a)
        let beforeB = engine.orientation(of: b)
        _ = engine.tap(a)
        XCTAssertEqual(engine.orientation(of: a), (beforeA + 1) % 6)
        XCTAssertEqual(engine.orientation(of: b), (beforeB + 5) % 6)
    }

    func testUndoAndResetRestoreState() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 1))
        let start = engine.orientations
        let hex = engine.playfield.hexes.first { !engine.isLocked($0) }!
        _ = engine.tap(hex)
        XCTAssertNotEqual(engine.orientations, start)
        XCTAssertTrue(engine.undo())
        XCTAssertEqual(engine.orientations, start)
        XCTAssertEqual(engine.moves, 0)

        _ = engine.tap(hex)
        _ = engine.tap(HexCoord(0, 1))
        engine.reset()
        XCTAssertEqual(engine.orientations, start)
        XCTAssertEqual(engine.moves, 0)
        XCTAssertTrue(engine.history.isEmpty)
    }

    func testSixTapsReturnToStartForFreeHex() {
        var engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 2))
        let hex = HexCoord(1, -1)
        let start = engine.orientation(of: hex)
        for _ in 0..<6 {
            _ = engine.tap(hex)
        }
        XCTAssertEqual(engine.orientation(of: hex), start)
    }

    func testHintPrefersMisalignedUnlockedTile() {
        let engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: 1))
        let hint = engine.hintHex()
        XCTAssertNotNil(hint)
        XCTAssertFalse(engine.isLocked(hint!))
        XCTAssertFalse(engine.isVisuallySolved(hint!))
    }
}
