import XCTest

final class TesselUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()
        waitForMainScreen()
    }

    func testLaunchShowsFirstLevelAndControls() {
        XCTAssertEqual(element("level-title").label, "First Cube")
        XCTAssertTrue(element("puzzle-board").exists)
        XCTAssertTrue(element("gallery-button").exists)
        XCTAssertTrue(element("undo-button").exists)
        XCTAssertTrue(element("reset-button").exists)
        XCTAssertTrue(element("hint-button").exists)
        XCTAssertTrue(element("sound-toggle").exists)
        XCTAssertTrue(element("move-count").exists)
        XCTAssertTrue(hexTile(q: 0, r: 0).waitForExistence(timeout: 10))
    }

    func testTapRotatesAndUndoResetRestoreMoves() {
        let hex = hexTile(q: 1, r: 0)
        XCTAssertTrue(hex.waitForExistence(timeout: 10))
        XCTAssertTrue(hex.isHittable)
        hex.tap()

        let moves = element("move-count")
        XCTAssertTrue(moves.waitForExistence(timeout: 5))
        XCTAssertTrue(moveCount(moves, equals: 1), "Expected one move, got \(moves.label) / \(String(describing: moves.value))")

        element("undo-button").tap()
        XCTAssertTrue(moveCount(moves, equals: 0), "Undo should restore the opening move count")

        hex.tap()
        XCTAssertTrue(moveCount(moves, equals: 1))
        element("reset-button").tap()
        XCTAssertTrue(moveCount(moves, equals: 0), "Reset should restore the opening move count")
    }

    func testRapidTapsKeepMoveCountAndTilesHittable() {
        let hex = hexTile(q: 1, r: 0)
        XCTAssertTrue(hex.waitForExistence(timeout: 10))
        XCTAssertTrue(hex.isHittable)
        hex.tap()
        hex.tap()
        hex.tap()

        let moves = element("move-count")
        XCTAssertTrue(moves.waitForExistence(timeout: 5))
        XCTAssertTrue(moveCount(moves, equals: 3), "Rapid taps should register three moves, got \(moves.label)")
        XCTAssertTrue(hexTile(q: 0, r: 0).isHittable)
        XCTAssertTrue(hexTile(q: -1, r: 1).isHittable)

        element("reset-button").tap()
        XCTAssertTrue(moveCount(moves, equals: 0), "Reset should restore the opening move count")
    }

    func testGalleryOpensAndSelectsALevel() {
        let galleryButton = element("gallery-button")
        XCTAssertTrue(galleryButton.waitForExistence(timeout: 10))
        galleryButton.tap()

        let levelTwo = element("gallery-level-2")
        XCTAssertTrue(
            levelTwo.waitForExistence(timeout: 30) || element("gallery-sheet").waitForExistence(timeout: 5),
            "Gallery did not appear after a cold launch"
        )
        XCTAssertTrue(levelTwo.waitForExistence(timeout: 30))
        levelTwo.tap()

        let title = element("level-title")
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertEqual(title.label, "Hollow Frame")
    }

    func testGalleryOpensCreatureLevel() {
        element("gallery-button").tap()
        let swallows = element("gallery-level-13")
        XCTAssertTrue(swallows.waitForExistence(timeout: 30), "Creature level missing from gallery")
        swallows.tap()
        let title = element("level-title")
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertEqual(title.label, "Swallows")
        XCTAssertTrue(hexTile(q: 0, r: 0).waitForExistence(timeout: 10))
        XCTAssertTrue(hexTile(q: 1, r: 0).isHittable)
    }

    private func waitForMainScreen() {
        // Cold GitHub Actions simulators can take well over 20 seconds to
        // present the first SwiftUI frame after install.
        let title = element("level-title")
        XCTAssertTrue(title.waitForExistence(timeout: 60), "Main screen did not appear after launch")
        XCTAssertTrue(element("puzzle-board").waitForExistence(timeout: 15))
        XCTAssertTrue(element("gallery-button").waitForExistence(timeout: 10))
    }

    private func hexTile(q: Int, r: Int) -> XCUIElement {
        element("hex-\(q)-\(r)")
    }

    private func moveCount(_ element: XCUIElement, equals value: Int) -> Bool {
        if let raw = element.value as? String, raw == String(value) {
            return true
        }
        return element.label.contains("·  \(value)  ·")
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }
}
