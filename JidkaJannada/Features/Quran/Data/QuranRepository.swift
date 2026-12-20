import Foundation

/// Loads the offline Quran text and Mushaf page table from the app bundle and caches them.
actor QuranRepository {
    enum LoadError: Error, Equatable {
        case missingResource(String)
    }

    private let bundle: Bundle
    private var textCache: [SurahText]?
    private var pagesCache: QuranPages?

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func all() throws -> [SurahText] {
        if let textCache { return textCache }
        let data = try Data(contentsOf: url(of: "quran", ext: "json"))
        let parsed = try QuranParser.parse(data)
        textCache = parsed
        return parsed
    }

    func surahs() throws -> [Surah] {
        try all().map(\.surah)
    }

    func surah(_ id: Int) throws -> SurahText? {
        let list = try all()
        guard (1...list.count).contains(id) else { return nil }
        return list[id - 1]
    }

    func pages() throws -> QuranPages {
        if let pagesCache { return pagesCache }
        let text = try String(contentsOf: url(of: "quran_pages", ext: "txt"), encoding: .utf8)
        let pages = QuranPages.parse(text)
        pagesCache = pages
        return pages
    }

    private func url(of name: String, ext: String) throws -> URL {
        guard let url = bundle.url(forResource: name, withExtension: ext) else {
            throw LoadError.missingResource("\(name).\(ext)")
        }
        return url
    }
}
