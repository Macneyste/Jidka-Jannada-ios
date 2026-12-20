import XCTest
@testable import JidkaJannada

final class HistoryStatsTests: XCTestCase {
    private let today = CivilDate(year: 2026, month: 12, day: 20)

    func testDailyTotalsParseAndroidKeys() {
        let totals = StatsCalc.dailyTotals(from: [
            "day_2026-12-20_allaahu_akbar": 5,
            "day_2026-12-20_subxaanallaah": 3,
            "day_2026-12-19_alxamdulillaah": 2,
            "day_bad_x": 1,
            "day_2026-13-01_x": 1,
            "day_2026-02-30_x": 1,
            "day_2026-12-18_": 4,
            "day_2026-12-17_subxaanallaah": "7",
            "count_subxaanallaah": 33,
        ])
        XCTAssertEqual(totals, [
            "2026-12-20": ["allaahu_akbar": 5, "subxaanallaah": 3],
            "2026-12-19": ["alxamdulillaah": 2],
        ])
    }

    func testSummaryTotalsStreakAndLastSevenDays() {
        let daily: [String: [String: Int]] = [
            "2026-12-20": ["subxaanallaah": 10, "alxamdulillaah": 5],
            "2026-12-19": ["subxaanallaah": 3],
            "2026-12-18": ["allaahu_akbar": 1],
            "2026-12-14": ["subxaanallaah": 100],
            "2026-12-10": ["subxaanallaah": 2],
        ]
        let summary = StatsCalc.summarize(daily, today: today)
        XCTAssertEqual(summary.today, 15)
        XCTAssertEqual(summary.week, 15 + 3 + 1 + 100)
        XCTAssertEqual(summary.streak, 3)
        XCTAssertEqual(summary.last7.map(\.date), (0...6).reversed().map { today.adding(days: -$0) })
        XCTAssertEqual(summary.last7.map(\.total), [100, 0, 0, 0, 1, 3, 15])
        XCTAssertEqual(summary.perDhikr, ["subxaanallaah": 115, "alxamdulillaah": 5, "allaahu_akbar": 1])
        XCTAssertEqual(summary.bestStreak, 3)
    }

    func testStreakStartsYesterdayWhenTodayIsEmptyAndBestStreakRemembersThePast() {
        var daily: [String: [String: Int]] = ["2026-12-19": ["subxaanallaah": 1], "2026-12-18": ["subxaanallaah": 1]]
        for day in 1...8 {
            daily[StatsCalc.dateKey(CivilDate(year: 2026, month: 11, day: day))] = ["alxamdulillaah": 1]
        }
        daily["2026-12-17"] = ["subxaanallaah": 0]
        let summary = StatsCalc.summarize(daily, today: today)
        XCTAssertEqual(summary.today, 0)
        XCTAssertEqual(summary.streak, 2)
        XCTAssertEqual(summary.bestStreak, 8)
    }

    func testStreakCrossesMonthAndYearBoundaries() {
        let daily: [String: [String: Int]] = ["2027-01-01": ["a": 1], "2026-12-31": ["a": 1], "2026-12-30": ["a": 1]]
        let summary = StatsCalc.summarize(daily, today: CivilDate(year: 2027, month: 1, day: 1))
        XCTAssertEqual(summary.streak, 3)
        XCTAssertEqual(summary.bestStreak, 3)
    }

    func testChallenges() {
        XCTAssertEqual(Challenges.next(bestStreak: 0), 3)
        XCTAssertEqual(Challenges.next(bestStreak: 7), 14)
        XCTAssertNil(Challenges.next(bestStreak: 100))
        XCTAssertEqual(Challenges.achieved(bestStreak: 14), [3, 7, 14])
    }

    @MainActor
    func testTasbeehStoreBuildsHistoryFromItsDailyCounters() {
        let suite = "HistoryStatsTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        // TasbeehStore writes its daily keys in the device zone.
        let zone = TimeZone.current
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        var clock = calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 12))!
        let store = TasbeehStore(defaults: defaults, now: { clock })
        XCTAssertEqual(store.historySummary(zone: zone).perDhikr, [:])

        for _ in 0..<4 {
            store.tap()
            clock.addTimeInterval(1)
        }
        defaults.set(6, forKey: "day_2026-12-19_alxamdulillaah")
        let summary = store.historySummary(zone: zone)
        XCTAssertEqual(summary.today, 4)
        XCTAssertEqual(summary.week, 10)
        XCTAssertEqual(summary.streak, 2)
        XCTAssertEqual(summary.perDhikr["alxamdulillaah"], 6)
    }
}
