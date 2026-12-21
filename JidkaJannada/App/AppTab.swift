import Foundation

/// The five bottom tabs, in the same order as the Android app (navigation/AppNav.kt).
enum AppTab: String, CaseIterable, Identifiable {
    case home
    case prayer
    case quran
    case dua
    case names

    var id: String { rawValue }

    /// Somali labels taken from the Android `values/strings.xml` (nav_*).
    var title: String {
        switch self {
        case .home: tr("Hoyga")
        case .prayer: tr("Salaad")
        case .quran: tr("Quraan")
        case .dua: tr("Dua")
        case .names: tr("Magacyada Alle")
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house"
        case .prayer: "clock"
        case .quran: "book"
        case .dua: "hands.sparkles"
        case .names: "star"
        }
    }
}
