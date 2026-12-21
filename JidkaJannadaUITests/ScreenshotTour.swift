import XCTest

/// Walks through the main screens and saves a screenshot of each, so the app can be seen
/// without a Mac or an iPhone. Runs only from the "App tour" workflow, which sets
/// `TEST_RUNNER_TOUR_OUTPUT`; normal test runs skip it.
final class ScreenshotTour: XCTestCase {
    private var app: XCUIApplication!
    private var outputDir: URL?
    private var index = 0

    override func setUpWithError() throws {
        let path = ProcessInfo.processInfo.environment["TOUR_OUTPUT"] ?? ""
        try XCTSkipIf(path.isEmpty, "Screenshot tour runs only from the App tour workflow")
        let dir = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        outputDir = dir
        // A missing screen should not stop the rest of the tour.
        continueAfterFailure = true
    }

    @MainActor
    func testTour() {
        app = XCUIApplication()
        app.launchArguments = ["-ui-testing"]
        app.launch()
        XCTAssertTrue(app.buttons["home.prayer"].waitForExistence(timeout: 15))

        shoot("hoyga")
        app.swipeUp()
        shoot("hoyga-hoose")
        app.swipeDown()

        tour(tile: "home.adhkar", "adkaar")
        tour(tile: "home.qibla", "qibla")
        if open("home.tasbeeh") {
            let tap = app.buttons["tasbeeh.tap"]
            if tap.waitForExistence(timeout: 5) { for _ in 0..<5 { tap.tap() } }
            shoot("tasbeeh")
            back()
        }
        tour(tile: "home.history", "taariikh")
        tour(tile: "home.activity", "hawshaada")
        if open("home.journey") {
            shoot("safarka")
            app.swipeUp()
            shoot("safarka-hawlaha")
            let rewards = app.buttons["Abaalmarino"]
            if rewards.exists {
                app.swipeDown()
                rewards.tap()
                shoot("abaalmarino")
            }
            back()
        }
        if open("drawer.open") {
            shoot("menu")
            if open("drawer.about") {
                shoot("ku-saabsan")
                app.buttons["drawer.page.close"].tap()
            }
        }
        page("location", "goobta")
        page("mosques", "masaajidda-ku-dhow")
        page("calendar", "kalandarka")
        page("settings", "dejinta")
        page("language", "luqadda")

        tab("Salaad")
        shoot("salaad")
        app.swipeUp()
        shoot("salaad-hoose")
        let reminders = app.switches["prayer.reminders"]
        if app.reveal(reminders) {
            reminders.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
            app.reveal(app.buttons["prayer.test"])
            shoot("ogeysiisyada")
        }

        tab("Quraan")
        shoot("quraan-liiska")
        if open("surah.1") {
            shoot("akhriyaha-fatiha")
            app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            shoot("akhriyaha-menu")
            let memorize = app.buttons["reader.memorize"]
            if memorize.waitForExistence(timeout: 3) {
                memorize.tap()
                shoot("waan-xifdiyay")
                app.buttons["Hagaag"].tap()
            }
            leaveReader()
        }
        if open("surah.2") {
            shoot("akhriyaha-baqara")
            leaveReader()
        }
        shoot("quraan-sii-wad")
        if open("quran.listen") {
            shoot("dhageyso")
            app.buttons["quran.listen.close"].tap()
        }
        if open("quran.tab.juz") {
            shoot("quraan-juz")
            app.buttons["quran.tab.surah"].tap()
        }

        tab("Dua")
        shoot("dua")
        if open("dua.quran") {
            shoot("dua-quraan")
            if open("dua.q2_255") {
                shoot("duco")
                back()
            }
            back()
        }

        tab("Magacyada Alle")
        shoot("magacyada-alle")
        if open("names.playAll") {
            shoot("dhagayso-dhammaan")
            app.buttons["names.stop"].tap()
        }
        if open("names.start") {
            app.buttons["name.meaning"].tap()
            shoot("magac-kaarka")
            back()
        }

        XCUIDevice.shared.appearance = .dark
        tab("Hoyga")
        shoot("hoyga-mugdi")
        tab("Quraan")
        if open("surah.1") {
            shoot("akhriyaha-mugdi")
            leaveReader()
        }
        tab("Salaad")
        shoot("salaad-mugdi")
        tab("Dua")
        shoot("dua-mugdi")
        XCUIDevice.shared.appearance = .light

        // The same app in the other languages; Arabic runs from right to left.
        tab("Hoyga")
        for (code, name) in [("en", "ingiriisi"), ("fr", "faransiis"), ("ar", "carabi")] {
            guard open("drawer.open"), open("drawer.language") else { continue }
            app.buttons["language.\(code)"].tap()
            app.buttons["drawer.page.close"].tap()
            shoot("hoyga-\(name)")
        }
    }

    // MARK: - Helpers

    @MainActor
    private func tour(tile id: String, _ name: String) {
        guard open(id) else { return }
        shoot(name)
        back()
    }

    /// Opens a page of the side menu.
    @MainActor
    private func page(_ id: String, _ name: String) {
        guard open("drawer.open"), open("drawer.\(id)") else { return }
        shoot(name)
        app.buttons["drawer.page.close"].tap()
    }

    /// Scrolls until the button can be tapped, then taps it.
    @MainActor
    @discardableResult
    private func open(_ id: String) -> Bool {
        let button = app.buttons[id]
        guard button.waitForExistence(timeout: 5) else {
            XCTFail("Missing \(id)")
            return false
        }
        // Buttons inside the navigation bar need no scrolling.
        guard app.navigationBars.buttons[id].exists || app.reveal(button) else {
            XCTFail("Cannot reach \(id)")
            return false
        }
        button.tap()
        return true
    }

    @MainActor
    private func back() {
        let bar = app.navigationBars.firstMatch
        if bar.exists, bar.buttons.firstMatch.exists {
            bar.buttons.element(boundBy: 0).tap()
        }
    }

    @MainActor
    private func leaveReader() {
        // The reader hides its bars until the page is tapped.
        let dib = app.buttons["reader.back"]
        if !dib.exists { app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
        if dib.waitForExistence(timeout: 3) { dib.tap() }
    }

    @MainActor
    private func tab(_ name: String) {
        let button = app.tabBars.buttons[name]
        if button.waitForExistence(timeout: 5) { button.tap() }
    }

    /// Waits for animations to settle, then saves "NN-name.png" and attaches it to the result.
    @MainActor
    private func shoot(_ name: String) {
        sleep(1)
        index += 1
        let file = String(format: "%02d-%@", index, name)
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = file
        attachment.lifetime = .keepAlways
        add(attachment)
        if let outputDir {
            do {
                try shot.pngRepresentation.write(to: outputDir.appendingPathComponent("\(file).png"))
            } catch {
                XCTFail("Could not save \(file): \(error)")
            }
        }
    }
}
