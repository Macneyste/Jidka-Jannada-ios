import XCTest
@testable import JidkaJannada

final class AdhkarCatalogTests: XCTestCase {
    func testPeriodsMatchAndroidCatalog() {
        XCTAssertEqual(AdhkarCatalog.items(for: .subax).count, 25)
        XCTAssertEqual(AdhkarCatalog.items(for: .masaa).count, 23)
        XCTAssertEqual(AdhkarCatalog.items(for: .salaad).count, 12)
        XCTAssertEqual(AdhkarCatalog.items(for: .hurdo).count, 14)
        XCTAssertEqual(AdhkarCatalog.items(for: .maalinta).count, 9)
        XCTAssertEqual(Set(AdhkarCatalog.all.map(\.id)).count, AdhkarCatalog.all.count, "ids are unique")
        XCTAssertTrue(AdhkarCatalog.all.allSatisfy { $0.count >= 1 && !$0.title.isEmpty && !$0.detail.isEmpty })
    }

    func testEveryItemHasArabicText() async throws {
        let quran = try await QuranRepository(bundle: .main).all()
        for item in AdhkarCatalog.all {
            let text = try XCTUnwrap(AdhkarCatalog.arabic(for: item, quran: quran), item.id)
            XCTAssertFalse(text.isEmpty, item.id)
        }
        let kursi = try XCTUnwrap(AdhkarCatalog.all.first { $0.id == "kursi_subax" })
        XCTAssertEqual(AdhkarCatalog.arabic(for: kursi, quran: quran), quran[1].verses[254])
    }

    func testDisputedNarrationsAreLabelled() {
        let disputed = AdhkarCatalog.all.filter(\.disputed).map(\.id)
        XCTAssertTrue(disputed.contains("ushhid_subax"))
        XCTAssertFalse(disputed.contains("sayyid_subax"))
    }

    func testMorningUntilThreePm() {
        XCTAssertEqual(AdhkarPeriod.at(hour: 5), .subax)
        XCTAssertEqual(AdhkarPeriod.at(hour: 14), .subax)
        XCTAssertEqual(AdhkarPeriod.at(hour: 15), .masaa)
        XCTAssertEqual(AdhkarPeriod.at(hour: 23), .masaa)
    }
}

@MainActor
final class AdhkarStoreTests: XCTestCase {
    func testTapCountsUntilDoneAndPersistsForTheDay() throws {
        let suite = "AdhkarStoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let item = try XCTUnwrap(AdhkarCatalog.all.first { $0.id == "ikhlaas_subax" })
        XCTAssertEqual(item.count, 3)

        let store = AdhkarStore(defaults: defaults)
        XCTAssertFalse(store.tap(item))
        XCTAssertFalse(store.tap(item))
        XCTAssertTrue(store.tap(item))
        XCTAssertFalse(store.tap(item), "No counting once done")

        let reloaded = AdhkarStore(defaults: defaults)
        XCTAssertTrue(reloaded.isDone(item))
        XCTAssertEqual(reloaded.count(item), 3)
        XCTAssertEqual(reloaded.doneCount(.subax), 1)
        XCTAssertEqual(reloaded.doneCount(.masaa), 0, "Morning and evening are separate lists")

        reloaded.setDone(item, false)
        XCTAssertEqual(reloaded.count(item), 0)
    }

    func testNewDayStartsFresh() throws {
        let suite = "AdhkarStoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let item = try XCTUnwrap(AdhkarCatalog.all.first { $0.id == "kursi_subax" })
        var clock = Date(timeIntervalSince1970: 1_800_000_000)
        let store = AdhkarStore(defaults: defaults) { clock }
        store.tap(item)
        XCTAssertTrue(store.isDone(item))
        clock += 86_400
        XCTAssertFalse(store.isDone(item))
    }
}
