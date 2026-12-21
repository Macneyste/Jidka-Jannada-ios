import SwiftUI

/// Colours of the reader page (Android: ReaderScreen PageColors).
struct PageColors {
    let paper: Color
    let ink: Color
    let frame: Color
    let mark: Color
    let marker: Color

    static let light = PageColors(
        paper: Color(rgb: 0xFDFAF1),
        ink: Color(rgb: 0x1F1A12),
        frame: Color(rgb: 0x6E5B3A),
        mark: Color(rgb: 0x90C4F5).opacity(0x70 / 255.0),
        marker: Color(rgb: 0x0E6B45)
    )

    static let dark = PageColors(
        paper: Palette.greenDeep,
        ink: .white,
        frame: Color(rgb: 0x9DB8A8),
        mark: Color(rgb: 0x509CE8).opacity(0x66 / 255.0),
        marker: Palette.sun
    )
}

enum MushafText {
    /// End-of-verse mark: U+06DD followed by the verse number in Arabic-Indic digits.
    static func verseMarker(_ verse: Int) -> String {
        "\u{06DD}" + QuranText.arabicDigits(verse)
    }

    /// Flowing text of one surah segment. A no-break space keeps each marker with its verse;
    /// only the bookmarked verse gets a background colour.
    static func attributed(
        surah: SurahText,
        verses: ClosedRange<Int>,
        bookmark: VerseRef?,
        colors: PageColors
    ) -> AttributedString {
        var result = AttributedString()
        for number in verses where surah.verses.indices.contains(number - 1) {
            var verse = AttributedString(surah.verses[number - 1] + "\u{00A0}")
            var marker = AttributedString(verseMarker(number))
            marker.foregroundColor = colors.marker
            if bookmark == VerseRef(surah: surah.surah.id, verse: number) {
                verse.backgroundColor = colors.mark
                marker.backgroundColor = colors.mark
            }
            result += verse
            result += marker
            result += AttributedString(" ")
        }
        return result
    }

    /// Text shared for a verse (Android: reader_share_text).
    static func shareText(surah: SurahText, verse: Int) -> String {
        guard surah.verses.indices.contains(verse - 1) else { return "" }
        return "\(surah.verses[verse - 1])\n\n(\(surah.surah.displayName) \(surah.surah.id):\(verse))"
    }
}
