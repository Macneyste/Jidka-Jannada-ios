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
    @Environment(\.dynamicTypeSize) private var typeSize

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
        .background {
            // The mosque stands beside the large title and slides behind the bar when the page scrolls.
            GeometryReader { proxy in
                MosqueSkyline(color: Palette.skyline)
                    .frame(width: proxy.size.width * 0.62, height: 84)
                    .frame(width: proxy.size.width, alignment: .trailing)
                    .offset(y: -84)
            }
            .mirroredArtwork()
            .background(Palette.creamPanel.ignoresSafeArea())
        }
        .navigationTitle(tr("Dua"))
        .tracksUsage(.dua)
        .task { await load() }
    }

    private func list(_ library: DuaLibrary) -> some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                SearchBox(prompt: tr("Raadi duco"), text: $query, identifier: "dua.search")
                if query.isEmpty {
                    Picker(tr("Dua"), selection: $tab) {
                        ForEach(Tab.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.vertical, 6)
                    switch tab {
                    case .categories:
                        grid(library)
                    case .favorites:
                        rows(library.duas.filter { store.favorites.contains($0.id) }, empty: tr("Weli wax halkan kuma jiraan."))
                    case .recent:
                        rows(store.recent.compactMap { id in library.duas.first { $0.id == id } }, empty: tr("Weli wax halkan kuma jiraan."))
                    }
                } else {
                    rows(DuaParser.filter(library.duas, query: query), empty: tr("Waxba lama helin."))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.immediately)
    }

    @ViewBuilder
    private func rows(_ duas: [Dua], empty: String) -> some View {
        if duas.isEmpty {
            Text(empty).foregroundStyle(Palette.brownMid).multilineTextAlignment(.center).padding(24)
        }
        ForEach(duas) { DuaLink(dua: $0, list: duas) }
    }

    /// Morning, evening and Quranic duas first, then the fifteen topics (Android: CategoryGrid).
    private func grid(_ library: DuaLibrary) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: typeSize.isAccessibilitySize ? 1 : 3)
        return LazyVGrid(columns: columns, spacing: 8) {
            NavigationLink {
                AdhkarView(repository: repository, period: .subax)
            } label: {
                CategoryTile(title: tr("Adkaarta Subax"), icon: DuaIcons.subax)
            }
            .accessibilityIdentifier("dua.adhkar.subax")
            NavigationLink {
                AdhkarView(repository: repository, period: .masaa)
            } label: {
                CategoryTile(title: tr("Adkaarta Masaa"), icon: DuaIcons.masaa)
            }
            .accessibilityIdentifier("dua.adhkar.masaa")
            NavigationLink {
                DuaListView(title: tr("Duca Quraanka"), duas: library.quranDuas)
            } label: {
                CategoryTile(title: tr("Duca Quraanka"), icon: DuaIcons.quran)
            }
            .accessibilityIdentifier("dua.quran")
            ForEach(library.categories) { category in
                NavigationLink {
                    DuaListView(title: category.name.text, duas: library.duas(in: category.id))
                } label: {
                    CategoryTile(title: category.name.text, icon: DuaIcons.symbol(for: category.id))
                }
                .accessibilityIdentifier("dua.category.\(category.id)")
            }
        }
        .buttonStyle(.plain)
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

/// One symbol for each category (Android: categoryIcon).
enum DuaIcons {
    static let subax = "sunrise"
    static let masaa = "moon.stars"
    static let quran = "book"

    static let categories = [
        "safar": "airplane", "salaad": "building.columns", "caafimaad": "cross.case", "walwal": "heart",
        "mahad": "face.smiling", "istaqfaar": "drop", "qoys": "person.3", "rizqi": "leaf", "aakhiro": "globe",
        "nabiyo": "text.book.closed", "maalinle": "calendar", "cunto": "fork.knife", "cimilo": "cloud.rain",
        "geeri": "hourglass", "xaj": "cube",
    ]

    static func symbol(for category: String) -> String { categories[category] ?? "hands.sparkles" }
}

private struct CategoryTile: View {
    let title: String
    let icon: String
    @ScaledMetric(relativeTo: .subheadline) private var iconHeight: CGFloat = 34

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(Palette.green)
                .frame(height: iconHeight)
                .accessibilityHidden(true)
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.brownInk)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 100)
        .background(RoundedRectangle(cornerRadius: 16).fill(Palette.cardCream).shadow(color: .black.opacity(0.12), radius: 2, y: 1))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Palette.line))
        .contentShape(RoundedRectangle(cornerRadius: 16))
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
        .buttonStyle(.plain)
        .accessibilityIdentifier("dua.\(dua.id)")
    }
}

private struct DuaRow: View {
    let dua: Dua

    var body: some View {
        // Meaning and source only, as on Android; the Arabic is on the page behind it.
        CreamCard {
            Text(dua.meaning.text).font(.body).foregroundStyle(Palette.brownInk).lineLimit(2).multilineTextAlignment(.leading)
            Text(dua.sourceLine).font(.caption.weight(.medium)).foregroundStyle(Palette.brownMid)
        }
        .contentShape(Rectangle())
    }
}

struct DuaListView: View {
    let title: String
    let duas: [Dua]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(duas) { DuaLink(dua: $0, list: duas) }
            }
            .padding(16)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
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
                CreamCard {
                    Text(dua.arabic)
                        .font(dua.isQuran ? .quran(size: 28) : .arabic(size: 28))
                        .foregroundStyle(Palette.brownInk)
                        .lineSpacing(10)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .environment(\.layoutDirection, .rightToLeft)
                        .textSelection(.enabled)
                    Text(dua.meaning.text).font(.body).foregroundStyle(Palette.brownInk).padding(.top, 4)
                    Text(dua.sourceLine).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.green).padding(.top, 4)
                    if dua.needsReview {
                        Text(tr("Macnuhu waa soo koobid aan weli culimo hubin."))
                            .font(.caption).foregroundStyle(Palette.brownMid)
                    }
                }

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
