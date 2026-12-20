import Foundation

/// Search normalisation shared by Names and Duas (Android: DuaSearch.normalize):
/// lower-case, drop Arabic diacritics, Quranic marks, tatweel, apostrophes and hyphens,
/// and fold alef and yaa variants.
enum ArabicSearch {
    static func normalize(_ text: String) -> String {
        var result = String.UnicodeScalarView()
        for scalar in text.lowercased().unicodeScalars {
            switch scalar.value {
            case 0x064B...0x065F, 0x06D6...0x06ED, 0x0670, 0x0640:
                continue
            case 0x0623, 0x0625, 0x0622, 0x0671:
                result.append(UnicodeScalar(0x0627)!)
            case 0x0649:
                result.append(UnicodeScalar(0x064A)!)
            case 0x0027, 0x2019, 0x002D:
                continue
            default:
                result.append(scalar)
            }
        }
        return String(result).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
