import Foundation

struct Surah: Identifiable, Hashable, Sendable {
    let id: Int
    let nameSomali: String
    let nameArabic: String
    let verseCount: Int
    let isMakki: Bool

    /// The Arabic name in Arabic, otherwise the reading (Android: Surah.displayName).
    var displayName: String { L10n.language == .arabic ? nameArabic : nameSomali }
}

struct SurahText: Sendable {
    let surah: Surah
    /// Verses in Tanzil numbering: index 0 is verse 1.
    let verses: [String]
}

/// A verse position (surah 1...114, verse 1...verseCount).
struct VerseRef: Hashable, Codable, Comparable, Sendable {
    let surah: Int
    let verse: Int

    static func < (lhs: VerseRef, rhs: VerseRef) -> Bool {
        (lhs.surah, lhs.verse) < (rhs.surah, rhs.verse)
    }
}

enum QuranText {
    /// Verse number written with Arabic-Indic digits (٠-٩).
    static func arabicDigits(_ number: Int) -> String {
        String(String(number).compactMap { char -> Character? in
            guard let digit = char.wholeNumberValue, let scalar = UnicodeScalar(0x0660 + digit) else { return nil }
            return Character(scalar)
        })
    }

    /// Bismillah is shown as a header before every surah except Al-Faatixa
    /// (where it is verse 1) and At-Tawba (which has none), as on Android.
    static func showsBismillahHeader(surah: Int) -> Bool {
        surah != 1 && surah != 9
    }
}
