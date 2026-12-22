import UIKit
import XCTest
@testable import JidkaJannada

final class DuaLibraryTests: XCTestCase {
    private func library() async throws -> (DuaLibrary, [SurahText]) {
        let quran = try await QuranRepository(bundle: .main).all()
        return (try DuaParser.load(bundle: .main, quran: quran), quran)
    }

    func testBundledLibraryShape() async throws {
        let (library, _) = try await library()
        XCTAssertEqual(library.categories.count, 15)
        XCTAssertEqual(library.categories.map(\.order), library.categories.map(\.order).sorted())
        XCTAssertEqual(library.duas.count, 88)
        XCTAssertEqual(library.quranDuas.count, 35)
        XCTAssertFalse(library.duas.contains { $0.arabic.isEmpty })
        let categoryIDs = Set(library.categories.map(\.id))
        XCTAssertTrue(library.duas.allSatisfy { categoryIDs.contains($0.categoryID) })
    }

    func testQuranicDuaUsesUnchangedVersesFromTheDataset() async throws {
        let (library, quran) = try await library()
        let kursi = try XCTUnwrap(library.duas.first { $0.id == "q2_255" })
        XCTAssertEqual(kursi.arabic, quran[1].verses[254])
        XCTAssertEqual(kursi.sourceLine, "Quraan 2:255")
        for dua in library.quranDuas {
            let expected = quran[dua.surah - 1].verses[(dua.from - 1)..<dua.to].joined(separator: " ")
            XCTAssertEqual(dua.arabic, expected, dua.id)
        }
    }

    func testHadithDuaKeepsItsReference() async throws {
        let (library, _) = try await library()
        let waking = try XCTUnwrap(library.duas.first { $0.id == "h1" })
        XCTAssertFalse(waking.isQuran)
        XCTAssertEqual(waking.sourceLine, "Al-Bukhari · Muslim")
    }

    func testEveryCategoryHasItsOwnSymbol() async throws {
        let (library, _) = try await library()
        XCTAssertEqual(Set(library.categories.map(\.id)), Set(DuaIcons.categories.keys))
        let symbols = Array(DuaIcons.categories.values) + [DuaIcons.subax, DuaIcons.masaa, DuaIcons.quran]
        XCTAssertEqual(symbols.count, 18)
        XCTAssertEqual(Set(symbols).count, 18, "Two tiles share a symbol")
        for symbol in symbols { XCTAssertNotNil(UIImage(systemName: symbol), symbol) }
    }

    func testSearchByReferenceMeaningAndArabic() async throws {
        let (library, _) = try await library()
        XCTAssertEqual(DuaParser.filter(library.duas, query: "2:255").map(\.id), ["q2_255"])
        XCTAssertTrue(DuaParser.filter(library.duas, query: "kursi").map(\.id).contains("q2_255"))
        XCTAssertTrue(DuaParser.filter(library.duas, query: "النشور").map(\.id).contains("h1"))
        XCTAssertEqual(DuaParser.filter(library.duas, query: "").count, 88)
    }

    func testInvalidVerseRangeIsRejected() {
        let json = #"{"version":1,"categories":[],"duas":[{"id":"x","category":"c","surah":1,"from":5,"to":9,"repeat":1,"so":"s"}]}"#
        let quran = [SurahText(surah: Surah(id: 1, nameSomali: "A", nameArabic: "ا", verseCount: 7, isMakki: true), verses: Array(repeating: "v", count: 7))]
        XCTAssertThrowsError(try DuaParser.parse(Data(json.utf8), quran: quran)) { error in
            XCTAssertEqual(error as? DuaParser.ParseError, .invalidVerses("x"))
        }
    }
}

@MainActor
final class DuaStoreTests: XCTestCase {
    private let dua = Dua(id: "d1", categoryID: "c", surah: 0, from: 0, to: 0, repeatCount: 3,
                          meaning: LocalizedText(somali: "m"), needsReview: true, arabic: "ا", hadithReference: "r")

    func testFavoritesRecentAndCounts() {
        let suite = "DuaStoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = DuaStore(defaults: defaults)
        store.toggleFavorite("d1")
        for i in 0..<25 { store.markRecent("r\(i)") }
        store.markRecent("r3")
        for _ in 0..<5 { store.increment(dua) }

        let reloaded = DuaStore(defaults: defaults)
        XCTAssertEqual(reloaded.favorites, ["d1"])
        XCTAssertEqual(reloaded.recent.count, 20)
        XCTAssertEqual(reloaded.recent.first, "r3")
        XCTAssertEqual(reloaded.recent.filter { $0 == "r3" }.count, 1)
        XCTAssertEqual(reloaded.count(dua), 3, "Never above the repeat count")
        reloaded.resetCount(dua)
        XCTAssertEqual(reloaded.count(dua), 0)
    }
}
