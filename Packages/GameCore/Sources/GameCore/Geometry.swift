import Foundation

public enum Geometry {
    public static func pointInConvexPolygon(_ point: Vec2, _ polygon: [Vec2], epsilon: Double = 1e-9) -> Bool {
        guard polygon.count >= 3 else { return false }
        var sign = 0
        for i in polygon.indices {
            let a = polygon[i]
            let b = polygon[(i + 1) % polygon.count]
            let cross = (b - a).cross(point - a)
            if abs(cross) <= epsilon { continue }
            let current = cross > 0 ? 1 : -1
            if sign == 0 {
                sign = current
            } else if sign != current {
                return false
            }
        }
        return true
    }

    public static func pointInPolygon(_ point: Vec2, _ polygon: [Vec2]) -> Bool {
        guard polygon.count >= 3 else { return false }
        var inside = false
        var j = polygon.count - 1
        for i in polygon.indices {
            let pi = polygon[i]
            let pj = polygon[j]
            let intersect = ((pi.y > point.y) != (pj.y > point.y))
                && (point.x < (pj.x - pi.x) * (point.y - pi.y) / ((pj.y - pi.y) + 1e-18) + pi.x)
            if intersect { inside.toggle() }
            j = i
        }
        return inside
    }

    public static func polygonArea(_ polygon: [Vec2]) -> Double {
        guard polygon.count >= 3 else { return 0 }
        var sum = 0.0
        for i in polygon.indices {
            let a = polygon[i]
            let b = polygon[(i + 1) % polygon.count]
            sum += a.cross(b)
        }
        return abs(sum) / 2
    }

    public static func ensureCounterClockwise(_ polygon: [Vec2]) -> [Vec2] {
        guard polygon.count >= 3 else { return polygon }
        var sum = 0.0
        for i in polygon.indices {
            let a = polygon[i]
            let b = polygon[(i + 1) % polygon.count]
            sum += a.cross(b)
        }
        return sum < 0 ? polygon.reversed() : polygon
    }

    public static func rotate(_ polygon: [Vec2], around center: Vec2, radians: Double) -> [Vec2] {
        polygon.map { center + ($0 - center).rotated(by: radians) }
    }

    public static func translate(_ polygon: [Vec2], by delta: Vec2) -> [Vec2] {
        polygon.map { $0 + delta }
    }

    public static func scale(_ polygon: [Vec2], around center: Vec2, factor: Double) -> [Vec2] {
        polygon.map { center + ($0 - center) * factor }
    }
}
