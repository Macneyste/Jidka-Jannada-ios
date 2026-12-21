import Foundation
import Observation

struct DuaCategory: Identifiable, Equatable, Sendable {
    let id: String
    let name: LocalizedText
    let order: Int
}

struct Dua: Identifiable, Equatable, Sendable {
    let id: String
    let categoryID: String
    let surah: Int
    let from: Int
    let to: Int
    let repeatCount: Int
    let meaning: LocalizedText
    let needsReview: Bool
    /// Arabic text: from the Quran dataset for Quranic duas, from Hisn al-Muslim for the others.
    var arabic: String
    let hadithReference: String

    var isQuran: Bool { surah > 0 }

    var reference: String {
        if !isQuran { return hadithReference }
        return to > from ? "\(surah):\(from)-\(to)" : "\(surah):\(from)"
    }

    /// Source line shown under the text (Android: dua_source).
    var sourceLine: String { isQuran ? tr("Quraan \(reference)") : hadithReference }
}

struct DuaLibrary: Sendable {
    let categories: [DuaCategory]
    let duas: [Dua]

    func duas(in categoryID: String) -> [Dua] {
        duas.filter { $0.categoryID == categoryID }
    }

    var quranDuas: [Dua] { duas.filter(\.isQuran) }
}

enum DuaParser {
    private struct RawCategory: Decodable {
        let id: String
        let so: String
        let en: String?
        let fr: String?
        let ar: String?
        let order: Int
    }

    private struct RawDua: Decodable {
        let id: String
        let category: String
        let surah: Int
        let from: Int
        let to: Int
        let `repeat`: Int
        let so: String
        let en: String?
        let fr: String?
        let ar: String?
        let needsReview: Bool?
        let text: String?
        let ref: String?
    }

    private struct File: Decodable {
        let categories: [RawCategory]
        let duas: [RawDua]
    }

    enum ParseError: Error, Equatable {
        case missingResource
        case invalidVerses(String)
    }

    /// Parses `dua.json` and fills Quranic duas with the unchanged verses from the Quran dataset.
    static func parse(_ data: Data, quran: [SurahText]) throws -> DuaLibrary {
        let file = try JSONDecoder().decode(File.self, from: data)
        let duas = try file.duas.map { raw -> Dua in
            var arabic = raw.text ?? ""
            if raw.surah > 0 {
                guard quran.indices.contains(raw.surah - 1), raw.from >= 1, raw.to >= raw.from,
                      raw.to <= quran[raw.surah - 1].verses.count else {
                    throw ParseError.invalidVerses(raw.id)
                }
                arabic = quran[raw.surah - 1].verses[(raw.from - 1)..<raw.to].joined(separator: " ")
            }
            return Dua(
                id: raw.id,
                categoryID: raw.category,
                surah: raw.surah,
                from: raw.from,
                to: raw.to,
                repeatCount: max(raw.repeat, 1),
                meaning: LocalizedText(somali: raw.so, english: raw.en, french: raw.fr, arabic: raw.ar),
                needsReview: raw.needsReview ?? true,
                arabic: arabic,
                hadithReference: raw.ref ?? ""
            )
        }
        let categories = file.categories
            .map { DuaCategory(id: $0.id, name: LocalizedText(somali: $0.so, english: $0.en, french: $0.fr, arabic: $0.ar), order: $0.order) }
            .sorted { $0.order < $1.order }
        return DuaLibrary(categories: categories, duas: duas)
    }

    static func load(bundle: Bundle = .main, quran: [SurahText]) throws -> DuaLibrary {
        guard let url = bundle.url(forResource: "dua", withExtension: "json") else { throw ParseError.missingResource }
        return try parse(Data(contentsOf: url), quran: quran)
    }

    /// Search by reference, meaning in any language or Arabic without diacritics.
    static func filter(_ duas: [Dua], query: String) -> [Dua] {
        let q = ArabicSearch.normalize(query)
        guard !q.isEmpty else { return duas }
        return duas.filter { dua in
            dua.reference == q || (dua.meaning.all + [dua.arabic]).contains { ArabicSearch.normalize($0).contains(q) }
        }
    }
}

/// Favourites, recently opened duas and today's repeat counts (Android keys).
@MainActor
@Observable
final class DuaStore {
    static let maxRecent = 20

    private let defaults: UserDefaults
    private let now: () -> Date
    private(set) var favorites: Set<String>
    private(set) var recent: [String]
    private var countsVersion = 0

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        favorites = Set(defaults.stringArray(forKey: "dua_favorites") ?? [])
        recent = (defaults.string(forKey: "dua_recent") ?? "").split(separator: ",").map(String.init)
    }

    /// Adding a favourite completes today's favourite step of the dua task, as on Android.
    func toggleFavorite(_ id: String) {
        if favorites.contains(id) {
            favorites.remove(id)
        } else {
            favorites.insert(id)
            JourneyLog.add(JourneyKeys.favorite, to: JourneyKeys.flags, in: defaults, now: now())
        }
        defaults.set(favorites.sorted(), forKey: "dua_favorites")
    }

    /// Also counts the dua as read today for the journey.
    func markRecent(_ id: String) {
        recent = Array(([id] + recent.filter { $0 != id }).prefix(Self.maxRecent))
        defaults.set(recent.joined(separator: ","), forKey: "dua_recent")
        JourneyLog.add(id, to: JourneyKeys.duas, in: defaults, now: now())
    }

    func count(_ dua: Dua) -> Int {
        _ = countsVersion
        return defaults.integer(forKey: countKey(dua.id))
    }

    /// Adds one repetition for today, never above the dua's repeat count.
    func increment(_ dua: Dua) {
        defaults.set(min(dua.repeatCount, count(dua) + 1), forKey: countKey(dua.id))
        countsVersion += 1
    }

    func resetCount(_ dua: Dua) {
        defaults.removeObject(forKey: countKey(dua.id))
        countsVersion += 1
    }

    private func countKey(_ id: String) -> String {
        "duac_\(TasbeehStore.dateKey(now()))_\(id)"
    }
}
