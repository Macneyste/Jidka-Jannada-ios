import Foundation

/// Addresses used by the menu (Android: constants in more/DrawerMenu).
enum AppLinks {
    static let contactEmail = "hello@macneyste.com"
    static let website = URL(string: "https://jidkajannada.macneyste.com")!
    static let privacy = URL(string: "https://jidkajannada.macneyste.com/privacy.html")!
    /// The developer's other apps on Google Play.
    static let androidApps = URL(string: "https://play.google.com/store/search?q=pub:Somast&c=apps")!

    /// Shares the public site until the app has an App Store page.
    static let shareText = "Jidka Jannada: https://jidkajannada.macneyste.com"

    /// Opens the user's mail app with the subject filled in.
    static func email(subject: String) -> URL {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = contactEmail
        components.queryItems = [URLQueryItem(name: "subject", value: subject)]
        return components.url!
    }
}
