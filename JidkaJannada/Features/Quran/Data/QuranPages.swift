import Foundation

/// The 604 pages of the Madinah Mushaf, each identified by the verse it starts with.
/// Data: `quran_pages.txt`, taken from Tanzil `quran-data.xml` (CC BY 3.0).
struct QuranPages: Sendable {
    struct Segment: Equatable, Sendable {
        let surah: Int
        let verses: ClosedRange<Int>
    }

    let starts: [VerseRef]

    var count: Int { starts.count }

    static func parse(_ text: String) -> QuranPages {
        let starts = text.split(whereSeparator: \.isNewline).compactMap { line -> VerseRef? in
            let parts = line.trimmingCharacters(in: .whitespaces).split(separator: ":")
            guard parts.count == 2, let surah = Int(parts[0]), let verse = Int(parts[1]) else { return nil }
            return VerseRef(surah: surah, verse: verse)
        }
        return QuranPages(starts: starts)
    }

    /// Zero-based page index containing the verse.
    func pageOf(_ ref: VerseRef) -> Int {
        var low = 0
        var high = starts.count - 1
        while low < high {
            let mid = (low + high + 1) / 2
            if starts[mid] <= ref { low = mid } else { high = mid - 1 }
        }
        return low
    }

    func firstVerse(ofPage page: Int) -> VerseRef {
        starts[min(max(page, 0), starts.count - 1)]
    }

    /// Surah segments shown on a page; `verseCount` gives the number of verses per surah.
    func segments(ofPage page: Int, verseCount: (Int) -> Int) -> [Segment] {
        let first = firstVerse(ofPage: page)
        let next = page + 1 < starts.count ? starts[page + 1] : nil
        var result: [Segment] = []
        var surah = first.surah
        var verse = first.verse
        while surah <= 114 {
            if let next, surah == next.surah {
                if next.verse > verse { result.append(Segment(surah: surah, verses: verse...(next.verse - 1))) }
                break
            }
            result.append(Segment(surah: surah, verses: verse...verseCount(surah)))
            surah += 1
            verse = 1
        }
        return result
    }
}

/// Start of each of the 30 juz (standard division).
enum Juz {
    static let starts: [VerseRef] = [
        (1, 1), (2, 142), (2, 253), (3, 93), (4, 24), (4, 148), (5, 82), (6, 111), (7, 88), (8, 41),
        (9, 93), (11, 6), (12, 53), (15, 1), (17, 1), (18, 75), (21, 1), (23, 1), (25, 21), (27, 56),
        (29, 46), (33, 31), (36, 28), (39, 32), (41, 47), (46, 1), (51, 31), (58, 1), (67, 1), (78, 1),
    ].map { VerseRef(surah: $0.0, verse: $0.1) }

    static let count = 30

    /// Juz number (1...30) containing the verse.
    static func of(_ ref: VerseRef) -> Int {
        (starts.lastIndex { $0 <= ref } ?? 0) + 1
    }
}
