import XCTest
@testable import GameCore

final class LevelCatalogTests: XCTestCase {
    func testEighteenHandcraftedLevels() {
        XCTAssertEqual(LevelCatalog.levels.count, 18)
        XCTAssertEqual(LevelCatalog.levels.map(\.id), Array(1...18))
        XCTAssertEqual(LevelCatalog.level(id: 1).hexes.count, 7)
        XCTAssertEqual(LevelCatalog.level(id: 3).hexes.count, 19)
        XCTAssertEqual(LevelCatalog.level(id: 12).hexes.count, 37)
        XCTAssertEqual(LevelCatalog.level(id: 17).hexes.count, 37)
        XCTAssertEqual(Set(LevelCatalog.levels.map(\.chapter)), [1, 2, 3, 4])
        XCTAssertEqual(LevelCatalog.playOrder.count, 18)
        XCTAssertEqual(Set(LevelCatalog.playOrder), Set(1...18))
        XCTAssertEqual(LevelCatalog.playOrder[1], 13, "Swallows should appear immediately after First Cube")
        XCTAssertEqual(LevelCatalog.nextID(after: 1), 13)
        XCTAssertEqual(LevelCatalog.nextID(after: 18), nil)
    }

    func testCreatureArtworkIsFigureRich() {
        var signatures: Set<Int> = []
        for id in [ArtworkID.swallows, .geckos, .koi, .moths, .skyAndWater, .reptiles] {
            let polygons = Artworks.polygons(for: id)
            XCTAssertGreaterThan(polygons.count, 12, "\(id) needs a composed multi-part figure")
            XCTAssertTrue(polygons.allSatisfy { $0.points.count >= 3 })
            XCTAssertTrue(polygons.contains { $0.fill.isAccent }, "\(id) should carry a restrained accent")
            signatures.insert(polygons.count)
            let areas = polygons.map { Geometry.polygonArea($0.points) }
            let largestFigure = areas.dropFirst().max() ?? 0
            XCTAssertGreaterThan(largestFigure, 1.2, "\(id) needs a sweeping figure, not a tiny stamp")
        }
        XCTAssertGreaterThanOrEqual(signatures.count, 4, "Creature boards should not share one repeated layout")
        XCTAssertGreaterThanOrEqual(CreatureArt.swallowMotif.count, 16)
        XCTAssertGreaterThanOrEqual(CreatureArt.geckoMotif.count, 20)
        XCTAssertGreaterThanOrEqual(CreatureArt.koiMotif.count, 16)
        XCTAssertGreaterThanOrEqual(CreatureArt.mothMotif.count, 20)
    }

    func testArchitecturalShadowsCarryASubtleAccent() {
        let cube = Artworks.polygons(for: .firstCube)
        XCTAssertTrue(cube.contains { $0.fill.isAccent }, "Shadow planes should pick up a woodblock tint")
        let vault = Artworks.polygons(for: .keystoneVault)
        XCTAssertTrue(vault.contains { $0.fill.isAccent })
    }

    func testEveryLevelHasArtworkPolygons() {
        for level in LevelCatalog.levels {
            let polygons = Artworks.polygons(for: level.artwork)
            XCTAssertFalse(polygons.isEmpty, "Level \(level.id) produced no polygons")
            XCTAssertTrue(polygons.allSatisfy { $0.points.count >= 3 })
        }
    }

    func testEveryTileReceivesClippedGeometry() {
        for level in LevelCatalog.levels {
            let field = LevelCatalog.playfield(for: level)
            XCTAssertEqual(field.tiles.count, level.hexes.count)
            let covered = field.tiles.values.filter { !$0.localPolygons.isEmpty }.count
            XCTAssertGreaterThan(covered, level.hexes.count / 2, "Level \(level.id) left too many empty hexes")
        }
    }

    func testScrambleIsDeterministicAndUnsolved() {
        for level in LevelCatalog.levels {
            let a = LevelCatalog.build(level)
            let b = LevelCatalog.build(level)
            XCTAssertEqual(a.startOrientations, b.startOrientations)
            XCTAssertEqual(a.scrambleTaps, b.scrambleTaps)
            XCTAssertEqual(a.par, b.par)
            XCTAssertGreaterThan(a.par, 0)
            let engine = PuzzleEngine(playfield: a)
            XCTAssertFalse(engine.isSolved, "Level \(level.id) scrambled into a solved state")
        }
    }

    func testAllEighteenLevelsAreSolvableByReversingTheScramble() {
        for level in LevelCatalog.levels {
            let field = LevelCatalog.playfield(for: level)
            XCTAssertTrue(
                LevelCatalog.verifySolvable(field),
                "Level \(level.id) \(level.title) is not solvable from its scramble"
            )
        }
    }

    func testSolvedAssemblyMatchesWorldArtwork() {
        for level in [LevelCatalog.level(id: 1), LevelCatalog.level(id: 3), LevelCatalog.level(id: 12), LevelCatalog.level(id: 13), LevelCatalog.level(id: 17)] {
            let field = LevelCatalog.playfield(for: level)
            let solved = Dictionary(uniqueKeysWithValues: field.hexes.map { ($0, 0) })
            var compared = 0
            var mismatches = 0
            for hex in field.hexes {
                let center = field.layout.center(of: hex)
                for sample in samplePoints(around: center, size: field.layout.size) {
                    guard field.layout.contains(sample, hex: hex, epsilon: 1e-4) else { continue }
                    let world = TileClipper.sample(sample, polygons: field.worldPolygons)
                    let assembled = TileClipper.assembledColor(
                        at: sample,
                        tiles: field.tiles,
                        orientations: solved,
                        layout: field.layout
                    )
                    compared += 1
                    if world.distance(to: assembled) > 0.12 {
                        mismatches += 1
                    }
                }
            }
            XCTAssertGreaterThan(compared, 20)
            let rate = Double(mismatches) / Double(compared)
            XCTAssertLessThan(rate, 0.08, "Level \(level.id) solved tiles drifted from the world artwork")
        }
    }

    func testSymmetryAwareSolveAcceptsMatchingOrientations() {
        let field = LevelCatalog.playfield(id: 1)
        for tile in field.tiles.values {
            XCTAssertTrue(tile.solvedOrientations.contains(0))
            for orientation in tile.solvedOrientations {
                XCTAssertTrue(tile.isSolved(orientation: orientation))
                XCTAssertTrue(
                    SymmetryAnalyzer.signaturesMatch(
                        localPolygons: tile.localPolygons,
                        orientationA: 0,
                        orientationB: orientation,
                        hexSize: field.layout.size
                    )
                )
            }
        }
    }

    func testLockedAndCoupledHexesBelongToTheBoard() {
        for level in LevelCatalog.levels {
            let board = Set(level.hexes)
            for locked in level.locked {
                XCTAssertTrue(board.contains(locked), "Locked hex off board in level \(level.id)")
            }
            for coupling in level.couplings {
                XCTAssertGreaterThanOrEqual(coupling.members.count, 2)
                for member in coupling.members {
                    XCTAssertTrue(board.contains(member), "Coupled hex off board in level \(level.id)")
                    XCTAssertFalse(level.lockedSet.contains(member), "Coupled hex is locked in level \(level.id)")
                }
            }
        }
    }

    private func samplePoints(around center: Vec2, size: Double) -> [Vec2] {
        var points: [Vec2] = [center]
        for i in 0..<8 {
            let angle = Double(i) * .pi / 4
            points.append(center + Vec2(cos(angle), sin(angle)) * (size * 0.35))
        }
        return points
    }
}
