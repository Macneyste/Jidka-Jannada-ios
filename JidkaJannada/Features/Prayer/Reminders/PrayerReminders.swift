import Foundation
import Observation
import UIKit
import UserNotifications

/// Reminder preferences (Android keys) and scheduling with UNUserNotificationCenter.
/// Permission is asked only when the user turns reminders on.
@MainActor
@Observable
final class PrayerReminders {
    enum Authorization: Equatable {
        case unknown, allowed, denied
    }

    private enum Key {
        static let enabled = "notif_enabled"
        static let offset = "reminder_offset"
        static let mode = "notif_mode"
        static func prayer(_ prayer: Prayer) -> String { "prayer_notify_\(prayer.rawValue)" }
    }

    /// Days of prayer times considered when planning.
    static let planningDays = 7
    /// Not a prayer id, so rescheduling never removes a running test.
    static let testID = "test.reminder"
    static let testDelay: TimeInterval = 5

    private let defaults: UserDefaults
    private let center: UNUserNotificationCenter?
    /// The notification center keeps only a weak reference to its delegate.
    private let foreground = ForegroundNotifications()

    private(set) var isEnabled: Bool
    private(set) var earlyMinutes: Int
    private(set) var mode: NotifyMode
    private(set) var enabledPrayers: Set<Prayer>
    private(set) var authorization: Authorization = .unknown
    private(set) var scheduledCount = 0

    /// Pass `center: nil` in tests to skip the system notification center.
    init(defaults: UserDefaults = .standard, center: UNUserNotificationCenter? = .current()) {
        self.defaults = defaults
        self.center = center
        isEnabled = defaults.bool(forKey: Key.enabled)
        let offset = defaults.integer(forKey: Key.offset)
        earlyMinutes = ReminderPlan.earlyOptions.contains(offset) ? offset : 0
        // Android starts with the adhan; iOS starts with the sound because no adhan recording is bundled yet.
        mode = NotifyMode(rawValue: defaults.string(forKey: Key.mode) ?? "") ?? .sound
        enabledPrayers = Set(Prayer.allCases.filter { defaults.object(forKey: Key.prayer($0)) as? Bool ?? true })
        center?.delegate = foreground
    }

    /// Sunrise has no switch and is always reminded, as on Android.
    func isOn(_ prayer: Prayer) -> Bool { prayer == .sunrise || enabledPrayers.contains(prayer) }

    /// Turning on asks for permission; if it is refused the switch stays off.
    func setEnabled(_ on: Bool, settings: PrayerSettings) async {
        if on {
            let granted = await requestAuthorization()
            isEnabled = granted
        } else {
            isEnabled = false
        }
        defaults.set(isEnabled, forKey: Key.enabled)
        await reschedule(settings: settings)
    }

    func setPrayer(_ prayer: Prayer, on: Bool, settings: PrayerSettings) async {
        guard prayer.isSalah else { return }
        if on { enabledPrayers.insert(prayer) } else { enabledPrayers.remove(prayer) }
        defaults.set(on, forKey: Key.prayer(prayer))
        await reschedule(settings: settings)
    }

    func setEarlyMinutes(_ minutes: Int, settings: PrayerSettings) async {
        earlyMinutes = ReminderPlan.earlyOptions.contains(minutes) ? minutes : 0
        defaults.set(earlyMinutes, forKey: Key.offset)
        await reschedule(settings: settings)
    }

    func setMode(_ new: NotifyMode, settings: PrayerSettings) async {
        mode = new
        defaults.set(new.rawValue, forKey: Key.mode)
        await reschedule(settings: settings)
    }

    /// "Tijaabi hadda": the next prayer's reminder in five seconds, with the chosen mode.
    func sendTest(settings: PrayerSettings, now: Date = Date()) async {
        guard let center, let request = testRequest(settings: settings, now: now) else { return }
        try? await center.add(request)
    }

    func testRequest(settings: PrayerSettings, now: Date) -> UNNotificationRequest? {
        guard let next = settings.upcoming(now: now), let minute = next.entry.minuteOfDay else { return nil }
        return UNNotificationRequest(
            identifier: Self.testID,
            content: makeContent(title: ReminderPlan.nowTitle(for: next.entry.prayer), minute: minute, settings: settings),
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: Self.testDelay, repeats: false)
        )
    }

    private func makeContent(title: String, minute: Int, settings: PrayerSettings) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = "\(settings.city.nameSomali) · \(PrayerMath.format(minute))"
        content.sound = mode.notificationSound
        return content
    }

    func refreshAuthorization() async {
        guard let center else { return }
        let status = await center.notificationSettings().authorizationStatus
        switch status {
        case .authorized, .provisional, .ephemeral: authorization = .allowed
        case .denied: authorization = .denied
        default: authorization = .unknown
        }
    }

    /// The reminders that would be scheduled now.
    func plan(settings: PrayerSettings, now: Date = Date()) -> [PlannedReminder] {
        guard isEnabled else { return [] }
        let today = CivilDate(now, in: settings.zone)
        let days = (0..<Self.planningDays).map { offset -> (date: CivilDate, times: [Prayer: Int]) in
            let date = today.adding(days: offset)
            return (date, settings.times(on: date))
        }
        return ReminderPlan.plan(days: days, enabled: enabledPrayers, earlyMinutes: earlyMinutes, now: now, zone: settings.zone)
    }

    /// Replaces all pending prayer reminders. Called on changes and when the app becomes active.
    func reschedule(settings: PrayerSettings) async {
        let planned = plan(settings: settings)
        scheduledCount = planned.count
        guard let center else { return }
        let pending = await center.pendingNotificationRequests()
        center.removePendingNotificationRequests(withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(ReminderPlan.idPrefix) })
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = settings.zone
        for reminder in planned {
            let content = makeContent(
                title: ReminderPlan.title(for: reminder),
                minute: minuteOfDay(reminder.prayerDate, calendar: calendar),
                settings: settings
            )
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.fireDate)
            var components = DateComponents(calendar: calendar, timeZone: settings.zone)
            components.year = parts.year
            components.month = parts.month
            components.day = parts.day
            components.hour = parts.hour
            components.minute = parts.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger))
        }
    }

    private func requestAuthorization() async -> Bool {
        guard let center else { return true }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        await refreshAuthorization()
        return granted
    }

    private func minuteOfDay(_ date: Date, calendar: Calendar) -> Int {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }
}
