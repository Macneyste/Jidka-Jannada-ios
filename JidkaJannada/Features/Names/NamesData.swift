import Foundation
import Observation

struct AllahName: Identifiable, Equatable, Sendable {
    let id: Int
    let arabic: String
    let latin: String
    let meaning: LocalizedText
}

extension AllahName: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id, latin, so, en, fr
        case arabic = "ar"
        case meaningArabic = "ar_meaning"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(Int.self, forKey: .id)
        arabic = try values.decode(String.self, forKey: .arabic)
        latin = try values.decode(String.self, forKey: .latin)
        meaning = LocalizedText(
            somali: try values.decode(String.self, forKey: .so),
            english: try values.decodeIfPresent(String.self, forKey: .en),
            french: try values.decodeIfPresent(String.self, forKey: .fr),
            arabic: try values.decodeIfPresent(String.self, forKey: .meaningArabic)
        )
    }
}

/// The 99 names from the Android `names.json` (meanings still need scholarly review).
enum NamesData {
    private struct File: Decodable {
        let names: [AllahName]
    }

    enum LoadError: Error, Equatable {
        case missingResource
    }

    static func load(bundle: Bundle = .main) throws -> [AllahName] {
        guard let url = bundle.url(forResource: "names", withExtension: "json") else { throw LoadError.missingResource }
        return try parse(Data(contentsOf: url))
    }

    static func parse(_ data: Data) throws -> [AllahName] {
        try JSONDecoder().decode(File.self, from: data).names
    }

    /// "Bilow barashada": the first name that is not learned yet, or the first of all.
    static func firstToLearn(_ names: [AllahName], learned: Set<Int>) -> Int {
        (names.first { !learned.contains($0.id) } ?? names.first)?.id ?? 1
    }

    /// Search by number, reading, meaning in any language or Arabic without diacritics.
    static func filter(_ names: [AllahName], query: String) -> [AllahName] {
        let q = ArabicSearch.normalize(query)
        guard !q.isEmpty else { return names }
        return names.filter { name in
            String(name.id) == q || (name.meaning.all + [name.latin, name.arabic]).contains {
                ArabicSearch.normalize($0).contains(q)
            }
        }
    }
}

/// Names the user marked "Waan bartay", stored on the device.
@MainActor
@Observable
final class NamesProgress {
    private static let key = "names_learned"
    private let defaults: UserDefaults
    private(set) var learned: Set<Int>

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.stringArray(forKey: Self.key) ?? []
        learned = Set(stored.compactMap(Int.init).filter { (1...99).contains($0) })
    }

    func toggle(_ id: Int) {
        if learned.contains(id) { learned.remove(id) } else { learned.insert(id) }
        defaults.set(learned.sorted().map(String.init), forKey: Self.key)
    }
}
