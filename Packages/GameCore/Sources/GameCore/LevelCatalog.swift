import Foundation

public enum LevelCatalog {
    public static let levels: [LevelDefinition] = [
        LevelDefinition(
            id: 1,
            title: "First Cube",
            artworkTitle: "Tumbling Block",
            chapter: 1,
            chapterTitle: "Forms",
            radius: 1,
            artwork: .firstCube,
            scrambleSeed: 0xC0FFEE01,
            scrambleMoves: 4
        ),
        LevelDefinition(
            id: 2,
            title: "Hollow Frame",
            artworkTitle: "Impossible Frame",
            chapter: 1,
            chapterTitle: "Forms",
            radius: 1,
            artwork: .hollowFrame,
            scrambleSeed: 0xC0FFEE02,
            scrambleMoves: 8
        ),
        LevelDefinition(
            id: 3,
            title: "Tribar",
            artworkTitle: "Penrose Tribar",
            chapter: 1,
            chapterTitle: "Forms",
            radius: 2,
            artwork: .tribar,
            scrambleSeed: 0xC0FFEE03,
            scrambleMoves: 14
        ),
        LevelDefinition(
            id: 4,
            title: "Ascending",
            artworkTitle: "Endless Stair",
            chapter: 1,
            chapterTitle: "Forms",
            radius: 2,
            artwork: .ascending,
            scrambleSeed: 0xC0FFEE04,
            scrambleMoves: 16
        ),
        LevelDefinition(
            id: 5,
            title: "Keystone Vault",
            artworkTitle: "The Vault",
            chapter: 2,
            chapterTitle: "Anchors",
            radius: 2,
            artwork: .keystoneVault,
            locked: [HexCoord(0, 0), HexCoord(1, -1), HexCoord(-1, 1)],
            scrambleSeed: 0xC0FFEE05,
            scrambleMoves: 16,
            caption: "Pinned keystones stay fixed"
        ),
        LevelDefinition(
            id: 6,
            title: "Necker Lattice",
            artworkTitle: "Reversible Lattice",
            chapter: 2,
            chapterTitle: "Anchors",
            radius: 2,
            artwork: .neckerLattice,
            locked: [HexCoord(0, 0), HexCoord(2, -1)],
            scrambleSeed: 0xC0FFEE06,
            scrambleMoves: 18
        ),
        LevelDefinition(
            id: 7,
            title: "Cantilever",
            artworkTitle: "Hanging Mass",
            chapter: 2,
            chapterTitle: "Anchors",
            radius: 2,
            artwork: .cantilever,
            locked: [HexCoord(0, 0), HexCoord(-2, 1), HexCoord(2, -1)],
            scrambleSeed: 0xC0FFEE07,
            scrambleMoves: 18
        ),
        LevelDefinition(
            id: 8,
            title: "Infinity Wells",
            artworkTitle: "Nested Shafts",
            chapter: 2,
            chapterTitle: "Anchors",
            radius: 2,
            artwork: .infinityWells,
            locked: [HexCoord(0, 0), HexCoord(0, -2), HexCoord(0, 2)],
            scrambleSeed: 0xC0FFEE08,
            scrambleMoves: 20
        ),
        LevelDefinition(
            id: 9,
            title: "Twin Pivot",
            artworkTitle: "Paired Arch",
            chapter: 3,
            chapterTitle: "Gears",
            radius: 2,
            artwork: .twinPivot,
            couplings: [
                Coupling(members: [HexCoord(-1, 0), HexCoord(1, 0)])
            ],
            scrambleSeed: 0xC0FFEE09,
            scrambleMoves: 16,
            caption: "Linked tiles turn together"
        ),
        LevelDefinition(
            id: 10,
            title: "Counterpoise",
            artworkTitle: "Double Weave",
            chapter: 3,
            chapterTitle: "Gears",
            radius: 2,
            artwork: .counterpoise,
            locked: [HexCoord(0, 0), HexCoord(0, -2)],
            couplings: [
                Coupling(members: [HexCoord(-2, 1), HexCoord(2, -1)], opposing: true),
                Coupling(members: [HexCoord(-1, -1), HexCoord(1, 1)], opposing: true)
            ],
            scrambleSeed: 0xC0FFEE0A,
            scrambleMoves: 18
        ),
        LevelDefinition(
            id: 11,
            title: "Escher's Atrium",
            artworkTitle: "The Atrium",
            chapter: 3,
            chapterTitle: "Gears",
            radius: 2,
            artwork: .escherAtrium,
            locked: [HexCoord(0, 0), HexCoord(-2, 2)],
            couplings: [
                Coupling(members: [HexCoord(-1, 0), HexCoord(1, -1), HexCoord(0, 1)]),
                Coupling(members: [HexCoord(2, -2), HexCoord(-2, 0)], opposing: true)
            ],
            scrambleSeed: 0xC0FFEE0B,
            scrambleMoves: 20
        ),
        LevelDefinition(
            id: 12,
            title: "Grand Monument",
            artworkTitle: "Impossible Monument",
            chapter: 3,
            chapterTitle: "Gears",
            radius: 3,
            artwork: .grandMonument,
            locked: [HexCoord(0, 0), HexCoord(3, -3), HexCoord(-3, 3), HexCoord(0, 3)],
            couplings: [
                Coupling(members: [HexCoord(-2, 0), HexCoord(2, 0)]),
                Coupling(members: [HexCoord(-1, 2), HexCoord(1, -2)], opposing: true),
                Coupling(members: [HexCoord(3, -1), HexCoord(3, -2), HexCoord(2, -3)])
            ],
            scrambleSeed: 0xC0FFEE0C,
            scrambleMoves: 24
        ),
        LevelDefinition(
            id: 13,
            title: "Swallows",
            artworkTitle: "Cubes Take Flight",
            chapter: 4,
            chapterTitle: "Creatures",
            radius: 2,
            artwork: .swallows,
            scrambleSeed: 0xC0FFEE0D,
            scrambleMoves: 14,
            caption: "Cubes unfold into swallows"
        ),
        LevelDefinition(
            id: 14,
            title: "Geckos",
            artworkTitle: "Ascent on the Column",
            chapter: 4,
            chapterTitle: "Creatures",
            radius: 2,
            artwork: .geckos,
            locked: [HexCoord(0, 0)],
            scrambleSeed: 0xC0FFEE0E,
            scrambleMoves: 16
        ),
        LevelDefinition(
            id: 15,
            title: "Koi",
            artworkTitle: "Spiral Lotus",
            chapter: 4,
            chapterTitle: "Creatures",
            radius: 2,
            artwork: .koi,
            scrambleSeed: 0xC0FFEE0F,
            scrambleMoves: 16
        ),
        LevelDefinition(
            id: 16,
            title: "Moths",
            artworkTitle: "Owl in the Arch",
            chapter: 4,
            chapterTitle: "Creatures",
            radius: 2,
            artwork: .moths,
            couplings: [
                Coupling(members: [HexCoord(-1, 0), HexCoord(1, 0)])
            ],
            scrambleSeed: 0xC0FFEE10,
            scrambleMoves: 16,
            caption: "Linked tiles turn together"
        ),
        LevelDefinition(
            id: 17,
            title: "Sky and Water",
            artworkTitle: "Horizon Metamorphosis",
            chapter: 4,
            chapterTitle: "Creatures",
            radius: 3,
            artwork: .skyAndWater,
            locked: [HexCoord(0, 0), HexCoord(0, 3), HexCoord(0, -3)],
            scrambleSeed: 0xC0FFEE11,
            scrambleMoves: 22
        ),
        LevelDefinition(
            id: 18,
            title: "Reptiles",
            artworkTitle: "Off the Page",
            chapter: 4,
            chapterTitle: "Creatures",
            radius: 3,
            artwork: .reptiles,
            locked: [HexCoord(0, 0), HexCoord(3, -3)],
            couplings: [
                Coupling(members: [HexCoord(-2, 0), HexCoord(2, 0)]),
                Coupling(members: [HexCoord(-1, 2), HexCoord(1, -2)], opposing: true)
            ],
            scrambleSeed: 0xC0FFEE12,
            scrambleMoves: 22
        )
    ]

    /// Linear play order. Creature puzzles appear early so the flock is not
    /// hidden behind the original twelve sculptures. Level ids stay stable.
    public static let playOrder: [Int] = [
        1, 13, 2, 3, 14, 4, 5, 6, 15, 7, 8, 9, 16, 10, 11, 12, 17, 18
    ]

    public static func nextID(after id: Int) -> Int? {
        guard let index = playOrder.firstIndex(of: id) else { return nil }
        let next = index + 1
        guard next < playOrder.count else { return nil }
        return playOrder[next]
    }

    public static var lastPlayableID: Int {
        playOrder.last ?? levels.last?.id ?? 1
    }

    public static func level(id: Int) -> LevelDefinition {
        levels.first { $0.id == id } ?? levels[0]
    }

    private static var cache: [Int: Playfield] = [:]
    private static let cacheLock = NSLock()

    public static func playfield(for level: LevelDefinition) -> Playfield {
        cacheLock.lock()
        if let cached = cache[level.id] {
            cacheLock.unlock()
            return cached
        }
        cacheLock.unlock()

        let built = build(level)

        cacheLock.lock()
        cache[level.id] = built
        cacheLock.unlock()
        return built
    }

    public static func playfield(id: Int) -> Playfield {
        playfield(for: level(id: id))
    }

    public static func build(_ level: LevelDefinition) -> Playfield {
        let layout = HexLayout.puzzle
        let hexes = level.hexes
        let raw = Artworks.polygons(for: level.artwork)
        let bounds = layout.clusterBounds(hexes: hexes)
        let fitted = ArtworkFit.fit(raw, into: bounds, padding: layout.size * 0.08)
        let tiles = TileClipper.clip(worldPolygons: fitted, hexes: hexes, layout: layout)

        var solved = PuzzleEngine(
            playfield: Playfield(
                level: level,
                layout: layout,
                hexes: hexes,
                tiles: tiles,
                worldPolygons: fitted,
                startOrientations: Dictionary(uniqueKeysWithValues: hexes.map { ($0, 0) }),
                scrambleTaps: [],
                par: 0
            )
        )
        solved.resetToSolved()

        let scrambled = Scrambler.scramble(
            playfieldSolved: solved,
            seed: level.scrambleSeed,
            moves: level.scrambleMoves
        )

        return Playfield(
            level: level,
            layout: layout,
            hexes: hexes,
            tiles: tiles,
            worldPolygons: fitted,
            startOrientations: scrambled.orientations,
            scrambleTaps: scrambled.taps,
            par: scrambled.par
        )
    }

    /// Replay the inverse of the scramble and confirm the puzzle solves.
    public static func verifySolvable(_ playfield: Playfield) -> Bool {
        var engine = PuzzleEngine(playfield: playfield)
        if engine.isSolved { return false }
        for tap in playfield.scrambleTaps.reversed() {
            engine.applyInverse(of: tap)
        }
        return engine.isSolved
    }
}
