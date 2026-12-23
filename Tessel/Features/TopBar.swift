import SwiftUI

struct TopBar: View {
    @Bindable var model: GameModel

    var body: some View {
        HStack(spacing: 10) {
            Button {
                model.showingGallery = true
            } label: {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 16, weight: .medium))
            }
            .accessibilityIdentifier("gallery-button")
            .accessibilityLabel("Level Gallery")

            VStack(alignment: .leading, spacing: 1) {
                Text(model.level.title)
                    .font(.system(.headline, design: .serif))
                    .foregroundStyle(Palette.ink)
                    .accessibilityIdentifier("level-title")
                Text("Level \(model.level.id)  ·  \(model.moves)  ·  par \(model.par)")
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(Palette.muted)
                    .accessibilityIdentifier("move-count")
                    .accessibilityValue("\(model.moves)")
            }

            Spacer(minLength: 8)

            barButton(model.soundEnabled ? "speaker.wave.2" : "speaker.slash", id: "sound-toggle", label: "Sound") {
                model.toggleSound()
            }
            barButton("arrow.uturn.backward", id: "undo-button", label: "Undo") {
                model.undo()
            }
            barButton("arrow.counterclockwise", id: "reset-button", label: "Reset") {
                model.reset()
            }
            barButton("lightbulb", id: "hint-button", label: "Hint") {
                model.hint()
            }
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Palette.paper.opacity(0.88))
    }

    private func barButton(_ systemName: String, id: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .medium))
                .frame(width: 28, height: 28)
        }
        .accessibilityIdentifier(id)
        .accessibilityLabel(label)
    }
}
