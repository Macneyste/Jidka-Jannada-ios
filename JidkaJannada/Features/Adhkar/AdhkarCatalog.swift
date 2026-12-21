import Foundation
import Observation

enum AdhkarPeriod: String, CaseIterable, Identifiable, Sendable {
    case subax, masaa, salaad, hurdo, maalinta

    var id: String { rawValue }

    var title: String {
        switch self {
        // Not the prayer of the same Somali name.
        case .subax: tr("adhkar.subax")
        case .masaa: tr("Masaa")
        case .salaad: tr("Salaadda kadib")
        case .hurdo: tr("Hurdo")
        case .maalinta: tr("Maalinta")
        }
    }

    /// Morning until 15:00, evening after (Android: AdhkarCatalog.periodAt).
    static func at(hour: Int) -> AdhkarPeriod {
        hour < 15 ? .subax : .masaa
    }
}

enum AdhkarSource: Equatable, Sendable {
    /// Verses read from the offline Quran dataset.
    case quran(surah: Int, from: Int, to: Int)
    /// Arabic text copied unchanged from the sources in LICENSES.md.
    case text(String)
}

struct AdhkarItem: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let detail: String
    let count: Int
    let period: AdhkarPeriod
    let source: AdhkarSource
    let reference: String
    /// Scholars disagree on the narration's authenticity; the screen says so.
    let disputed: Bool

    var isQuran: Bool {
        if case .quran = source { return true }
        return false
    }
}

enum AdhkarCatalog {
    static func items(for period: AdhkarPeriod) -> [AdhkarItem] {
        all.filter { $0.period == period }
    }

    /// Arabic text of an item; Quranic items come from the dataset, unchanged.
    static func arabic(for item: AdhkarItem, quran: [SurahText]) -> String? {
        switch item.source {
        case .text(let text):
            return text
        case let .quran(surah, from, to):
            guard quran.indices.contains(surah - 1), from >= 1, to >= from,
                  to <= quran[surah - 1].verses.count else { return nil }
            return quran[surah - 1].verses[(from - 1)..<to].joined(separator: " ")
        }
    }
}

/// Today's adhkar counts and completion, with the Android key format.
@MainActor
@Observable
final class AdhkarStore {
    private let defaults: UserDefaults
    private let now: () -> Date
    private var version = 0

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
    }

    func count(_ item: AdhkarItem) -> Int {
        _ = version
        return isDone(item) ? item.count : defaults.integer(forKey: key("adhkarc", item))
    }

    func isDone(_ item: AdhkarItem) -> Bool {
        _ = version
        return defaults.bool(forKey: key("adhkar", item))
    }

    /// One repetition; reaching the item's count marks it done. Returns true when it became done.
    @discardableResult
    func tap(_ item: AdhkarItem) -> Bool {
        guard !isDone(item) else { return false }
        let next = min(item.count, count(item) + 1)
        defaults.set(next, forKey: key("adhkarc", item))
        if next >= item.count { defaults.set(true, forKey: key("adhkar", item)) }
        version += 1
        return next >= item.count
    }

    func setDone(_ item: AdhkarItem, _ done: Bool) {
        defaults.set(done, forKey: key("adhkar", item))
        if !done { defaults.removeObject(forKey: key("adhkarc", item)) }
        version += 1
    }

    func doneCount(_ period: AdhkarPeriod) -> Int {
        AdhkarCatalog.items(for: period).filter(isDone).count
    }

    private func key(_ prefix: String, _ item: AdhkarItem) -> String {
        "\(prefix)_\(TasbeehStore.dateKey(now()))_\(item.period.rawValue)_\(item.id)"
    }
}
