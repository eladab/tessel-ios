import Foundation

/// A filled vector polygon in world or hex-local space.
public struct WorldPolygon: Equatable, Sendable {
    public var points: [Vec2]
    public var fill: InkColor
    public var stroke: Bool

    public init(points: [Vec2], fill: InkColor, stroke: Bool = true) {
        self.points = points
        self.fill = fill
        self.stroke = stroke
    }

    public func translated(by delta: Vec2) -> WorldPolygon {
        WorldPolygon(points: Geometry.translate(points, by: delta), fill: fill, stroke: stroke)
    }

    public func rotated(around center: Vec2, radians: Double) -> WorldPolygon {
        WorldPolygon(points: Geometry.rotate(points, around: center, radians: radians), fill: fill, stroke: stroke)
    }

    public func rotatedClockwise(steps: Int, around center: Vec2 = .zero) -> WorldPolygon {
        rotated(around: center, radians: -Double(((steps % 6) + 6) % 6) * .pi / 3)
    }
}
