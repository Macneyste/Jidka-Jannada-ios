import Foundation

/// One local notification to schedule.
struct PlannedReminder: Equatable, Sendable {
    let id: String
    let prayer: Prayer
    let fireDate: Date
    let prayerDate: Date
    /// 0 = at the prayer time; > 0 = minutes before.
    let earlyMinutes: Int
}

/// Pure planning of prayer reminders (Android: reminder/ReminderPlan.kt).
enum ReminderPlan {
    static let idPrefix = "prayer."
    /// iOS keeps at most 64 pending notifications per app; leave room for other uses.
    static let maximumPending = 60
    static let earlyOptions = [0, 5, 10, 15]

    /// - Parameters:
    ///   - days: consecutive days with their prayer times.
    ///   - enabled: prayers whose bell is on. Sunrise is always included and has no switch
    ///     (Android: `SettingsStore.entriesFrom`), and like Android it also gets the early alert.
    static func plan(
        days: [(date: CivilDate, times: [Prayer: Int])],
        enabled: Set<Prayer>,
        earlyMinutes: Int,
        now: Date,
        zone: TimeZone
    ) -> [PlannedReminder] {
        var result: [PlannedReminder] = []
        for (date, times) in days {
            for prayer in Prayer.allCases where prayer == .sunrise || enabled.contains(prayer) {
                guard let minute = times[prayer], let at = date.date(atMinute: minute, in: zone) else { continue }
                let base = "\(idPrefix)\(date.year)-\(date.month)-\(date.day).\(prayer.rawValue)"
                if at > now {
                    result.append(PlannedReminder(id: "\(base).0", prayer: prayer, fireDate: at, prayerDate: at, earlyMinutes: 0))
                }
                if earlyMinutes > 0 {
                    let early = at.addingTimeInterval(TimeInterval(-earlyMinutes * 60))
                    if early > now {
                        result.append(PlannedReminder(id: "\(base).\(earlyMinutes)", prayer: prayer, fireDate: early,
                                                      prayerDate: at, earlyMinutes: earlyMinutes))
                    }
                }
            }
        }
        return Array(result.sorted { $0.fireDate < $1.fireDate }.prefix(maximumPending))
    }

    /// Somali notification title (Android: NotificationHelper with notif_sunrise, notif_title_now, notif_title_before).
    static func title(for reminder: PlannedReminder) -> String {
        if reminder.earlyMinutes > 0 {
            return "\(reminder.prayer.nameSomali): \(reminder.earlyMinutes) daqiiqo ayaa ka hadhay"
        }
        return nowTitle(for: reminder.prayer)
    }

    static func nowTitle(for prayer: Prayer) -> String {
        prayer == .sunrise ? "Qorraxdii way soo baxday" : "Waa waqtiga \(prayer.nameSomali)"
    }
}
