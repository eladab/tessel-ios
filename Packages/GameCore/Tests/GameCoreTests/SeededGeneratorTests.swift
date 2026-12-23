import XCTest
@testable import GameCore

final class SeededGeneratorTests: XCTestCase {
    func testSameSeedReplays() {
        var a = SeededGenerator(seed: 42)
        var b = SeededGenerator(seed: 42)
        XCTAssertEqual(a.next(), b.next())
        XCTAssertEqual(a.nextUnitInterval(), b.nextUnitInterval())
    }

    func testDifferentSeedsDiverge() {
        var a = SeededGenerator(seed: 1)
        var b = SeededGenerator(seed: 2)
        XCTAssertNotEqual(a.next(), b.next())
    }
}
