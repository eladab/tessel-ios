import Foundation

/// Pointy-top axial layout. `size` is the distance from center to a vertex.
public struct HexLayout: Equatable, Sendable {
    public var size: Double
    public var origin: Vec2

    public init(size: Double, origin: Vec2 = .zero) {
        self.size = size
        self.origin = origin
    }

    public static let puzzle = HexLayout(size: 1)

    public func center(of hex: HexCoord) -> Vec2 {
        let x = size * (3.0.squareRoot() * Double(hex.q) + 3.0.squareRoot() / 2 * Double(hex.r))
        let y = size * (1.5 * Double(hex.r))
        return origin + Vec2(x, y)
    }

    /// Pointy-top vertices, counter-clockwise, starting near the lower-right.
    public func vertices(of hex: HexCoord) -> [Vec2] {
        vertices(around: center(of: hex))
    }

    public func vertices(around center: Vec2) -> [Vec2] {
        (0..<6).map { index in
            let angle = Double(index) * .pi / 3 - .pi / 6
            return center + Vec2(cos(angle) * size, sin(angle) * size)
        }
    }

    public func localVertices() -> [Vec2] {
        vertices(around: .zero)
    }

    /// Hex whose Voronoi cell contains `point`, using cube rounding.
    public func hex(containing point: Vec2) -> HexCoord {
        let local = point - origin
        let q = (3.0.squareRoot() / 3 * local.x - 1.0 / 3 * local.y) / size
        let r = (2.0 / 3 * local.y) / size
        return HexLayout.round(q: q, r: r)
    }

    public static func round(q: Double, r: Double) -> HexCoord {
        let s = -q - r
        var rq = q.rounded()
        var rr = r.rounded()
        let rs = s.rounded()
        let qDiff = abs(rq - q)
        let rDiff = abs(rr - r)
        let sDiff = abs(rs - s)
        if qDiff > rDiff && qDiff > sDiff {
            rq = -rr - rs
        } else if rDiff > sDiff {
            rr = -rq - rs
        }
        return HexCoord(Int(rq), Int(rr))
    }

    public func contains(_ point: Vec2, hex: HexCoord, epsilon: Double = 1e-9) -> Bool {
        Geometry.pointInConvexPolygon(point, vertices(of: hex), epsilon: epsilon)
    }

    public func clusterBounds(hexes: [HexCoord]) -> Rect2 {
        var points: [Vec2] = []
        points.reserveCapacity(hexes.count * 6)
        for hex in hexes {
            points.append(contentsOf: vertices(of: hex))
        }
        return Rect2.bounding(points) ?? Rect2(minX: -1, minY: -1, maxX: 1, maxY: 1)
    }

    /// Shared edge between two neighboring hexes, if they touch.
    public func sharedEdge(_ a: HexCoord, _ b: HexCoord) -> (Vec2, Vec2)? {
        guard a.distance(to: b) == 1 else { return nil }
        let va = vertices(of: a)
        let vb = vertices(of: b)
        var shared: [Vec2] = []
        for pa in va {
            for pb in vb where pa.distance(to: pb) < size * 1e-6 {
                if !shared.contains(where: { $0.distance(to: pa) < size * 1e-6 }) {
                    shared.append(pa)
                }
            }
        }
        guard shared.count >= 2 else { return nil }
        return (shared[0], shared[1])
    }
}
