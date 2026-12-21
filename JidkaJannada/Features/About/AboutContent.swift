import Foundation

/// Licence texts bundled with the app (`Resources/Licenses`), as the OFL, Apache and MIT licences require.
enum BundledLicense: String, CaseIterable, Identifiable {
    case ofl = "OFL-Amiri"
    case apache = "Apache-2.0"
    case mit = "MIT-SeenArabic"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ofl: "SIL Open Font License 1.1 (Amiri)"
        case .apache: "Apache License 2.0 (muslim-data-flutter)"
        case .mit: "MIT License (Seen Arabic)"
        }
    }

    func text(bundle: Bundle = .main) -> String? {
        guard let url = bundle.url(forResource: rawValue, withExtension: "txt") else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }
}

/// Somali About, privacy and source texts (Android: about_app, privacy_body, about_sources).
enum AboutContent {
    struct Source: Hashable {
        let title: String
        let detail: String
    }

    static var app: String { tr("Jidka Jannada: app Islaami ah oo Soomaali ah, offline ah. Xayeysiis, akoon iyo raadraac ma laha.") }

    /// Android names Google's location service; on iOS the place name comes from Apple's.
    static var privacy: String { tr(data: privacySomali) }

    private static let privacySomali = "Ma lihin server aan xogtaada ku ururinno, mana jiraan xayeysiis, akoon ama raadraac. "
        + "Waqtiyada salaadda iyo Qibla waxaa lagu xisaabiyaa qalabkaaga. "
        + "Goobtaada qiyaasta ah waxaa la isticmaalaa oo kaliya marka aad doorato \"Isticmaal goobtayda\"; si magaca magaalada loo garto, "
        + "goobta waxaa la weydiiyaa adeegga goobaha ee telefoonka (Apple). "
        + "Marka aad furto \"Masjidka ku dhow\", goobta aad dooratay waxaa loo diraa Apple Maps si masaajidda loo raadiyo. "
        + "Ogeysiisyada salaadda waxaa jadwaleeya telefoonkaaga. "
        + "Akhriska, calaamadaha, tirinta, dejimaha iyo duada aad doorato qalabkaaga ayay ku kaydsan yihiin."

    static var sources: [Source] { [
        Source(title: tr("Qoraalka Quraanka"),
               detail: tr("Tanzil Project (tanzil.net) iyo quran-json, CC BY. Qoraalka lama beddelin.")),
        Source(title: tr("Bogagga Mushafka"),
               detail: tr("Bilowga 604-ta bog ee Mushafka Madiina: Tanzil quran-data, CC BY 3.0.")),
        Source(title: tr("Farta"),
               detail: tr("Amiri iyo Amiri Quran, The Amiri Project Authors, SIL OFL 1.1.")),
        Source(title: tr("Adkaarta"),
               detail: tr("Seen Arabic, Morning-And-Evening-Adhkar-DB (MIT) iyo my-prayers/muslim-data-flutter (Apache 2.0).")),
        Source(title: tr("Duada"),
               detail: tr("Duada Quraanka: Tanzil. Xisnul Muslim: my-prayers/muslim-data-flutter v2.7.0 (Apache 2.0), kaliya kuwa Al-Bukhari ama Muslim; tilmaamaha qaar waa laga saaray.")),
    ] }

    static var reviewNote: String { tr("Macnayaasha Soomaaliga ee duada, adkaarta iyo magacyada weli culimo ma hubin.") }

    static func versionLabel(bundle: Bundle = .main) -> String {
        let info = bundle.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? "?"
        guard let build = info["CFBundleVersion"] as? String else { return version }
        return "\(version) (\(build))"
    }
}
