import XCTest

final class DuaUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testGridShowsAllEighteenCategories() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Dua"].tap()
        XCTAssertTrue(app.buttons["dua.adhkar.subax"].waitForExistence(timeout: 10))
        let topics = ["safar", "salaad", "caafimaad", "walwal", "mahad", "istaqfaar", "qoys", "rizqi", "aakhiro",
                      "nabiyo", "maalinle", "cunto", "cimilo", "geeri", "xaj"]
        for id in ["dua.adhkar.subax", "dua.adhkar.masaa", "dua.quran"] + topics.map({ "dua.category.\($0)" }) {
            let tile = app.buttons[id]
            if !tile.exists { app.swipeUp() }
            XCTAssertTrue(tile.waitForExistence(timeout: 3), "Missing \(id)")
        }
    }

    @MainActor
    func testSearchFindsADuaByItsReference() {
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()

        app.tabBars.buttons["Dua"].tap()
        let search = app.textFields["dua.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 10))
        search.tap()
        search.typeText("2:255")
        XCTAssertTrue(app.buttons["dua.q2_255"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["dua.quran"].exists)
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
