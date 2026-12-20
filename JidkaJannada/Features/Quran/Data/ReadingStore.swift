import Foundation
import Observation

/// Reading progress and reader preferences, persisted on the device only.
///
/// Each verse position is stored as one "surah:verse" string so a write can never leave
/// a surah from one position paired with a verse from another.
@MainActor
@Observable
final class ReadingStore {
    static let defaultFontSize = 28
    static let fontSizeRange = 18...48
    static let fontStep = 3

    private enum Key {
        static let lastRead = "quran_last_read"
        static let bookmark = "quran_bookmark"
        static let fontSize = "quran_font_size"
        static let readerDark = "reader_dark"
    }

    private let defaults: UserDefaults
    private let now: () -> Date

    private(set) var lastRead: VerseRef?
    private(set) var bookmark: VerseRef?
    private(set) var fontSize: Int
    private(set) var readerDark: Bool

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        lastRead = Self.decode(defaults.string(forKey: Key.lastRead))
        bookmark = Self.decode(defaults.string(forKey: Key.bookmark))
        let storedSize = defaults.object(forKey: Key.fontSize) as? Int ?? Self.defaultFontSize
        fontSize = Self.clampFont(storedSize)
        readerDark = defaults.bool(forKey: Key.readerDark)
    }

    func setLastRead(_ ref: VerseRef) {
        guard Self.isValid(ref), ref != lastRead else { return }
        lastRead = ref
        defaults.set(Self.encode(ref), forKey: Key.lastRead)
    }

    /// Saves the verse as the single bookmark, or clears it if it is already the bookmark.
    /// Saving one completes today's bookmark task, as on Android.
    func toggleBookmark(_ ref: VerseRef) {
        guard Self.isValid(ref) else { return }
        if bookmark == ref {
            bookmark = nil
            defaults.removeObject(forKey: Key.bookmark)
        } else {
            bookmark = ref
            defaults.set(Self.encode(ref), forKey: Key.bookmark)
            JourneyLog.add(JourneyKeys.bookmark, to: JourneyKeys.flags, in: defaults, now: now())
        }
    }

    /// Called after the share sheet for a verse was opened (Android: onShared).
    func recordShare() {
        JourneyLog.add(JourneyKeys.shareAyah, to: JourneyKeys.flags, in: defaults, now: now())
    }

    func makeTextSmaller() {
        setFontSize(fontSize - Self.fontStep)
    }

    /// Same rule as Android: growing starts from at least the default size.
    func makeTextBigger() {
        setFontSize(max(fontSize, Self.defaultFontSize) + Self.fontStep)
    }

    func setFontSize(_ size: Int) {
        fontSize = Self.clampFont(size)
        defaults.set(fontSize, forKey: Key.fontSize)
    }

    /// Either direction completes today's theme task, as on Android.
    func toggleReaderDark() {
        readerDark.toggle()
        defaults.set(readerDark, forKey: Key.readerDark)
        JourneyLog.add(JourneyKeys.theme, to: JourneyKeys.flags, in: defaults, now: now())
    }

    static func encode(_ ref: VerseRef) -> String {
        "\(ref.surah):\(ref.verse)"
    }

    /// Returns nil for missing, malformed or out-of-range values.
    static func decode(_ text: String?) -> VerseRef? {
        guard let parts = text?.split(separator: ":"), parts.count == 2,
              let surah = Int(parts[0]), let verse = Int(parts[1]) else { return nil }
        let ref = VerseRef(surah: surah, verse: verse)
        return isValid(ref) ? ref : nil
    }

    private static func isValid(_ ref: VerseRef) -> Bool {
        (1...114).contains(ref.surah) && (1...286).contains(ref.verse)
    }

    private static func clampFont(_ size: Int) -> Int {
        min(max(size, fontSizeRange.lowerBound), fontSizeRange.upperBound)
    }
}
