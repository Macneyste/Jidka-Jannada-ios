import UserNotifications
import XCTest
@testable import JidkaJannada

final class ReminderPlanTests: XCTestCase {
    private let zone = TimeZone(identifier: "Africa/Mogadishu")!
    private let day = CivilDate(year: 2026, month: 12, day: 20)
    private let times: [Prayer: Int] = [.subax: 300, .sunrise: 360, .duhur: 720, .casar: 930, .maghrib: 1080, .cishe: 1150]

    private func at(_ minute: Int, _ date: CivilDate? = nil) -> Date {
        (date ?? day).date(atMinute: minute, in: zone)!
    }

    func testSkipsPastTimesAndAddsEarlyReminders() {
        let plan = ReminderPlan.plan(days: [(day, times)], enabled: Set(Prayer.allCases), earlyMinutes: 10, now: at(700), zone: zone)
        XCTAssertEqual(plan.map(\.id), [
            "prayer.2026-12-20.duhur.10", "prayer.2026-12-20.duhur.0",
            "prayer.2026-12-20.casar.10", "prayer.2026-12-20.casar.0",
            "prayer.2026-12-20.maghrib.10", "prayer.2026-12-20.maghrib.0",
            "prayer.2026-12-20.cishe.10", "prayer.2026-12-20.cishe.0",
        ])
        XCTAssertEqual(plan.first?.fireDate, at(710))
        XCTAssertEqual(plan.first?.prayerDate, at(720))
    }

    func testSunriseIsAlwaysRemindedAndDisabledPrayersAreSkipped() {
        let plan = ReminderPlan.plan(days: [(day, times)], enabled: [.casar], earlyMinutes: 5, now: at(0), zone: zone)
        XCTAssertEqual(plan.map(\.id), [
            "prayer.2026-12-20.sunrise.5", "prayer.2026-12-20.sunrise.0",
            "prayer.2026-12-20.casar.5", "prayer.2026-12-20.casar.0",
        ])
    }

    func testPlanIsCappedForTheIOSPendingLimit() {
        let days = (0..<7).map { (date: day.adding(days: $0), times: times) }
        let plan = ReminderPlan.plan(days: days, enabled: Set(Prayer.allCases), earlyMinutes: 15, now: at(0), zone: zone)
        XCTAssertEqual(plan.count, ReminderPlan.maximumPending)
        XCTAssertEqual(plan.map(\.fireDate), plan.map(\.fireDate).sorted())
        XCTAssertEqual(Set(plan.map(\.id)).count, plan.count)
    }

    func testTitles() {
        let now = PlannedReminder(id: "a", prayer: .duhur, fireDate: at(720), prayerDate: at(720), earlyMinutes: 0)
        let early = PlannedReminder(id: "b", prayer: .casar, fireDate: at(920), prayerDate: at(930), earlyMinutes: 10)
        let sunrise = PlannedReminder(id: "c", prayer: .sunrise, fireDate: at(360), prayerDate: at(360), earlyMinutes: 0)
        let earlySunrise = PlannedReminder(id: "d", prayer: .sunrise, fireDate: at(355), prayerDate: at(360), earlyMinutes: 5)
        XCTAssertEqual(ReminderPlan.title(for: now), "Waa waqtiga Duhur")
        XCTAssertEqual(ReminderPlan.title(for: early), "Casar: 10 daqiiqo ayaa ka hadhay")
        XCTAssertEqual(ReminderPlan.title(for: sunrise), "Qorraxdii way soo baxday")
        XCTAssertEqual(ReminderPlan.title(for: earlySunrise), "Qorrax soo bax: 5 daqiiqo ayaa ka hadhay")
    }
}

@MainActor
final class PrayerRemindersTests: XCTestCase {
    func testPreferencesPersistAndPlanFollowsThem() async {
        let suite = "PrayerRemindersTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PrayerSettings(defaults: defaults)

        let reminders = PrayerReminders(defaults: defaults, center: nil)
        XCTAssertFalse(reminders.isEnabled)
        XCTAssertTrue(reminders.plan(settings: settings).isEmpty, "Nothing is planned while reminders are off")

        await reminders.setEnabled(true, settings: settings)
        await reminders.setPrayer(.subax, on: false, settings: settings)
        await reminders.setEarlyMinutes(7, settings: settings)
        XCTAssertEqual(reminders.earlyMinutes, 0, "Only 0, 5, 10 or 15 are allowed")
        await reminders.setEarlyMinutes(5, settings: settings)

        let reloaded = PrayerReminders(defaults: defaults, center: nil)
        XCTAssertTrue(reloaded.isEnabled)
        XCTAssertFalse(reloaded.isOn(.subax))
        XCTAssertTrue(reloaded.isOn(.duhur))
        await reloaded.setPrayer(.sunrise, on: false, settings: settings)
        XCTAssertTrue(reloaded.isOn(.sunrise), "Sunrise has no switch")
        XCTAssertEqual(reloaded.earlyMinutes, 5)
        let plan = reloaded.plan(settings: settings)
        XCTAssertFalse(plan.isEmpty)
        XCTAssertFalse(plan.contains { $0.prayer == .subax })
        XCTAssertLessThanOrEqual(plan.count, ReminderPlan.maximumPending)
    }

    func testModeStartsWithSoundPersistsAndIgnoresUnknownValues() async {
        let suite = "PrayerRemindersTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PrayerSettings(defaults: defaults)

        let reminders = PrayerReminders(defaults: defaults, center: nil)
        XCTAssertEqual(reminders.mode, .sound)
        await reminders.setMode(.vibrate, settings: settings)
        XCTAssertEqual(defaults.string(forKey: "notif_mode"), "vibrate")
        XCTAssertEqual(PrayerReminders(defaults: defaults, center: nil).mode, .vibrate)
        defaults.set("drums", forKey: "notif_mode")
        XCTAssertEqual(PrayerReminders(defaults: defaults, center: nil).mode, .sound)
    }

    func testOnlySilentModeHasNoSoundAndTheSilentFileIsBundled() {
        XCTAssertNil(NotifyMode.silent.notificationSound)
        for mode in [NotifyMode.sound, .adhan, .vibrate] {
            XCTAssertNotNil(mode.notificationSound, mode.rawValue)
        }
        XCTAssertNotNil(Bundle.main.url(forResource: "silence", withExtension: "wav"))
    }

    func testTestReminderNamesTheNextPrayerAndFiresInFiveSeconds() throws {
        let suite = "PrayerRemindersTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PrayerSettings(defaults: defaults)
        let noon = try XCTUnwrap(CivilDate(year: 2026, month: 12, day: 21).date(atMinute: 13 * 60, in: settings.zone))

        let request = try XCTUnwrap(PrayerReminders(defaults: defaults, center: nil).testRequest(settings: settings, now: noon))
        XCTAssertEqual(request.content.title, "Waa waqtiga Casar")
        XCTAssertTrue(request.content.body.hasPrefix("Muqdisho · "), request.content.body)
        XCTAssertEqual((request.trigger as? UNTimeIntervalNotificationTrigger)?.timeInterval, 5)
        XCTAssertFalse(request.identifier.hasPrefix(ReminderPlan.idPrefix))
    }
}
