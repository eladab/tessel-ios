import Foundation

public struct ClippedTile: Equatable, Sendable {
    public var coord: HexCoord
    /// Polygons in hex-local space at the solved orientation (0).
    public var localPolygons: [WorldPolygon]
    /// Orientations that look identical to the solved artwork.
    public var solvedOrientations: Set<Int>

    public init(coord: HexCoord, localPolygons: [WorldPolygon], solvedOrientations: Set<Int>) {
        self.coord = coord
        self.localPolygons = localPolygons
        self.solvedOrientations = solvedOrientations
    }

    public func polygons(rotatedBy orientation: Int) -> [WorldPolygon] {
        localPolygons.map { $0.rotatedClockwise(steps: orientation) }
    }

    public func isSolved(orientation: Int) -> Bool {
        solvedOrientations.contains(((orientation % 6) + 6) % 6)
    }
}

public enum TileClipper {
    public static func clip(
        worldPolygons: [WorldPolygon],
        hexes: [HexCoord],
        layout: HexLayout
    ) -> [HexCoord: ClippedTile] {
        var tiles: [HexCoord: ClippedTile] = [:]
        for hex in hexes {
            let clipPolygon = layout.vertices(of: hex)
            let clipped = PolygonClip.clipPolygons(worldPolygons, toConvex: clipPolygon)
            let center = layout.center(of: hex)
            let local = clipped.map { $0.translated(by: -center) }
            let solved = SymmetryAnalyzer.solvedOrientations(localPolygons: local, hexSize: layout.size)
            tiles[hex] = ClippedTile(coord: hex, localPolygons: local, solvedOrientations: solved)
        }
        return tiles
    }

    /// Color of the assembled puzzle at a world point, using each tile's current orientation.
    public static func assembledColor(
        at point: Vec2,
        tiles: [HexCoord: ClippedTile],
        orientations: [HexCoord: Int],
        layout: HexLayout
    ) -> InkColor {
        let hex = layout.hex(containing: point)
        guard let tile = tiles[hex], layout.contains(point, hex: hex, epsilon: 1e-6) else {
            return EscherInk.paper
        }
        let local = point - layout.center(of: hex)
        let orientation = orientations[hex] ?? 0
        let polygons = tile.polygons(rotatedBy: orientation)
        return sample(local, polygons: polygons)
    }

    public static func sample(_ point: Vec2, polygons: [WorldPolygon]) -> InkColor {
        var color = EscherInk.paper
        for polygon in polygons where Geometry.pointInPolygon(point, polygon.points) {
            color = polygon.fill
        }
        return color
    }
}
