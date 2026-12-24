import SwiftUI

/// Museum parchment behind every screen: ivory field, hairline construction
/// geometry, and optional zen motion. Canvas-driven so XCUITest never waits
/// on an implicit SwiftUI animation, and paused entirely under `-UITesting`.
struct MuseumBackground: View {
    var animated: Bool = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isUITest: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITesting")
    }

    private var motionEnabled: Bool {
        animated && !reduceMotion && !isUITest
    }

    var body: some View {
        Group {
            if motionEnabled {
                TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: false)) { timeline in
                    canvas(time: timeline.date.timeIntervalSinceReferenceDate, moving: true)
                }
            } else {
                // UI tests and Reduce Motion get a still canvas. A paused
                // TimelineView can still keep XCUITest from reaching idle.
                canvas(time: 0, moving: false)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func canvas(time: TimeInterval, moving: Bool) -> some View {
        Canvas { context, size in
            draw(context: &context, size: size, time: time, moving: moving)
        }
        .allowsHitTesting(false)
    }

    private func draw(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let rect = CGRect(origin: .zero, size: size)
        context.fill(Path(rect), with: .color(Palette.paper))

        drawConstruction(context: &context, size: size)
        drawHexLattice(context: &context, size: size)
        drawRipples(context: &context, size: size, time: time, moving: moving)
        drawMotes(context: &context, size: size, time: time, moving: moving)
        drawDistantBirds(context: &context, size: size, time: time, moving: moving)
        drawVignette(context: &context, size: size)
    }

    private func drawConstruction(context: inout GraphicsContext, size: CGSize) {
        let ink = Palette.ink.opacity(0.045)
        var iso = Path()
        let spacing: CGFloat = 46
        let slope: CGFloat = 0.577 // ~30°, isometric drafting angle
        var x: CGFloat = -size.height
        while x < size.width + size.height {
            iso.move(to: CGPoint(x: x, y: 0))
            iso.addLine(to: CGPoint(x: x + size.height * slope, y: size.height))
            iso.move(to: CGPoint(x: x, y: 0))
            iso.addLine(to: CGPoint(x: x - size.height * slope, y: size.height))
            x += spacing
        }
        context.stroke(iso, with: .color(ink), lineWidth: 0.6)

        var horizon = Path()
        horizon.move(to: CGPoint(x: 0, y: size.height * 0.18))
        horizon.addLine(to: CGPoint(x: size.width, y: size.height * 0.18))
        context.stroke(horizon, with: .color(Palette.ink.opacity(0.035)), lineWidth: 0.7)
    }

    private func drawHexLattice(context: inout GraphicsContext, size: CGSize) {
        let radius: CGFloat = 28
        let dx = radius * 1.5
        let dy = radius * sqrt(3)
        var path = Path()
        var row = 0
        var y: CGFloat = -dy
        while y < size.height + dy {
            var x: CGFloat = row.isMultiple(of: 2) ? -dx : -dx / 2
            while x < size.width + dx {
                addHex(to: &path, center: CGPoint(x: x, y: y), radius: radius)
                x += dx * 2
            }
            y += dy
            row += 1
        }
        context.stroke(path, with: .color(Palette.ink.opacity(0.038)), lineWidth: 0.55)
    }

    private func drawRipples(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.58)
        let period = 11.0
        let rings = 4
        for i in 0..<rings {
            let phase: Double
            if moving {
                phase = ((time / period) + Double(i) / Double(rings)).truncatingRemainder(dividingBy: 1)
            } else {
                phase = 0.28 + Double(i) * 0.16
            }
            let radius = CGFloat(36 + phase * Double(min(size.width, size.height)) * 0.62)
            let fade = moving ? (1 - phase) : 0.55
            var hex = Path()
            addHex(to: &hex, center: center, radius: radius)
            context.stroke(
                hex,
                with: .color(Palette.ink.opacity(0.055 * fade)),
                lineWidth: 0.8
            )
        }
    }

    private func drawMotes(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let seeds: [(CGFloat, CGFloat, CGFloat)] = [
            (0.12, 0.22, 1.1), (0.28, 0.70, 0.8), (0.46, 0.18, 1.3),
            (0.63, 0.76, 0.9), (0.81, 0.30, 1.0), (0.18, 0.52, 0.7),
            (0.72, 0.58, 1.2), (0.90, 0.80, 0.85), (0.38, 0.88, 0.75)
        ]
        for (index, seed) in seeds.enumerated() {
            let drift = moving ? CGFloat(sin(time * 0.11 + Double(index))) * 10 : 0
            let rise = moving ? CGFloat(cos(time * 0.08 + Double(index) * 0.7)) * 8 : 0
            let point = CGPoint(x: seed.0 * size.width + drift, y: seed.1 * size.height + rise)
            let r = seed.2
            let mote = Path(ellipseIn: CGRect(x: point.x - r, y: point.y - r, width: r * 2, height: r * 2))
            context.fill(mote, with: .color(Palette.ink.opacity(0.07)))
        }
    }

    private func drawDistantBirds(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let flights: [(CGFloat, CGFloat, CGFloat)] = [
            (0.18, 0.14, 1.0),
            (0.62, 0.11, 0.82)
        ]
        for (index, flight) in flights.enumerated() {
            let travel: CGFloat
            if moving {
                let cycle = (time / 28.0 + Double(index) * 0.37).truncatingRemainder(dividingBy: 1)
                travel = CGFloat(cycle) * (size.width + 80) - 40
            } else {
                travel = flight.0 * size.width
            }
            let y = flight.1 * size.height + (moving ? CGFloat(sin(time * 0.2 + Double(index))) * 4 : 0)
            var bird = Path()
            let s = 11 * flight.2
            bird.move(to: CGPoint(x: travel - s, y: y + s * 0.15))
            bird.addQuadCurve(to: CGPoint(x: travel, y: y), control: CGPoint(x: travel - s * 0.4, y: y - s * 0.55))
            bird.addQuadCurve(to: CGPoint(x: travel + s, y: y + s * 0.15), control: CGPoint(x: travel + s * 0.4, y: y - s * 0.55))
            context.stroke(bird, with: .color(Palette.ink.opacity(0.10)), lineWidth: 0.9)
        }
    }

    private func drawVignette(context: inout GraphicsContext, size: CGSize) {
        let vignette = Gradient(colors: [Palette.paper.opacity(0), Palette.ink.opacity(0.07)])
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(
                vignette,
                center: CGPoint(x: size.width / 2, y: size.height / 2),
                startRadius: min(size.width, size.height) * 0.25,
                endRadius: max(size.width, size.height) * 0.78
            )
        )
    }

    private func addHex(to path: inout Path, center: CGPoint, radius: CGFloat) {
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3 - .pi / 6
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
    }
}
