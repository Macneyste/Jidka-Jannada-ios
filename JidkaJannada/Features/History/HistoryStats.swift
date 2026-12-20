import Foundation

struct DayBar: Equatable, Sendable {
    let date: CivilDate
    let total: Int
}

struct StatsSummary: Equatable, Sendable {
    let today: Int
    let week: Int
    let streak: Int
    let last7: [DayBar]
    let perDhikr: [String: Int]
    /// Longest run of consecutive days ever.
    let bestStreak: Int
}

/// Streak milestones in days (Android: history/Challenges).
enum Challenges {
    static let milestones = [3, 7, 14, 30, 100]

    /// The next milestone not yet reached, or nil when all are reached.
    static func next(bestStreak: Int) -> Int? { milestones.first { $0 > bestStreak } }

    static func achieved(bestStreak: Int) -> [Int] { milestones.filter { $0 <= bestStreak } }
}

/// Pure port of Android `StatsCalc`.
enum StatsCalc {
    static let dayPrefix = "day_"

    static func dateKey(_ date: CivilDate) -> String {
        String(format: "%04d-%02d-%02d", date.year, date.month, date.day)
    }

    static func parseDateKey(_ key: String) -> CivilDate? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        let date = CivilDate(year: parts[0], month: parts[1], day: parts[2])
        // Rejects impossible days such as 2026-02-30 and non-canonical spellings.
        guard CivilDate(epochDay: date.epochDay) == date, dateKey(date) == key else { return nil }
        return date
    }

    /// Groups `day_<yyyy-MM-dd>_<dhikr id>` counters by date (Android: SettingsStore.dailyTotals).
    static func dailyTotals(from values: [String: Any]) -> [String: [String: Int]] {
        var out: [String: [String: Int]] = [:]
        for (key, value) in values where key.hasPrefix(dayPrefix) {
            guard let count = value as? Int else { continue }
            let rest = key.dropFirst(dayPrefix.count)
            guard let separator = rest.firstIndex(of: "_") else { continue }
            let date = String(rest[..<separator])
            let id = String(rest[rest.index(after: separator)...])
            guard !id.isEmpty, parseDateKey(date) != nil else { continue }
            out[date, default: [:]][id] = count
        }
        return out
    }

    /// Streak of days the app was checked in: one count per day (Android: StatsCalc.visits).
    static func visits(_ days: Set<String>, today: CivilDate) -> StatsSummary {
        summarize(Dictionary(uniqueKeysWithValues: days.map { ($0, ["open": 1]) }), today: today)
    }

    static func summarize(_ daily: [String: [String: Int]], today: CivilDate) -> StatsSummary {
        func total(_ date: CivilDate) -> Int { daily[dateKey(date)]?.values.reduce(0, +) ?? 0 }

        let last7 = (0...6).reversed().map { offset in
            let date = today.adding(days: -offset)
            return DayBar(date: date, total: total(date))
        }
        // Consecutive days with a count; if today is still empty, start from yesterday.
        var cursor = total(today) > 0 ? today : today.adding(days: -1)
        var streak = 0
        while total(cursor) > 0 {
            streak += 1
            cursor = cursor.adding(days: -1)
        }
        var perDhikr: [String: Int] = [:]
        for counts in daily.values {
            for (id, count) in counts { perDhikr[id, default: 0] += count }
        }
        let days = daily
            .filter { $0.value.values.reduce(0, +) > 0 }
            .keys
            .compactMap(parseDateKey)
            .sorted { $0.epochDay < $1.epochDay }
        var best = 0
        var run = 0
        var previous: CivilDate?
        for day in days {
            run = (previous.map { $0.adding(days: 1) == day } ?? false) ? run + 1 : 1
            best = max(best, run)
            previous = day
        }
        return StatsSummary(
            today: total(today),
            week: last7.reduce(0) { $0 + $1.total },
            streak: streak,
            last7: last7,
            perDhikr: perDhikr,
            bestStreak: max(best, streak)
        )
    }
}
