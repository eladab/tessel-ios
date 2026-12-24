import GameCore
import SwiftUI

struct GameScreen: View {
    @Bindable var model: GameModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var motion = BoardMotion(hexes: [], orientations: [:])
    @State private var sheen: Double = 0
    @State private var settleGeneration = 0

    private var isUITest: Bool {
        ProcessInfo.processInfo.arguments.contains("-UITesting")
    }

    private var snapsInstantly: Bool {
        isUITest || reduceMotion
    }

    var body: some View {
        ZStack {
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
                board
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
            }
            if model.completionVisible {
                completionOverlay
            }
        }
        .background {
            MuseumBackground(chapter: model.level.chapter)
        }
        .sheet(isPresented: $model.showingGallery) {
            GalleryView(model: model)
        }
        .onAppear {
            snapOrientations()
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
            if snapsInstantly {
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

    @ViewBuilder
    private var board: some View {
        if isUITest || !motion.isAnimating {
            boardCanvas(orientations: visualOrientations(at: Date()))
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
                boardCanvas(orientations: visualOrientations(at: timeline.date))
            }
        }
    }

    private func boardCanvas(orientations: [HexCoord: Double]) -> BoardCanvas {
        BoardCanvas(
            playfield: model.playfield,
            orientations: orientations,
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
            Button(model.levelID == LevelCatalog.lastPlayableID ? "Gallery" : "Next") {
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
        if snapsInstantly {
            snapOrientations()
            return
        }
        let now = Date().timeIntervalSinceReferenceDate
        motion.applyRotation(
            hexes: model.playfield.hexes,
            before: before,
            after: after,
            at: now
        )
        scheduleSettle()
    }

    private func snapOrientations() {
        settleGeneration += 1
        motion.snap(hexes: model.playfield.hexes, orientations: model.engine.orientations)
    }

    private func visualOrientations(at date: Date) -> [HexCoord: Double] {
        if motion.settled.isEmpty {
            return model.engine.orientations.mapValues { Double($0) }
        }
        return motion.orientations(at: date.timeIntervalSinceReferenceDate, hexes: model.playfield.hexes)
    }

    private func scheduleSettle() {
        settleGeneration += 1
        let generation = settleGeneration
        Task { @MainActor in
            let nanos = UInt64((RotationAnimator.duration + 0.02) * 1_000_000_000)
            try? await Task.sleep(nanoseconds: nanos)
            guard generation == settleGeneration else { return }
            motion.finishIfNeeded(
                hexes: model.playfield.hexes,
                orientations: model.engine.orientations,
                at: Date().timeIntervalSinceReferenceDate
            )
        }
    }
}

#Preview("Tessel") {
    GameScreen(model: GameModel(defaults: UserDefaults(suiteName: "tessel.preview") ?? .standard))
}
