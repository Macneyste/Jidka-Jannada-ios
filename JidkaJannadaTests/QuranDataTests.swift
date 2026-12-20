import XCTest
@testable import JidkaJannada

/// Checks the bundled Tanzil text and Madinah Mushaf page table (mirrors the Android tests).
final class QuranDataTests: XCTestCase {
    private let repository = QuranRepository(bundle: .main)

    func testDatasetHas114SurahsAnd6236Verses() async throws {
        let all = try await repository.all()
        XCTAssertEqual(all.count, 114)
        XCTAssertEqual(all.map(\.surah.id), Array(1...114))
        XCTAssertEqual(all.reduce(0) { $0 + $1.verses.count }, 6236)
        XCTAssertTrue(all.allSatisfy { $0.surah.verseCount == $0.verses.count })
        XCTAssertFalse(all.contains { $0.verses.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty } })
    }

    func testFirstAndLastSurahs() async throws {
        let all = try await repository.all()
        XCTAssertEqual(all[0].surah.nameSomali, "Al-Faatixa")
        XCTAssertEqual(all[0].surah.nameArabic, "الفاتحة")
        XCTAssertEqual(all[0].verses.count, 7)
        XCTAssertTrue(all[0].surah.isMakki)
        XCTAssertEqual(all[1].verses.count, 286)
        XCTAssertFalse(all[1].surah.isMakki)
        XCTAssertEqual(all[113].surah.nameSomali, "An-Naas")
        XCTAssertEqual(all[113].verses.count, 6)
    }

    func testBismillahIsVerseOneOnlyInAlFatiha() async throws {
        let all = try await repository.all()
        let bismillah = all[0].verses[0]
        XCTAssertTrue(bismillah.hasPrefix("بِسۡمِ"))
        XCTAssertEqual(all.filter { $0.verses[0].hasPrefix(bismillah) }.map(\.surah.id), [1])
        XCTAssertEqual(all[1].verses[0], "الٓمٓ")
        XCTAssertFalse(QuranText.showsBismillahHeader(surah: 1))
        XCTAssertFalse(QuranText.showsBismillahHeader(surah: 9))
        XCTAssertTrue(QuranText.showsBismillahHeader(surah: 2))
        XCTAssertTrue(QuranText.showsBismillahHeader(surah: 114))
    }

    func testMadinahMushafHas604Pages() async throws {
        let pages = try await repository.pages()
        XCTAssertEqual(pages.count, 604)
        XCTAssertEqual(pages.firstVerse(ofPage: 0), VerseRef(surah: 1, verse: 1))
        XCTAssertEqual(pages.firstVerse(ofPage: 292), VerseRef(surah: 17, verse: 105))
        XCTAssertEqual(pages.firstVerse(ofPage: 603), VerseRef(surah: 112, verse: 1))
    }

    func testPage293SpansEndOfIsraAndStartOfKahf() async throws {
        let all = try await repository.all()
        let pages = try await repository.pages()
        let segments = pages.segments(ofPage: 292) { all[$0 - 1].verses.count }
        XCTAssertEqual(segments, [.init(surah: 17, verses: 105...111), .init(surah: 18, verses: 1...4)])
        XCTAssertEqual(pages.pageOf(VerseRef(surah: 17, verse: 110)), 292)
        XCTAssertEqual(pages.pageOf(VerseRef(surah: 18, verse: 1)), 292)
    }

    func testEveryVerseAppearsOnExactlyOnePage() async throws {
        let all = try await repository.all()
        let pages = try await repository.pages()
        var seen: [VerseRef] = []
        for page in 0..<pages.count {
            for segment in pages.segments(ofPage: page, verseCount: { all[$0 - 1].verses.count }) {
                seen += segment.verses.map { VerseRef(surah: segment.surah, verse: $0) }
            }
            XCTAssertEqual(pages.pageOf(pages.firstVerse(ofPage: page)), page)
        }
        XCTAssertEqual(seen.count, 6236)
        XCTAssertEqual(Set(seen).count, 6236)
        XCTAssertEqual(pages.pageOf(VerseRef(surah: 114, verse: 6)), 603)
    }

    func testJuzStartsAreOrderedAndResolveKnownVerses() {
        XCTAssertEqual(Juz.starts.count, 30)
        XCTAssertEqual(Juz.starts, Juz.starts.sorted())
        XCTAssertEqual(Juz.of(VerseRef(surah: 1, verse: 1)), 1)
        XCTAssertEqual(Juz.of(VerseRef(surah: 2, verse: 141)), 1)
        XCTAssertEqual(Juz.of(VerseRef(surah: 2, verse: 142)), 2)
        XCTAssertEqual(Juz.of(VerseRef(surah: 4, verse: 148)), 6)
        XCTAssertEqual(Juz.of(VerseRef(surah: 112, verse: 1)), 30)
        XCTAssertEqual(Juz.of(VerseRef(surah: 114, verse: 6)), 30)
    }

    func testArabicIndicDigits() {
        XCTAssertEqual(QuranText.arabicDigits(1), "١")
        XCTAssertEqual(QuranText.arabicDigits(255), "٢٥٥")
    }

    func testSearchByNumberSomaliAndArabicNames() async throws {
        let surahs = try await repository.surahs()
        XCTAssertEqual(QuranParser.filter(surahs, query: "  ").count, 114)
        XCTAssertEqual(QuranParser.filter(surahs, query: "18").map(\.id), [18])
        XCTAssertEqual(QuranParser.filter(surahs, query: "faatixa").map(\.id), [1])
        XCTAssertEqual(QuranParser.filter(surahs, query: "AlBaqara").map(\.id), [2])
        XCTAssertEqual(QuranParser.filter(surahs, query: "البقرة").map(\.id), [2])
        XCTAssertTrue(QuranParser.filter(surahs, query: "zzzz").isEmpty)
    }

    func testParserRejectsVerseCountMismatch() {
        let json = #"[{"id":1,"so":"A","ar":"ا","type":"makki","n":2,"v":["x"]}]"#
        XCTAssertThrowsError(try QuranParser.parse(Data(json.utf8))) { error in
            XCTAssertEqual(error as? QuranParser.ParseError, .verseCountMismatch(surah: 1))
        }
    }

    func testMissingResourceIsReported() async {
        let empty = QuranRepository(bundle: Bundle(for: QuranDataTests.self))
        do {
            _ = try await empty.all()
            XCTFail("Expected missing resource")
        } catch {
            XCTAssertEqual(error as? QuranRepository.LoadError, .missingResource("quran.json"))
        }
    }
}
