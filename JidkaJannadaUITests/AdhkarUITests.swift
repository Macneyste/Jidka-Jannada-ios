import XCTest

final class AdhkarUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testCompletingFirstDhikrUpdatesProgress() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let tile = app.buttons["home.adhkar"]
        XCTAssertTrue(tile.waitForExistence(timeout: 10))
        tile.tap()

        let progress = app.staticTexts["adhkar.progress"]
        XCTAssertTrue(progress.waitForExistence(timeout: 10))
        XCTAssertTrue(progress.label.hasPrefix("0 /"), progress.label)

        // The first morning and evening item is Aayatul Kursi, said once.
        let counter = app.buttons["adhkar.tap"].firstMatch
        XCTAssertTrue(counter.waitForExistence(timeout: 5))
        counter.tap()
        XCTAssertTrue(progress.label.hasPrefix("1 /"), progress.label)
    }
}
