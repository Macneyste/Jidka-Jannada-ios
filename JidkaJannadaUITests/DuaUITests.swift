import XCTest

final class DuaUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testCountFavoriteAndFindInFavorites() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Dua"].tap()
        let quran = app.buttons["dua.quran"]
        XCTAssertTrue(quran.waitForExistence(timeout: 10))
        quran.tap()

        let kursi = app.buttons["dua.q2_255"]
        XCTAssertTrue(kursi.waitForExistence(timeout: 5))
        kursi.tap()

        let counter = app.buttons["dua.counter"]
        XCTAssertTrue(counter.waitForExistence(timeout: 5))
        XCTAssertTrue(counter.label.contains("0 / 1"), counter.label)
        counter.tap()
        XCTAssertTrue(counter.label.contains("Ducada xigta"), counter.label)

        app.buttons["dua.favorite"].tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.navigationBars.buttons.element(boundBy: 0).tap()

        app.buttons["Kuwa la doortay"].tap()
        XCTAssertTrue(app.buttons["dua.q2_255"].waitForExistence(timeout: 5))
    }
}
