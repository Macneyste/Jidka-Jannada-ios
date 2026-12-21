import Foundation

/// Areas whose open time is counted (Android: history/UsageArea). `rawValue` is the storage name.
enum UsageArea: String, CaseIterable, Sendable {
    case quran, adhkar, tasbeeh, dua, prayer, qibla, names

    /// Somali labels from the Android `strings.xml` (nav_*).
    var label: String {
        switch self {
        case .quran: tr("Quraan")
        case .adhkar: tr("Adkaar")
        case .tasbeeh: tr("Tasbeeh")
        case .dua: tr("Dua")
        case .prayer: tr("Salaad")
        case .qibla: tr("Qibla")
        case .names: tr("Magacyada Alle")
        }
    }

    var systemImage: String {
        switch self {
        case .quran: "book"
        case .adhkar: "sun.horizon"
        case .tasbeeh: "circle.hexagongrid"
        case .dua: "hands.sparkles"
        case .prayer: "clock"
        case .qibla: "safari"
        case .names: "sparkles"
        }
    }
}

struct AreaTime: Equatable, Sendable {
    let area: UsageArea
    /// Seconds today and over the last 7 days.
    let today: Int
    let week: Int
}

struct UsageSummary: Equatable, Sendable {
    let areas: [AreaTime]
    /// Total per day for the last 7 days, today last.
    let last7: [DayBar]

    var today: Int { areas.reduce(0) { $0 + $1.today } }
    var week: Int { areas.reduce(0) { $0 + $1.week } }
}

/// Pure port of Android `UsageCalc`, plus the parsing of `time_<date>_<name>` counters.
enum UsageCalc {
    static let timePrefix = "time_"
    /// Storage name for the whole app time (Android: JourneyKeys.APP_TIME).
    static let appTime = "app"
    /// The daily journey, including app time, follows Mogadishu time (Android: JourneyCalc.ZONE).
    static let journeyZone = TimeZone(identifier: "Africa/Mogadishu") ?? TimeZone(secondsFromGMT: 3 * 3600)!

    /// Groups `time_<yyyy-MM-dd>_<name>` seconds by date (Android: SettingsStore.dailyUsage).
    static func dailyUsage(from values: [String: Any]) -> [String: [String: Int]] {
        var out: [String: [String: Int]] = [:]
        for (key, value) in values where key.hasPrefix(timePrefix) {
            guard let seconds = value as? Int else { continue }
            let rest = key.dropFirst(timePrefix.count)
            guard let separator = rest.firstIndex(of: "_") else { continue }
            let date = String(rest[..<separator])
            let name = String(rest[rest.index(after: separator)...])
            guard !name.isEmpty, StatsCalc.parseDateKey(date) != nil else { continue }
            out[date, default: [:]][name] = seconds
        }
        return out
    }

    static func summarize(_ daily: [String: [String: Int]], today: CivilDate) -> UsageSummary {
        let days = (0...6).reversed().map { today.adding(days: -$0) }
        func seconds(_ day: CivilDate, _ area: UsageArea) -> Int { daily[StatsCalc.dateKey(day)]?[area.rawValue] ?? 0 }
        return UsageSummary(
            areas: UsageArea.allCases.map { area in
                AreaTime(area: area, today: seconds(today, area), week: days.reduce(0) { $0 + seconds($1, area) })
            },
            last7: days.map { day in DayBar(date: day, total: UsageArea.allCases.reduce(0) { $0 + seconds(day, $1) }) }
        )
    }

    /// App minutes over the last 7 days (Android: JourneyCalc.weekMinutes).
    static func weekAppMinutes(_ daily: [String: [String: Int]], today: CivilDate) -> Int {
        (0...6).reduce(0) { $0 + (daily[StatsCalc.dateKey(today.adding(days: -$1))]?[appTime] ?? 0) } / 60
    }

    /// Somali duration (Android: duration_seconds, duration_minutes, duration_hours).
    static func format(seconds: Int) -> String {
        switch seconds {
        case ..<60: tr("\(max(seconds, 0)) sek")
        case ..<3600: tr("\(seconds / 60) daq")
        default: tr("\(seconds / 3600) saac \(seconds % 3600 / 60) daq")
        }
    }
}
