import Foundation
import GameCore
import Observation

@Observable
final class GameModel {
    private(set) var engine: PuzzleEngine
    private(set) var levelID: Int
    var showingGallery = false
    var soundEnabled: Bool
    var hintHex: HexCoord?
    var captionVisible: Bool
    var completionVisible = false
    var sheenProgress: Double = 0
    var lockedWiggle: HexCoord?
    var pulseCoupling: [HexCoord] = []

    private var store: ProgressStore
    private let tones = ToneEngine()
    private let isUITest: Bool

    init(defaults: UserDefaults) {
        self.store = ProgressStore(defaults: defaults)
        self.isUITest = ProcessInfo.processInfo.arguments.contains("-UITesting")
        let startID = ProcessInfo.processInfo.arguments.contains("-UITesting") ? 1 : store.currentLevel
        self.levelID = min(max(1, startID), LevelCatalog.levels.count)
        self.engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: self.levelID))
        self.soundEnabled = store.soundEnabled
        self.captionVisible = engine.level.caption != nil
    }

    var level: LevelDefinition { engine.level }
    var playfield: Playfield { engine.playfield }
    var moves: Int { engine.moves }
    var par: Int { engine.par }
    var isSolved: Bool { engine.isSolved }

    func load(level id: Int) {
        levelID = min(max(1, id), LevelCatalog.levels.count)
        store.currentLevel = levelID
        engine = PuzzleEngine(playfield: LevelCatalog.playfield(id: levelID))
        hintHex = nil
        completionVisible = false
        sheenProgress = 0
        captionVisible = engine.level.caption != nil
        showingGallery = false
        lockedWiggle = nil
        pulseCoupling = []
    }

    func tap(_ hex: HexCoord) {
        guard !engine.isSolved else { return }
        let outcome = engine.tap(hex)
        switch outcome {
        case .ignored:
            break
        case .locked(let locked):
            lockedWiggle = locked
            if soundEnabled { tones.locked() }
            Haptics.locked()
            captionVisible = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { [weak self] in
                if self?.lockedWiggle == locked {
                    self?.lockedWiggle = nil
                }
            }
        case .rotated(_, let affected, let seamLocks, let solved):
            captionVisible = false
            hintHex = nil
            pulseCoupling = affected.count > 1 ? affected : []
            if soundEnabled { tones.tap() }
            Haptics.tap()
            if seamLocks > 0 {
                if soundEnabled { tones.seam() }
                Haptics.seam()
            }
            if solved {
                finishSolve()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
                self?.pulseCoupling = []
            }
        }
    }

    func undo() {
        guard engine.undo() else { return }
        completionVisible = false
        sheenProgress = 0
        hintHex = nil
    }

    func reset() {
        engine.reset()
        completionVisible = false
        sheenProgress = 0
        hintHex = nil
        captionVisible = engine.level.caption != nil
    }

    func hint() {
        hintHex = engine.hintHex()
    }

    func toggleSound() {
        soundEnabled.toggle()
        store.soundEnabled = soundEnabled
    }

    func nextLevel() {
        if levelID < LevelCatalog.levels.count {
            load(level: levelID + 1)
        } else {
            showingGallery = true
        }
    }

    func isCompleted(_ id: Int) -> Bool {
        store.isCompleted(id)
    }

    func bestMoves(for id: Int) -> Int? {
        store.bestMoves(for: id)
    }

    private func finishSolve() {
        store.recordCompletion(level: levelID, moves: engine.moves)
        if soundEnabled { tones.solved() }
        Haptics.solved()
        completionVisible = true
        if isUITest {
            sheenProgress = 1
        } else {
            sheenProgress = 0
        }
    }
}
