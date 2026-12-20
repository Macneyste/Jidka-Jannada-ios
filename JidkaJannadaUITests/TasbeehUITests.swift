import XCTest

final class TasbeehUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testTapsAreCountedAndResetAsksForConfirmation() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let tile = app.buttons["home.tasbeeh"]
        XCTAssertTrue(tile.waitForExistence(timeout: 10))
        tile.tap()

        let counter = app.buttons["tasbeeh.tap"]
        XCTAssertTrue(counter.waitForExistence(timeout: 5))
        counter.tap()
        counter.tap()
        counter.tap()
        XCTAssertTrue(counter.label.contains("3 ka mid ah 33"), counter.label)

        app.buttons["Dib u bilow"].tap()
        let alert = app.alerts["Dib u bilow?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Dib u bilow"].tap()
        XCTAssertTrue(counter.label.contains("0 ka mid ah 33"), counter.label)
    }
}
