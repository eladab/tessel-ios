import SwiftUI
import UIKit

@main
struct TesselApp: App {
    @State private var model: GameModel

    init() {
        if ProcessInfo.processInfo.arguments.contains("-UITesting") {
            UIView.setAnimationsEnabled(false)
        }
        let paper = UIColor(red: 0.957, green: 0.941, blue: 0.910, alpha: 1)
        UIWindow.appearance().backgroundColor = paper
        _model = State(initialValue: GameModel(defaults: AppDefaults.current))
    }

    var body: some Scene {
        WindowGroup {
            GameScreen(model: model)
        }
    }
}

enum AppDefaults {
    static let uiTestSuite = "tessel.uitests"

    static var current: UserDefaults {
        let arguments = ProcessInfo.processInfo.arguments
        guard arguments.contains("-UITesting") else { return .standard }
        let defaults = UserDefaults(suiteName: uiTestSuite) ?? .standard
        defaults.removePersistentDomain(forName: uiTestSuite)
        return defaults
    }
}
