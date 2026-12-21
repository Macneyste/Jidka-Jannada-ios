import SwiftUI

/// Adhkar one per page with tap-to-count and auto-advance (Android: AdhkarScreen).
struct AdhkarView: View {
    let repository: QuranRepository
    @State var period: AdhkarPeriod

    @Environment(AdhkarStore.self) private var store
    @State private var quran: [SurahText]?
    @State private var failed = false
    @State private var page: String?

    var body: some View {
        let items = AdhkarCatalog.items(for: period)
        VStack(spacing: 12) {
            Picker(tr("Adkaar"), selection: $period) {
                ForEach(AdhkarPeriod.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            Text("\(store.doneCount(period)) / \(items.count) · \(tr("Waa la dhammeeyay"))")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(Palette.brownMid)
                .accessibilityIdentifier("adhkar.progress")

            if let quran {
                TabView(selection: $page) {
                    ForEach(items) { item in
                        AdhkarCard(
                            item: item,
                            arabic: AdhkarCatalog.arabic(for: item, quran: quran) ?? "",
                            count: store.count(item),
                            done: store.isDone(item),
                            onTap: { tap(item, in: items) },
                            onUndo: { store.setDone(item, false) }
                        )
                        .tag(Optional(item.id))
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            } else if failed {
                ContentUnavailableView(tr("Adkaarta lama furi karo."), systemImage: "exclamationmark.triangle")
            } else {
                ProgressView().frame(maxHeight: .infinity)
            }
        }
        .padding(.top, 8)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Adkaar"))
        .tracksUsage(.adhkar)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: period) { _, newValue in page = AdhkarCatalog.items(for: newValue).first?.id }
        .task {
            guard quran == nil else { return }
            do {
                quran = try await repository.all()
                page = items.first?.id
            } catch {
                failed = true
            }
        }
    }

    private func tap(_ item: AdhkarItem, in items: [AdhkarItem]) {
        guard store.tap(item), let index = items.firstIndex(of: item), index + 1 < items.count else { return }
        withAnimation { page = items[index + 1].id }
    }
}

private struct AdhkarCard: View {
    let item: AdhkarItem
    let arabic: String
    let count: Int
    let done: Bool
    let onTap: () -> Void
    let onUndo: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(tr(data: item.title)).font(.title3.bold()).foregroundStyle(Palette.brownInk)
                    Spacer()
                    if done {
                        Button(action: onUndo) {
                            Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Palette.green)
                        }
                        .accessibilityLabel(tr("Waa la dhammeeyay"))
                    }
                }
                Text(arabic)
                    .font(item.isQuran ? .quran(size: 26) : .arabic(size: 24))
                    .foregroundStyle(Palette.green)
                    .lineSpacing(10)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .environment(\.layoutDirection, .rightToLeft)
                Text(tr(data: item.detail)).font(.body).foregroundStyle(Palette.brownInk)
                if !item.reference.isEmpty {
                    Text(item.reference).font(.caption).foregroundStyle(Palette.brownMid)
                }
                if item.disputed {
                    Label(tr("Fiiro: culimadu saxnimada xadiiskan way isku khilaafeen."), systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(Palette.errorRed)
                }
                Button(action: onTap) {
                    Text(done ? tr("Waa la dhammeeyay") : tr("Tiri \(count) / \(item.count)"))
                        .font(.title3.weight(.semibold).monospacedDigit())
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.green)
                .disabled(done)
                .accessibilityIdentifier("adhkar.tap")
            }
            .padding(20)
            .background(RoundedRectangle(cornerRadius: 22).fill(Palette.cardCream))
            .padding(.horizontal, 16)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
    }
}
