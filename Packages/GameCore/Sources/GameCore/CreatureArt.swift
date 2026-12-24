import Foundation

/// Unique Escher-style creature compositions. Each puzzle is a single
/// multi-tile artwork — metamorphosis, spiral koi, reptiles leaving the page —
/// rather than a lattice of identical stamped silhouettes.
public enum CreatureArt {
    public static func polygons(for id: ArtworkID) -> [WorldPolygon] {
        switch id {
        case .swallows:
            return swallows()
        case .geckos:
            return geckos()
        case .koi:
            return koi()
        case .moths:
            return moths()
        case .skyAndWater:
            return skyAndWater()
        case .reptiles:
            return reptiles()
        default:
            return []
        }
    }

    /// Rigid isometric cubes on the left unfold into soaring swallows on the right.
    public static func swallows() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(0, 0, 16, 13.2, fill: EscherInk.paper)]

        var scene = IsoScene()
        scene.addBox(
            x: -0.25, y: 0, z: -0.25, sx: 4.6, sy: 0.18, sz: 3.8,
            top: EscherInk.topWarm,
            left: EscherInk.left.mixed(with: EscherInk.indigo, amount: 0.28),
            right: EscherInk.charcoal, depthBias: -3
        )
        scene.addCube(0.1, 0.18, 0.1, size: 1.15)
        scene.addCube(1.3, 0.18, 0.1, size: 1.15)
        scene.addCube(0.1, 0.18, 1.3, size: 1.15)
        scene.addCube(1.3, 1.33, 0.1, size: 1.15)
        scene.addBox(
            x: 2.6, y: 0.18, z: 0.7, sx: 1.0, sy: 1.0, sz: 1.0,
            top: EscherInk.top,
            left: EscherInk.left.mixed(with: EscherInk.indigo, amount: 0.22),
            right: EscherInk.right
        )
        scene.addBox(x: 2.68, y: 1.28, z: 0.78, sx: 0.84, sy: 0.12, sz: 0.84, top: EscherInk.ochreWash)
        polygons.append(contentsOf: shift(scene.projectedPolygons(), by: Vec2(1.8, 2.4)))

        polygons.append(WorldPolygon(
            points: morphDiamond(center: Vec2(7.3, 4.4), width: 2.1, height: 1.8, stretch: 0.4),
            fill: EscherInk.left.mixed(with: EscherInk.indigo, amount: 0.25)
        ))
        polygons.append(WorldPolygon(
            points: morphDiamond(center: Vec2(8.5, 6.6), width: 2.4, height: 1.6, stretch: 0.85),
            fill: EscherInk.indigo.mixed(with: EscherInk.charcoal, amount: 0.3)
        ))
        polygons.append(WorldPolygon(
            points: placed(swallowMotif, origin: Vec2(8.0, 3.0), scale: 1.05, rotation: 0.4, pivot: Vec2(1.55, 1.2)),
            fill: EscherInk.indigoDeep
        ))

        polygons.append(contentsOf: birdFigure(
            at: Vec2(11.2, 9.4), scale: 1.55, rotation: -0.18,
            fill: EscherInk.charcoal
        ))
        polygons.append(contentsOf: birdFigure(
            at: Vec2(13.0, 6.0), scale: 1.28, rotation: 0.22,
            fill: EscherInk.indigoDeep
        ))
        polygons.append(contentsOf: craneFigure(
            at: Vec2(10.2, 2.2), scale: 1.55, rotation: -0.38,
            fill: EscherInk.charcoal
        ))
        polygons.append(contentsOf: birdFigure(
            at: Vec2(13.6, 11.0), scale: 1.05, rotation: 0.04,
            fill: EscherInk.indigo
        ))
        return polygons
    }

    /// A large gecko climbs an isometric column; a second animal holds a different pose.
    public static func geckos() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(0, 0, 16, 13.2, fill: EscherInk.celadonWash)]

        var scene = IsoScene()
        scene.addBox(
            x: -0.3, y: 0, z: -0.3, sx: 6.4, sy: 0.16, sz: 5.0,
            top: EscherInk.topWarm,
            left: EscherInk.left.mixed(with: EscherInk.celadon, amount: 0.32),
            right: EscherInk.charcoal, depthBias: -3
        )
        scene.addBox(
            x: 2.4, y: 0.16, z: 1.8, sx: 0.95, sy: 3.6, sz: 0.95,
            top: EscherInk.top, left: EscherInk.celadon, right: EscherInk.indigoDeep
        )
        scene.addArch(x: 0.3, y: 0.16, z: 0.35, width: 2.2, height: 2.4, depth: 1.15, thickness: 0.3, segments: 12)
        scene.addBox(x: 4.5, y: 0.16, z: 0.45, sx: 1.4, sy: 0.18, sz: 1.4, top: EscherInk.ochreWash)
        polygons.append(contentsOf: shift(scene.projectedPolygons(), by: Vec2(2.0, 2.2)))

        polygons.append(contentsOf: geckoFigure(
            at: Vec2(9.4, 8.6), scale: 1.85, rotation: 1.15,
            fill: EscherInk.charcoal
        ))
        polygons.append(contentsOf: geckoFigure(
            at: Vec2(12.6, 4.6), scale: 1.55, rotation: -0.35,
            fill: EscherInk.indigoDeep
        ))
        polygons.append(contentsOf: geckoFigure(
            at: Vec2(5.2, 10.6), scale: 1.15, rotation: 0.45,
            fill: EscherInk.celadon.mixed(with: EscherInk.charcoal, amount: 0.35)
        ))
        return polygons
    }

    /// Two large koi spiral around a lotus and ripple vortex.
    public static func koi() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(0, 0, 16, 13.2, fill: EscherInk.indigoWash)]

        let vortex = Vec2(8.0, 6.6)
        for i in 0..<5 {
            let radius = 1.15 + Double(i) * 0.95
            polygons.append(WorldPolygon(
                points: ellipse(center: vortex, rx: radius * 1.18, ry: radius * 0.9, sides: 32),
                fill: i.isMultiple(of: 2)
                    ? EscherInk.indigo.mixed(with: EscherInk.paper, amount: 0.62)
                    : EscherInk.celadonWash,
                stroke: true
            ))
        }
        polygons.append(contentsOf: lotus(at: vortex, scale: 1.35))

        polygons.append(contentsOf: koiFigure(
            at: Vec2(4.6, 8.3), scale: 2.85, rotation: 0.95,
            fill: EscherInk.charcoal, fin: EscherInk.terracotta
        ))
        polygons.append(contentsOf: koiFigure(
            at: Vec2(11.4, 4.9), scale: 2.75, rotation: 0.95 + .pi,
            fill: EscherInk.paper, fin: EscherInk.ochre
        ))
        return polygons
    }

    /// A nocturne owl in an isometric archway, with two unique moths at dusk.
    public static func moths() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(0, 0, 16, 13.2, fill: EscherInk.plumWash)]

        var scene = IsoScene()
        scene.addBox(
            x: -0.25, y: 0, z: -0.25, sx: 6.2, sy: 0.16, sz: 4.6,
            top: EscherInk.topWarm,
            left: EscherInk.left.mixed(with: EscherInk.plum, amount: 0.32),
            right: EscherInk.charcoal, depthBias: -3
        )
        scene.addArch(x: 1.2, y: 0.16, z: 0.65, width: 3.2, height: 3.4, depth: 1.4, thickness: 0.38, segments: 14)
        scene.addBox(x: 1.05, y: 3.56, z: 0.5, sx: 3.5, sy: 0.24, sz: 1.7)
        scene.addBox(x: 0.3, y: 0.16, z: 3.2, sx: 0.34, sy: 2.2, sz: 0.34)
        scene.addBox(x: 5.3, y: 0.16, z: 3.2, sx: 0.34, sy: 2.2, sz: 0.34)
        polygons.append(contentsOf: shift(scene.projectedPolygons(), by: Vec2(2.4, 2.0)))

        polygons.append(contentsOf: owlFigure(at: Vec2(10.6, 7.6), scale: 2.2))
        polygons.append(contentsOf: mothFigure(
            at: Vec2(3.4, 10.2), scale: 1.85, rotation: -0.35,
            fill: EscherInk.plum, mark: EscherInk.ochre
        ))
        polygons.append(contentsOf: mothFigure(
            at: Vec2(13.2, 3.6), scale: 1.55, rotation: 0.5,
            fill: EscherInk.indigoDeep, mark: EscherInk.celadon
        ))
        return polygons
    }

    /// Dark birds occupy the sky and morph across the horizon into luminous fish.
    public static func skyAndWater() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [
            plate(0, 6.5, 16, 13.2, fill: EscherInk.paper),
            plate(0, 0, 16, 6.5, fill: EscherInk.indigoWash),
            WorldPolygon(
                points: [Vec2(0, 6.38), Vec2(16, 6.38), Vec2(16, 6.62), Vec2(0, 6.62)],
                fill: EscherInk.indigoDeep,
                stroke: false
            )
        ]

        polygons.append(contentsOf: birdFigure(
            at: Vec2(2.6, 10.0), scale: 1.42, rotation: 0.04,
            fill: EscherInk.charcoal
        ))
        polygons.append(contentsOf: craneFigure(
            at: Vec2(7.6, 11.0), scale: 1.55, rotation: -0.08,
            fill: EscherInk.indigoDeep
        ))
        polygons.append(contentsOf: birdFigure(
            at: Vec2(12.0, 9.3), scale: 1.25, rotation: 0.22,
            fill: EscherInk.charcoal
        ))

        polygons.append(WorldPolygon(
            points: squash(
                placed(swallowMotif, origin: Vec2(2.2, 6.5), scale: 1.35, rotation: 0.08, pivot: Vec2(1.55, 1.2)),
                aroundY: 6.5, factor: 0.36
            ),
            fill: EscherInk.indigo
        ))
        polygons.append(WorldPolygon(
            points: squash(
                placed(koiMotif, origin: Vec2(7.4, 5.7), scale: 2.05, rotation: -0.06, pivot: Vec2(1.14, 0.8)),
                aroundY: 6.5, factor: 0.48
            ),
            fill: EscherInk.celadon
        ))
        polygons.append(WorldPolygon(
            points: squash(
                placed(swallowMotif, origin: Vec2(11.6, 6.5), scale: 1.2, rotation: 0.18, pivot: Vec2(1.55, 1.2)),
                aroundY: 6.5, factor: 0.32
            ),
            fill: EscherInk.indigoDeep
        ))

        polygons.append(contentsOf: koiFigure(
            at: Vec2(2.6, 3.3), scale: 2.15, rotation: 0.1,
            fill: EscherInk.paper, fin: EscherInk.ochre
        ))
        polygons.append(contentsOf: koiFigure(
            at: Vec2(8.0, 2.2), scale: 2.45, rotation: -0.16,
            fill: EscherInk.celadonWash, fin: EscherInk.terracotta
        ))
        polygons.append(contentsOf: koiFigure(
            at: Vec2(12.6, 4.0), scale: 1.85, rotation: 0.32,
            fill: EscherInk.top, fin: EscherInk.ochre
        ))
        return polygons
    }

    /// A sculptural lizard crawls out of a flat drawing onto an isometric stair.
    public static func reptiles() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [
            plate(0, 0, 7.3, 13.2, fill: EscherInk.paper),
            plate(7.3, 0, 16, 13.2, fill: EscherInk.paperDeep)
        ]

        polygons.append(WorldPolygon(
            points: [Vec2(0.45, 0.7), Vec2(6.85, 0.7), Vec2(6.85, 12.5), Vec2(0.45, 12.5)],
            fill: EscherInk.top,
            stroke: true
        ))
        for i in 0..<6 {
            let y = 1.6 + Double(i) * 1.7
            polygons.append(WorldPolygon(
                points: [Vec2(0.8, y), Vec2(6.5, y), Vec2(6.5, y + 0.09), Vec2(0.8, y + 0.09)],
                fill: EscherInk.left,
                stroke: false
            ))
        }
        polygons.append(contentsOf: geckoFigure(
            at: Vec2(3.5, 6.8), scale: 1.55, rotation: 0.08,
            fill: EscherInk.charcoal
        ))

        var scene = IsoScene()
        scene.addBox(
            x: -0.2, y: 0, z: -0.2, sx: 5.4, sy: 0.16, sz: 4.4,
            top: EscherInk.topWarm,
            left: EscherInk.terracotta.mixed(with: EscherInk.left, amount: 0.3),
            right: EscherInk.charcoal, depthBias: -3
        )
        for i in 0..<5 {
            scene.addBox(
                x: 0.35 + Double(i) * 0.74,
                y: 0.16 + Double(i) * 0.3,
                z: 0.4,
                sx: 0.74,
                sy: 0.3,
                sz: 1.6,
                top: EscherInk.top,
                left: EscherInk.left.mixed(with: EscherInk.terracotta, amount: 0.28),
                right: EscherInk.right
            )
        }
        scene.addBox(x: 4.1, y: 1.66, z: 0.35, sx: 1.2, sy: 0.16, sz: 1.75, top: EscherInk.ochreWash)
        scene.addCube(4.3, 1.82, 0.7, size: 0.72)
        polygons.append(contentsOf: shift(scene.projectedPolygons(), by: Vec2(8.4, 2.0)))

        polygons.append(contentsOf: geckoFigure(
            at: Vec2(11.2, 3.8), scale: 1.65, rotation: 0.55,
            fill: EscherInk.terracotta.mixed(with: EscherInk.charcoal, amount: 0.22)
        ))
        polygons.append(contentsOf: geckoFigure(
            at: Vec2(13.0, 7.4), scale: 1.2, rotation: 0.95,
            fill: EscherInk.charcoal
        ))
        return polygons
    }

    // MARK: - Motifs (kept public so catalog tests can assert figure richness)

    /// Swallow in flight, facing right: beak, swept wings, forked tail.
    public static let swallowMotif: [Vec2] = [
        Vec2(3.15, 1.02), Vec2(2.72, 1.12), Vec2(2.48, 1.28), Vec2(2.22, 1.18),
        Vec2(2.05, 1.42), Vec2(1.72, 1.95), Vec2(1.18, 2.42), Vec2(0.55, 2.55),
        Vec2(0.22, 2.18), Vec2(0.62, 1.72), Vec2(0.95, 1.48), Vec2(0.42, 1.38),
        Vec2(0.00, 1.52), Vec2(0.28, 1.08), Vec2(0.00, 0.62), Vec2(0.42, 0.78),
        Vec2(0.95, 0.68), Vec2(0.58, 0.28), Vec2(0.28, 0.02), Vec2(0.78, 0.22),
        Vec2(1.28, 0.55), Vec2(1.78, 0.72), Vec2(2.22, 0.82), Vec2(2.68, 0.90)
    ]

    /// Gecko, top-down, facing right, with four splayed feet and a curved tail.
    public static let geckoMotif: [Vec2] = [
        Vec2(3.05, 1.05), Vec2(2.72, 1.22), Vec2(2.42, 1.18), Vec2(2.28, 1.42),
        Vec2(2.05, 1.72), Vec2(1.82, 1.55), Vec2(1.95, 1.28), Vec2(1.62, 1.18),
        Vec2(1.48, 1.48), Vec2(1.22, 1.78), Vec2(0.98, 1.52), Vec2(1.18, 1.18),
        Vec2(0.82, 1.08), Vec2(0.42, 1.22), Vec2(0.08, 1.55), Vec2(0.00, 1.22),
        Vec2(0.28, 0.95), Vec2(0.72, 0.88), Vec2(1.12, 0.82), Vec2(1.28, 0.52),
        Vec2(1.05, 0.22), Vec2(1.32, 0.12), Vec2(1.52, 0.48), Vec2(1.82, 0.62),
        Vec2(1.95, 0.32), Vec2(2.18, 0.18), Vec2(2.32, 0.52), Vec2(2.55, 0.72),
        Vec2(2.82, 0.82)
    ]

    /// Koi facing right, with dorsal fin, pectoral fin, and a forked tail.
    public static let koiMotif: [Vec2] = [
        Vec2(2.28, 0.70), Vec2(2.08, 0.84), Vec2(1.86, 0.92), Vec2(1.70, 1.08),
        Vec2(1.52, 1.22), Vec2(1.32, 1.02), Vec2(1.08, 0.96), Vec2(0.86, 1.04),
        Vec2(0.62, 1.28), Vec2(0.28, 1.48), Vec2(0.42, 1.10), Vec2(0.18, 0.78),
        Vec2(0.42, 0.48), Vec2(0.28, 0.12), Vec2(0.62, 0.32), Vec2(0.86, 0.52),
        Vec2(1.08, 0.50), Vec2(1.28, 0.38), Vec2(1.48, 0.18), Vec2(1.62, 0.40),
        Vec2(1.86, 0.48), Vec2(2.08, 0.56)
    ]

    /// Moth seen from above, with antennae and scalloped wings.
    public static let mothMotif: [Vec2] = [
        Vec2(1.20, 1.52), Vec2(1.32, 1.42), Vec2(1.38, 1.58), Vec2(1.34, 1.40),
        Vec2(1.52, 1.48), Vec2(1.78, 1.62), Vec2(2.08, 1.48), Vec2(2.18, 1.22),
        Vec2(2.02, 1.08), Vec2(2.20, 0.88), Vec2(2.04, 0.70), Vec2(2.12, 0.48),
        Vec2(1.88, 0.28), Vec2(1.58, 0.38), Vec2(1.38, 0.22), Vec2(1.20, 0.08),
        Vec2(1.02, 0.22), Vec2(0.82, 0.38), Vec2(0.52, 0.28), Vec2(0.28, 0.48),
        Vec2(0.36, 0.70), Vec2(0.20, 0.88), Vec2(0.38, 1.08), Vec2(0.22, 1.22),
        Vec2(0.32, 1.48), Vec2(0.62, 1.62), Vec2(0.88, 1.48), Vec2(1.06, 1.40),
        Vec2(1.02, 1.58), Vec2(1.08, 1.42)
    ]

    // MARK: - Figures

    private static func birdFigure(
        at origin: Vec2,
        scale: Double,
        rotation: Double,
        fill: InkColor
    ) -> [WorldPolygon] {
        let body = placed(swallowMotif, origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.55, 1.2))
        let eye = origin + Vec2(1.05, 0.02).rotated(by: rotation) * scale
        return [
            WorldPolygon(points: body, fill: fill),
            WorldPolygon(points: octagon(center: eye, radius: 0.065 * scale), fill: EscherInk.paper, stroke: false)
        ]
    }

    private static func craneFigure(at origin: Vec2, scale: Double, rotation: Double, fill: InkColor) -> [WorldPolygon] {
        let crane: [Vec2] = [
            Vec2(2.7, 0.52), Vec2(2.15, 0.62), Vec2(1.85, 1.05), Vec2(1.25, 1.72),
            Vec2(0.45, 1.95), Vec2(0.05, 1.35), Vec2(0.5, 0.95), Vec2(0.0, 0.38),
            Vec2(0.65, 0.52), Vec2(1.15, 0.08), Vec2(1.75, 0.32), Vec2(2.2, 0.4)
        ]
        let body = placed(crane, origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.3, 0.9))
        let neck = placed(
            [Vec2(2.15, 0.46), Vec2(3.05, 1.05), Vec2(3.18, 0.88), Vec2(2.28, 0.34)],
            origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.3, 0.9)
        )
        return [
            WorldPolygon(points: body, fill: fill),
            WorldPolygon(points: neck, fill: fill.mixed(with: EscherInk.indigo, amount: 0.22), stroke: false)
        ]
    }

    private static func geckoFigure(
        at origin: Vec2,
        scale: Double,
        rotation: Double,
        fill: InkColor
    ) -> [WorldPolygon] {
        let body = placed(geckoMotif, origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.5, 1.0))
        return [
            WorldPolygon(points: body, fill: fill),
            WorldPolygon(
                points: octagon(center: origin + Vec2(1.25, 0.08).rotated(by: rotation) * scale, radius: 0.08 * scale),
                fill: EscherInk.paper,
                stroke: false
            )
        ]
    }

    private static func koiFigure(
        at origin: Vec2,
        scale: Double,
        rotation: Double,
        fill: InkColor,
        fin: InkColor
    ) -> [WorldPolygon] {
        let body = placed(koiMotif, origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.14, 0.8))
        let finShape = placed(
            [Vec2(1.32, 1.02), Vec2(1.58, 1.62), Vec2(1.12, 1.24), Vec2(1.02, 0.94)],
            origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.14, 0.8)
        )
        let eyeFill = fill.distance(to: EscherInk.paper) < 0.22 ? EscherInk.charcoal : EscherInk.paper
        return [
            WorldPolygon(points: body, fill: fill),
            WorldPolygon(points: finShape, fill: fin, stroke: false),
            WorldPolygon(
                points: octagon(center: origin + Vec2(0.88, 0.0).rotated(by: rotation) * scale, radius: 0.07 * scale),
                fill: eyeFill,
                stroke: false
            )
        ]
    }

    private static func mothFigure(
        at origin: Vec2,
        scale: Double,
        rotation: Double,
        fill: InkColor,
        mark: InkColor
    ) -> [WorldPolygon] {
        let body = placed(mothMotif, origin: origin, scale: scale, rotation: rotation, pivot: Vec2(1.2, 0.85))
        return [
            WorldPolygon(points: body, fill: fill),
            WorldPolygon(
                points: octagon(center: origin + Vec2(-0.4, 0.3).rotated(by: rotation) * scale, radius: 0.15 * scale),
                fill: mark, stroke: false
            ),
            WorldPolygon(
                points: octagon(center: origin + Vec2(0.4, 0.3).rotated(by: rotation) * scale, radius: 0.15 * scale),
                fill: mark, stroke: false
            )
        ]
    }

    private static func owlFigure(at origin: Vec2, scale: Double) -> [WorldPolygon] {
        let body = ellipse(center: origin, rx: 1.2 * scale, ry: 1.5 * scale, sides: 22)
        let leftWing = ellipse(center: origin + Vec2(-1.12, -0.08) * scale, rx: 0.7 * scale, ry: 1.2 * scale, sides: 16)
        let rightWing = ellipse(center: origin + Vec2(1.12, -0.08) * scale, rx: 0.7 * scale, ry: 1.2 * scale, sides: 16)
        let face = ellipse(center: origin + Vec2(0, 0.38) * scale, rx: 0.82 * scale, ry: 0.72 * scale, sides: 18)
        let tuftL = [
            origin + Vec2(-0.58, 1.2) * scale,
            origin + Vec2(-0.92, 1.95) * scale,
            origin + Vec2(-0.12, 1.28) * scale
        ]
        let tuftR = [
            origin + Vec2(0.58, 1.2) * scale,
            origin + Vec2(0.92, 1.95) * scale,
            origin + Vec2(0.12, 1.28) * scale
        ]
        return [
            WorldPolygon(points: leftWing, fill: EscherInk.plum),
            WorldPolygon(points: rightWing, fill: EscherInk.indigoDeep),
            WorldPolygon(points: body, fill: EscherInk.charcoal),
            WorldPolygon(points: tuftL, fill: EscherInk.charcoal),
            WorldPolygon(points: tuftR, fill: EscherInk.charcoal),
            WorldPolygon(points: face, fill: EscherInk.ochreWash, stroke: false),
            WorldPolygon(points: octagon(center: origin + Vec2(-0.3, 0.45) * scale, radius: 0.24 * scale), fill: EscherInk.paper, stroke: false),
            WorldPolygon(points: octagon(center: origin + Vec2(0.3, 0.45) * scale, radius: 0.24 * scale), fill: EscherInk.paper, stroke: false),
            WorldPolygon(points: octagon(center: origin + Vec2(-0.3, 0.45) * scale, radius: 0.11 * scale), fill: EscherInk.charcoal, stroke: false),
            WorldPolygon(points: octagon(center: origin + Vec2(0.3, 0.45) * scale, radius: 0.11 * scale), fill: EscherInk.charcoal, stroke: false),
            WorldPolygon(
                points: [
                    origin + Vec2(0, 0.24) * scale,
                    origin + Vec2(-0.13, 0.02) * scale,
                    origin + Vec2(0.13, 0.02) * scale
                ],
                fill: EscherInk.ochre,
                stroke: false
            )
        ]
    }

    private static func lotus(at center: Vec2, scale: Double) -> [WorldPolygon] {
        var polygons: [WorldPolygon] = []
        for i in 0..<8 {
            let angle = Double(i) * .pi / 4
            let tip = center + Vec2(cos(angle), sin(angle)) * (1.2 * scale)
            let left = center + Vec2(cos(angle - 0.38), sin(angle - 0.38)) * (0.44 * scale)
            let right = center + Vec2(cos(angle + 0.38), sin(angle + 0.38)) * (0.44 * scale)
            polygons.append(WorldPolygon(
                points: [center, left, tip, right],
                fill: i.isMultiple(of: 2) ? EscherInk.celadon : EscherInk.paper
            ))
        }
        polygons.append(WorldPolygon(
            points: ellipse(center: center, rx: 0.34 * scale, ry: 0.34 * scale, sides: 14),
            fill: EscherInk.ochre,
            stroke: false
        ))
        return polygons
    }

    // MARK: - Geometry helpers

    private static func plate(_ minX: Double, _ minY: Double, _ maxX: Double, _ maxY: Double, fill: InkColor) -> WorldPolygon {
        WorldPolygon(
            points: [Vec2(minX, minY), Vec2(maxX, minY), Vec2(maxX, maxY), Vec2(minX, maxY)],
            fill: fill,
            stroke: false
        )
    }

    private static func placed(
        _ points: [Vec2],
        origin: Vec2,
        scale: Double,
        rotation: Double,
        pivot: Vec2
    ) -> [Vec2] {
        points.map { point in
            let local = (point - pivot) * scale
            return origin + local.rotated(by: rotation)
        }
    }

    private static func shift(_ polygons: [WorldPolygon], by delta: Vec2) -> [WorldPolygon] {
        polygons.map { $0.translated(by: delta) }
    }

    private static func squash(_ points: [Vec2], aroundY: Double, factor: Double) -> [Vec2] {
        points.map { Vec2($0.x, aroundY + ($0.y - aroundY) * factor) }
    }

    private static func octagon(center: Vec2, radius: Double) -> [Vec2] {
        ellipse(center: center, rx: radius, ry: radius, sides: 8)
    }

    private static func ellipse(center: Vec2, rx: Double, ry: Double, sides: Int) -> [Vec2] {
        (0..<sides).map { index in
            let angle = Double(index) * 2 * .pi / Double(sides)
            return center + Vec2(cos(angle) * rx, sin(angle) * ry)
        }
    }

    private static func morphDiamond(center: Vec2, width: Double, height: Double, stretch: Double) -> [Vec2] {
        [
            center + Vec2(-width * 0.5, 0),
            center + Vec2(-width * 0.1, height * 0.5),
            center + Vec2(width * (0.45 + stretch * 0.4), height * 0.12),
            center + Vec2(width * 0.15, -height * 0.45)
        ]
    }
}
