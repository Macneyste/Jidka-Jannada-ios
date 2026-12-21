import Foundation

/// Hijri date from the Umm al-Qura calendar, computed offline (Android: core/date/HijriDate.kt).
struct HijriDate: Equatable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    /// Somali names, which are also the keys of the translations.
    static let monthNames = [
        "Muxarram", "Safar", "Rabiicul Awwal", "Rabiicul Aakhir", "Jumaadal Uula", "Jumaadal Aakhira",
        "Rajab", "Shacbaan", "Ramadaan", "Showaal", "Dhul Qicda", "Dhul Xijja",
    ]

    static func of(_ date: Date, in zone: TimeZone = .current) -> HijriDate {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = zone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return HijriDate(year: parts.year ?? 0, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    var monthName: String {
        Self.monthNames.indices.contains(month - 1) ? tr(data: Self.monthNames[month - 1]) : ""
    }

    /// For example "1 Muxarram 1446 H" (Android: hijri_format).
    var formatted: String { tr("\(String(day)) \(monthName) \(String(year)) H") }
}
