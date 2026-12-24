import Foundation

public enum ArtworkID: String, CaseIterable, Sendable {
    case firstCube
    case hollowFrame
    case tribar
    case ascending
    case keystoneVault
    case neckerLattice
    case cantilever
    case infinityWells
    case twinPivot
    case counterpoise
    case escherAtrium
    case grandMonument
    case swallows
    case geckos
    case koi
    case moths
    case skyAndWater
    case reptiles
}

/// Mathematically constructed world-space optical illusions.
public enum Artworks {
    public static func polygons(for id: ArtworkID) -> [WorldPolygon] {
        switch id {
        case .swallows, .geckos, .koi, .moths, .skyAndWater, .reptiles:
            return CreatureArt.polygons(for: id)
        default:
            break
        }

        var scene = IsoScene()
        switch id {
        case .firstCube:
            firstCube(&scene)
        case .hollowFrame:
            hollowFrame(&scene)
        case .tribar:
            plinth(&scene, x: -0.35, z: -0.35, sx: 4.3, sz: 4.3, height: 0.14)
            tribar(&scene, origin: Vec3(0.15, 0.14, 0.15), scale: 1)
        case .ascending:
            ascending(&scene)
        case .keystoneVault:
            keystoneVault(&scene)
        case .neckerLattice:
            neckerLattice(&scene)
        case .cantilever:
            cantilever(&scene)
        case .infinityWells:
            infinityWells(&scene)
        case .twinPivot:
            twinPivot(&scene)
        case .counterpoise:
            counterpoise(&scene)
        case .escherAtrium:
            escherAtrium(&scene)
        case .grandMonument:
            grandMonument(&scene)
        case .swallows, .geckos, .koi, .moths, .skyAndWater, .reptiles:
            break
        }
        return tintShadows(scene.projectedPolygons(), for: id)
    }

    /// Whisper of woodblock color on shadow planes. Ivory, ink, and stone stay dominant.
    private static func tintShadows(_ polygons: [WorldPolygon], for id: ArtworkID) -> [WorldPolygon] {
        let accent = shadowAccent(for: id)
        return polygons.map { polygon in
            var tinted = polygon
            if polygon.fill == EscherInk.left || polygon.fill == EscherInk.leftDeep || polygon.fill == EscherInk.recess {
                tinted.fill = polygon.fill.mixed(with: accent, amount: 0.30)
            }
            return tinted
        }
    }

    private static func shadowAccent(for id: ArtworkID) -> InkColor {
        switch id {
        case .firstCube, .hollowFrame, .tribar, .ascending:
            return EscherInk.ochre
        case .keystoneVault, .neckerLattice, .cantilever, .infinityWells:
            return EscherInk.indigo
        case .twinPivot, .counterpoise, .escherAtrium, .grandMonument:
            return EscherInk.terracotta
        case .swallows, .geckos, .koi, .moths, .skyAndWater, .reptiles:
            return EscherInk.celadon
        }
    }

    // MARK: - Chapter I

    private static func firstCube(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.35, z: -0.35, sx: 3.5, sz: 3.5, height: 0.16)
        scene.addCube(0.15, 0.16, 0.15)
        scene.addCube(1.15, 0.16, 0.15)
        scene.addCube(0.15, 0.16, 1.15)
        scene.addCube(1.15, 0.16, 1.15)
        scene.addCube(0.15, 1.16, 0.15)
        scene.addCube(1.15, 1.16, 0.15)
        scene.addCube(0.15, 1.16, 1.15)
        scene.addBox(x: 2.05, y: 0.16, z: 0.55, sx: 0.82, sy: 0.82, sz: 0.82)
        scene.addBox(x: 0.4, y: 2.16, z: 0.4, sx: 0.62, sy: 0.62, sz: 0.62)
    }

    private static func hollowFrame(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.45, z: -0.45, sx: 4.1, sz: 4.1, height: 0.14)
        wireCube(&scene, x: 0.15, y: 0.14, z: 0.15, size: 2.9, thickness: 0.26)
    }

    /// Open 3D chain whose isometric projection closes into the Penrose tribar.
    private static func tribar(_ scene: inout IsoScene, origin: Vec3, scale: Double) {
        let t = 0.62 * scale
        let length = 3.05 * scale
        let o = origin
        // Overlap the joints so the projected loop reads as one continuous ribbon.
        scene.addBox(x: o.x - t, y: o.y, z: o.z, sx: length + t, sy: t, sz: t)
        scene.addBox(x: o.x + length - t, y: o.y, z: o.z, sx: t, sy: length + t * 0.15, sz: t)
        scene.addBox(
            x: o.x + length - t,
            y: o.y + length - t,
            z: o.z - t,
            sx: t,
            sy: t,
            sz: length + t * 1.35,
            depthBias: 0.7
        )
        scene.addBox(
            x: o.x - t,
            y: o.y,
            z: o.z,
            sx: t * 1.15,
            sy: t,
            sz: t,
            top: EscherInk.topWarm,
            depthBias: 0.95
        )
    }

    private static func ascending(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.35, z: -0.35, sx: 5.3, sz: 5.3, height: 0.12)
        let steps = 4
        let rise = 0.24
        let run = 0.7
        let width = 0.78
        let base = 0.12
        let x0 = 0.35
        let z0 = 0.35
        let span = Double(steps) * run

        scene.addBox(
            x: x0 + width,
            y: base,
            z: z0 + width,
            sx: span - width,
            sy: 0.14,
            sz: span - width,
            top: EscherInk.paperDeep,
            left: EscherInk.leftDeep,
            right: EscherInk.charcoal
        )

        for i in 0..<steps {
            scene.addBox(x: x0 + Double(i) * run, y: base + Double(i) * rise, z: z0, sx: run, sy: rise, sz: width)
        }
        scene.addBox(x: x0 + span, y: base + Double(steps) * rise, z: z0, sx: width, sy: 0.16, sz: width)

        for i in 0..<steps {
            scene.addBox(
                x: x0 + span,
                y: base + Double(steps + i) * rise,
                z: z0 + Double(i) * run,
                sx: width,
                sy: rise,
                sz: run
            )
        }
        scene.addBox(x: x0 + span, y: base + Double(2 * steps) * rise, z: z0 + span, sx: width, sy: 0.16, sz: width)

        for i in 0..<steps {
            scene.addBox(
                x: x0 + span - Double(i + 1) * run,
                y: base + Double(2 * steps + i) * rise,
                z: z0 + span,
                sx: run,
                sy: rise,
                sz: width
            )
        }
        scene.addBox(x: x0, y: base + Double(3 * steps) * rise, z: z0 + span, sx: width, sy: 0.16, sz: width)

        for i in 0..<steps {
            scene.addBox(
                x: x0,
                y: base + Double(3 * steps + i) * rise,
                z: z0 + span - Double(i + 1) * run,
                sx: width,
                sy: rise,
                sz: run
            )
        }
        scene.addBox(
            x: x0,
            y: base + Double(4 * steps) * rise,
            z: z0,
            sx: width,
            sy: 0.16,
            sz: width,
            top: EscherInk.topWarm,
            depthBias: 0.45
        )
    }

    // MARK: - Chapter II

    private static func keystoneVault(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.35, z: -0.25, sx: 6.6, sz: 4.3, height: 0.12)
        // Far wall sits at low Z so the colonnade reads in front of it.
        scene.addBox(
            x: 0.15,
            y: 0.12,
            z: 0.15,
            sx: 5.9,
            sy: 2.55,
            sz: 0.28,
            top: EscherInk.topWarm,
            left: EscherInk.leftDeep,
            right: EscherInk.right
        )
        scene.addArch(x: 0.35, y: 0.12, z: 0.7, width: 1.7, height: 2.25, depth: 1.55, thickness: 0.28, segments: 12)
        scene.addArch(x: 2.25, y: 0.12, z: 0.7, width: 1.7, height: 2.25, depth: 1.55, thickness: 0.28, segments: 12)
        scene.addArch(x: 4.15, y: 0.12, z: 0.7, width: 1.7, height: 2.25, depth: 1.55, thickness: 0.28, segments: 12)
        scene.addBox(x: 0.2, y: 2.37, z: 0.55, sx: 5.8, sy: 0.24, sz: 1.85)
        scene.addBox(x: 0.4, y: 2.61, z: 0.7, sx: 5.4, sy: 0.18, sz: 1.55, top: EscherInk.topWarm)
    }

    private static func neckerLattice(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.4, z: -0.4, sx: 5.8, sz: 5.0, height: 0.12)
        let t = 0.15
        for ix in 0..<3 {
            for iz in 0..<2 {
                let lift = Double((ix + iz) % 2) * 0.42
                wireCube(
                    &scene,
                    x: 0.15 + Double(ix) * 1.65,
                    y: 0.12 + lift,
                    z: 0.15 + Double(iz) * 1.65,
                    size: 1.42,
                    thickness: t
                )
            }
        }
    }

    private static func cantilever(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.4, z: -0.4, sx: 5.8, sz: 4.8, height: 0.14)
        scene.addBox(x: 1.7, y: 0.14, z: 1.45, sx: 1.25, sy: 0.62, sz: 1.25)
        scene.addBox(x: 1.82, y: 0.76, z: 1.57, sx: 1.02, sy: 0.62, sz: 1.02)
        scene.addBox(x: 1.94, y: 1.38, z: 1.69, sx: 0.82, sy: 0.62, sz: 0.82)
        scene.addBox(x: 2.06, y: 2.00, z: 1.81, sx: 0.64, sy: 0.62, sz: 0.64)
        scene.addBox(x: 2.16, y: 2.62, z: 1.91, sx: 0.48, sy: 0.55, sz: 0.48)

        scene.addBox(x: 0.25, y: 1.38, z: 1.78, sx: 1.75, sy: 0.18, sz: 0.62)
        scene.addBox(x: 2.55, y: 2.00, z: 1.84, sx: 2.05, sy: 0.18, sz: 0.62)
        scene.addBox(x: 0.45, y: 2.62, z: 1.92, sx: 1.75, sy: 0.16, sz: 0.5)
        scene.addBox(x: 2.5, y: 3.17, z: 1.96, sx: 1.55, sy: 0.15, sz: 0.46)
        scene.addCube(0.2, 1.56, 1.86, size: 0.48)
        scene.addCube(4.2, 2.18, 1.9, size: 0.44)
    }

    private static func infinityWells(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.35, z: -0.35, sx: 5.5, sz: 5.5, height: 0.1)
        nestedWell(&scene, x: 0.2, z: 0.2, size: 4.6, rim: 0.42, depth: 0.55, y: 0.1)
        nestedWell(&scene, x: 0.85, z: 0.85, size: 3.3, rim: 0.38, depth: 0.7, y: -0.4)
        nestedWell(&scene, x: 1.45, z: 1.45, size: 2.15, rim: 0.34, depth: 0.85, y: -1.05)
        nestedWell(&scene, x: 1.95, z: 1.95, size: 1.2, rim: 0.28, depth: 1.05, y: -1.85, floor: true)
    }

    // MARK: - Chapter III

    private static func twinPivot(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.35, z: -0.3, sx: 5.7, sz: 4.4, height: 0.12)
        scene.addArch(x: 1.15, y: 0.12, z: 0.85, width: 2.7, height: 2.7, depth: 1.2, thickness: 0.4, segments: 14)
        scene.addBox(x: 1.05, y: 2.82, z: 0.75, sx: 2.95, sy: 0.22, sz: 1.4)
        for i in 0..<4 {
            scene.addBox(
                x: 2.05,
                y: 0.12 + Double(i) * 0.16,
                z: 0.15 + Double(3 - i) * 0.18,
                sx: 0.95,
                sy: 0.16,
                sz: 0.28
            )
        }
    }

    private static func counterpoise(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.4, z: -0.4, sx: 7.4, sz: 6.0, height: 0.12)
        tribar(&scene, origin: Vec3(0.15, 0.12, 0.2), scale: 0.78)
        tribar(&scene, origin: Vec3(3.15, 0.12, 1.55), scale: 0.78)
        scene.addBox(x: 2.55, y: 0.12, z: 2.35, sx: 0.95, sy: 0.28, sz: 0.95, top: EscherInk.topWarm)
    }

    private static func escherAtrium(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.35, z: -0.35, sx: 6.3, sz: 5.8, height: 0.12)
        scene.addBox(
            x: 1.9,
            y: 0.12,
            z: 1.9,
            sx: 1.9,
            sy: 0.16,
            sz: 1.9,
            top: EscherInk.paperDeep,
            left: EscherInk.leftDeep,
            right: EscherInk.charcoal
        )
        for i in 0..<5 {
            scene.addBox(x: 0.25, y: 0.12 + Double(i) * 0.22, z: 0.35 + Double(i) * 0.4, sx: 1.15, sy: 0.22, sz: 0.4)
        }
        for i in 0..<5 {
            scene.addBox(x: 4.35, y: 0.12 + Double(i) * 0.22, z: 4.15 - Double(i) * 0.4, sx: 1.15, sy: 0.22, sz: 0.4)
        }
        scene.addArch(x: 1.75, y: 0.28, z: 0.35, width: 2.2, height: 2.2, depth: 0.7, thickness: 0.28, segments: 12)
        scene.addBox(x: 0.45, y: 1.22, z: 2.55, sx: 0.38, sy: 1.55, sz: 0.38)
        scene.addBox(x: 4.9, y: 1.22, z: 2.55, sx: 0.38, sy: 1.55, sz: 0.38)
        scene.addBox(x: 0.45, y: 2.77, z: 2.45, sx: 4.85, sy: 0.2, sz: 0.58)
        scene.addBox(x: 0.55, y: 1.22, z: 2.15, sx: 1.15, sy: 0.16, sz: 0.7)
        nestedWell(&scene, x: 2.15, z: 2.15, size: 1.4, rim: 0.22, depth: 0.45, y: 0.28)
    }

    private static func grandMonument(_ scene: inout IsoScene) {
        plinth(&scene, x: -0.45, z: -0.45, sx: 7.6, sz: 7.3, height: 0.12)
        scene.addBox(x: 2.35, y: 0.12, z: 2.35, sx: 2.3, sy: 0.38, sz: 2.3)
        scene.addBox(x: 2.6, y: 0.50, z: 2.6, sx: 1.8, sy: 0.34, sz: 1.8)
        scene.addBox(x: 2.85, y: 0.84, z: 2.85, sx: 1.3, sy: 1.35, sz: 1.3)
        tribar(&scene, origin: Vec3(2.7, 2.19, 2.7), scale: 0.52)

        for i in 0..<5 {
            scene.addBox(x: 0.25, y: 0.12 + Double(i) * 0.2, z: 0.3 + Double(i) * 0.42, sx: 1.2, sy: 0.2, sz: 0.42)
        }
        for i in 0..<5 {
            scene.addBox(x: 5.55, y: 0.12 + Double(i) * 0.2, z: 5.7 - Double(i) * 0.42, sx: 1.2, sy: 0.2, sz: 0.42)
        }
        scene.addArch(x: 0.35, y: 0.12, z: 5.15, width: 1.85, height: 2.05, depth: 0.75, thickness: 0.26, segments: 12)
        scene.addArch(x: 4.7, y: 0.12, z: 0.35, width: 1.85, height: 2.05, depth: 0.75, thickness: 0.26, segments: 12)
        nestedWell(&scene, x: 0.4, z: 0.4, size: 1.35, rim: 0.22, depth: 0.5, y: 0.12)
        nestedWell(&scene, x: 5.15, z: 5.15, size: 1.35, rim: 0.22, depth: 0.5, y: 0.12)
        scene.addBox(x: 1.15, y: 1.85, z: 3.15, sx: 1.55, sy: 0.16, sz: 0.46)
        scene.addBox(x: 4.15, y: 2.2, z: 3.15, sx: 1.55, sy: 0.16, sz: 0.46)
    }

    // MARK: - Shared motifs

    private static func plinth(_ scene: inout IsoScene, x: Double, z: Double, sx: Double, sz: Double, height: Double) {
        scene.addBox(
            x: x,
            y: 0,
            z: z,
            sx: sx,
            sy: height,
            sz: sz,
            top: EscherInk.topWarm,
            left: EscherInk.leftDeep,
            right: EscherInk.charcoal,
            depthBias: -3
        )
    }

    private static func wireCube(_ scene: inout IsoScene, x: Double, y: Double, z: Double, size: Double, thickness: Double) {
        let t = thickness
        let s = size
        scene.beamX(x: x, y: y, z: z, length: s, thickness: t)
        scene.beamX(x: x, y: y, z: z + s - t, length: s, thickness: t)
        scene.beamZ(x: x, y: y, z: z, length: s, thickness: t)
        scene.beamZ(x: x + s - t, y: y, z: z, length: s, thickness: t)
        scene.beamX(x: x, y: y + s - t, z: z, length: s, thickness: t)
        scene.beamX(x: x, y: y + s - t, z: z + s - t, length: s, thickness: t)
        scene.beamZ(x: x, y: y + s - t, z: z, length: s, thickness: t)
        scene.beamZ(x: x + s - t, y: y + s - t, z: z, length: s, thickness: t)
        scene.beamY(x: x, y: y, z: z, length: s, thickness: t)
        scene.beamY(x: x + s - t, y: y, z: z, length: s, thickness: t)
        scene.beamY(x: x, y: y, z: z + s - t, length: s, thickness: t)
        scene.beamY(x: x + s - t, y: y, z: z + s - t, length: s, thickness: t)
    }

    /// Square shaft drawn as a rim, inner walls, and a dark floor so the well stays open.
    private static func nestedWell(
        _ scene: inout IsoScene,
        x: Double,
        z: Double,
        size: Double,
        rim: Double,
        depth: Double,
        y: Double,
        floor: Bool = false
    ) {
        let inner = size - rim * 2
        guard inner > 0.08 else { return }

        let wall = 0.22
        scene.addBox(x: x, y: y, z: z, sx: size, sy: wall, sz: rim, top: EscherInk.top, left: EscherInk.left, right: EscherInk.right)
        scene.addBox(x: x, y: y, z: z + size - rim, sx: size, sy: wall, sz: rim, top: EscherInk.top, left: EscherInk.left, right: EscherInk.right)
        scene.addBox(x: x, y: y, z: z + rim, sx: rim, sy: wall, sz: inner, top: EscherInk.topWarm, left: EscherInk.left, right: EscherInk.right)
        scene.addBox(x: x + size - rim, y: y, z: z + rim, sx: rim, sy: wall, sz: inner, top: EscherInk.topWarm, left: EscherInk.left, right: EscherInk.right)

        if floor {
            scene.addPolygon(
                [
                    Vec3(x + rim, y - depth, z + rim),
                    Vec3(x + rim + inner, y - depth, z + rim),
                    Vec3(x + rim + inner, y - depth, z + rim + inner),
                    Vec3(x + rim, y - depth, z + rim + inner)
                ],
                fill: EscherInk.well,
                depthBias: -1.2
            )
        }
        scene.addPolygon(
            [
                Vec3(x + rim, y + wall, z + rim + inner),
                Vec3(x + rim + inner, y + wall, z + rim + inner),
                Vec3(x + rim + inner, y - depth, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim + inner)
            ],
            fill: EscherInk.leftDeep,
            depthBias: -0.2
        )
        scene.addPolygon(
            [
                Vec3(x + rim + inner, y + wall, z + rim),
                Vec3(x + rim + inner, y + wall, z + rim + inner),
                Vec3(x + rim + inner, y - depth, z + rim + inner),
                Vec3(x + rim + inner, y - depth, z + rim)
            ],
            fill: EscherInk.right,
            depthBias: -0.2
        )
        scene.addPolygon(
            [
                Vec3(x + rim, y + wall, z + rim),
                Vec3(x + rim + inner, y + wall, z + rim),
                Vec3(x + rim + inner, y - depth, z + rim),
                Vec3(x + rim, y - depth, z + rim)
            ],
            fill: EscherInk.recess,
            depthBias: -0.25
        )
        scene.addPolygon(
            [
                Vec3(x + rim, y + wall, z + rim),
                Vec3(x + rim, y + wall, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim)
            ],
            fill: EscherInk.left,
            depthBias: -0.25
        )
    }
}
