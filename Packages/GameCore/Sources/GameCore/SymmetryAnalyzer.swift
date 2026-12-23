import Foundation

/// Detects rotational symmetries of a clipped hex tile so visually identical
/// orientations all count as solved.
public enum SymmetryAnalyzer {
    public static func solvedOrientations(
        localPolygons: [WorldPolygon],
        hexSize: Double,
        samplesPerAxis: Int = 18,
        mismatchTolerance: Double = 0.045
    ) -> Set<Int> {
        let baseline = signature(localPolygons: localPolygons, orientation: 0, hexSize: hexSize, samplesPerAxis: samplesPerAxis)
        var solved: Set<Int> = [0]
        for orientation in 1..<6 {
            let other = signature(localPolygons: localPolygons, orientation: orientation, hexSize: hexSize, samplesPerAxis: samplesPerAxis)
            if mismatchRate(baseline, other) <= mismatchTolerance {
                solved.insert(orientation)
            }
        }
        return solved
    }

    public static func signaturesMatch(
        localPolygons: [WorldPolygon],
        orientationA: Int,
        orientationB: Int,
        hexSize: Double
    ) -> Bool {
        let a = signature(localPolygons: localPolygons, orientation: orientationA, hexSize: hexSize, samplesPerAxis: 16)
        let b = signature(localPolygons: localPolygons, orientation: orientationB, hexSize: hexSize, samplesPerAxis: 16)
        return mismatchRate(a, b) <= 0.045
    }

    private static func signature(
        localPolygons: [WorldPolygon],
        orientation: Int,
        hexSize: Double,
        samplesPerAxis: Int
    ) -> [InkColor] {
        let rotated = localPolygons.map { $0.rotatedClockwise(steps: orientation) }
        let layout = HexLayout(size: hexSize)
        let vertices = layout.localVertices()
        var colors: [InkColor] = []
        colors.reserveCapacity(samplesPerAxis * samplesPerAxis)

        let minX = vertices.map(\.x).min() ?? -hexSize
        let maxX = vertices.map(\.x).max() ?? hexSize
        let minY = vertices.map(\.y).min() ?? -hexSize
        let maxY = vertices.map(\.y).max() ?? hexSize

        for iy in 0..<samplesPerAxis {
            for ix in 0..<samplesPerAxis {
                let u = (Double(ix) + 0.5) / Double(samplesPerAxis)
                let v = (Double(iy) + 0.5) / Double(samplesPerAxis)
                let point = Vec2(minX + (maxX - minX) * u, minY + (maxY - minY) * v)
                // Stay inside the hex so edge samples do not dominate.
                let inset = point * 0.86
                if Geometry.pointInConvexPolygon(inset, vertices) {
                    colors.append(TileClipper.sample(inset, polygons: rotated).quantized())
                } else {
                    colors.append(EscherInk.paper.quantized())
                }
            }
        }
        return colors
    }

    private static func mismatchRate(_ a: [InkColor], _ b: [InkColor]) -> Double {
        guard a.count == b.count, !a.isEmpty else { return 1 }
        var mismatches = 0
        for i in a.indices where a[i].distance(to: b[i]) > 0.08 {
            mismatches += 1
        }
        return Double(mismatches) / Double(a.count)
    }
}
