import Foundation

/// Sutherland–Hodgman clipping of a subject polygon against a convex clip polygon.
public enum PolygonClip {
    public static func clip(_ subject: [Vec2], toConvex clipPolygon: [Vec2], epsilon: Double = 1e-10) -> [Vec2] {
        let clip = Geometry.ensureCounterClockwise(clipPolygon)
        guard subject.count >= 3, clip.count >= 3 else { return [] }

        var output = subject
        for i in clip.indices {
            let a = clip[i]
            let b = clip[(i + 1) % clip.count]
            let input = output
            output = []
            guard let last = input.last else { return [] }
            var previous = last
            for current in input {
                let currentInside = isInside(current, edgeStart: a, edgeEnd: b, epsilon: epsilon)
                let previousInside = isInside(previous, edgeStart: a, edgeEnd: b, epsilon: epsilon)
                if currentInside {
                    if !previousInside, let hit = intersection(previous, current, a, b) {
                        output.append(hit)
                    }
                    output.append(current)
                } else if previousInside, let hit = intersection(previous, current, a, b) {
                    output.append(hit)
                }
                previous = current
            }
            if output.isEmpty { return [] }
        }

        return deduplicate(output, epsilon: 1e-9)
    }

    public static func clipPolygons(_ polygons: [WorldPolygon], toConvex clipPolygon: [Vec2]) -> [WorldPolygon] {
        var result: [WorldPolygon] = []
        result.reserveCapacity(polygons.count)
        for polygon in polygons {
            let clipped = clip(polygon.points, toConvex: clipPolygon)
            if clipped.count >= 3, Geometry.polygonArea(clipped) > 1e-8 {
                result.append(WorldPolygon(points: clipped, fill: polygon.fill, stroke: polygon.stroke))
            }
        }
        return result
    }

    private static func isInside(_ point: Vec2, edgeStart: Vec2, edgeEnd: Vec2, epsilon: Double) -> Bool {
        (edgeEnd - edgeStart).cross(point - edgeStart) >= -epsilon
    }

    private static func intersection(_ p1: Vec2, _ p2: Vec2, _ a: Vec2, _ b: Vec2) -> Vec2? {
        let r = p2 - p1
        let s = b - a
        let denom = r.cross(s)
        if abs(denom) < 1e-14 {
            return p2
        }
        let t = (a - p1).cross(s) / denom
        return p1 + r * t
    }

    private static func deduplicate(_ points: [Vec2], epsilon: Double) -> [Vec2] {
        guard !points.isEmpty else { return [] }
        var result: [Vec2] = [points[0]]
        for point in points.dropFirst() where point.distance(to: result.last!) > epsilon {
            result.append(point)
        }
        if result.count >= 2, result.first!.distance(to: result.last!) <= epsilon {
            result.removeLast()
        }
        return result
    }
}
