import Foundation
import Observation

/// Persists the Tasbeeh chain and daily totals with the same keys as Android.
@MainActor
@Observable
final class TasbeehStore {
    private let defaults: UserDefaults
    private let now: () -> Date
    private var lastTapMs: Int64?

    private(set) var state: TasbeehState

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        let selected = defaults.string(forKey: "selected_dhikr")
        state = TasbeehState(
            index: max(Dhikrs.all.firstIndex { $0.id == selected } ?? 0, 0),
            counts: Dhikrs.all.map { min(max(defaults.integer(forKey: "count_\($0.id)"), 0), $0.goal) },
            totalCompleted: defaults.integer(forKey: "tas_total_completed")
        )
    }

    var current: Dhikr { Dhikrs.all[state.index] }

    /// Counts one tap unless it comes within 120 ms of the previous one.
    @discardableResult
    func tap() -> TapOutcome? {
        let moment = now()
        let nowMs = TasbeehState.milliseconds(moment)
        guard TasbeehState.acceptTap(nowMs: nowMs, lastAcceptedMs: lastTapMs) else { return nil }
        lastTapMs = nowMs
        let countedIndex = state.isFull(state.index) ? state.nextOpen(after: state.index) : state.index
        guard let outcome = state.tap(), let countedIndex else { return nil }
        let dayKey = "day_\(Self.dateKey(moment))_\(Dhikrs.all[countedIndex].id)"
        defaults.set(defaults.integer(forKey: dayKey) + 1, forKey: dayKey)
        save()
        return outcome
    }

    func skipToNext() {
        if state.skipToNext() { save() }
    }

    func reset() {
        state.reset()
        save()
    }

    /// Today's count for a dhikr.
    func todayCount(_ dhikr: Dhikr) -> Int {
        defaults.integer(forKey: "day_\(Self.dateKey(now()))_\(dhikr.id)")
    }

    /// History built from the daily counters (Android: StatsRepository).
    func historySummary(zone: TimeZone = .current) -> StatsSummary {
        StatsCalc.summarize(
            StatsCalc.dailyTotals(from: defaults.dictionaryRepresentation()),
            today: CivilDate(now(), in: zone)
        )
    }

    private func save() {
        for (i, dhikr) in Dhikrs.all.enumerated() {
            defaults.set(state.counts[i], forKey: "count_\(dhikr.id)")
        }
        defaults.set(Dhikrs.all[state.index].id, forKey: "selected_dhikr")
        defaults.set(state.totalCompleted, forKey: "tas_total_completed")
    }

    /// Local date as yyyy-MM-dd, the format of the Android daily keys.
    static func dateKey(_ date: Date, zone: TimeZone = .current) -> String {
        let day = CivilDate(date, in: zone)
        return String(format: "%04d-%02d-%02d", day.year, day.month, day.day)
    }
}
