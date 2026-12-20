import CoreText
import SwiftUI
import UIKit

/// Bundled Amiri fonts (SIL OFL 1.1, see LICENSES.md), registered for this process at launch.
enum AppFonts {
    /// Amiri Quran: Quran text with full tajweed marks.
    static let quran = "AmiriQuran-Regular"
    /// Amiri: other Arabic text (adhkar, duas, names).
    static let arabic = "Amiri-Regular"

    private static let files = ["AmiriQuran", "Amiri-Regular"]

    /// Registers the bundled fonts. Returns the file names that could not be registered.
    @discardableResult
    static func registerAll(bundle: Bundle = .main) -> [String] {
        files.filter { name in
            guard let url = bundle.url(forResource: name, withExtension: "ttf") else { return true }
            var error: Unmanaged<CFError>?
            if CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) { return false }
            // Already registered (for example by an earlier call) is not a failure.
            if let cfError = error?.takeRetainedValue(),
               CFErrorGetCode(cfError) == CTFontManagerError.alreadyRegistered.rawValue {
                return false
            }
            return true
        }
    }

    static func isAvailable(_ postScriptName: String) -> Bool {
        UIFont(name: postScriptName, size: 12) != nil
    }
}

extension Font {
    /// Quran text that also follows Dynamic Type.
    static func quran(size: CGFloat) -> Font {
        .custom(AppFonts.quran, size: size, relativeTo: .title)
    }

    static func arabic(size: CGFloat) -> Font {
        .custom(AppFonts.arabic, size: size, relativeTo: .title2)
    }
}
