import Foundation

public struct Coupling: Equatable, Sendable {
    public var members: [HexCoord]
    /// When true, the partner of a tapped hex turns the opposite way.
    public var opposing: Bool

    public init(members: [HexCoord], opposing: Bool = false) {
        self.members = members
        self.opposing = opposing
    }

    public func contains(_ hex: HexCoord) -> Bool {
        members.contains(hex)
    }
}

public struct LevelDefinition: Equatable, Sendable, Identifiable {
    public var id: Int
    public var title: String
    public var artworkTitle: String
    public var chapter: Int
    public var chapterTitle: String
    public var radius: Int
    public var artwork: ArtworkID
    public var locked: [HexCoord]
    public var couplings: [Coupling]
    public var scrambleSeed: UInt64
    public var scrambleMoves: Int
    public var caption: String?

    public init(
        id: Int,
        title: String,
        artworkTitle: String,
        chapter: Int,
        chapterTitle: String,
        radius: Int,
        artwork: ArtworkID,
        locked: [HexCoord] = [],
        couplings: [Coupling] = [],
        scrambleSeed: UInt64,
        scrambleMoves: Int,
        caption: String? = nil
    ) {
        self.id = id
        self.title = title
        self.artworkTitle = artworkTitle
        self.chapter = chapter
        self.chapterTitle = chapterTitle
        self.radius = radius
        self.artwork = artwork
        self.locked = locked
        self.couplings = couplings
        self.scrambleSeed = scrambleSeed
        self.scrambleMoves = scrambleMoves
        self.caption = caption
    }

    public var hexes: [HexCoord] {
        HexCoord.hexes(inRadius: radius)
    }

    public var lockedSet: Set<HexCoord> {
        Set(locked)
    }
}

public enum TapOutcome: Equatable, Sendable {
    case ignored
    case locked(HexCoord)
    case rotated(hex: HexCoord, affected: [HexCoord], seamLocks: Int, solved: Bool)
}

public struct Playfield: Sendable {
    public let level: LevelDefinition
    public let layout: HexLayout
    public let hexes: [HexCoord]
    public let tiles: [HexCoord: ClippedTile]
    public let worldPolygons: [WorldPolygon]
    public let startOrientations: [HexCoord: Int]
    public let scrambleTaps: [HexCoord]
    public let par: Int

    public init(
        level: LevelDefinition,
        layout: HexLayout,
        hexes: [HexCoord],
        tiles: [HexCoord: ClippedTile],
        worldPolygons: [WorldPolygon],
        startOrientations: [HexCoord: Int],
        scrambleTaps: [HexCoord],
        par: Int
    ) {
        self.level = level
        self.layout = layout
        self.hexes = hexes
        self.tiles = tiles
        self.worldPolygons = worldPolygons
        self.startOrientations = startOrientations
        self.scrambleTaps = scrambleTaps
        self.par = par
    }
}
