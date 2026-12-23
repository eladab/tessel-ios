import XCTest

final class TesselUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-UITesting"]
        app.launch()
    }

    func testLaunchShowsFirstLevelAndControls() {
        XCTAssertTrue(element("level-title").waitForExistence(timeout: 20))
        XCTAssertEqual(element("level-title").label, "First Cube")
        XCTAssertTrue(element("puzzle-board").exists)
        XCTAssertTrue(element("gallery-button").exists)
        XCTAssertTrue(element("undo-button").exists)
        XCTAssertTrue(element("reset-button").exists)
        XCTAssertTrue(element("hint-button").exists)
        XCTAssertTrue(element("sound-toggle").exists)
        XCTAssertTrue(element("move-count").exists)
    }

    func testTapRotatesAndUndoResetRestoreMoves() {
        XCTAssertTrue(element("level-title").waitForExistence(timeout: 20))
        let hex = firstHittableHex()
        XCTAssertNotNil(hex)
        hex?.tap()

        let moves = element("move-count")
        XCTAssertTrue(moves.waitForExistence(timeout: 5))
        XCTAssertTrue(moveCount(moves, equals: 1), "Expected one move, got \(moves.label) / \(String(describing: moves.value))")

        element("undo-button").tap()
        XCTAssertTrue(moveCount(moves, equals: 0), "Undo should restore the opening move count")

        hex?.tap()
        XCTAssertTrue(moveCount(moves, equals: 1))
        element("reset-button").tap()
        XCTAssertTrue(moveCount(moves, equals: 0), "Reset should restore the opening move count")
    }

    func testGalleryOpensAndSelectsALevel() {
        XCTAssertTrue(element("gallery-button").waitForExistence(timeout: 20))
        element("gallery-button").tap()

        let gallery = element("gallery-sheet")
        XCTAssertTrue(gallery.waitForExistence(timeout: 5) || element("gallery-level-1").waitForExistence(timeout: 5))
        XCTAssertTrue(element("gallery-level-2").waitForExistence(timeout: 5))
        element("gallery-level-2").tap()

        let title = element("level-title")
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "Hollow Frame")
    }

    private func firstHittableHex() -> XCUIElement? {
        let hexes = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'hex-'"))
        for index in 0..<hexes.count {
            let hex = hexes.element(boundBy: index)
            if hex.exists && hex.isHittable {
                return hex
            }
        }
        return hexes.firstMatch.exists ? hexes.firstMatch : nil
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
