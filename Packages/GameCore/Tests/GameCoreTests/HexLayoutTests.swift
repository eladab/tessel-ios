import XCTest
@testable import GameCore

final class HexLayoutTests: XCTestCase {
    func testRadiusCounts() {
        XCTAssertEqual(HexCoord.hexes(inRadius: 0).count, 1)
        XCTAssertEqual(HexCoord.hexes(inRadius: 1).count, 7)
        XCTAssertEqual(HexCoord.hexes(inRadius: 2).count, 19)
        XCTAssertEqual(HexCoord.hexes(inRadius: 3).count, 37)
    }

    func testNeighborsAreDistanceOne() {
        let origin = HexCoord.origin
        XCTAssertEqual(origin.neighbors.count, 6)
        for neighbor in origin.neighbors {
            XCTAssertEqual(origin.distance(to: neighbor), 1)
        }
        XCTAssertEqual(HexCoord(2, -1).distance(to: HexCoord(-1, 2)), 3)
    }

    func testCenterRoundTrip() {
        let layout = HexLayout(size: 1.25)
        for hex in HexCoord.hexes(inRadius: 3) {
            let center = layout.center(of: hex)
            XCTAssertEqual(layout.hex(containing: center), hex)
            XCTAssertTrue(layout.contains(center, hex: hex))
        }
    }

    func testPointInHexRejectsFarPoints() {
        let layout = HexLayout.puzzle
        let hex = HexCoord.origin
        XCTAssertTrue(layout.contains(layout.center(of: hex), hex: hex))
        XCTAssertFalse(layout.contains(Vec2(10, 10), hex: hex))
    }

    func testSharedEdgeExistsForNeighbors() {
        let layout = HexLayout.puzzle
        let edge = layout.sharedEdge(HexCoord.origin, HexCoord(1, 0))
        XCTAssertNotNil(edge)
        XCTAssertNil(layout.sharedEdge(HexCoord.origin, HexCoord(2, 0)))
    }

    func testClockwiseRotationMovesPoint() {
        let point = Vec2(1, 0)
        let rotated = point.rotatedClockwise(steps: 1)
        XCTAssertEqual(rotated.x, 0.5, accuracy: 1e-9)
        XCTAssertEqual(rotated.y, -3.0.squareRoot() / 2, accuracy: 1e-9)
        let full = point.rotatedClockwise(steps: 6)
        XCTAssertEqual(full.x, 1, accuracy: 1e-9)
        XCTAssertEqual(full.y, 0, accuracy: 1e-9)
    }
}
