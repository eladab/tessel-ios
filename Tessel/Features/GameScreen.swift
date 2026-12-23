import GameCore
import SwiftUI

struct GameScreen: View {
    @Bindable var model: GameModel
    @State private var displayOrientations: [HexCoord: Double] = [:]
    @State private var sheen: Double = 0
    @State private var animationFrom: [HexCoord: Double] = [:]
    @State private var animationTo: [HexCoord: Double] = [:]
    @State private var animationStarted: Date?

    private var isUITest: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITesting")
    }

    var body: some View {
        ZStack {
            Palette.paper.ignoresSafeArea()
            VStack(spacing: 0) {
                TopBar(model: model)
                if model.captionVisible, let caption = model.level.caption {
                    Text(caption)
                        .font(.system(.footnote, design: .serif))
                        .foregroundStyle(Palette.muted)
                        .padding(.top, 4)
                        .transition(.opacity)
                        .accessibilityIdentifier("mechanic-caption")
                }
                TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: isUITest || animationStarted == nil)) { timeline in
                    BoardCanvas(
                        playfield: model.playfield,
                        orientations: interpolatedOrientations(at: timeline.date),
                        solved: model.isSolved,
                        hintHex: model.hintHex,
                        lockedWiggle: model.lockedWiggle,
                        pulseCoupling: model.pulseCoupling,
                        sheenProgress: sheen,
                        seamOpacity: { a, b in
                            model.engine.neighborsAreSeamLocked(a, b) ? 1 : 0
                        },
                        onTap: { hex in
                            rotate(hex)
                        }
                    )
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
            }
            if model.completionVisible {
                completionOverlay
            }
        }
        .sheet(isPresented: $model.showingGallery) {
            GalleryView(model: model)
        }
        .onAppear {
            syncOrientations(animated: false)
        }
        .onChange(of: model.levelID) { _, _ in
            snapOrientations()
            sheen = 0
        }
        .onChange(of: model.engine.history.count) { old, new in
            if new < old || model.moves == 0 {
                snapOrientations()
            }
        }
        .onChange(of: model.completionVisible) { _, visible in
            guard visible else { return }
            if isUITest {
                sheen = 1
            } else {
                sheen = 0
                withAnimation(.easeInOut(duration: 1.15)) {
                    sheen = 1
                }
            }
        }
        .statusBarHidden(true)
    }

    private var completionOverlay: some View {
        VStack(spacing: 14) {
            Spacer()
            Text(model.level.artworkTitle)
                .font(.system(.title, design: .serif))
                .foregroundStyle(Palette.ink)
                .accessibilityIdentifier("artwork-title")
            Text("The sculpture holds.")
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(Palette.muted)
            Button(model.levelID < 12 ? "Next" : "Gallery") {
                model.nextLevel()
            }
            .font(.system(.headline, design: .serif))
            .foregroundStyle(Palette.paper)
            .padding(.horizontal, 28)
            .padding(.vertical, 10)
            .background(Palette.ink)
            .clipShape(Capsule())
            .accessibilityIdentifier("next-button")
            .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.paper.opacity(0.18))
        .transition(.opacity)
    }

    private func rotate(_ hex: HexCoord) {
        let before = model.engine.orientations
        model.tap(hex)
        let after = model.engine.orientations
        guard before != after else { return }
        if isUITest {
            snapOrientations()
            return
        }
        animationFrom = currentVisualOrientations()
        var targets = animationFrom
        for (coord, value) in after {
            let previous = before[coord] ?? 0
            var delta = value - previous
            if delta > 3 { delta -= 6 }
            if delta < -3 { delta += 6 }
            targets[coord] = (animationFrom[coord] ?? Double(previous)) + Double(delta)
        }
        animationTo = targets
        animationStarted = Date()
        displayOrientations = targets
    }

    private func snapOrientations() {
        animationStarted = nil
        displayOrientations = model.engine.orientations.mapValues { Double($0) }
        animationFrom = displayOrientations
        animationTo = displayOrientations
    }

    private func syncOrientations(animated: Bool) {
        snapOrientations()
    }

    private func currentVisualOrientations() -> [HexCoord: Double] {
        if animationStarted == nil {
            return displayOrientations.isEmpty
                ? model.engine.orientations.mapValues { Double($0) }
                : displayOrientations
        }
        return interpolatedOrientations(at: Date())
    }

    private func interpolatedOrientations(at date: Date) -> [HexCoord: Double] {
        guard let start = animationStarted else {
            return displayOrientations.isEmpty
                ? model.engine.orientations.mapValues { Double($0) }
                : displayOrientations
        }
        let t = min(1, date.timeIntervalSince(start) / 0.38)
        let eased = 1 - pow(1 - t, 3)
        var result: [HexCoord: Double] = [:]
        for hex in model.playfield.hexes {
            let from = animationFrom[hex] ?? 0
            let to = animationTo[hex] ?? from
            result[hex] = from + (to - from) * eased
        }
        if t >= 1 {
            DispatchQueue.main.async {
                animationStarted = nil
                displayOrientations = animationTo
            }
        }
        return result
    }
}

#Preview("Tessel") {
    GameScreen(model: GameModel(defaults: UserDefaults(suiteName: "tessel.preview") ?? .standard))
}
