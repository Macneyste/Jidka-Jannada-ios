import Foundation

/// The languages of the app, each named in its own language (Android: core/locale).
enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case somali = "so"
    case english = "en"
    case french = "fr"
    case arabic = "ar"

    var id: String { rawValue }

    var nativeName: String {
        switch self {
        case .somali: "Soomaali"
        case .english: "English"
        case .french: "Français"
        case .arabic: "العربية"
        }
    }

    /// Used for dates and numbers. Arabic keeps Western digits so counters match the clock times.
    var locale: Locale { Locale(identifier: self == .arabic ? "ar@numbers=latn" : rawValue) }

    var isRightToLeft: Bool { self == .arabic }

    /// The supported language of an identifier such as "fr-CA", or nil.
    init?(identifier: String?) {
        guard let code = identifier.flatMap({ Locale(identifier: $0).language.languageCode?.identifier }) else { return nil }
        self.init(rawValue: code)
    }
}

/// Texts in the language chosen in the app, from `App.xcstrings`.
///
/// Somali texts are the keys. A text without an approved translation stays in Somali in every language.
enum L10n {
    static let table = "App"

    /// Set by `RootView` before it builds the screens.
    nonisolated(unsafe) private(set) static var language: AppLanguage = .somali

    private static let bundles: [AppLanguage: Bundle] = {
        var found: [AppLanguage: Bundle] = [:]
        for language in AppLanguage.allCases {
            if let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj") {
                found[language] = Bundle(path: path)
            }
        }
        return found
    }()

    static var locale: Locale { language.locale }

    static func use(_ new: AppLanguage) {
        language = new
    }

    static func string(_ key: String.LocalizationValue, in language: AppLanguage = L10n.language) -> String {
        String(localized: key, table: table, bundle: bundles[language] ?? .main, locale: language.locale)
    }

    /// Looks up a Somali text that comes from data, such as an adhkar title.
    static func string(forKey key: String, in language: AppLanguage = L10n.language) -> String {
        (bundles[language] ?? .main).localizedString(forKey: key, value: key, table: table)
    }
}

/// The text in the chosen language. The key is the Somali text.
func tr(_ key: String.LocalizationValue) -> String { L10n.string(key) }

/// The same for Somali texts that come from data.
func tr(data key: String) -> String { L10n.string(forKey: key) }

/// A text stored with its translations in a content file. Missing translations fall back to Somali.
struct LocalizedText: Equatable, Sendable {
    let somali: String
    var english: String?
    var french: String?
    var arabic: String?

    var text: String { text(in: L10n.language) }

    func text(in language: AppLanguage) -> String {
        switch language {
        case .somali: somali
        case .english: english ?? somali
        case .french: french ?? somali
        case .arabic: arabic ?? somali
        }
    }

    /// Every version, for search.
    var all: [String] { [somali, english, french, arabic].compactMap { $0 } }
}
