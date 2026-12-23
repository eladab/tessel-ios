import Foundation

/// Axial hex coordinate. Cube `s` is implied: `s = -q - r`.
public struct HexCoord: Equatable, Hashable, Sendable, Comparable {
    public var q: Int
    public var r: Int

    public init(_ q: Int, _ r: Int) {
        self.q = q
        self.r = r
    }

    public var s: Int { -q - r }

    public static let origin = HexCoord(0, 0)

    public static let neighborOffsets: [HexCoord] = [
        HexCoord(1, 0),
        HexCoord(1, -1),
        HexCoord(0, -1),
        HexCoord(-1, 0),
        HexCoord(-1, 1),
        HexCoord(0, 1)
    ]

    public var neighbors: [HexCoord] {
        HexCoord.neighborOffsets.map { HexCoord(q + $0.q, r + $0.r) }
    }

    public func neighbor(_ direction: Int) -> HexCoord {
        let offset = HexCoord.neighborOffsets[((direction % 6) + 6) % 6]
        return HexCoord(q + offset.q, r + offset.r)
    }

    public func distance(to other: HexCoord) -> Int {
        (abs(q - other.q) + abs(r - other.r) + abs(s - other.s)) / 2
    }

    public static func < (lhs: HexCoord, rhs: HexCoord) -> Bool {
        if lhs.q != rhs.q { return lhs.q < rhs.q }
        return lhs.r < rhs.r
    }

    /// All hexes in a hexagon of the given radius, including the origin.
    public static func hexes(inRadius radius: Int) -> [HexCoord] {
        precondition(radius >= 0)
        var result: [HexCoord] = []
        result.reserveCapacity(1 + 3 * radius * (radius + 1))
        for q in -radius...radius {
            let rMin = max(-radius, -q - radius)
            let rMax = min(radius, -q + radius)
            for r in rMin...rMax {
                result.append(HexCoord(q, r))
            }
        }
        return result.sorted()
    }
}
