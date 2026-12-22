import XCTest
@testable import JidkaJannada

final class MushafTextTests: XCTestCase {
    private let fixture = SurahText(
        surah: Surah(id: 112, nameSomali: "Al-Ikhlaas", nameArabic: "الإخلاص", verseCount: 3, isMakki: true),
        verses: ["أ", "ب", "ج"]
    )

    func testVerseMarkerUsesEndOfAyahSignAndArabicDigits() {
        XCTAssertEqual(MushafText.verseMarker(12), "\u{06DD}١٢")
    }

    func testAttributedTextKeepsVerseOrderAndMarkers() {
        let text = MushafText.attributed(surah: fixture, verses: 2...3, bookmark: nil, colors: .light)
        XCTAssertEqual(String(text.characters), "ب\u{00A0}\u{06DD}٢ ج\u{00A0}\u{06DD}٣ ")
    }

    func testOutOfRangeVersesAreSkipped() {
        let text = MushafText.attributed(surah: fixture, verses: 3...5, bookmark: nil, colors: .light)
        XCTAssertEqual(String(text.characters), "ج\u{00A0}\u{06DD}٣ ")
    }

    func testOnlyBookmarkedVerseHasBackground() {
        let mark = VerseRef(surah: 112, verse: 2)
        let text = MushafText.attributed(surah: fixture, verses: 1...3, bookmark: mark, colors: .light)
        let highlighted = text.runs.filter { $0[AttributeScopes.SwiftUIAttributes.BackgroundColorAttribute.self] != nil }
            .map { String(text[$0.range].characters) }
            .joined()
        XCTAssertEqual(highlighted, "ب\u{00A0}\u{06DD}٢")
    }

    func testShareTextFormat() {
        XCTAssertEqual(MushafText.shareText(surah: fixture, verse: 1), "أ\n\n(Al-Ikhlaas 112:1)")
        XCTAssertEqual(MushafText.shareText(surah: fixture, verse: 9), "")
    }
}
