import GameCore
import SwiftUI

struct BoardCanvas: View {
    let playfield: Playfield
    let orientations: [HexCoord: Double]
    let solved: Bool
    let hintHex: HexCoord?
    let lockedWiggle: HexCoord?
    let pulseCoupling: [HexCoord]
    let sheenProgress: Double
    let seamOpacity: (HexCoord, HexCoord) -> Double
    var showsChrome: Bool = true
    var onTap: ((HexCoord) -> Void)?

    var body: some View {
        GeometryReader { proxy in
            let transform = BoardTransform(playfield: playfield, size: proxy.size)
            ZStack {
                Canvas { context, size in
                    drawPaper(context: &context, size: size)
                    drawTiles(context: &context, transform: transform)
                    if showsChrome {
                        drawSeams(context: &context, transform: transform)
                        drawMechanics(context: &context, transform: transform)
                    }
                    if solved {
                        drawSheen(context: &context, size: size, transform: transform)
                    }
                }
                .accessibilityHidden(true)

                if showsChrome, let onTap {
                    hitTargets(transform: transform, onTap: onTap)
                }
            }
        }
        // Keep the board as a container so each hex button stays visible to
        // VoiceOver and XCUITest. A lone identifier on this view would collapse
        // the children and hide the tiles.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(showsChrome ? "puzzle-board" : "artwork-preview")
    }

    private func drawPaper(context: inout GraphicsContext, size: CGSize) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.paper))
        let vignette = Gradient(colors: [Palette.paper.opacity(0), Palette.ink.opacity(0.06)])
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(
                vignette,
                center: CGPoint(x: size.width / 2, y: size.height / 2),
                startRadius: min(size.width, size.height) * 0.2,
                endRadius: max(size.width, size.height) * 0.72
            )
        )
    }

    private func drawTiles(context: inout GraphicsContext, transform: BoardTransform) {
        for hex in playfield.hexes {
            guard let tile = playfield.tiles[hex] else { continue }
            let orientation = orientations[hex] ?? 0
            var tileContext = context
            tileContext.clip(to: transform.hexPath(hex))
            if lockedWiggle == hex {
                tileContext.translateBy(x: 1.6, y: 0)
            }
            let radians = -orientation * .pi / 3
            for polygon in tile.localPolygons.map({ $0.rotated(around: .zero, radians: radians) }) {
                let path = transform.path(for: polygon, hex: hex)
                tileContext.fill(path, with: .color(Palette.color(polygon.fill)))
                if polygon.stroke {
                    tileContext.stroke(path, with: .color(Palette.ink.opacity(0.88)), lineWidth: transform.hairline)
                }
            }
        }
    }

    private func drawSeams(context: inout GraphicsContext, transform: BoardTransform) {
        let borderFade = solved ? 0.0 : 1.0
        for hex in playfield.hexes {
            for neighbor in hex.neighbors where neighbor > hex && playfield.tiles[neighbor] != nil {
                guard let edge = playfield.layout.sharedEdge(hex, neighbor) else { continue }
                let locked = seamOpacity(hex, neighbor)
                let opacity = (0.18 + 0.42 * (1 - locked)) * borderFade
                var path = Path()
                path.move(to: transform.point(edge.0))
                path.addLine(to: transform.point(edge.1))
                context.stroke(path, with: .color(Palette.ink.opacity(opacity)), lineWidth: transform.hairline * 1.15)
            }
        }

        if !solved {
            for hex in playfield.hexes {
                let path = transform.hexPath(hex)
                context.stroke(path, with: .color(Palette.ink.opacity(0.22)), lineWidth: transform.hairline)
            }
        }

        if let hintHex {
            context.stroke(
                transform.hexPath(hintHex),
                with: .color(Palette.brass.opacity(0.9)),
                lineWidth: transform.hairline * 2.4
            )
        }
    }

    private func drawMechanics(context: inout GraphicsContext, transform: BoardTransform) {
        for locked in playfield.level.locked {
            let center = transform.point(playfield.layout.center(of: locked))
            let radius = transform.hexPixel * 0.08
            let pin = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
            context.fill(pin, with: .color(Palette.brass))
            context.stroke(pin, with: .color(Palette.ink), lineWidth: transform.hairline)
        }

        for coupling in playfield.level.couplings {
            let centers = coupling.members.map { transform.point(playfield.layout.center(of: $0)) }
            if centers.count >= 2 {
                var arc = Path()
                arc.move(to: centers[0])
                for point in centers.dropFirst() {
                    arc.addLine(to: point)
                }
                let pulsing = coupling.members.contains(where: { pulseCoupling.contains($0) })
                context.stroke(
                    arc,
                    with: .color(Palette.brass.opacity(pulsing ? 0.95 : 0.55)),
                    style: StrokeStyle(lineWidth: transform.hairline * (pulsing ? 2.2 : 1.3), lineCap: .round)
                )
            }
            for center in centers {
                let radius = transform.hexPixel * 0.11
                let ring = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
                context.stroke(ring, with: .color(Palette.brass), lineWidth: transform.hairline * 1.4)
            }
        }
    }

    private func drawSheen(context: inout GraphicsContext, size: CGSize, transform: BoardTransform) {
        var cluster = Path()
        for hex in playfield.hexes {
            cluster.addPath(transform.hexPath(hex))
        }
        context.clip(to: cluster)
        let x = size.width * (-0.3 + 1.6 * sheenProgress)
        let sheen = Gradient(colors: [
            Palette.paper.opacity(0),
            Color.white.opacity(0.28),
            Palette.paper.opacity(0)
        ])
        context.fill(
            Path(CGRect(x: x, y: 0, width: size.width * 0.28, height: size.height)),
            with: .linearGradient(
                sheen,
                startPoint: CGPoint(x: x, y: 0),
                endPoint: CGPoint(x: x + size.width * 0.28, y: size.height)
            )
        )
    }

    @ViewBuilder
    private func hitTargets(transform: BoardTransform, onTap: @escaping (HexCoord) -> Void) -> some View {
        ForEach(playfield.hexes, id: \.self) { hex in
            let center = transform.point(playfield.layout.center(of: hex))
            let side = max(44, transform.hexPixel * 1.2)
            Button {
                onTap(hex)
            } label: {
                // XCUITest ignores fully clear hit targets, so keep a nearly
                // invisible fill while the hex shape stays the touch region.
                HexagonShape()
                    .fill(Color.white.opacity(0.012))
                    .frame(width: side, height: side)
                    .contentShape(HexagonShape())
            }
            .buttonStyle(.plain)
            .frame(width: side, height: side)
            .contentShape(HexagonShape())
            .position(center)
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("hex-\(hex.q)-\(hex.r)")
            .accessibilityLabel(accessibilityLabel(for: hex))
            .accessibilityHint("Rotates this tile sixty degrees clockwise")
        }
    }

    private func accessibilityLabel(for hex: HexCoord) -> String {
        if playfield.level.lockedSet.contains(hex) {
            return "Locked keystone"
        }
        return "Hex tile"
    }
}

struct BoardTransform {
    let playfield: Playfield
    let size: CGSize
    let scale: CGFloat
    let origin: CGPoint
    let hexPixel: CGFloat
    let hairline: CGFloat

    init(playfield: Playfield, size: CGSize) {
        self.playfield = playfield
        self.size = size
        let bounds = playfield.layout.clusterBounds(hexes: playfield.hexes)
        let pad: CGFloat = 18
        let sx = (size.width - pad * 2) / CGFloat(max(bounds.width, 0.001))
        let sy = (size.height - pad * 2) / CGFloat(max(bounds.height, 0.001))
        self.scale = min(sx, sy)
        self.hexPixel = CGFloat(playfield.layout.size) * scale
        self.hairline = max(0.6, scale * 0.018)
        let midX = CGFloat(bounds.center.x)
        let midY = CGFloat(bounds.center.y)
        self.origin = CGPoint(
            x: size.width / 2 - midX * scale,
            y: size.height / 2 + midY * scale
        )
    }

    func point(_ world: Vec2) -> CGPoint {
        CGPoint(
            x: origin.x + CGFloat(world.x) * scale,
            y: origin.y - CGFloat(world.y) * scale
        )
    }

    func hexPath(_ hex: HexCoord) -> Path {
        var path = Path()
        let vertices = playfield.layout.vertices(of: hex).map(point)
        guard let first = vertices.first else { return path }
        path.move(to: first)
        for vertex in vertices.dropFirst() {
            path.addLine(to: vertex)
        }
        path.closeSubpath()
        return path
    }

    func path(for polygon: WorldPolygon, hex: HexCoord) -> Path {
        let center = playfield.layout.center(of: hex)
        var path = Path()
        let points = polygon.points.map { point($0 + center) }
        guard let first = points.first else { return path }
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        path.closeSubpath()
        return path
    }
}

struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        for i in 0..<6 {
            let angle = Double(i) * .pi / 3 - .pi / 6
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
