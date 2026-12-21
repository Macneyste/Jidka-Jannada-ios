import SwiftUI

/// Mushaf reader: 604 pages turned right-to-left. A tap shows or hides the bars
/// (Android: ReaderScreen). The first verse of the settled page is saved as the last read.
struct ReaderView: View {
    let repository: QuranRepository
    let start: VerseRef

    @Environment(ReadingStore.self) private var reading
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var content: Content?
    @State private var failed = false
    @State private var pageID: Int?
    @State private var showBars = false
    @State private var selected: VerseRef?
    @State private var showIndex = false
    @State private var showMemorize = false

    struct Content {
        let surahs: [SurahText]
        let pages: QuranPages

        func segments(ofPage page: Int) -> [QuranPages.Segment] {
            pages.segments(ofPage: page) { surahs[$0 - 1].verses.count }
        }
    }

    private var isDark: Bool { reading.readerDark || colorScheme == .dark }
    private var colors: PageColors { isDark ? .dark : .light }

    var body: some View {
        ZStack {
            colors.paper.ignoresSafeArea()
            if let content {
                pager(content)
            } else if failed {
                ContentUnavailableView {
                    Label(tr("Quraanka lama furi karo. Isku day mar kale."), systemImage: "exclamationmark.triangle")
                } actions: {
                    Button(tr("Dib u noqo")) { dismiss() }
                }
            } else {
                ProgressView(tr("Waa la soo rarayaa…"))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .tracksUsage(.quran)
        .statusBarHidden(!showBars)
        .task { await load() }
    }

    private func pager(_ content: Content) -> some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(0..<content.pages.count, id: \.self) { page in
                        MushafPageView(
                            pageNumber: page + 1,
                            segments: content.segments(ofPage: page),
                            surahs: content.surahs,
                            fontSize: CGFloat(reading.fontSize),
                            colors: colors,
                            bookmark: reading.bookmark
                        )
                        .containerRelativeFrame([.horizontal, .vertical])
                        .contentShape(Rectangle())
                        .onTapGesture { toggleBars() }
                        .id(page)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $pageID)
            .scrollIndicators(.hidden)
            // Mushaf order: the next page lies to the left.
            .environment(\.layoutDirection, .rightToLeft)
            .onAppear { if let pageID { proxy.scrollTo(pageID) } }
        }
        .overlay(alignment: .top) {
            if showBars { topBar(content) }
        }
        .overlay(alignment: .bottom) {
            if showBars { bottomBar(content) }
        }
        .onChange(of: pageID) { _, page in
            if let page { reading.setLastRead(content.pages.firstVerse(ofPage: page)) }
        }
        .sheet(isPresented: $showIndex) {
            ReaderIndexView(surahs: content.surahs) { goTo($0, in: content) }
        }
        .sheet(isPresented: $showMemorize) {
            MemorizeSheet(segments: content.segments(ofPage: currentPage), surahs: content.surahs)
                .presentationDetents([.medium, .large])
        }
    }

    private var currentPage: Int { pageID ?? 0 }

    /// The verse actions apply to: the opened or chosen verse if it is on this page, else the page's first verse.
    private func target(_ content: Content) -> VerseRef {
        if let selected, content.pages.pageOf(selected) == currentPage { return selected }
        return content.pages.firstVerse(ofPage: currentPage)
    }

    private func topBar(_ content: Content) -> some View {
        let first = content.pages.firstVerse(ofPage: currentPage)
        return HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.backward").font(.title3.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(tr("Dib u noqo"))
            .accessibilityIdentifier("reader.back")
            VStack(alignment: .leading, spacing: 2) {
                Text(content.surahs[first.surah - 1].surah.displayName).font(.headline)
                Text("\(tr("Bog \(currentPage + 1)")) · \(tr("Juz \(Juz.of(first))"))").font(.caption)
            }
            Spacer()
            Button { showIndex = true } label: {
                Image(systemName: "list.bullet").font(.title3).frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(tr("Tusmo"))
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 6)
        .foregroundStyle(.white)
        .background(Palette.greenDeep.opacity(0.95).ignoresSafeArea(edges: .top))
    }

    private func bottomBar(_ content: Content) -> some View {
        let verse = target(content)
        let surah = content.surahs[verse.surah - 1]
        let isBookmarked = reading.bookmark == verse
        return VStack(spacing: 8) {
            Text("\(surah.surah.displayName) \(verse.surah):\(verse.verse)")
                .font(.subheadline.weight(.semibold))
            HStack(spacing: 4) {
                barButton("textformat.size.smaller", tr("Yaree qoraalka")) { reading.makeTextSmaller() }
                    .disabled(reading.fontSize <= ReadingStore.fontSizeRange.lowerBound)
                barButton("textformat.size.larger", tr("Weynee qoraalka")) { reading.makeTextBigger() }
                    .disabled(reading.fontSize >= ReadingStore.fontSizeRange.upperBound)
                barButton(isBookmarked ? "bookmark.fill" : "bookmark", tr("Keydi calaamad")) {
                    reading.toggleBookmark(verse)
                }
                .accessibilityValue(isBookmarked ? tr("La kaydiyay") : "")
                barButton("arrow.uturn.forward", tr("Tag calaamadda")) {
                    if let mark = reading.bookmark { goTo(mark, in: content) }
                }
                .disabled(reading.bookmark == nil)
                ShareLink(item: MushafText.shareText(surah: surah, verse: verse.verse)) {
                    Image(systemName: "square.and.arrow.up").frame(maxWidth: .infinity, minHeight: 44)
                }
                .simultaneousGesture(TapGesture().onEnded { reading.recordShare() })
                .accessibilityLabel(tr("Wadaag"))
                barButton(reading.readerDark ? "sun.max" : "moon", tr("Midabka")) { reading.toggleReaderDark() }
                barButton("checkmark.circle", tr("Waan xifdiyay")) { showMemorize = true }
                    .accessibilityIdentifier("reader.memorize")
            }
            .font(.title3)
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .foregroundStyle(.white)
        .background(Palette.greenDeep.opacity(0.95).ignoresSafeArea(edges: .bottom))
    }

    private func barButton(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).frame(maxWidth: .infinity, minHeight: 44)
        }
        .accessibilityLabel(label)
    }

    private func toggleBars() {
        withAnimation(.easeInOut(duration: 0.2)) { showBars.toggle() }
        if !showBars { selected = nil }
    }

    private func goTo(_ ref: VerseRef, in content: Content) {
        selected = ref.verse > 1 ? ref : nil
        pageID = content.pages.pageOf(ref)
    }

    private func load() async {
        guard content == nil else { return }
        do {
            let loaded = Content(surahs: try await repository.all(), pages: try await repository.pages())
            let page = loaded.pages.pageOf(start)
            selected = start.verse > 1 ? start : nil
            pageID = page
            content = loaded
            // As on Android, the opened page counts as read even before any page turn.
            reading.setLastRead(loaded.pages.firstVerse(ofPage: page))
        } catch {
            failed = true
        }
    }
}

/// "Waan xifdiyay": tick the verses on this page memorised today. It does not mark the page
/// (Android: MemorizeDialog).
private struct MemorizeSheet: View {
    let segments: [QuranPages.Segment]
    let surahs: [SurahText]

    @Environment(JourneyStore.self) private var journey
    @Environment(\.dismiss) private var dismiss

    private var verses: [VerseRef] {
        segments.flatMap { segment in segment.verses.map { VerseRef(surah: segment.surah, verse: $0) } }
    }

    var body: some View {
        let _ = journey.revision
        let memorized = journey.memorizedToday
        NavigationStack {
            List(verses, id: \.self) { ref in
                let done = memorized.contains("\(ref.surah):\(ref.verse)")
                Button { journey.toggleMemorized(ref) } label: {
                    HStack {
                        Text("\(surahs[ref.surah - 1].surah.displayName) \(ref.surah):\(ref.verse)")
                            .foregroundStyle(.primary)
                        Spacer()
                        if done {
                            Image(systemName: "checkmark").foregroundStyle(Palette.green)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .accessibilityValue(done ? tr("La xifdiyay") : "")
                .accessibilityIdentifier("memorize.\(ref.surah).\(ref.verse)")
            }
            .navigationTitle(tr("Aayadaha aad maanta xifdisay"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(tr("Hagaag")) { dismiss() }
                }
            }
        }
    }
}

/// "Tusmo": jump to a surah or juz from inside the reader.
private struct ReaderIndexView: View {
    let surahs: [SurahText]
    let onSelect: (VerseRef) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showJuz = false

    var body: some View {
        NavigationStack {
            List {
                Picker(tr("Tusmo"), selection: $showJuz) {
                    Text(tr("Suurad")).tag(false)
                    Text(tr("Juzyada")).tag(true)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                if showJuz {
                    ForEach(Array(Juz.starts.enumerated()), id: \.offset) { index, start in
                        Button(tr("Juz \(index + 1)")) { choose(start) }
                    }
                } else {
                    ForEach(surahs, id: \.surah.id) { item in
                        Button("\(item.surah.id). \(item.surah.displayName)") {
                            choose(VerseRef(surah: item.surah.id, verse: 1))
                        }
                    }
                }
            }
            .navigationTitle(tr("Tusmo"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(tr("Xir")) { dismiss() }
                }
            }
        }
    }

    private func choose(_ ref: VerseRef) {
        onSelect(ref)
        dismiss()
    }
}
