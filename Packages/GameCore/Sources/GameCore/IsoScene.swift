import Foundation

/// Axis-aligned 3D point. Y is up.
public struct Vec3: Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var z: Double

    public init(_ x: Double, _ y: Double, _ z: Double) {
        self.x = x
        self.y = y
        self.z = z
    }

    public static func + (lhs: Vec3, rhs: Vec3) -> Vec3 {
        Vec3(lhs.x + rhs.x, lhs.y + rhs.y, lhs.z + rhs.z)
    }

    public var depth: Double { x + y + z }
}

/// Builds isometric Escher geometry from 3D solids, then projects to world polygons.
public struct IsoScene: Sendable {
    private struct Face: Sendable {
        var vertices: [Vec3]
        var fill: InkColor
        var stroke: Bool
        var depthBias: Double
    }

    private var faces: [Face] = []

    public init() {}

    /// Classic isometric: camera looks from +X+Y+Z. +Y is top, +Z is left, +X is right.
    public static func project(_ point: Vec3) -> Vec2 {
        let isoX = (point.x - point.z) * (3.0.squareRoot() / 2)
        let isoY = point.y - (point.x + point.z) * 0.5
        return Vec2(isoX, isoY)
    }

    public mutating func addBox(
        x: Double,
        y: Double,
        z: Double,
        sx: Double,
        sy: Double,
        sz: Double,
        top: InkColor = EscherInk.top,
        left: InkColor = EscherInk.left,
        right: InkColor = EscherInk.right,
        stroke: Bool = true,
        depthBias: Double = 0
    ) {
        guard sx > 0, sy > 0, sz > 0 else { return }

        // +Y top
        faces.append(Face(
            vertices: [
                Vec3(x, y + sy, z),
                Vec3(x + sx, y + sy, z),
                Vec3(x + sx, y + sy, z + sz),
                Vec3(x, y + sy, z + sz)
            ],
            fill: top,
            stroke: stroke,
            depthBias: depthBias
        ))
        // +Z left
        faces.append(Face(
            vertices: [
                Vec3(x, y, z + sz),
                Vec3(x + sx, y, z + sz),
                Vec3(x + sx, y + sy, z + sz),
                Vec3(x, y + sy, z + sz)
            ],
            fill: left,
            stroke: stroke,
            depthBias: depthBias
        ))
        // +X right
        faces.append(Face(
            vertices: [
                Vec3(x + sx, y, z),
                Vec3(x + sx, y, z + sz),
                Vec3(x + sx, y + sy, z + sz),
                Vec3(x + sx, y + sy, z)
            ],
            fill: right,
            stroke: stroke,
            depthBias: depthBias
        ))
    }

    public mutating func addCube(_ x: Double, _ y: Double, _ z: Double, size: Double = 1) {
        addBox(x: x, y: y, z: z, sx: size, sy: size, sz: size)
    }

    /// Horizontal beam along X.
    public mutating func beamX(x: Double, y: Double, z: Double, length: Double, thickness: Double) {
        addBox(x: x, y: y, z: z, sx: length, sy: thickness, sz: thickness)
    }

    /// Vertical beam along Y.
    public mutating func beamY(x: Double, y: Double, z: Double, length: Double, thickness: Double) {
        addBox(x: x, y: y, z: z, sx: thickness, sy: length, sz: thickness)
    }

    /// Depth beam along Z.
    public mutating func beamZ(x: Double, y: Double, z: Double, length: Double, thickness: Double) {
        addBox(x: x, y: y, z: z, sx: thickness, sy: thickness, sz: length)
    }

    public mutating func addPolygon(_ vertices: [Vec3], fill: InkColor, stroke: Bool = true, depthBias: Double = 0) {
        guard vertices.count >= 3 else { return }
        faces.append(Face(vertices: vertices, fill: fill, stroke: stroke, depthBias: depthBias))
    }

    /// Recessed rectangular well: outer rim, inner walls, and a dark floor.
    public mutating func addWell(
        x: Double,
        z: Double,
        size: Double,
        depth: Double,
        rim: Double,
        y: Double = 0
    ) {
        let inner = size - rim * 2
        guard inner > 0.05, depth > 0 else { return }

        // Outer rim top
        addPolygon(
            [
                Vec3(x, y, z),
                Vec3(x + size, y, z),
                Vec3(x + size, y, z + size),
                Vec3(x, y, z + size)
            ],
            fill: EscherInk.topWarm,
            depthBias: 0.02
        )

        // Dark floor
        addPolygon(
            [
                Vec3(x + rim, y - depth, z + rim),
                Vec3(x + rim + inner, y - depth, z + rim),
                Vec3(x + rim + inner, y - depth, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim + inner)
            ],
            fill: EscherInk.well,
            depthBias: -0.4
        )

        // Inner walls
        addPolygon(
            [
                Vec3(x + rim, y, z + rim + inner),
                Vec3(x + rim + inner, y, z + rim + inner),
                Vec3(x + rim + inner, y - depth, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim + inner)
            ],
            fill: EscherInk.leftDeep,
            depthBias: -0.1
        )
        addPolygon(
            [
                Vec3(x + rim + inner, y, z + rim),
                Vec3(x + rim + inner, y, z + rim + inner),
                Vec3(x + rim + inner, y - depth, z + rim + inner),
                Vec3(x + rim + inner, y - depth, z + rim)
            ],
            fill: EscherInk.right,
            depthBias: -0.1
        )
        addPolygon(
            [
                Vec3(x + rim, y, z + rim),
                Vec3(x + rim + inner, y, z + rim),
                Vec3(x + rim + inner, y - depth, z + rim),
                Vec3(x + rim, y - depth, z + rim)
            ],
            fill: EscherInk.recess,
            depthBias: -0.15
        )
        addPolygon(
            [
                Vec3(x + rim, y, z + rim),
                Vec3(x + rim, y, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim + inner),
                Vec3(x + rim, y - depth, z + rim)
            ],
            fill: EscherInk.left,
            depthBias: -0.15
        )
    }

    /// Semicircular arch extruded along Z, sitting on two piers.
    public mutating func addArch(
        x: Double,
        y: Double,
        z: Double,
        width: Double,
        height: Double,
        depth: Double,
        thickness: Double,
        segments: Int = 10
    ) {
        let pier = thickness
        addBox(x: x, y: y, z: z, sx: pier, sy: height - width / 2, sz: depth)
        addBox(x: x + width - pier, y: y, z: z, sx: pier, sy: height - width / 2, sz: depth)

        let cx = x + width / 2
        let cy = y + height - width / 2
        let outer = width / 2
        let inner = max(0.08, outer - thickness)
        let steps = max(6, segments)

        for i in 0..<steps {
            let a0 = Double.pi * Double(i) / Double(steps)
            let a1 = Double.pi * Double(i + 1) / Double(steps)
            let o0 = Vec3(cx + cos(a0) * outer, cy + sin(a0) * outer, z + depth)
            let o1 = Vec3(cx + cos(a1) * outer, cy + sin(a1) * outer, z + depth)
            let i1 = Vec3(cx + cos(a1) * inner, cy + sin(a1) * inner, z + depth)
            let i0 = Vec3(cx + cos(a0) * inner, cy + sin(a0) * inner, z + depth)
            addPolygon([o0, o1, i1, i0], fill: EscherInk.left, depthBias: 0.05)

            let o0b = Vec3(cx + cos(a0) * outer, cy + sin(a0) * outer, z)
            let o1b = Vec3(cx + cos(a1) * outer, cy + sin(a1) * outer, z)
            addPolygon(
                [o0, o1, o1b, o0b],
                fill: EscherInk.top,
                depthBias: 0.08
            )

            let i0b = Vec3(cx + cos(a0) * inner, cy + sin(a0) * inner, z)
            let i1b = Vec3(cx + cos(a1) * inner, cy + sin(a1) * inner, z)
            addPolygon(
                [i0, i1, i1b, i0b],
                fill: EscherInk.recess,
                depthBias: 0.01
            )
        }
    }

    public func projectedPolygons() -> [WorldPolygon] {
        let sorted = faces.sorted { lhs, rhs in
            let ld = lhs.vertices.map(\.depth).reduce(0, +) / Double(lhs.vertices.count) + lhs.depthBias
            let rd = rhs.vertices.map(\.depth).reduce(0, +) / Double(rhs.vertices.count) + rhs.depthBias
            if abs(ld - rd) > 1e-9 { return ld < rd }
            return lhs.vertices.count < rhs.vertices.count
        }
        return sorted.map { face in
            WorldPolygon(points: face.vertices.map(IsoScene.project), fill: face.fill, stroke: face.stroke)
        }
    }
}

public enum ArtworkFit {
    /// Uniformly scale and center `polygons` so they fill `bounds` with padding.
    public static func fit(_ polygons: [WorldPolygon], into bounds: Rect2, padding: Double) -> [WorldPolygon] {
        let points = polygons.flatMap(\.points)
        guard let art = Rect2.bounding(points), art.width > 1e-6, art.height > 1e-6 else {
            return polygons
        }
        let target = bounds.inset(by: padding)
        let scale = min(target.width / art.width, target.height / art.height)
        let sourceCenter = art.center
        let targetCenter = target.center
        return polygons.map { polygon in
            let moved = polygon.points.map { point -> Vec2 in
                let local = (point - sourceCenter) * scale
                return targetCenter + local
            }
            return WorldPolygon(points: moved, fill: polygon.fill, stroke: polygon.stroke)
        }
    }
}
