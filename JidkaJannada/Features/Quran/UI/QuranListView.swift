import SwiftUI

/// Surah and Juz index with search and "continue reading" (Android: QuranListScreen).
struct QuranListView: View {
    let repository: QuranRepository

    @Environment(ReadingStore.self) private var reading
    @State private var surahs: [Surah] = []
    @State private var phase: LoadPhase = .loading
    @State private var query = ""
    @State private var mode: IndexMode = .surah

    enum LoadPhase { case loading, failed, loaded }

    enum IndexMode: String, CaseIterable, Identifiable {
        case surah, juz
        var id: String { rawValue }
        var title: String { self == .surah ? tr("Suurad") : tr("Juz") }
    }

    var body: some View {
        content
            .background(Palette.creamPanel)
            .navigationTitle(tr("Quraan"))
            .tracksUsage(.quran)
            .navigationDestination(for: VerseRef.self) { ref in
                ReaderView(repository: repository, start: ref)
            }
            .task { if phase != .loaded { await load() } }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .loading:
            ProgressView(tr("Waa la soo rarayaa…"))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed:
            ContentUnavailableView {
                Label(tr("Quraanka lama furi karo. Isku day mar kale."), systemImage: "exclamationmark.triangle")
            } actions: {
                Button(tr("Isku day mar kale")) { Task { await load() } }
                    .buttonStyle(.borderedProminent)
            }
        case .loaded:
            list
        }
    }

    private var list: some View {
        List {
            Picker(tr("Tusmo"), selection: $mode) {
                ForEach(IndexMode.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .listRowBackground(Color.clear)

            if mode == .surah {
                if query.isEmpty, let last = reading.lastRead, surahs.indices.contains(last.surah - 1) {
                    Section {
                        NavigationLink(value: last) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(tr("Sii wad akhriska")).font(.headline).foregroundStyle(Palette.green)
                                Text(tr("\(surahs[last.surah - 1].displayName) · aayadda \(last.verse)"))
                                    .font(.subheadline).foregroundStyle(Palette.brownMid)
                            }
                        }
                        .accessibilityIdentifier("quran.continue")
                    }
                }
                let filtered = QuranParser.filter(surahs, query: query)
                if filtered.isEmpty {
                    Text(tr("Suurad lama helin.")).foregroundStyle(Palette.brownMid)
                }
                ForEach(filtered) { surah in
                    NavigationLink(value: VerseRef(surah: surah.id, verse: 1)) {
                        SurahRow(surah: surah)
                    }
                    .accessibilityIdentifier("surah.\(surah.id)")
                }
            } else {
                ForEach(Array(Juz.starts.enumerated()), id: \.offset) { index, start in
                    NavigationLink(value: start) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(tr("Juz \(index + 1)")).font(.headline).foregroundStyle(Palette.brownInk)
                            if surahs.indices.contains(start.surah - 1) {
                                Text(tr("Waxay ka bilaabataa \(surahs[start.surah - 1].displayName) · aayadda \(start.verse)"))
                                    .font(.subheadline).foregroundStyle(Palette.brownMid)
                            }
                        }
                    }
                    .accessibilityIdentifier("juz.\(index + 1)")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .searchable(text: $query, prompt: tr("Raadi suurad"))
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

private struct SurahRow: View {
    let surah: Surah

    var body: some View {
        HStack(spacing: 14) {
            Text("\(surah.id)")
                .font(.subheadline.monospacedDigit().weight(.semibold))
                .foregroundStyle(Palette.green)
                .frame(minWidth: 36, minHeight: 36)
                .background(Circle().fill(Palette.sand))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(surah.displayName).font(.headline).foregroundStyle(Palette.brownInk)
                Text("\(tr("\(surah.verseCount) aayad")) · \(surah.isMakki ? tr("Makki") : tr("Madani"))")
                    .font(.caption).foregroundStyle(Palette.brownMid)
            }
            Spacer(minLength: 8)
            Text(surah.nameArabic)
                .font(.arabic(size: 22))
                .foregroundStyle(Palette.green)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .accessibilityElement(children: .combine)
    }
}
