import SwiftUI

/// Museum parchment behind every screen: warm stone gradient, readable
/// architectural drafting, and slow zen motion. Canvas-driven so XCUITest
/// never waits on an implicit SwiftUI animation, and paused entirely under
/// `-UITesting`.
///
/// Previous hairlines sat at 0.03–0.10 opacity with sub-point widths. On an
/// OLED iPhone those marks vanished into the ivory field, so the living
/// background never appeared. Contrast, scale, and cadence here are tuned so
/// the atmosphere is visible at a glance while the puzzle stays the hero.
struct MuseumBackground: View {
    var animated: Bool = true
    var chapter: Int = 0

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
        drawParchment(context: &context, size: size)
        drawPaperGrain(context: &context, size: size)
        drawConstruction(context: &context, size: size)
        drawHexLattice(context: &context, size: size)
        drawFramingArcs(context: &context, size: size)
        drawHalos(context: &context, size: size, time: time, moving: moving)
        drawRipples(context: &context, size: size, time: time, moving: moving)
        drawWisps(context: &context, size: size, time: time, moving: moving)
        drawMotes(context: &context, size: size, time: time, moving: moving)
        drawDistantBirds(context: &context, size: size, time: time, moving: moving)
        drawVignette(context: &context, size: size)
    }

    private func drawParchment(context: inout GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        let wash = Palette.chapterWash(chapter)
        context.fill(
            Path(rect),
            with: .linearGradient(
                Gradient(colors: [
                    Palette.paper,
                    wash.opacity(0.55),
                    Palette.stone.opacity(0.92)
                ]),
                startPoint: CGPoint(x: size.width * 0.15, y: 0),
                endPoint: CGPoint(x: size.width * 0.9, y: size.height)
            )
        )
        context.fill(
            Path(rect),
            with: .radialGradient(
                Gradient(colors: [Palette.paper.opacity(0.55), Palette.paper.opacity(0)]),
                center: CGPoint(x: size.width * 0.5, y: size.height * 0.42),
                startRadius: 8,
                endRadius: max(size.width, size.height) * 0.62
            )
        )
    }

    private func drawPaperGrain(context: inout GraphicsContext, size: CGSize) {
        var rng = GrainRNG(seed: 0xC0FFEE)
        let count = Int((size.width * size.height) / 280)
        for _ in 0..<count {
            let x = CGFloat(rng.next()) * size.width
            let y = CGFloat(rng.next()) * size.height
            let warm = rng.next() > 0.5
            let speck = Path(ellipseIn: CGRect(x: x, y: y, width: 1.1, height: 1.1))
            context.fill(
                speck,
                with: .color((warm ? Palette.ochre : Palette.ink).opacity(warm ? 0.045 : 0.035))
            )
        }
    }

    private func drawConstruction(context: inout GraphicsContext, size: CGSize) {
        let ink = Palette.ink.opacity(0.13)
        var iso = Path()
        let spacing: CGFloat = 42
        let slope: CGFloat = 0.577
        var x: CGFloat = -size.height
        while x < size.width + size.height {
            iso.move(to: CGPoint(x: x, y: 0))
            iso.addLine(to: CGPoint(x: x + size.height * slope, y: size.height))
            iso.move(to: CGPoint(x: x, y: 0))
            iso.addLine(to: CGPoint(x: x - size.height * slope, y: size.height))
            x += spacing
        }
        context.stroke(iso, with: .color(ink), lineWidth: 0.85)

        var horizon = Path()
        horizon.move(to: CGPoint(x: 0, y: size.height * 0.16))
        horizon.addLine(to: CGPoint(x: size.width, y: size.height * 0.16))
        context.stroke(horizon, with: .color(Palette.ink.opacity(0.11)), lineWidth: 0.9)

        // Japanese print registration marks in the four corners.
        let mark = Palette.ink.opacity(0.22)
        let inset: CGFloat = 18
        let arm: CGFloat = 14
        let corners = [
            CGPoint(x: inset, y: inset),
            CGPoint(x: size.width - inset, y: inset),
            CGPoint(x: inset, y: size.height - inset),
            CGPoint(x: size.width - inset, y: size.height - inset)
        ]
        for corner in corners {
            var cross = Path()
            cross.move(to: CGPoint(x: corner.x - arm, y: corner.y))
            cross.addLine(to: CGPoint(x: corner.x + arm, y: corner.y))
            cross.move(to: CGPoint(x: corner.x, y: corner.y - arm))
            cross.addLine(to: CGPoint(x: corner.x, y: corner.y + arm))
            context.stroke(cross, with: .color(mark), lineWidth: 0.9)
        }
    }

    private func drawHexLattice(context: inout GraphicsContext, size: CGSize) {
        let radius: CGFloat = 26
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
        context.stroke(path, with: .color(Palette.ink.opacity(0.10)), lineWidth: 0.7)
    }

    private func drawFramingArcs(context: inout GraphicsContext, size: CGSize) {
        let accent = Palette.chapterAccent(chapter)
        let corners: [(CGPoint, Double)] = [
            (CGPoint(x: 0, y: 0), 0),
            (CGPoint(x: size.width, y: 0), .pi / 2),
            (CGPoint(x: size.width, y: size.height), .pi),
            (CGPoint(x: 0, y: size.height), 3 * .pi / 2)
        ]
        for (index, item) in corners.enumerated() {
            for ring in 0..<3 {
                let radius = CGFloat(54 + ring * 22)
                var arc = Path()
                arc.addArc(
                    center: item.0,
                    radius: radius,
                    startAngle: .radians(item.1),
                    endAngle: .radians(item.1 + .pi / 2),
                    clockwise: false
                )
                let color = (index + ring).isMultiple(of: 2) ? Palette.ink : accent
                context.stroke(arc, with: .color(color.opacity(0.16 - Double(ring) * 0.03)), lineWidth: 1.05)
            }
        }

        var compass = Path()
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        let reach = min(size.width, size.height) * 0.48
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3 - .pi / 6
            compass.move(to: center)
            compass.addLine(to: CGPoint(x: center.x + cos(angle) * reach, y: center.y + sin(angle) * reach))
        }
        context.stroke(compass, with: .color(Palette.ink.opacity(0.07)), lineWidth: 0.7)
    }

    private func drawHalos(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let breath = moving ? (0.5 + 0.5 * sin(time * 0.35)) : 0.55
        let foci: [(CGFloat, CGFloat, CGFloat)] = [
            (0.22, 0.28, 0.22),
            (0.78, 0.70, 0.18)
        ]
        for (index, focus) in foci.enumerated() {
            let radius = min(size.width, size.height) * focus.2 * CGFloat(0.92 + 0.08 * breath)
            let center = CGPoint(x: focus.0 * size.width, y: focus.1 * size.height)
            let color = index == 0 ? Palette.chapterAccent(chapter) : Palette.ochre
            context.fill(
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                with: .radialGradient(
                    Gradient(colors: [color.opacity(0.10 + 0.05 * breath), color.opacity(0)]),
                    center: center,
                    startRadius: 4,
                    endRadius: radius
                )
            )
        }
    }

    private func drawRipples(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let foci: [(CGPoint, Bool)] = [
            (CGPoint(x: size.width * 0.18, y: size.height * 0.74), true),
            (CGPoint(x: size.width * 0.84, y: size.height * 0.26), false)
        ]
        let period = 8.5
        let rings = 5
        let span = Double(min(size.width, size.height))
        for (focusIndex, focus) in foci.enumerated() {
            for i in 0..<rings {
                let phase: Double
                if moving {
                    phase = ((time / period) + Double(i) / Double(rings) + Double(focusIndex) * 0.31)
                        .truncatingRemainder(dividingBy: 1)
                } else {
                    phase = 0.22 + Double(i) * 0.14
                }
                let radius = CGFloat(22 + phase * span * 0.58)
                let fade = moving ? (1 - phase) : 0.62
                let opacity = 0.20 * fade
                if focus.1 {
                    var hex = Path()
                    addHex(to: &hex, center: focus.0, radius: radius)
                    context.stroke(hex, with: .color(Palette.ink.opacity(opacity)), lineWidth: 1.25)
                } else {
                    let oval = Path(ellipseIn: CGRect(
                        x: focus.0.x - radius,
                        y: focus.0.y - radius,
                        width: radius * 2,
                        height: radius * 2
                    ))
                    context.stroke(
                        oval,
                        with: .color(Palette.chapterAccent(chapter).opacity(opacity * 0.95)),
                        lineWidth: 1.2
                    )
                }
            }
        }
    }

    private func drawWisps(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let wisps: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (0.08, 0.34, 46, 11),
            (0.90, 0.48, 52, 12),
            (0.14, 0.86, 40, 10),
            (0.78, 0.12, 44, 9)
        ]
        for (index, wisp) in wisps.enumerated() {
            let drift = moving ? CGFloat(sin(time * 0.09 + Double(index) * 1.3)) * 16 : 0
            let rise = moving ? CGFloat(cos(time * 0.07 + Double(index))) * 10 : 0
            let rect = CGRect(
                x: wisp.0 * size.width + drift - wisp.2 / 2,
                y: wisp.1 * size.height + rise - wisp.3 / 2,
                width: wisp.2,
                height: wisp.3
            )
            context.fill(
                Path(ellipseIn: rect),
                with: .color(Palette.ink.opacity(0.08))
            )
            context.stroke(
                Path(ellipseIn: rect.insetBy(dx: -3, dy: -2)),
                with: .color(Palette.chapterAccent(chapter).opacity(0.10)),
                lineWidth: 0.8
            )
        }
    }

    private func drawMotes(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let seeds: [(CGFloat, CGFloat, CGFloat)] = [
            (0.10, 0.22, 2.4), (0.24, 0.68, 1.9), (0.42, 0.14, 2.6),
            (0.61, 0.80, 2.1), (0.86, 0.32, 2.3), (0.16, 0.50, 1.7),
            (0.74, 0.58, 2.5), (0.92, 0.78, 1.8), (0.36, 0.90, 2.0),
            (0.54, 0.40, 1.6), (0.68, 0.18, 2.2), (0.30, 0.36, 1.8)
        ]
        for (index, seed) in seeds.enumerated() {
            let drift = moving ? CGFloat(sin(time * 0.13 + Double(index))) * 14 : 0
            let rise = moving ? CGFloat(cos(time * 0.09 + Double(index) * 0.7)) * 12 : 0
            let point = CGPoint(x: seed.0 * size.width + drift, y: seed.1 * size.height + rise)
            let r = seed.2
            if index.isMultiple(of: 3) {
                var petal = Path()
                addHex(to: &petal, center: point, radius: r)
                context.fill(petal, with: .color(Palette.chapterAccent(chapter).opacity(0.20)))
            } else {
                let mote = Path(ellipseIn: CGRect(x: point.x - r, y: point.y - r, width: r * 2, height: r * 2))
                context.fill(mote, with: .color(Palette.ink.opacity(0.18)))
            }
        }
    }

    private func drawDistantBirds(context: inout GraphicsContext, size: CGSize, time: TimeInterval, moving: Bool) {
        let flights: [(CGFloat, CGFloat, CGFloat)] = [
            (0.18, 0.11, 1.15),
            (0.58, 0.08, 0.92),
            (0.36, 0.90, 0.78)
        ]
        for (index, flight) in flights.enumerated() {
            let travel: CGFloat
            if moving {
                let cycle = (time / 22.0 + Double(index) * 0.37).truncatingRemainder(dividingBy: 1)
                travel = CGFloat(cycle) * (size.width + 90) - 45
            } else {
                travel = flight.0 * size.width
            }
            let y = flight.1 * size.height + (moving ? CGFloat(sin(time * 0.22 + Double(index))) * 6 : 0)
            var bird = Path()
            let s = 16 * flight.2
            bird.move(to: CGPoint(x: travel - s, y: y + s * 0.18))
            bird.addQuadCurve(to: CGPoint(x: travel, y: y), control: CGPoint(x: travel - s * 0.42, y: y - s * 0.62))
            bird.addQuadCurve(to: CGPoint(x: travel + s, y: y + s * 0.18), control: CGPoint(x: travel + s * 0.42, y: y - s * 0.62))
            context.stroke(bird, with: .color(Palette.ink.opacity(0.32)), lineWidth: 1.35)
        }
    }

    private func drawVignette(context: inout GraphicsContext, size: CGSize) {
        let vignette = Gradient(colors: [Palette.paper.opacity(0), Palette.ink.opacity(0.10)])
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(
                vignette,
                center: CGPoint(x: size.width / 2, y: size.height / 2),
                startRadius: min(size.width, size.height) * 0.28,
                endRadius: max(size.width, size.height) * 0.82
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

/// Tiny deterministic LCG so paper grain stays still across frames.
private struct GrainRNG {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1
        return Double(state >> 33) / Double(1 << 31)
    }
}
