import Foundation

struct ProgressStore {
    private let defaults: UserDefaults
    private let completedKey = "tessel.completed"
    private let bestKey = "tessel.bestMoves"
    private let soundKey = "tessel.soundEnabled"
    private let levelKey = "tessel.currentLevel"

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    var soundEnabled: Bool {
        get {
            if defaults.object(forKey: soundKey) == nil { return true }
            return defaults.bool(forKey: soundKey)
        }
        set { defaults.set(newValue, forKey: soundKey) }
    }

    var currentLevel: Int {
        get { max(1, defaults.integer(forKey: levelKey) == 0 ? 1 : defaults.integer(forKey: levelKey)) }
        set { defaults.set(newValue, forKey: levelKey) }
    }

    func isCompleted(_ level: Int) -> Bool {
        completed.contains(level)
    }

    func bestMoves(for level: Int) -> Int? {
        let value = defaults.dictionary(forKey: bestKey)?[String(level)] as? Int
        return value
    }

    mutating func recordCompletion(level: Int, moves: Int) {
        var set = completed
        set.insert(level)
        defaults.set(Array(set).sorted(), forKey: completedKey)
        var best = defaults.dictionary(forKey: bestKey) as? [String: Int] ?? [:]
        let key = String(level)
        if let existing = best[key] {
            best[key] = min(existing, moves)
        } else {
            best[key] = moves
        }
        defaults.set(best, forKey: bestKey)
    }

    private var completed: Set<Int> {
        Set(defaults.array(forKey: completedKey) as? [Int] ?? [])
    }
}
