import XCTest
@testable import JidkaJannada

final class LocalizationTests: XCTestCase {
    override func tearDown() {
        L10n.use(.somali)
        super.tearDown()
    }

    func testPlainTextsInEveryLanguage() {
        XCTAssertEqual(AppLanguage.allCases.map { L10n.string("Hoyga", in: $0) }, ["Hoyga", "Home", "Accueil", "الرئيسية"])
        XCTAssertEqual(L10n.string(forKey: "Ramadaan", in: .arabic), "رمضان")
    }

    func testTextsWithArguments() {
        XCTAssertEqual(L10n.string("\(3) maalmood", in: .somali), "3 maalmood")
        XCTAssertEqual(L10n.string("\(3) maalmood", in: .english), "3 days")
        let prayer = "Asr"
        XCTAssertEqual(L10n.string("\(prayer): \(10) daqiiqo ayaa ka hadhay", in: .english), "Asr: 10 minutes left")
        // Foundation wraps Latin words in invisible direction marks, so they do not reorder the Arabic around them.
        let arabic = L10n.string("\(prayer) · aayadda \(5)", in: .arabic).filter { !"\u{2068}\u{2069}".contains($0) }
        XCTAssertEqual(arabic, "Asr · الآية 5", "Arabic keeps Western digits")
    }

    /// One Somali word can need two translations, so these have their own keys.
    func testKeysThatAreNotSomaliTexts() {
        XCTAssertEqual(AdhkarPeriod.subax.title, "Subax")
        XCTAssertEqual(L10n.string("adhkar.subax", in: .english), "Morning")
        XCTAssertEqual(L10n.string("Subax", in: .english), "Fajr")
        XCTAssertEqual(L10n.string("journey.tab", in: .somali), "Safar")
        XCTAssertEqual(L10n.string("journey.tab", in: .english), "Journey")
    }

    func testTextsWithoutATranslationStaySomali() {
        for language in AppLanguage.allCases {
            XCTAssertEqual(L10n.string("Bogagga Mushafka", in: language), "Bogagga Mushafka")
        }
    }

    func testChosenLanguageIsUsedByModels() throws {
        L10n.use(.english)
        XCTAssertEqual(AppTab.allCases.map(\.title), ["Home", "Prayer", "Quran", "Dua", "Names of Allah"])
        XCTAssertEqual(Prayer.casar.name, "Asr")
        XCTAssertEqual(HijriDate(year: 1446, month: 1, day: 1).formatted, "1 Muharram 1446 H")
        let surah = Surah(id: 1, nameSomali: "Al-Faatixa", nameArabic: "الفاتحة", verseCount: 7, isMakki: true)
        XCTAssertEqual(surah.displayName, "Al-Faatixa")
        L10n.use(.arabic)
        XCTAssertEqual(surah.displayName, "الفاتحة")
        XCTAssertEqual(try NamesData.load()[0].meaning.text, "الرحمة العامة")
    }

    func testEveryAdhkarTextIsTranslated() {
        for item in AdhkarCatalog.all {
            for text in [item.title, item.detail] {
                XCTAssertNotEqual(L10n.string(forKey: text, in: .arabic), text, item.id)
            }
        }
    }

    func testLanguageIdentifiers() {
        XCTAssertEqual(AppLanguage(identifier: "fr-CA"), .french)
        XCTAssertEqual(AppLanguage(identifier: "ar"), .arabic)
        XCTAssertNil(AppLanguage(identifier: "de-DE"))
        XCTAssertNil(AppLanguage(identifier: nil))
    }
}

@MainActor
final class LanguageSettingTests: XCTestCase {
    func testSomaliIsTheDefaultAndTheChoiceIsKept() {
        let suite = "LanguageSettingTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let settings = AppSettings(defaults: defaults)
        XCTAssertEqual(settings.language, .somali)
        settings.setLanguage(.arabic)
        XCTAssertEqual(AppSettings(defaults: defaults).language, .arabic)
        // A later choice in the iPhone settings wins.
        XCTAssertEqual(AppSettings(defaults: defaults, phoneLanguage: .french).language, .french)
    }
}
