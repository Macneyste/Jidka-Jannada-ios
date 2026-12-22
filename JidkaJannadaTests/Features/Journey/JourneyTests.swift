import XCTest
@testable import JidkaJannada

final class JourneyCalcTests: XCTestCase {
    private func mogadishu(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = JourneyCalc.zone
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    func testProgressPerTaskIsCappedAtTheTarget() {
        var day = DayData()
        XCTAssertEqual(DailyTask.allCases.map { JourneyCalc.progress($0, day) }, Array(repeating: 0, count: 9))

        day.checkedIn = true
        day.appSeconds = 25 * 60
        day.flags = [JourneyKeys.shareAyah, JourneyKeys.bookmark, JourneyKeys.theme, JourneyKeys.favorite]
        day.memorized = ["1:1", "1:2"]
        day.duasSeen = Set((1...7).map { "d\($0)" })
        day.tasbeehCount = 40
        XCTAssertEqual(JourneyCalc.progress(.checkIn, day), 1)
        XCTAssertEqual(JourneyCalc.progress(.tenMinutes, day), 10)
        XCTAssertEqual(JourneyCalc.progress(.shareAyah, day), 1)
        XCTAssertEqual(JourneyCalc.progress(.shareAchievement, day), 0)
        XCTAssertEqual(JourneyCalc.progress(.memorize, day), 2)
        XCTAssertEqual(JourneyCalc.progress(.bookmark, day), 1)
        XCTAssertEqual(JourneyCalc.progress(.tasbeeh, day), 1)
        XCTAssertEqual(JourneyCalc.progress(.theme, day), 1)
        XCTAssertEqual(JourneyCalc.progress(.duas, day), 6, "5 duas seen at most, plus one favourite")

        day.flags = []
        XCTAssertEqual(JourneyCalc.progress(.duas, day), 5)
    }

    func testTargetsMatchAndroid() {
        XCTAssertEqual(DailyTask.allCases.map(\.target), [1, 10, 1, 1, 3, 1, 1, 1, 6])
    }

    func testStripWindowShowsTenBoxesAroundTheStreak() {
        XCTAssertEqual(JourneyCalc.stripWindow(streak: 0), 1...10)
        XCTAssertEqual(JourneyCalc.stripWindow(streak: 1), 1...10)
        XCTAssertEqual(JourneyCalc.stripWindow(streak: 10), 1...10)
        XCTAssertEqual(JourneyCalc.stripWindow(streak: 11), 11...20)
        XCTAssertEqual(JourneyCalc.stripWindow(streak: 100), 91...100)
    }

    func testMinutesUntilMidnightUseMogadishuTime() {
        XCTAssertEqual(JourneyCalc.minutesUntilMidnight(mogadishu(20, 23, 30)), 30)
        XCTAssertEqual(JourneyCalc.minutesUntilMidnight(mogadishu(20, 0, 0)), 24 * 60)
        XCTAssertEqual(JourneyCalc.todayKey(mogadishu(20, 23, 59)), "2026-12-20")
    }

    func testCheckInStreak() {
        let today = CivilDate(year: 2026, month: 12, day: 20)
        let streak = JourneyCalc.streak(["2026-12-19", "2026-12-18", "2026-12-10", "2026-12-11", "2026-12-12", "2026-12-13"], today: today)
        XCTAssertEqual(streak.streak, 2, "Not checked in today yet: the streak still counts from yesterday")
        XCTAssertEqual(streak.bestStreak, 4)
        XCTAssertEqual(JourneyCalc.streak(["2026-12-17"], today: today).streak, 0, "A missed day resets the streak")
    }

    func testShareText() {
        XCTAssertEqual(JourneyCalc.shareText(days: 7),
                       "Alxamdulillaah, 7 maalmood oo isku xiga ayaan ku jiray Safarka Maalinlaha ah ee Jidka Jannada.")
    }
}

@MainActor
final class JourneyStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!
    private var now = Date()

    override func setUp() async throws {
        suiteName = "JourneyStoreTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = JourneyCalc.zone
        now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 10))!
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeStore() -> JourneyStore {
        JourneyStore(defaults: defaults, now: { [unowned self] in now })
    }

    func testCheckInOncePerDayAndPersist() {
        let store = makeStore()
        XCTAssertFalse(store.checkedInToday)
        store.checkIn()
        store.checkIn()
        XCTAssertTrue(store.checkedInToday)
        XCTAssertEqual(defaults.stringArray(forKey: "checkin_days"), ["2026-12-20"])
        XCTAssertEqual(store.streak().streak, 1)

        now.addTimeInterval(24 * 3600)
        let reloaded = makeStore()
        XCTAssertFalse(reloaded.checkedInToday, "A new day starts at midnight in Mogadishu")
        reloaded.checkIn()
        XCTAssertEqual(reloaded.streak().streak, 2)
    }

    func testDayDataCombinesFlagsUsageAndTasbeeh() {
        let store = makeStore()
        store.mark(JourneyKeys.bookmark)
        store.mark(JourneyKeys.bookmark)
        JourneyLog.add("q2_255", to: JourneyKeys.duas, in: defaults, now: now)
        defaults.set(660, forKey: "time_2026-12-20_app")
        defaults.set(5, forKey: "day_2026-12-20_subxaanallaah")
        defaults.set(9, forKey: "day_2026-12-19_subxaanallaah")
        store.toggleMemorized(VerseRef(surah: 2, verse: 255))

        let day = store.dayData()
        XCTAssertEqual(day.flags, [JourneyKeys.bookmark])
        XCTAssertEqual(day.duasSeen, ["q2_255"])
        XCTAssertEqual(day.appSeconds, 660)
        XCTAssertEqual(day.tasbeehCount, 5)
        XCTAssertEqual(day.memorized, ["2:255"])
        XCTAssertEqual(defaults.stringArray(forKey: "journey_2026-12-20_flags"), ["bookmark"])

        let progress = Dictionary(uniqueKeysWithValues: store.tasks().map { ($0.task, $0.progress) })
        XCTAssertEqual(progress[.tenMinutes], 10)
        XCTAssertEqual(progress[.bookmark], 1)
        XCTAssertEqual(progress[.tasbeeh], 1)
        XCTAssertEqual(progress[.memorize], 1)
        XCTAssertEqual(progress[.duas], 1)
    }

    func testMemorizedVersesToggleAndResetTheNextDay() {
        let store = makeStore()
        let ref = VerseRef(surah: 1, verse: 2)
        store.toggleMemorized(ref)
        XCTAssertEqual(store.memorizedToday, ["1:2"])
        store.toggleMemorized(ref)
        XCTAssertEqual(store.memorizedToday, [])
        store.toggleMemorized(ref)
        now.addTimeInterval(24 * 3600)
        XCTAssertEqual(store.memorizedToday, [], "Tasks start again every day")
    }

    func testReaderRecordsBookmarkThemeAndShareTasks() {
        let reading = ReadingStore(defaults: defaults, now: { [unowned self] in now })
        let ref = VerseRef(surah: 2, verse: 255)
        reading.toggleBookmark(ref)
        reading.toggleBookmark(ref)
        XCTAssertEqual(makeStore().dayData().flags, [JourneyKeys.bookmark], "Clearing keeps the task done")

        reading.toggleReaderDark()
        reading.recordShare()
        let progress = Dictionary(uniqueKeysWithValues: makeStore().tasks().map { ($0.task, $0.done) })
        XCTAssertEqual(progress[.bookmark], true)
        XCTAssertEqual(progress[.theme], true)
        XCTAssertEqual(progress[.shareAyah], true)
        XCTAssertEqual(progress[.shareAchievement], false)
    }

    func testClearingABookmarkDoesNotCountAsSaving() {
        defaults.set("36:1", forKey: "quran_bookmark")
        let reading = ReadingStore(defaults: defaults, now: { [unowned self] in now })
        reading.toggleBookmark(VerseRef(surah: 36, verse: 1))
        XCTAssertNil(reading.bookmark)
        XCTAssertEqual(makeStore().dayData().flags, [])
    }

    func testDuaStoreRecordsReadDuasAndNewFavourites() {
        let duas = DuaStore(defaults: defaults, now: { [unowned self] in now })
        for id in ["a", "b", "a", "c", "d", "e", "f"] { duas.markRecent(id) }
        duas.toggleFavorite("a")
        duas.toggleFavorite("a")

        let store = makeStore()
        XCTAssertEqual(store.dayData().duasSeen, ["a", "b", "c", "d", "e", "f"])
        XCTAssertEqual(store.dayData().flags, [JourneyKeys.favorite])
        let duaTask = store.tasks().first { $0.task == .duas }
        XCTAssertEqual(duaTask?.progress, 6, "Five read duas plus one favourite")
        XCTAssertEqual(duaTask?.done, true)
    }

    func testRemovingAFavouriteDoesNotCount() {
        defaults.set(["a"], forKey: "dua_favorites")
        let duas = DuaStore(defaults: defaults, now: { [unowned self] in now })
        duas.toggleFavorite("a")
        XCTAssertEqual(makeStore().dayData().flags, [])
    }
}
