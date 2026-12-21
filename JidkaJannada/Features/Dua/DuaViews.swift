import SwiftUI
import UIKit

/// Dua library: categories, favourites and recent, with search (Android: DuaHomeScreen).
struct DuaHomeView: View {
    let repository: QuranRepository

    @Environment(DuaStore.self) private var store
    @State private var library: DuaLibrary?
    @State private var failed = false
    @State private var query = ""
    @State private var tab: Tab = .categories

    enum Tab: String, CaseIterable, Identifiable {
        case categories, favorites, recent
        var id: String { rawValue }

        var title: String {
            switch self {
            case .categories: tr("Qaybaha")
            case .favorites: tr("Kuwa la doortay")
            case .recent: tr("Dhawaan")
            }
        }
    }

    var body: some View {
        Group {
            if let library {
                list(library)
            } else if failed {
                ContentUnavailableView(tr("Ducooyinka lama furi karo."), systemImage: "exclamationmark.triangle")
            } else {
                ProgressView(tr("Waa la soo rarayaa…")).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Palette.creamPanel)
        .navigationTitle(tr("Dua"))
        .tracksUsage(.dua)
        .task { await load() }
    }

    private func list(_ library: DuaLibrary) -> some View {
        List {
            if !query.isEmpty {
                let results = DuaParser.filter(library.duas, query: query)
                if results.isEmpty { Text(tr("Waxba lama helin.")).foregroundStyle(Palette.brownMid) }
                ForEach(results) { DuaLink(dua: $0, list: results) }
            } else {
                Picker(tr("Dua"), selection: $tab) {
                    ForEach(Tab.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)

                switch tab {
                case .categories:
                    NavigationLink {
                        AdhkarView(repository: repository, period: .subax)
                    } label: {
                        CategoryRow(title: tr("Adkaarta Subax"), count: AdhkarCatalog.items(for: .subax).count, icon: "sunrise")
                    }
                    .accessibilityIdentifier("dua.adhkar.subax")
                    NavigationLink {
                        AdhkarView(repository: repository, period: .masaa)
                    } label: {
                        CategoryRow(title: tr("Adkaarta Masaa"), count: AdhkarCatalog.items(for: .masaa).count, icon: "sunset")
                    }
                    .accessibilityIdentifier("dua.adhkar.masaa")
                    NavigationLink {
                        DuaListView(title: tr("Duca Quraanka"), duas: library.quranDuas)
                    } label: {
                        CategoryRow(title: tr("Duca Quraanka"), count: library.quranDuas.count, icon: "book.fill")
                    }
                    .accessibilityIdentifier("dua.quran")
                    ForEach(library.categories) { category in
                        let duas = library.duas(in: category.id)
                        NavigationLink {
                            DuaListView(title: category.name.text, duas: duas)
                        } label: {
                            CategoryRow(title: category.name.text, count: duas.count, icon: "hands.sparkles")
                        }
                        .accessibilityIdentifier("dua.category.\(category.id)")
                    }
                case .favorites:
                    let favorites = library.duas.filter { store.favorites.contains($0.id) }
                    if favorites.isEmpty { Text(tr("Weli wax halkan kuma jiraan.")).foregroundStyle(Palette.brownMid) }
                    ForEach(favorites) { DuaLink(dua: $0, list: favorites) }
                case .recent:
                    let recent = store.recent.compactMap { id in library.duas.first { $0.id == id } }
                    if recent.isEmpty { Text(tr("Weli wax halkan kuma jiraan.")).foregroundStyle(Palette.brownMid) }
                    ForEach(recent) { DuaLink(dua: $0, list: recent) }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .searchable(text: $query, prompt: tr("Raadi duco"))
    }

    private func load() async {
        guard library == nil else { return }
        do {
            let quran = try await repository.all()
            library = try DuaParser.load(quran: quran)
        } catch {
            failed = true
        }
    }
}

private struct CategoryRow: View {
    let title: String
    let count: Int
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(Palette.green).frame(width: 28).accessibilityHidden(true)
            Text(title).foregroundStyle(Palette.brownInk)
            Spacer()
            Text("\(count)").font(.subheadline.monospacedDigit()).foregroundStyle(Palette.brownMid)
        }
    }
}

private struct DuaLink: View {
    let dua: Dua
    let list: [Dua]

    var body: some View {
        NavigationLink {
            DuaDetailView(duas: list, currentID: dua.id)
        } label: {
            DuaRow(dua: dua)
        }
        .accessibilityIdentifier("dua.\(dua.id)")
    }
}

private struct DuaRow: View {
    let dua: Dua

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(dua.arabic)
                .font(.arabic(size: 20))
                .foregroundStyle(Palette.green)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .multilineTextAlignment(.trailing)
            Text(dua.meaning.text).font(.subheadline).foregroundStyle(Palette.brownInk).lineLimit(2)
            Text(dua.sourceLine).font(.caption).foregroundStyle(Palette.brownMid)
        }
        .padding(.vertical, 4)
    }
}

struct DuaListView: View {
    let title: String
    let duas: [Dua]

    var body: some View {
        List(duas) { DuaLink(dua: $0, list: duas) }
            .scrollContentBackground(.hidden)
            .background(Palette.creamPanel)
            .navigationTitle(title)
            .tracksUsage(.dua)
    }
}

/// One dua with its counter, favourite, copy and share; "Ducada xigta ›" moves within the list.
struct DuaDetailView: View {
    let duas: [Dua]
    @State var currentID: String

    @Environment(DuaStore.self) private var store
    @State private var copied = false

    private var index: Int { duas.firstIndex { $0.id == currentID } ?? 0 }
    private var dua: Dua { duas[index] }

    var body: some View {
        let count = store.count(dua)
        let done = count >= dua.repeatCount
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(dua.arabic)
                    .font(dua.isQuran ? .quran(size: 28) : .arabic(size: 26))
                    .foregroundStyle(Palette.brownInk)
                    .lineSpacing(10)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .environment(\.layoutDirection, .rightToLeft)
                    .textSelection(.enabled)

                Text(dua.meaning.text).font(.body).foregroundStyle(Palette.brownInk)
                if dua.needsReview {
                    Text(tr("Macnuhu waa soo koobid aan weli culimo hubin."))
                        .font(.caption).foregroundStyle(Palette.brownMid)
                }
                Text(dua.sourceLine).font(.footnote.weight(.semibold)).foregroundStyle(Palette.green)

                Button {
                    if done {
                        if index < duas.count - 1 { move(1) } else { store.resetCount(dua) }
                    } else {
                        store.increment(dua)
                    }
                } label: {
                    Text(done ? (index < duas.count - 1 ? tr("Ducada xigta ›") : tr("Dib u bilow")) : "\(count) / \(dua.repeatCount)")
                        .font(.title3.weight(.semibold).monospacedDigit())
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.green)
                .accessibilityIdentifier("dua.counter")

                HStack(spacing: 12) {
                    Button {
                        store.toggleFavorite(dua.id)
                    } label: {
                        Label(store.favorites.contains(dua.id) ? tr("Ka saar kuwa la doortay") : tr("Ku dar kuwa la doortay"),
                              systemImage: store.favorites.contains(dua.id) ? "heart.fill" : "heart")
                    }
                    .accessibilityIdentifier("dua.favorite")
                    Spacer()
                    Button {
                        UIPasteboard.general.string = shareText
                        copied = true
                    } label: {
                        Label(copied ? tr("La koobiyay") : tr("Koobi"), systemImage: "doc.on.doc")
                    }
                    ShareLink(item: shareText) { Label(tr("Wadaag"), systemImage: "square.and.arrow.up") }
                }
                .labelStyle(.iconOnly)
                .font(.title3)
                .tint(Palette.green)

                HStack {
                    Button { move(-1) } label: { Image(systemName: "chevron.backward").frame(minWidth: 44, minHeight: 44) }
                        .disabled(index == 0)
                        .accessibilityLabel(tr("‹ Hore"))
                    Spacer()
                    Text("\(index + 1) / \(duas.count)").font(.footnote.monospacedDigit()).foregroundStyle(Palette.brownMid)
                    Spacer()
                    Button { move(1) } label: { Image(systemName: "chevron.forward").frame(minWidth: 44, minHeight: 44) }
                        .disabled(index >= duas.count - 1)
                        .accessibilityLabel(tr("Ducada xigta ›"))
                }
                .tint(Palette.green)
            }
            .padding(20)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .navigationBarTitleDisplayMode(.inline)
        .tracksUsage(.dua)
        .onAppear { store.markRecent(dua.id) }
        .onChange(of: currentID) { _, id in
            store.markRecent(id)
            copied = false
        }
    }

    private var shareText: String {
        "\(dua.arabic)\n\n\(dua.meaning.text)\n(\(dua.sourceLine))"
    }

    private func move(_ step: Int) {
        currentID = duas[min(max(index + step, 0), duas.count - 1)].id
    }
}
