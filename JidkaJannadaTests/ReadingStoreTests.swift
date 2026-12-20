import XCTest
@testable import JidkaJannada

@MainActor
final class ReadingStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() async throws {
        suiteName = "ReadingStoreTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testDefaultsWhenNothingStored() {
        let store = ReadingStore(defaults: defaults)
        XCTAssertNil(store.lastRead)
        XCTAssertNil(store.bookmark)
        XCTAssertEqual(store.fontSize, 28)
        XCTAssertFalse(store.readerDark)
    }

    func testLastReadSurvivesRelaunch() {
        ReadingStore(defaults: defaults).setLastRead(VerseRef(surah: 18, verse: 10))
        XCTAssertEqual(ReadingStore(defaults: defaults).lastRead, VerseRef(surah: 18, verse: 10))
    }

    func testBookmarkTogglesAndPersists() {
        let store = ReadingStore(defaults: defaults)
        let ref = VerseRef(surah: 2, verse: 255)
        store.toggleBookmark(ref)
        XCTAssertEqual(ReadingStore(defaults: defaults).bookmark, ref)
        store.toggleBookmark(VerseRef(surah: 36, verse: 1))
        XCTAssertEqual(ReadingStore(defaults: defaults).bookmark, VerseRef(surah: 36, verse: 1))
        store.toggleBookmark(VerseRef(surah: 36, verse: 1))
        XCTAssertNil(store.bookmark)
        XCTAssertNil(ReadingStore(defaults: defaults).bookmark)
    }

    func testFontSizeStepsAndClamps() {
        let store = ReadingStore(defaults: defaults)
        store.makeTextBigger()
        XCTAssertEqual(store.fontSize, 31)
        store.setFontSize(100)
        XCTAssertEqual(store.fontSize, 48)
        store.setFontSize(19)
        store.makeTextSmaller()
        XCTAssertEqual(store.fontSize, 18)
        store.makeTextBigger()
        XCTAssertEqual(store.fontSize, 31, "Growing starts from the default size, as on Android")
        XCTAssertEqual(ReadingStore(defaults: defaults).fontSize, 31)
    }

    func testCorruptOrOutOfRangeValuesAreIgnored() {
        defaults.set("abc", forKey: "quran_last_read")
        defaults.set("115:1", forKey: "quran_bookmark")
        defaults.set(500, forKey: "quran_font_size")
        let store = ReadingStore(defaults: defaults)
        XCTAssertNil(store.lastRead)
        XCTAssertNil(store.bookmark)
        XCTAssertEqual(store.fontSize, 48)
    }

    func testEncodingRoundTrip() {
        XCTAssertEqual(ReadingStore.encode(VerseRef(surah: 3, verse: 7)), "3:7")
        XCTAssertEqual(ReadingStore.decode("3:7"), VerseRef(surah: 3, verse: 7))
        XCTAssertNil(ReadingStore.decode("3:0"))
        XCTAssertNil(ReadingStore.decode("3"))
        XCTAssertNil(ReadingStore.decode(nil))
    }

    func testReaderDarkPersists() {
        ReadingStore(defaults: defaults).toggleReaderDark()
        XCTAssertTrue(ReadingStore(defaults: defaults).readerDark)
    }
}
