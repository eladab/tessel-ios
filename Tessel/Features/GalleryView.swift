import GameCore
import SwiftUI

struct GalleryView: View {
    @Bindable var model: GameModel

    private let columns = [GridItem(.adaptive(minimum: 148), spacing: 16)]

    var body: some View {
        NavigationStack {
            ZStack {
                MuseumBackground(animated: true, chapter: 0)
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 18) {
                        ForEach(LevelCatalog.playOrder, id: \.self) { id in
                            galleryButton(id: id)
                        }
                    }
                    .padding(20)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Gallery")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { model.showingGallery = false }
                        .accessibilityIdentifier("gallery-done")
                }
            }
        }
        .accessibilityIdentifier("gallery-sheet")
    }

    private func galleryButton(id: Int) -> some View {
        let level = LevelCatalog.level(id: id)
        return Button {
            model.load(level: level.id)
        } label: {
            galleryCard(level)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("gallery-level-\(level.id)")
    }

    private func galleryCard(_ level: LevelDefinition) -> some View {
        let field = LevelCatalog.playfield(for: level)
        let completed = model.isCompleted(level.id)
        let orientations = Dictionary(uniqueKeysWithValues: field.hexes.map { hex in
            (hex, Double(completed ? 0 : (field.startOrientations[hex] ?? 0)))
        })

        return VStack(alignment: .leading, spacing: 8) {
            BoardCanvas(
                playfield: field,
                orientations: orientations,
                solved: completed,
                hintHex: nil,
                lockedWiggle: nil,
                pulseCoupling: [],
                sheenProgress: 0,
                seamOpacity: { _, _ in completed ? 1 : 0 },
                showsChrome: false
            )
            .frame(height: 120)
            .background(Palette.paperDeep.opacity(0.45))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Text(level.title)
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(Palette.ink)
            HStack {
                Text(level.chapterTitle)
                    .font(.system(.caption2, design: .serif))
                    .foregroundStyle(Palette.muted)
                Spacer()
                if completed {
                    Text(badge(for: level.id, par: field.par))
                        .font(.system(.caption2, design: .serif))
                        .foregroundStyle(Palette.brass)
                        .accessibilityIdentifier("gallery-badge-\(level.id)")
                }
            }
        }
    }

    private func badge(for id: Int, par: Int) -> String {
        if let best = model.bestMoves(for: id) {
            return best <= par ? "Par \(best)" : "\(best) moves"
        }
        return "Solved"
    }
}
