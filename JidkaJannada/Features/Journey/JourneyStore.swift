import Foundation
import Observation

/// Writes today's journey values (`journey_<date>_<name>`), so other stores can record tasks (Android: addJourney).
enum JourneyLog {
    static func key(date: String, name: String) -> String { "journey_\(date)_\(name)" }

    static func values(_ name: String, date: String, in defaults: UserDefaults) -> Set<String> {
        Set(defaults.stringArray(forKey: key(date: date, name: name)) ?? [])
    }

    static func add(_ value: String, to name: String, in defaults: UserDefaults, now: Date = Date()) {
        let date = JourneyCalc.todayKey(now)
        var set = values(name, date: date, in: defaults)
        guard set.insert(value).inserted else { return }
        defaults.set(set.sorted(), forKey: key(date: date, name: name))
    }
}

/// Daily check-in and journey progress, kept on the device only (Android: SettingsStore journey section).
@MainActor
@Observable
final class JourneyStore {
    private enum Key {
        static let checkInDays = "checkin_days"
    }

    private let defaults: UserDefaults
    private let now: () -> Date

    private(set) var checkInDays: Set<String>
    /// Bumped on every change, and by `refresh()` when other screens recorded tasks.
    private(set) var revision = 0

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        checkInDays = Set(defaults.stringArray(forKey: Key.checkInDays) ?? [])
    }

    var todayKey: String { JourneyCalc.todayKey(now()) }
    var checkedInToday: Bool { checkInDays.contains(todayKey) }

    func streak() -> StatsSummary {
        JourneyCalc.streak(checkInDays, today: JourneyCalc.today(now()))
    }

    func checkIn() {
        guard checkInDays.insert(todayKey).inserted else { return }
        defaults.set(checkInDays.sorted(), forKey: Key.checkInDays)
        revision += 1
    }

    func mark(_ value: String, in name: String = JourneyKeys.flags) {
        JourneyLog.add(value, to: name, in: defaults, now: now())
        revision += 1
    }

    /// Verses marked as memorised today, as "surah:verse".
    var memorizedToday: Set<String> {
        JourneyLog.values(JourneyKeys.ayat, date: todayKey, in: defaults)
    }

    /// Adds or removes a verse memorised today (Android: toggleMemorized).
    func toggleMemorized(_ ref: VerseRef) {
        let value = "\(ref.surah):\(ref.verse)"
        var set = memorizedToday
        if set.remove(value) == nil { set.insert(value) }
        defaults.set(set.sorted(), forKey: JourneyLog.key(date: todayKey, name: JourneyKeys.ayat))
        revision += 1
    }

    func refresh() {
        revision += 1
    }

    /// Today's data for task progress (Android: JourneyViewModel.dayData).
    func dayData() -> DayData {
        let date = todayKey
        let values = defaults.dictionaryRepresentation()
        return DayData(
            checkedIn: checkInDays.contains(date),
            appSeconds: UsageCalc.dailyUsage(from: values)[date]?[UsageCalc.appTime] ?? 0,
            flags: JourneyLog.values(JourneyKeys.flags, date: date, in: defaults),
            memorized: JourneyLog.values(JourneyKeys.ayat, date: date, in: defaults),
            duasSeen: JourneyLog.values(JourneyKeys.duas, date: date, in: defaults),
            tasbeehCount: StatsCalc.dailyTotals(from: values)[date]?.values.reduce(0, +) ?? 0
        )
    }

    func tasks() -> [TaskProgress] {
        let day = dayData()
        return DailyTask.allCases.map { TaskProgress(task: $0, progress: JourneyCalc.progress($0, day)) }
    }
}

struct TaskProgress: Equatable, Sendable {
    let task: DailyTask
    let progress: Int

    var done: Bool { progress >= task.target }
}
