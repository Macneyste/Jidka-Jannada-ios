import XCTest
@testable import JidkaJannada

final class NamesDataTests: XCTestCase {
    func testBundledListHas99NamesInOrder() throws {
        let names = try NamesData.load(bundle: .main)
        XCTAssertEqual(names.count, 99)
        XCTAssertEqual(names.map(\.id), Array(1...99))
        XCTAssertEqual(names[0].latin, "Ar-Raxmaan")
        XCTAssertEqual(names[0].meaning.somali, "Naxariistaha guud")
        XCTAssertFalse(names.contains { $0.arabic.isEmpty || $0.latin.isEmpty || $0.meaning.all.count != 4 })
    }

    func testSearchIgnoresDiacriticsHyphensAndCase() throws {
        let names = try NamesData.load(bundle: .main)
        XCTAssertEqual(NamesData.filter(names, query: "").count, 99)
        XCTAssertEqual(NamesData.filter(names, query: "1").map(\.id), [1])
        XCTAssertEqual(NamesData.filter(names, query: "arraxmaan").map(\.id), [1])
        XCTAssertEqual(NamesData.filter(names, query: "الرحمن").map(\.id), [1])
        XCTAssertTrue(NamesData.filter(names, query: "boqorka").map(\.id).contains(3))
    }

    func testLearningStartsAtTheFirstNameNotLearned() throws {
        let names = try NamesData.load(bundle: .main)
        XCTAssertEqual(NamesData.firstToLearn(names, learned: []), 1)
        XCTAssertEqual(NamesData.firstToLearn(names, learned: [1, 2, 4]), 3)
        XCTAssertEqual(NamesData.firstToLearn(names, learned: Set(1...99)), 1)
        XCTAssertEqual(NamesData.firstToLearn([], learned: []), 1)
    }

    func testNormaliseFoldsArabicVariants() {
        XCTAssertEqual(ArabicSearch.normalize("ٱلرَّحْمَٰنُ"), "الرحمن")
        XCTAssertEqual(ArabicSearch.normalize("إِلَى"), "الي")
        XCTAssertEqual(ArabicSearch.normalize(" Al-Mu'min "), "almumin")
    }

    func testMissingResourceIsReported() {
        XCTAssertThrowsError(try NamesData.load(bundle: Bundle(for: NamesDataTests.self))) { error in
            XCTAssertEqual(error as? NamesData.LoadError, .missingResource)
        }
    }
}

@MainActor
final class NamesProgressTests: XCTestCase {
    func testLearnedNamesPersistAndIgnoreInvalidValues() {
        let suite = "NamesProgressTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(["5", "abc", "120"], forKey: "names_learned")
        let progress = NamesProgress(defaults: defaults)
        XCTAssertEqual(progress.learned, [5])
        progress.toggle(7)
        progress.toggle(5)
        XCTAssertEqual(NamesProgress(defaults: defaults).learned, [7])
    }
}

@MainActor
final class NameSpeechTests: XCTestCase {
    private final class SilentVoice: SpeechVoice {
        var onFinish: (() -> Void)?
        private(set) var spoken: [String] = []
        private(set) var stops = 0

        func speak(_ text: String) { spoken.append(text) }
        func stop() { stops += 1 }
    }

    private let names = (1...3).map { AllahName(id: $0, arabic: "a\($0)", latin: "l\($0)", meaning: LocalizedText(somali: "m")) }

    func testAllNamesAreReadInOrderAndThenItEnds() {
        let voice = SilentVoice()
        let speech = NameSpeech { voice }
        speech.playAll(names)
        XCTAssertTrue(speech.isPlayingAll)
        XCTAssertEqual(speech.currentID, 1)
        voice.onFinish?()
        XCTAssertEqual(speech.currentID, 2)
        voice.onFinish?()
        XCTAssertEqual(speech.currentID, 3)
        voice.onFinish?()
        XCTAssertNil(speech.currentID)
        XCTAssertFalse(speech.isPlayingAll)
        XCTAssertEqual(voice.spoken, ["a1", "a2", "a3"])
    }

    func testStopEndsTheList() {
        let voice = SilentVoice()
        let speech = NameSpeech { voice }
        speech.playAll(names)
        speech.stop()
        XCTAssertFalse(speech.isPlayingAll)
        XCTAssertNil(speech.currentID)
        XCTAssertEqual(voice.stops, 1)
        voice.onFinish?()
        XCTAssertEqual(voice.spoken, ["a1"])
    }

    func testOneNameInterruptsTheList() {
        let voice = SilentVoice()
        let speech = NameSpeech { voice }
        speech.playAll(names)
        speech.speak(names[2])
        XCTAssertFalse(speech.isPlayingAll)
        XCTAssertEqual(speech.currentID, 3)
        voice.onFinish?()
        XCTAssertNil(speech.currentID)
        XCTAssertEqual(voice.spoken, ["a1", "a3"])
    }

    func testNothingIsReadWithoutNames() {
        let voice = SilentVoice()
        let speech = NameSpeech { voice }
        speech.playAll([])
        speech.stop()
        XCTAssertFalse(speech.isPlayingAll)
        XCTAssertEqual(voice.spoken, [])
    }
}
