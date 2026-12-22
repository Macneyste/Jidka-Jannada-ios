import XCTest
@testable import JidkaJannada

/// Ports of the Android PrayerTimesCalcTest, CalcMethodTest, PrayerCountdownTest and HijriTest.
final class PrayerTimesTests: XCTestCase {
    private func hm(_ hour: Int, _ minute: Int) -> Int { hour * 60 + minute }

    func testMogadishuMarchTimesAreInPlausibleRanges() {
        let times = PrayerTimesCalc.compute(date: CivilDate(year: 2025, month: 3, day: 10), city: Cities.byID("muqdisho"))
        XCTAssertTrue((hm(4, 50)...hm(5, 20)).contains(times[.subax]!), "fajr \(times[.subax]!)")
        XCTAssertTrue((hm(12, 5)...hm(12, 15)).contains(times[.duhur]!), "dhuhr \(times[.duhur]!)")
        XCTAssertTrue((hm(15, 15)...hm(15, 40)).contains(times[.casar]!), "asr \(times[.casar]!)")
        XCTAssertTrue((hm(18, 10)...hm(18, 30)).contains(times[.maghrib]!), "maghrib \(times[.maghrib]!)")
        XCTAssertTrue((hm(19, 15)...hm(19, 35)).contains(times[.cishe]!), "isha \(times[.cishe]!)")
    }

    func testTimesAreOrderedThroughTheDay() {
        for city in Cities.all {
            for date in [CivilDate(year: 2025, month: 1, day: 5), CivilDate(year: 2025, month: 6, day: 21)] {
                let times = PrayerTimesCalc.compute(date: date, city: city)
                let sequence = [Prayer.subax, .sunrise, .duhur, .casar, .maghrib, .cishe].map { times[$0]! }
                XCTAssertEqual(sequence, sequence.sorted(), "\(city.id) \(date)")
            }
        }
    }

    func testHargeysaDhuhrIsLaterThanBoosaasoByLongitude() {
        let date = CivilDate(year: 2025, month: 3, day: 10)
        let hargeysa = PrayerTimesCalc.compute(date: date, city: Cities.byID("hargeysa"))[.duhur]!
        let boosaaso = PrayerTimesCalc.compute(date: date, city: Cities.byID("boosaaso"))[.duhur]!
        XCTAssertGreaterThan(hargeysa, boosaaso)
    }

    func testUnknownCityFallsBackToMogadishu() {
        XCTAssertEqual(Cities.byID("x").id, "muqdisho")
        XCTAssertEqual(Cities.byID(nil).id, "muqdisho")
        XCTAssertEqual(PrayerTimesCalc.zone(for: Cities.defaultCity).identifier, "Africa/Mogadishu")
    }

    func testSmallerAngleMeansLaterFajrAndEarlierIsha() {
        let saumur = City(id: "custom", nameSomali: "Saumur", latitude: 47.26, longitude: -0.08)
        let date = CivilDate(year: 2026, month: 11, day: 30)
        let mwl = PrayerTimesCalc.compute(date: date, city: saumur, utcOffsetHours: 1, method: .mwl)
        let france = PrayerTimesCalc.compute(date: date, city: saumur, utcOffsetHours: 1, method: .fr12)
        XCTAssertGreaterThan(france[.subax]!, mwl[.subax]!)
        XCTAssertLessThan(france[.cishe]!, mwl[.cishe]!)
        XCTAssertEqual(france[.duhur], mwl[.duhur])
        XCTAssertEqual(PrayerTimesCalc.compute(date: date, city: saumur, utcOffsetHours: 1), mwl)
    }

    func testMethodKeysDefaultToMWL() {
        XCTAssertEqual(CalcMethod.byKey(nil), .mwl)
        XCTAssertEqual(CalcMethod.byKey("nope"), .mwl)
        XCTAssertEqual(CalcMethod.byKey("egypt"), .egypt)
    }

    func testOffsetFollowsDaylightSavingForTravel() {
        let paris = TimeZone(identifier: "Europe/Paris")!
        XCTAssertEqual(PrayerTimesCalc.utcOffsetHours(paris, on: CivilDate(year: 2026, month: 1, day: 15)), 1)
        XCTAssertEqual(PrayerTimesCalc.utcOffsetHours(paris, on: CivilDate(year: 2026, month: 7, day: 15)), 2)
        XCTAssertEqual(PrayerTimesCalc.utcOffsetHours(TimeZone(identifier: "Africa/Mogadishu")!, on: CivilDate(year: 2026, month: 7, day: 15)), 3)
    }

    // MARK: - Countdown

    private let paris = TimeZone(identifier: "Europe/Paris")!
    private let entries = [
        PrayerEntry(prayer: .subax, minuteOfDay: 7 * 60),
        PrayerEntry(prayer: .sunrise, minuteOfDay: 8 * 60),
        PrayerEntry(prayer: .duhur, minuteOfDay: 13 * 60),
        PrayerEntry(prayer: .cishe, minuteOfDay: 18 * 60 + 30),
    ]

    private func moment(_ hour: Int, _ minute: Int, _ second: Int = 0) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = paris
        return calendar.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: hour, minute: minute, second: second))!
    }

    func testCountdownSwitchesAtPrayerAndSkipsSunrise() {
        let before = PrayerMath.upcoming(now: moment(6, 59, 59), zone: paris, today: entries, tomorrow: entries)!
        XCTAssertEqual(before.entry.prayer, .subax)
        XCTAssertEqual(PrayerMath.formatCountdown(before.seconds), "00:00:01")
        let after = PrayerMath.upcoming(now: moment(7, 0), zone: paris, today: entries, tomorrow: entries)!
        XCTAssertEqual(after.entry.prayer, .duhur)
    }

    func testAfterIshaUsesNextDayFajr() {
        let next = PrayerMath.upcoming(now: moment(19, 0), zone: paris, today: entries, tomorrow: entries)!
        XCTAssertEqual(next.entry.prayer, .subax)
        XCTAssertEqual(next.date, CivilDate(year: 2026, month: 11, day: 30))
        XCTAssertEqual(PrayerMath.formatCountdown(next.seconds), "12:00:00")
    }

    func testCurrentPrayerIsLatestPassedOrWrapsToLast() {
        let list = [PrayerEntry(prayer: .subax, minuteOfDay: 300), PrayerEntry(prayer: .duhur, minuteOfDay: 720), PrayerEntry(prayer: .casar, minuteOfDay: nil)]
        XCTAssertEqual(PrayerMath.current(list, nowMinute: 800)?.prayer, .duhur)
        XCTAssertEqual(PrayerMath.current(list, nowMinute: 100)?.prayer, .duhur)
        XCTAssertNil(PrayerMath.current([PrayerEntry(prayer: .casar, minuteOfDay: nil)], nowMinute: 100))
    }

    func testFormatting() {
        XCTAssertEqual(PrayerMath.format(5 * 60 + 7), "05:07")
        XCTAssertEqual(PrayerMath.formatCountdown(3 * 3600 + 61), "03:01:01")
    }

    // MARK: - Dates

    func testCivilDateRoundTrip() {
        XCTAssertEqual(CivilDate(year: 1970, month: 1, day: 1).epochDay, 0)
        XCTAssertEqual(CivilDate(year: 2025, month: 3, day: 10).epochDay, 20157)
        XCTAssertEqual(CivilDate(epochDay: 20157), CivilDate(year: 2025, month: 3, day: 10))
        XCTAssertEqual(CivilDate(year: 2024, month: 2, day: 28).adding(days: 1), CivilDate(year: 2024, month: 2, day: 29))
        XCTAssertEqual(CivilDate(year: 2026, month: 12, day: 31).adding(days: 1), CivilDate(year: 2027, month: 1, day: 1))
    }

    func testHijriKnownDate() {
        // 1 Muharram 1446 = 2024-07-07 (Umm al-Qura), as in the Android test.
        let utc = TimeZone(identifier: "UTC")!
        let date = CivilDate(year: 2024, month: 7, day: 7).date(atMinute: 12 * 60, in: utc)!
        let hijri = HijriDate.of(date, in: utc)
        XCTAssertEqual(hijri, HijriDate(year: 1446, month: 1, day: 1))
        XCTAssertEqual(hijri.formatted, "1 Muxarram 1446 H")
    }
}
