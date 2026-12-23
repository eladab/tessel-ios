import XCTest
@testable import GameCore

final class PolygonClipTests: XCTestCase {
    func testClipKeepsInteriorPolygon() {
        let hex = HexLayout.puzzle.localVertices()
        let square = [Vec2(-0.2, -0.2), Vec2(0.2, -0.2), Vec2(0.2, 0.2), Vec2(-0.2, 0.2)]
        let clipped = PolygonClip.clip(square, toConvex: hex)
        XCTAssertEqual(clipped.count, 4)
        XCTAssertEqual(Geometry.polygonArea(clipped), 0.16, accuracy: 1e-6)
    }

    func testClipRemovesExteriorPolygon() {
        let hex = HexLayout.puzzle.localVertices()
        let square = [Vec2(4, 4), Vec2(5, 4), Vec2(5, 5), Vec2(4, 5)]
        XCTAssertTrue(PolygonClip.clip(square, toConvex: hex).isEmpty)
    }

    func testClipCutsOverlappingPolygon() {
        let hex = HexLayout.puzzle.localVertices()
        let square = [Vec2(0, -0.2), Vec2(2, -0.2), Vec2(2, 0.2), Vec2(0, 0.2)]
        let clipped = PolygonClip.clip(square, toConvex: hex)
        XCTAssertGreaterThanOrEqual(clipped.count, 3)
        XCTAssertLessThan(Geometry.polygonArea(clipped), Geometry.polygonArea(square))
        for point in clipped {
            XCTAssertTrue(Geometry.pointInConvexPolygon(point, hex, epsilon: 1e-6))
        }
    }

    func testWorldPolygonClipPreservesFill() {
        let hex = HexCoord.origin
        let layout = HexLayout.puzzle
        let polygon = WorldPolygon(
            points: layout.vertices(of: hex).map { $0 * 0.4 },
            fill: EscherInk.left
        )
        let clipped = PolygonClip.clipPolygons([polygon], toConvex: layout.vertices(of: hex))
        XCTAssertEqual(clipped.count, 1)
        XCTAssertEqual(clipped[0].fill, EscherInk.left)
    }
}
