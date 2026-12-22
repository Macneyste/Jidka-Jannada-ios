import XCTest
@testable import JidkaJannada

final class TasbeehStateTests: XCTestCase {
    func testThirtyThirdTapFillsJarAndMovesOn() {
        var state = TasbeehState.empty
        for _ in 0..<32 { XCTAssertEqual(state.tap(), TapOutcome(jarFilled: false, completed: false)) }
        XCTAssertEqual(state.tap(), TapOutcome(jarFilled: true, completed: false))
        XCTAssertEqual(state.index, 1)
        XCTAssertEqual(state.counts, [33, 0, 0])
    }

    func testNinetyNinthTapCompletesChainOnce() {
        var state = TasbeehState.empty
        var last: TapOutcome?
        for _ in 0..<99 { last = state.tap() }
        XCTAssertEqual(last, TapOutcome(jarFilled: true, completed: true))
        XCTAssertTrue(state.isComplete)
        XCTAssertEqual(state.totalCompleted, 1)
        XCTAssertNil(state.tap(), "No counting after the chain is complete")
        XCTAssertEqual(state.total, 99)
    }

    func testSkipMovesToNextOpenJarWithoutCounting() {
        var state = TasbeehState(index: 0, counts: [5, 33, 0], totalCompleted: 0)
        XCTAssertTrue(state.skipToNext())
        XCTAssertEqual(state.index, 2)
        XCTAssertEqual(state.counts, [5, 33, 0])
        XCTAssertTrue(state.skipToNext())
        XCTAssertEqual(state.index, 0)
    }

    func testResetKeepsCompletionTotal() {
        var state = TasbeehState(index: 2, counts: [33, 33, 33], totalCompleted: 4)
        state.reset()
        XCTAssertEqual(state, TasbeehState(index: 0, counts: [0, 0, 0], totalCompleted: 4))
    }

    func testTapsCloserThan120msAreRejected() {
        XCTAssertTrue(TasbeehState.acceptTap(nowMs: 10_000, lastAcceptedMs: nil))
        XCTAssertFalse(TasbeehState.acceptTap(nowMs: 10_119, lastAcceptedMs: 10_000))
        XCTAssertTrue(TasbeehState.acceptTap(nowMs: 10_120, lastAcceptedMs: 10_000))
        XCTAssertEqual(TasbeehState.milliseconds(Date(timeIntervalSince1970: 10.12)), 10_120)
    }
}

@MainActor
final class TasbeehStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!
    private var clock = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() async throws {
        suiteName = "TasbeehStoreTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeStore() -> TasbeehStore {
        TasbeehStore(defaults: defaults) { [unowned self] in self.clock }
    }

    func testCountsPersistAcrossRelaunchAndDebounce() {
        let store = makeStore()
        store.tap()
        store.tap() // same instant: rejected
        clock += 0.2
        store.tap()
        XCTAssertEqual(store.state.counts, [2, 0, 0])
        XCTAssertEqual(makeStore().state.counts, [2, 0, 0])
        XCTAssertEqual(makeStore().todayCount(Dhikrs.all[0]), 2)
    }

    func testDailyTotalGoesToTheJarThatWasCounted() {
        let store = makeStore()
        for _ in 0..<34 {
            store.tap()
            clock += 0.2
        }
        XCTAssertEqual(store.todayCount(Dhikrs.all[0]), 33)
        XCTAssertEqual(store.todayCount(Dhikrs.all[1]), 1)
        XCTAssertEqual(makeStore().current.id, "alxamdulillaah")
    }

    func testCorruptStoredCountsAreClamped() {
        defaults.set(500, forKey: "count_subxaanallaah")
        defaults.set(-3, forKey: "count_alxamdulillaah")
        defaults.set("unknown", forKey: "selected_dhikr")
        let store = makeStore()
        XCTAssertEqual(store.state.counts, [33, 0, 0])
        XCTAssertEqual(store.state.index, 0)
    }

    func testDateKeyFormat() {
        let utc = TimeZone(identifier: "UTC")!
        XCTAssertEqual(TasbeehStore.dateKey(Date(timeIntervalSince1970: 0), zone: utc), "1970-01-01")
    }
}
