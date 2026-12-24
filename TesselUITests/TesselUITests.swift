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
        tapHex(q: 1, r: 0)
        XCTAssertTrue(waitForMoveCount(1), "Expected one move, got \(element("move-count").label)")

        element("undo-button").tap()
        XCTAssertTrue(waitForMoveCount(0), "Undo should restore the opening move count")

        tapHex(q: 1, r: 0)
        XCTAssertTrue(waitForMoveCount(1))
        element("reset-button").tap()
        XCTAssertTrue(waitForMoveCount(0), "Reset should restore the opening move count")
    }

    func testRapidTapsKeepMoveCountAndTilesHittable() {
        tapHex(q: 1, r: 0)
        tapHex(q: 1, r: 0)
        tapHex(q: 1, r: 0)
        XCTAssertTrue(waitForMoveCount(3), "Rapid taps should register three moves, got \(element("move-count").label)")
        XCTAssertTrue(hexTile(q: 0, r: 0).isHittable)
        XCTAssertTrue(hexTile(q: -1, r: 1).isHittable)

        element("reset-button").tap()
        XCTAssertTrue(waitForMoveCount(0), "Reset should restore the opening move count")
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

    private func tapHex(q: Int, r: Int) {
        let hex = hexTile(q: q, r: r)
        XCTAssertTrue(hex.waitForExistence(timeout: 10), "Missing hex \(q),\(r)")
        XCTAssertTrue(hex.isHittable, "Hex \(q),\(r) was not hittable")
        hex.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    private func waitForMoveCount(_ value: Int, timeout: TimeInterval = 5) -> Bool {
        let moves = element("move-count")
        XCTAssertTrue(moves.waitForExistence(timeout: timeout))
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if moveCount(moves, equals: value) { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
        }
        return moveCount(moves, equals: value)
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
