import Foundation

/// Reads the bundled `quran.json` (Tanzil Uthmani text via quran-json, see LICENSES.md).
enum QuranParser {
    enum ParseError: Error, Equatable {
        case unexpectedSurahOrder(found: Int, expected: Int)
        case verseCountMismatch(surah: Int)
    }

    private struct RawSurah: Decodable {
        let id: Int
        let so: String
        let ar: String
        let type: String
        let n: Int
        let v: [String]
    }

    static func parse(_ data: Data) throws -> [SurahText] {
        let raw = try JSONDecoder().decode([RawSurah].self, from: data)
        return try raw.enumerated().map { index, item in
            guard item.id == index + 1 else {
                throw ParseError.unexpectedSurahOrder(found: item.id, expected: index + 1)
            }
            guard item.n == item.v.count else { throw ParseError.verseCountMismatch(surah: item.id) }
            let surah = Surah(
                id: item.id,
                nameSomali: item.so,
                nameArabic: item.ar,
                verseCount: item.n,
                isMakki: item.type == "makki"
            )
            return SurahText(surah: surah, verses: item.v)
        }
    }

    /// Search by number, Somali name (ignoring case, hyphens and apostrophes) or Arabic name.
    static func filter(_ surahs: [Surah], query: String) -> [Surah] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return surahs }
        let loose = simplify(trimmed)
        return surahs.filter { surah in
            String(surah.id) == trimmed
                || surah.nameSomali.lowercased().contains(trimmed)
                || simplify(surah.nameSomali.lowercased()).contains(loose)
                || surah.nameArabic.contains(trimmed)
        }
    }

    private static func simplify(_ text: String) -> String {
        text.replacingOccurrences(of: "-", with: "").replacingOccurrences(of: "'", with: "")
    }
}
