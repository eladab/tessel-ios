import Foundation

/// Vector Escher-style animals used by the Creatures chapter.
/// Figures are tessellated in world space so hex clipping produces interlocking
/// shards that reassemble into a continuous flock, school, or colony.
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

    public static func swallows() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(-1.2, -1.0, 16.5, 12.4, fill: EscherInk.paperDeep)]
        polygons.append(contentsOf: tessellate(
            motif: swallowMotif,
            partner: mirrorX(swallowMotif, width: 2.22),
            columns: 8,
            rows: 8,
            stepX: 1.72,
            stepY: 1.28,
            stagger: 0.86,
            fillA: EscherInk.charcoal,
            fillB: EscherInk.top,
            origin: Vec2(0.1, 0.15)
        ))
        polygons.append(contentsOf: eyesOnLattice(
            columns: 8, rows: 8, stepX: 1.72, stepY: 1.28, stagger: 0.86,
            origin: Vec2(0.1, 0.15), local: Vec2(1.78, 0.86), partnerLocal: Vec2(0.44, 0.86),
            radius: 0.055
        ))
        return polygons
    }

    public static func geckos() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(-1.2, -1.0, 16.8, 12.2, fill: EscherInk.topWarm)]
        polygons.append(contentsOf: tessellate(
            motif: geckoMotif,
            partner: rot180(geckoMotif, cx: 1.09, cy: 0.79),
            columns: 8,
            rows: 8,
            stepX: 1.78,
            stepY: 1.22,
            stagger: 0.89,
            fillA: EscherInk.charcoal,
            fillB: EscherInk.paper,
            origin: Vec2(0.05, 0.1)
        ))
        return polygons
    }

    public static func koi() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(-1.2, -1.0, 16.8, 12.0, fill: EscherInk.leftDeep)]
        polygons.append(contentsOf: tessellate(
            motif: koiMotif,
            partner: mirrorX(koiMotif, width: 2.28),
            columns: 8,
            rows: 8,
            stepX: 1.78,
            stepY: 1.18,
            stagger: 0.89,
            fillA: EscherInk.top,
            fillB: EscherInk.charcoal,
            origin: Vec2(0.08, 0.12)
        ))
        polygons.append(contentsOf: eyesOnLattice(
            columns: 8, rows: 8, stepX: 1.78, stepY: 1.18, stagger: 0.89,
            origin: Vec2(0.08, 0.12), local: Vec2(1.96, 0.78), partnerLocal: Vec2(0.32, 0.78),
            radius: 0.05
        ))
        return polygons
    }

    public static func moths() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [plate(-1.2, -1.0, 16.2, 12.4, fill: EscherInk.paperDeep)]
        polygons.append(contentsOf: tessellate(
            motif: mothMotif,
            partner: mothMotif,
            columns: 7,
            rows: 7,
            stepX: 2.05,
            stepY: 1.48,
            stagger: 1.02,
            fillA: EscherInk.charcoal,
            fillB: EscherInk.top,
            origin: Vec2(0.1, 0.1)
        ))
        polygons.append(contentsOf: mothMarks(
            columns: 7, rows: 7, stepX: 2.05, stepY: 1.48, stagger: 1.02, origin: Vec2(0.1, 0.1)
        ))
        return polygons
    }

    /// Birds occupy the ivory sky; fish occupy the darker water. Near the
    /// horizon the two flocks share a band so the metamorphosis reads.
    public static func skyAndWater() -> [WorldPolygon] {
        var polygons: [WorldPolygon] = [
            plate(-1.4, 4.55, 17.2, 13.2, fill: EscherInk.paper),
            plate(-1.4, -1.2, 17.2, 4.55, fill: EscherInk.leftDeep),
            WorldPolygon(
                points: [Vec2(-1.4, 4.48), Vec2(17.2, 4.48), Vec2(17.2, 4.62), Vec2(-1.4, 4.62)],
                fill: EscherInk.charcoal,
                stroke: false
            )
        ]

        let swallowB = mirrorX(swallowMotif, width: 2.22)
        for row in 0..<5 {
            for column in 0..<8 {
                let origin = Vec2(
                    0.1 + Double(column) * 1.72 + (row.isMultiple(of: 2) ? 0 : 0.86),
                    4.85 + Double(row) * 1.22
                )
                let even = (column + row).isMultiple(of: 2)
                polygons.append(WorldPolygon(
                    points: translate(even ? swallowMotif : swallowB, by: origin),
                    fill: even ? EscherInk.charcoal : EscherInk.topWarm
                ))
            }
        }

        let koiB = mirrorX(koiMotif, width: 2.28)
        for row in 0..<5 {
            for column in 0..<8 {
                let origin = Vec2(
                    0.05 + Double(column) * 1.78 + (row.isMultiple(of: 2) ? 0 : 0.89),
                    -0.15 + Double(row) * 1.05
                )
                let even = (column + row).isMultiple(of: 2)
                polygons.append(WorldPolygon(
                    points: translate(even ? koiMotif : koiB, by: origin),
                    fill: even ? EscherInk.top : EscherInk.charcoal
                ))
            }
        }

        // Horizon band: flattened birds becoming fish.
        for column in 0..<7 {
            let bird = translate(column.isMultiple(of: 2) ? swallowMotif : swallowB, by: Vec2(0.4 + Double(column) * 2.15, 4.15))
            polygons.append(WorldPolygon(points: squash(bird, aroundY: 4.55, factor: 0.42), fill: EscherInk.recess))
            let fish = translate(column.isMultiple(of: 2) ? koiB : koiMotif, by: Vec2(0.2 + Double(column) * 2.15, 3.55))
            polygons.append(WorldPolygon(points: squash(fish, aroundY: 4.55, factor: 0.55), fill: EscherInk.left))
        }
        return polygons
    }

    /// Lizards crawl off an isometric drawing, echoing Escher's *Reptiles*.
    public static func reptiles() -> [WorldPolygon] {
        var scene = IsoScene()
        scene.addBox(
            x: -0.4, y: 0, z: -0.4, sx: 7.4, sy: 0.14, sz: 6.6,
            top: EscherInk.topWarm, left: EscherInk.leftDeep, right: EscherInk.charcoal, depthBias: -3
        )
        scene.addBox(x: 0.3, y: 0.14, z: 0.35, sx: 2.4, sy: 0.12, sz: 1.8, top: EscherInk.paper, left: EscherInk.left, right: EscherInk.right)
        scene.addBox(x: 3.1, y: 0.14, z: 2.4, sx: 2.2, sy: 0.12, sz: 1.7, top: EscherInk.paper, left: EscherInk.left, right: EscherInk.right)
        scene.addCube(1.1, 0.26, 0.7, size: 0.85)
        scene.addCube(3.7, 0.26, 2.85, size: 0.72)
        scene.addBox(x: 2.15, y: 0.14, z: 0.2, sx: 0.22, sy: 1.55, sz: 0.22)
        scene.addBox(x: 5.35, y: 0.14, z: 4.3, sx: 0.22, sy: 1.35, sz: 0.22)

        var polygons = scene.projectedPolygons()
        polygons.insert(plate(-6.5, -5.2, 7.2, 5.6, fill: EscherInk.paperDeep), at: 0)

        let geckoB = rot180(geckoMotif, cx: 1.09, cy: 0.79)
        let placements: [(Vec2, Bool, Double)] = [
            (Vec2(-5.4, -3.6), true, 1.15),
            (Vec2(-3.2, -2.4), false, 1.05),
            (Vec2(-1.1, -3.5), true, 1.2),
            (Vec2(1.2, -2.6), false, 1.1),
            (Vec2(3.3, -3.4), true, 1.0),
            (Vec2(-4.6, -0.6), false, 1.18),
            (Vec2(-2.2, 0.4), true, 1.08),
            (Vec2(0.2, -0.5), false, 1.22),
            (Vec2(2.5, 0.5), true, 1.12),
            (Vec2(4.6, -0.4), false, 1.05),
            (Vec2(-5.0, 2.0), true, 1.1),
            (Vec2(-2.6, 2.6), false, 1.16),
            (Vec2(-0.2, 1.8), true, 1.04),
            (Vec2(2.1, 2.7), false, 1.2),
            (Vec2(4.2, 1.9), true, 1.08)
        ]
        for (origin, dark, scale) in placements {
            let motif = dark ? geckoMotif : geckoB
            let scaled = scalePoints(motif, around: Vec2(1.09, 0.79), factor: scale)
            polygons.append(WorldPolygon(
                points: translate(scaled, by: origin),
                fill: dark ? EscherInk.charcoal : EscherInk.top
            ))
        }
        return polygons
    }

    // MARK: - Motifs

    /// Swallow in flight, facing right: beak, swept wings, forked tail.
    static let swallowMotif: [Vec2] = [
        Vec2(2.22, 0.70),
        Vec2(1.98, 0.78),
        Vec2(1.86, 0.92),
        Vec2(1.68, 0.88),
        Vec2(1.58, 1.02),
        Vec2(1.42, 1.28),
        Vec2(1.18, 1.58),
        Vec2(1.02, 1.36),
        Vec2(0.78, 1.48),
        Vec2(0.58, 1.22),
        Vec2(0.28, 1.08),
        Vec2(0.00, 1.18),
        Vec2(0.18, 0.86),
        Vec2(0.00, 0.58),
        Vec2(0.28, 0.62),
        Vec2(0.52, 0.42),
        Vec2(0.78, 0.18),
        Vec2(1.02, 0.38),
        Vec2(1.22, 0.48),
        Vec2(1.46, 0.52),
        Vec2(1.70, 0.54),
        Vec2(1.96, 0.60)
    ]

    /// Gecko, top-down, facing right, with four splayed feet and a curved tail.
    static let geckoMotif: [Vec2] = [
        Vec2(2.18, 0.78),
        Vec2(2.02, 0.92),
        Vec2(1.82, 0.98),
        Vec2(1.70, 1.08),
        Vec2(1.62, 1.28),
        Vec2(1.48, 1.34),
        Vec2(1.42, 1.18),
        Vec2(1.50, 1.08),
        Vec2(1.32, 1.00),
        Vec2(1.18, 1.22),
        Vec2(1.02, 1.38),
        Vec2(0.90, 1.22),
        Vec2(1.02, 1.04),
        Vec2(0.82, 0.96),
        Vec2(0.58, 1.02),
        Vec2(0.28, 1.18),
        Vec2(0.00, 1.08),
        Vec2(0.10, 0.90),
        Vec2(0.32, 0.82),
        Vec2(0.58, 0.74),
        Vec2(0.82, 0.68),
        Vec2(1.00, 0.50),
        Vec2(0.90, 0.28),
        Vec2(1.04, 0.22),
        Vec2(1.16, 0.42),
        Vec2(1.32, 0.52),
        Vec2(1.48, 0.46),
        Vec2(1.42, 0.24),
        Vec2(1.56, 0.20),
        Vec2(1.64, 0.42),
        Vec2(1.78, 0.52),
        Vec2(2.00, 0.62)
    ]

    /// Koi facing right, with dorsal fin, pectoral fin, and a forked tail.
    static let koiMotif: [Vec2] = [
        Vec2(2.28, 0.70),
        Vec2(2.08, 0.84),
        Vec2(1.86, 0.92),
        Vec2(1.70, 1.08),
        Vec2(1.52, 1.22),
        Vec2(1.32, 1.02),
        Vec2(1.08, 0.96),
        Vec2(0.86, 1.04),
        Vec2(0.62, 1.28),
        Vec2(0.28, 1.48),
        Vec2(0.42, 1.10),
        Vec2(0.18, 0.78),
        Vec2(0.42, 0.48),
        Vec2(0.28, 0.12),
        Vec2(0.62, 0.32),
        Vec2(0.86, 0.52),
        Vec2(1.08, 0.50),
        Vec2(1.28, 0.38),
        Vec2(1.48, 0.18),
        Vec2(1.62, 0.40),
        Vec2(1.86, 0.48),
        Vec2(2.08, 0.56)
    ]

    /// Moth seen from above, with antennae and scalloped wings.
    static let mothMotif: [Vec2] = [
        Vec2(1.20, 1.52),
        Vec2(1.32, 1.42),
        Vec2(1.38, 1.58),
        Vec2(1.34, 1.40),
        Vec2(1.52, 1.48),
        Vec2(1.78, 1.62),
        Vec2(2.08, 1.48),
        Vec2(2.18, 1.22),
        Vec2(2.02, 1.08),
        Vec2(2.20, 0.88),
        Vec2(2.04, 0.70),
        Vec2(2.12, 0.48),
        Vec2(1.88, 0.28),
        Vec2(1.58, 0.38),
        Vec2(1.38, 0.22),
        Vec2(1.20, 0.08),
        Vec2(1.02, 0.22),
        Vec2(0.82, 0.38),
        Vec2(0.52, 0.28),
        Vec2(0.28, 0.48),
        Vec2(0.36, 0.70),
        Vec2(0.20, 0.88),
        Vec2(0.38, 1.08),
        Vec2(0.22, 1.22),
        Vec2(0.32, 1.48),
        Vec2(0.62, 1.62),
        Vec2(0.88, 1.48),
        Vec2(1.06, 1.40),
        Vec2(1.02, 1.58),
        Vec2(1.08, 1.42)
    ]

    // MARK: - Tessellation helpers

    private static func tessellate(
        motif: [Vec2],
        partner: [Vec2],
        columns: Int,
        rows: Int,
        stepX: Double,
        stepY: Double,
        stagger: Double,
        fillA: InkColor,
        fillB: InkColor,
        origin: Vec2
    ) -> [WorldPolygon] {
        var polygons: [WorldPolygon] = []
        polygons.reserveCapacity(columns * rows)
        for row in 0..<rows {
            for column in 0..<columns {
                let even = (column + row).isMultiple(of: 2)
                let shift = Vec2(
                    origin.x + Double(column) * stepX + (row.isMultiple(of: 2) ? 0 : stagger),
                    origin.y + Double(row) * stepY
                )
                polygons.append(WorldPolygon(
                    points: translate(even ? motif : partner, by: shift),
                    fill: even ? fillA : fillB
                ))
            }
        }
        return polygons
    }

    private static func eyesOnLattice(
        columns: Int,
        rows: Int,
        stepX: Double,
        stepY: Double,
        stagger: Double,
        origin: Vec2,
        local: Vec2,
        partnerLocal: Vec2,
        radius: Double
    ) -> [WorldPolygon] {
        var polygons: [WorldPolygon] = []
        for row in 0..<rows {
            for column in 0..<columns {
                let even = (column + row).isMultiple(of: 2)
                let shift = Vec2(
                    origin.x + Double(column) * stepX + (row.isMultiple(of: 2) ? 0 : stagger),
                    origin.y + Double(row) * stepY
                )
                let center = (even ? local : partnerLocal) + shift
                polygons.append(WorldPolygon(
                    points: octagon(center: center, radius: radius),
                    fill: even ? EscherInk.paper : EscherInk.charcoal,
                    stroke: false
                ))
            }
        }
        return polygons
    }

    private static func mothMarks(
        columns: Int,
        rows: Int,
        stepX: Double,
        stepY: Double,
        stagger: Double,
        origin: Vec2
    ) -> [WorldPolygon] {
        var polygons: [WorldPolygon] = []
        for row in 0..<rows {
            for column in 0..<columns {
                let even = (column + row).isMultiple(of: 2)
                let shift = Vec2(
                    origin.x + Double(column) * stepX + (row.isMultiple(of: 2) ? 0 : stagger),
                    origin.y + Double(row) * stepY
                )
                let mark = even ? EscherInk.left : EscherInk.recess
                polygons.append(WorldPolygon(points: octagon(center: Vec2(1.62, 1.18) + shift, radius: 0.13), fill: mark, stroke: false))
                polygons.append(WorldPolygon(points: octagon(center: Vec2(0.78, 1.18) + shift, radius: 0.13), fill: mark, stroke: false))
                polygons.append(WorldPolygon(
                    points: [
                        Vec2(1.16, 0.28) + shift,
                        Vec2(1.24, 0.28) + shift,
                        Vec2(1.24, 1.38) + shift,
                        Vec2(1.16, 1.38) + shift
                    ],
                    fill: even ? EscherInk.leftDeep : EscherInk.left,
                    stroke: false
                ))
            }
        }
        return polygons
    }

    private static func plate(_ minX: Double, _ minY: Double, _ maxX: Double, _ maxY: Double, fill: InkColor) -> WorldPolygon {
        WorldPolygon(
            points: [Vec2(minX, minY), Vec2(maxX, minY), Vec2(maxX, maxY), Vec2(minX, maxY)],
            fill: fill,
            stroke: false
        )
    }

    private static func translate(_ points: [Vec2], by delta: Vec2) -> [Vec2] {
        points.map { $0 + delta }
    }

    private static func mirrorX(_ points: [Vec2], width: Double) -> [Vec2] {
        points.map { Vec2(width - $0.x, $0.y) }
    }

    private static func rot180(_ points: [Vec2], cx: Double, cy: Double) -> [Vec2] {
        points.map { Vec2(2 * cx - $0.x, 2 * cy - $0.y) }
    }

    private static func scalePoints(_ points: [Vec2], around center: Vec2, factor: Double) -> [Vec2] {
        points.map { center + ($0 - center) * factor }
    }

    private static func squash(_ points: [Vec2], aroundY: Double, factor: Double) -> [Vec2] {
        points.map { Vec2($0.x, aroundY + ($0.y - aroundY) * factor) }
    }

    private static func octagon(center: Vec2, radius: Double) -> [Vec2] {
        (0..<8).map { index in
            let angle = Double(index) * .pi / 4
            return center + Vec2(cos(angle) * radius, sin(angle) * radius)
        }
    }
}
