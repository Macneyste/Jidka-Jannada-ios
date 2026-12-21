import EventKit
import Foundation

/// One prayer to add to the phone's calendar.
struct PrayerEvent: Equatable, Sendable {
    let prayer: Prayer
    let start: Date

    var title: String { "\(prayer.nameSomali) · Jidka Jannada" }
    /// Same length as on Android (DrawerMenu: 30 minutes).
    var end: Date { start.addingTimeInterval(30 * 60) }
}

/// Chooses the prayers to add and writes them with write-only calendar access.
enum PrayerCalendar {
    enum Outcome: Equatable {
        case added(Int)
        case nothingToAdd
        case denied
        case failed
    }

    /// The five daily prayers (never sunrise) after `now`, for `days` days starting today.
    @MainActor
    static func events(settings: PrayerSettings, days: Int, now: Date = Date()) -> [PrayerEvent] {
        let zone = settings.zone
        let today = CivilDate(now, in: zone)
        return (0..<max(days, 0)).flatMap { offset -> [PrayerEvent] in
            let date = today.adding(days: offset)
            return PrayerMath.entries(settings.times(on: date)).compactMap { entry in
                guard entry.prayer.isSalah, let minute = entry.minuteOfDay,
                      let start = date.date(atMinute: minute, in: zone), start > now else { return nil }
                return PrayerEvent(prayer: entry.prayer, start: start)
            }
        }
    }

    /// Asks for permission to add events only, then saves them all together.
    @MainActor
    static func add(_ events: [PrayerEvent], zone: TimeZone, store: EKEventStore = EKEventStore()) async -> Outcome {
        guard !events.isEmpty else { return .nothingToAdd }
        do {
            guard try await store.requestWriteOnlyAccessToEvents() else { return .denied }
            guard let calendar = store.defaultCalendarForNewEvents else { return .failed }
            for item in events {
                let event = EKEvent(eventStore: store)
                event.title = item.title
                event.startDate = item.start
                event.endDate = item.end
                event.timeZone = zone
                event.calendar = calendar
                try store.save(event, span: .thisEvent, commit: false)
            }
            try store.commit()
            return .added(events.count)
        } catch {
            return EKEventStore.authorizationStatus(for: .event) == .denied ? .denied : .failed
        }
    }
}
