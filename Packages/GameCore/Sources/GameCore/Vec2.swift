import Foundation

/// Two-dimensional vector used throughout the puzzle geometry.
/// GameCore uses a Y-up world so hex math matches the usual axial layout.
public struct Vec2: Equatable, Hashable, Sendable {
    public var x: Double
    public var y: Double

    public init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }

    public static let zero = Vec2(0, 0)

    public static func + (lhs: Vec2, rhs: Vec2) -> Vec2 {
        Vec2(lhs.x + rhs.x, lhs.y + rhs.y)
    }

    public static func - (lhs: Vec2, rhs: Vec2) -> Vec2 {
        Vec2(lhs.x - rhs.x, lhs.y - rhs.y)
    }

    public static func * (lhs: Vec2, rhs: Double) -> Vec2 {
        Vec2(lhs.x * rhs, lhs.y * rhs)
    }

    public static func * (lhs: Double, rhs: Vec2) -> Vec2 {
        rhs * lhs
    }

    public static prefix func - (value: Vec2) -> Vec2 {
        Vec2(-value.x, -value.y)
    }

    public var length: Double {
        (x * x + y * y).squareRoot()
    }

    public var lengthSquared: Double {
        x * x + y * y
    }

    public func dot(_ other: Vec2) -> Double {
        x * other.x + y * other.y
    }

    public func cross(_ other: Vec2) -> Double {
        x * other.y - y * other.x
    }

    public func rotated(by radians: Double) -> Vec2 {
        let c = cos(radians)
        let s = sin(radians)
        return Vec2(x * c - y * s, x * s + y * c)
    }

    /// Clockwise rotation in Y-up space, in 60° steps.
    public func rotatedClockwise(steps: Int) -> Vec2 {
        let turns = ((steps % 6) + 6) % 6
        return rotated(by: -Double(turns) * .pi / 3)
    }

    public func distance(to other: Vec2) -> Double {
        (self - other).length
    }
}

public struct Rect2: Equatable, Sendable {
    public var minX: Double
    public var minY: Double
    public var maxX: Double
    public var maxY: Double

    public init(minX: Double, minY: Double, maxX: Double, maxY: Double) {
        self.minX = minX
        self.minY = minY
        self.maxX = maxX
        self.maxY = maxY
    }

    public var width: Double { maxX - minX }
    public var height: Double { maxY - minY }
    public var center: Vec2 { Vec2((minX + maxX) / 2, (minY + maxY) / 2) }

    public func inset(by padding: Double) -> Rect2 {
        Rect2(minX: minX + padding, minY: minY + padding, maxX: maxX - padding, maxY: maxY - padding)
    }

    public static func bounding(_ points: [Vec2]) -> Rect2? {
        guard let first = points.first else { return nil }
        var minX = first.x
        var minY = first.y
        var maxX = first.x
        var maxY = first.y
        for point in points.dropFirst() {
            minX = min(minX, point.x)
            minY = min(minY, point.y)
            maxX = max(maxX, point.x)
            maxY = max(maxY, point.y)
        }
        return Rect2(minX: minX, minY: minY, maxX: maxX, maxY: maxY)
    }
}
