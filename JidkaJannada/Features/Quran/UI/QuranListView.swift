import SwiftUI

/// Surah and Juz index with search and "continue reading" (Android: QuranListScreen).
struct QuranListView: View {
    let repository: QuranRepository

    @Environment(ReadingStore.self) private var reading
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var surahs: [Surah] = []
    @State private var phase: LoadPhase = .loading
    @State private var query = ""
    @State private var mode: IndexMode = .surah
    @State private var showsListen = false
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 42

    enum LoadPhase { case loading, failed, loaded }

    enum IndexMode: String, CaseIterable, Identifiable {
        case surah, juz
        var id: String { rawValue }
        var title: String { self == .surah ? tr("Suurad") : tr("Juz") }
        var icon: String { self == .surah ? "book" : "square.3.layers.3d" }
    }

    /// Part of the backdrop that lies under the title, without the status and navigation bars.
    private static let headerHeight: CGFloat = 256

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                header
                tabs
                if mode == .surah { searchField }
                switch phase {
                case .loading: ProgressView(tr("Waa la soo rarayaa…")).padding(24)
                case .failed: failure
                case .loaded where mode == .surah: surahList
                case .loaded: juzList
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.immediately)
        .foregroundStyle(.white)
        .tint(QuranColors.arabic)
        .background {
            GeometryReader { proxy in
                let top = proxy.safeAreaInsets.top
                QuranHeaderBackdrop()
                    .frame(height: Self.headerHeight + top)
                    .offset(y: -top)
            }
            .background { QuranColors.background.ignoresSafeArea() }
        }
        // The page is dark in both appearances; the bar keeps its texts light and hides scrolled rows.
        .environment(\.colorScheme, .dark)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(
            LinearGradient(colors: [Color(rgb: 0x00402D), Color(rgb: 0x00402D).opacity(0)], startPoint: .top, endPoint: .bottom),
            for: .navigationBar
        )
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tracksUsage(.quran)
        .navigationDestination(for: VerseRef.self) { ref in
            ReaderView(repository: repository, start: ref)
        }
        .sheet(isPresented: $showsListen) { ListenSheet() }
        .task { if phase != .loaded { await load() } }
    }

    // MARK: - Header

    private var header: some View {
        // The button keeps its whole label and the title shrinks next to it; with very large text the
        // button goes under the title.
        let titleRow = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .lastTextBaseline, spacing: 12))
        return VStack(spacing: 14) {
            titleRow {
                Text(tr("Quraan"))
                    .font(.system(size: titleSize, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                ListenPill { showsListen = true }
                    .layoutPriority(1)
            }
            HStack(spacing: 8) {
                goldLine(from: .leading)
                RoundedRectangle(cornerRadius: 2).fill(QuranColors.gold).frame(width: 9, height: 9)
                goldLine(from: .trailing)
            }
            .accessibilityHidden(true)
        }
        .padding(.top, 54)
        .padding(.horizontal, 4)
    }

    private func goldLine(from start: UnitPoint) -> some View {
        LinearGradient(
            colors: [QuranColors.gold.opacity(0), QuranColors.gold],
            startPoint: start, endPoint: start == .leading ? .trailing : .leading
        )
        .frame(width: 110, height: 1)
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            ForEach(IndexMode.allCases) { item in
                let selected = item == mode
                Button { mode = item } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.icon)
                            .foregroundStyle(selected ? Color.white : QuranColors.arabic)
                            .accessibilityHidden(true)
                        Text(item.title).fontWeight(.semibold)
                    }
                    .font(.title3)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background {
                        if selected {
                            Capsule()
                                .fill(LinearGradient(colors: [Color(rgb: 0x00A06C), Color(rgb: 0x006846)], startPoint: .top, endPoint: .bottom))
                                .strokeBorder(QuranColors.goldLine, lineWidth: 1.5)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("quran.tab.\(item.rawValue)")
            }
        }
        .padding(3)
        .background(
            Capsule()
                .fill(LinearGradient(colors: [Color(rgb: 0x003323), Color(rgb: 0x00281C)], startPoint: .top, endPoint: .bottom))
                .strokeBorder(QuranColors.border)
        )
    }

    private var searchField: some View {
        HStack(spacing: 16) {
            Image(systemName: "magnifyingglass").foregroundStyle(QuranColors.lightGold).accessibilityHidden(true)
            TextField(tr("Raadi suurad"), text: $query, prompt: Text(tr("Raadi suurad")).foregroundStyle(QuranColors.secondary))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .accessibilityIdentifier("quran.search")
        }
        .font(.title3)
        .padding(.horizontal, 20)
        .frame(minHeight: 58)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: [Color(rgb: 0x00402D), Color(rgb: 0x003323)], startPoint: .leading, endPoint: .trailing))
                .strokeBorder(QuranColors.border)
        )
    }

    // MARK: - Lists

    @ViewBuilder
    private var surahList: some View {
        if query.isEmpty, let last = reading.lastRead, surahs.indices.contains(last.surah - 1) {
            NavigationLink(value: last) { ContinueCard(surah: surahs[last.surah - 1], verse: last.verse) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("quran.continue")
        }
        let filtered = QuranParser.filter(surahs, query: query)
        if filtered.isEmpty {
            Text(tr("Suurad lama helin.")).foregroundStyle(QuranColors.secondary).padding(24)
        }
        ForEach(filtered) { surah in
            NavigationLink(value: VerseRef(surah: surah.id, verse: 1)) {
                IndexCard(
                    number: surah.id,
                    title: surah.displayName,
                    detail: "\(tr("\(surah.verseCount) aayad")) · \(surah.isMakki ? tr("Makki") : tr("Madani"))",
                    arabic: surah.nameArabic
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("surah.\(surah.id)")
        }
    }

    private var juzList: some View {
        ForEach(Array(Juz.starts.enumerated()), id: \.offset) { index, start in
            NavigationLink(value: start) {
                IndexCard(
                    number: index + 1,
                    title: tr("Juz \(index + 1)"),
                    detail: surahs.indices.contains(start.surah - 1)
                        ? tr("Waxay ka bilaabataa \(surahs[start.surah - 1].displayName) · aayadda \(start.verse)")
                        : "",
                    arabic: nil
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("juz.\(index + 1)")
        }
    }

    private var failure: some View {
        VStack(spacing: 16) {
            Text(tr("Quraanka lama furi karo. Isku day mar kale."))
                .foregroundStyle(QuranColors.secondary)
                .multilineTextAlignment(.center)
            Button(tr("Isku day mar kale")) { Task { await load() } }
                .buttonStyle(.bordered)
        }
        .padding(24)
    }

    private func load() async {
        phase = .loading
        do {
            surahs = try await repository.surahs()
            phase = .loaded
        } catch {
            phase = .failed
        }
    }
}

/// One surah or juz: number in a gold star, name, details and the Arabic name.
struct IndexCard: View {
    let number: Int
    let title: String
    let detail: String
    let arabic: String?

    var body: some View {
        HStack(spacing: 14) {
            OctagramBadge(number: number)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title3.bold())
                Text(detail).font(.footnote).foregroundStyle(QuranColors.secondary)
            }
            Spacer(minLength: 8)
            if let arabic {
                Text(arabic)
                    .font(.arabic(size: 26))
                    .foregroundStyle(QuranColors.arabic)
                    .lineLimit(1)
                    .environment(\.layoutDirection, .rightToLeft)
            }
            Image(systemName: "chevron.forward")
                .font(.headline)
                .foregroundStyle(QuranColors.arabic)
                .accessibilityHidden(true)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 82)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(LinearGradient(colors: [Color(rgb: 0x00492F), Color(rgb: 0x003B28)], startPoint: .leading, endPoint: .trailing))
                .strokeBorder(LinearGradient(
                    colors: [QuranColors.gold.opacity(0.4), Color(rgb: 0x00C88A).opacity(0.33), QuranColors.gold.opacity(0.2)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
                .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
        )
        .contentShape(RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }
}

/// "Sii wad akhriska": opens the saved surah and verse.
struct ContinueCard: View {
    let surah: Surah
    let verse: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(tr("Sii wad akhriska")).font(.title2.bold()).lineLimit(2).minimumScaleFactor(0.7)
            HStack(spacing: 8) {
                Text(tr("\(surah.displayName) · aayadda \(verse)"))
                    .font(.headline)
                    .foregroundStyle(QuranColors.arabic)
                Spacer(minLength: 0)
                Text(surah.nameArabic)
                    .font(.arabic(size: 30))
                    .lineLimit(1)
                    .environment(\.layoutDirection, .rightToLeft)
            }
        }
        .foregroundStyle(.white)
        .padding(.leading, 118)
        .padding(.trailing, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
        .background {
            ZStack {
                LinearGradient(
                    colors: [Color(rgb: 0x005B3E), Color(rgb: 0x004A33), Color(rgb: 0x003D2B)],
                    startPoint: .leading, endPoint: .trailing
                )
                ContinueCardArt()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay {
            RoundedRectangle(cornerRadius: 28).strokeBorder(
                LinearGradient(colors: [QuranColors.lightGold, QuranColors.gold, QuranColors.gold.opacity(0.6)], startPoint: .top, endPoint: .bottom),
                lineWidth: 2
            )
        }
        .contentShape(RoundedRectangle(cornerRadius: 28))
        .accessibilityElement(children: .combine)
    }
}
