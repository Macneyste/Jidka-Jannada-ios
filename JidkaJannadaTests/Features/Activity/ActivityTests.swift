import XCTest
@testable import JidkaJannada

final class UsageCalcTests: XCTestCase {
    private let today = CivilDate(year: 2026, month: 12, day: 20)

    func testDailyUsageParsesAndroidTimeKeys() {
        let daily = UsageCalc.dailyUsage(from: [
            "time_2026-12-20_quran": 120,
            "time_2026-12-20_app": 300,
            "time_2026-12-19_dua": 45,
            "time_2026-02-30_quran": 9,
            "time_2026-12-18_": 9,
            "time_2026-12-17_qibla": "60",
            "day_2026-12-20_subxaanallaah": 3,
        ])
        XCTAssertEqual(daily, [
            "2026-12-20": ["quran": 120, "app": 300],
            "2026-12-19": ["dua": 45],
        ])
    }

    func testSummaryPerAreaAndLastSevenDays() {
        let daily: [String: [String: Int]] = [
            "2026-12-20": ["quran": 120, "prayer": 30, "app": 999],
            "2026-12-19": ["quran": 60],
            "2026-12-14": ["names": 10],
            "2026-12-13": ["quran": 500],
        ]
        let summary = UsageCalc.summarize(daily, today: today)
        XCTAssertEqual(summary.areas.map(\.area), UsageArea.allCases)
        let quran = summary.areas.first { $0.area == .quran }
        XCTAssertEqual(quran?.today, 120)
        XCTAssertEqual(quran?.week, 180, "Day 8 is outside the week")
        XCTAssertEqual(summary.today, 150, "App time is not an area")
        XCTAssertEqual(summary.week, 220, "Quran 180, prayer 30 and names 10 from the seventh day")
        XCTAssertEqual(summary.last7.map(\.total), [10, 0, 0, 0, 0, 60, 150])
        XCTAssertEqual(summary.last7.last?.date, today)
    }

    func testWeekAppMinutes() {
        let daily: [String: [String: Int]] = [
            "2026-12-20": ["app": 600],
            "2026-12-15": ["app": 59],
            "2026-12-13": ["app": 6000],
        ]
        XCTAssertEqual(UsageCalc.weekAppMinutes(daily, today: today), 10)
    }

    func testDurationFormat() {
        XCTAssertEqual(UsageCalc.format(seconds: 0), "0 sek")
        XCTAssertEqual(UsageCalc.format(seconds: 59), "59 sek")
        XCTAssertEqual(UsageCalc.format(seconds: 61), "1 daq")
        XCTAssertEqual(UsageCalc.format(seconds: 3725), "1 saac 2 daq")
    }
}

@MainActor
final class UsageTrackerTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!
    private var clock: TimeInterval = 1000
    private let noon: Date = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 12))!
    }()

    override func setUp() async throws {
        suiteName = "UsageTrackerTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        clock = 1000
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeTracker() -> (UsageStore, UsageTracker) {
        let store = UsageStore(defaults: defaults, now: { [noon] in noon })
        let tracker = UsageTracker(store: store, uptime: { [unowned self] in clock })
        return (store, tracker)
    }

    private func seconds(_ store: UsageStore, _ name: String) -> Int {
        store.daily().values.reduce(0) { $0 + ($1[name] ?? 0) }
    }

    func testNothingIsCountedWhileInactive() {
        let (store, tracker) = makeTracker()
        tracker.enter(.quran)
        clock += 30
        tracker.flush()
        XCTAssertEqual(store.daily(), [:])
    }

    func testAreaAndAppTimeKeepTheRemainder() {
        let (store, tracker) = makeTracker()
        tracker.setActive(true)
        tracker.enter(.quran)
        clock += 30.6
        tracker.flush()
        XCTAssertEqual(seconds(store, "quran"), 30)
        XCTAssertEqual(seconds(store, UsageCalc.appTime), 30)
        clock += 0.5
        tracker.flush()
        XCTAssertEqual(seconds(store, "quran"), 31, "The 0.6 s left over is not lost")
        XCTAssertEqual(store.revision, 4)
    }

    func testSwitchingAreasAndLateDisappear() {
        let (store, tracker) = makeTracker()
        tracker.setActive(true)
        tracker.enter(.prayer)
        clock += 5
        // The new tab can appear before the old one disappears.
        tracker.enter(.qibla)
        tracker.leave(.prayer)
        clock += 7
        tracker.leave(.qibla)
        clock += 100
        tracker.flush()
        XCTAssertEqual(seconds(store, "prayer"), 5)
        XCTAssertEqual(seconds(store, "qibla"), 7)
        XCTAssertEqual(seconds(store, UsageCalc.appTime), 112, "App time counts screens without an area too")
    }

    func testGoingToTheBackgroundStopsCounting() {
        let (store, tracker) = makeTracker()
        tracker.setActive(true)
        tracker.enter(.names)
        clock += 4
        tracker.setActive(false)
        clock += 600
        tracker.flush()
        XCTAssertEqual(seconds(store, "names"), 4)
        tracker.setActive(true)
        clock += 3
        tracker.flush()
        XCTAssertEqual(seconds(store, "names"), 7, "The open area resumes when the app is active again")
    }

    func testAreaTimeUsesTheLocalDateAndAppTimeTheMogadishuDate() {
        let (store, tracker) = makeTracker()
        tracker.setActive(true)
        tracker.enter(.dua)
        clock += 10
        tracker.flush()
        let daily = store.daily()
        XCTAssertEqual(daily[StatsCalc.dateKey(CivilDate(noon, in: .current))]?["dua"], 10)
        XCTAssertEqual(daily[StatsCalc.dateKey(CivilDate(noon, in: UsageCalc.journeyZone))]?[UsageCalc.appTime], 10)
    }
}
