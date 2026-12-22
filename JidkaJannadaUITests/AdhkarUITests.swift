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
        XCTAssertTrue(progress.label.contains("dhammaysay 0 /"), progress.label)

        // The first morning and evening item is Aayatul Kursi, said once.
        let counter = app.buttons["adhkar.tap"].firstMatch
        XCTAssertTrue(counter.waitForExistence(timeout: 5))
        counter.tap()
        XCTAssertTrue(progress.label.contains("dhammaysay 1 /"), progress.label)

        // The next dhikr comes by itself; the button goes back, where the first one can be started over.
        let previous = app.buttons["adhkar.previous"]
        let enabled = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: previous)
        wait(for: [enabled], timeout: 5)
        previous.tap()
        app.buttons["Dib u bilow"].tap()
        XCTAssertTrue(progress.label.contains("dhammaysay 0 /"), progress.label)
    }

    @MainActor
    func testTappingThePageCountsAndPeriodsCanBeChosen() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        let tile = app.buttons["home.adhkar"]
        XCTAssertTrue(tile.waitForExistence(timeout: 10))
        tile.tap()

        let sleep = app.buttons["adhkar.period.hurdo"]
        XCTAssertTrue(sleep.waitForExistence(timeout: 10))
        if !sleep.isHittable { app.buttons["adhkar.period.salaad"].swipeLeft() }
        sleep.tap()
        XCTAssertTrue(sleep.isSelected)
        let progress = app.staticTexts["adhkar.progress"]
        XCTAssertTrue(progress.waitForExistence(timeout: 10))
        XCTAssertTrue(progress.label.contains("dhammaysay 0 /"), progress.label)

        // The first two sleep adhkar are said once each: a counted tap finishes the first one and the
        // next page opens by itself with the same counter label, so the day's progress shows the tap.
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45)).tap()
        let counted = expectation(for: NSPredicate(format: "label CONTAINS %@", "dhammaysay 1 /"), evaluatedWith: progress)
        wait(for: [counted], timeout: 5)
    }
}
