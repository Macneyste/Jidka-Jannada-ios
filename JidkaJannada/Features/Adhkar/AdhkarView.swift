import SwiftUI

/// Adhkar one per page: a tap anywhere on the page counts, and a finished dhikr moves on (Android: AdhkarScreen).
struct AdhkarView: View {
    let repository: QuranRepository
    @State var period: AdhkarPeriod

    @Environment(AdhkarStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @State private var quran: [SurahText]?
    @State private var failed = false
    @State private var page: String?
    @State private var tapTick = 0
    @State private var doneTick = 0

    var body: some View {
        let items = AdhkarCatalog.items(for: period)
        VStack(spacing: 0) {
            periodBar
            if let quran {
                Text(tr("Maanta waad dhammaysay \(store.doneCount(period)) / \(items.count)"))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Palette.brownMid)
                    .padding(.top, 8)
                    .accessibilityIdentifier("adhkar.progress")
                TabView(selection: $page) {
                    ForEach(items) { item in
                        AdhkarPage(item: item, arabic: AdhkarCatalog.arabic(for: item, quran: quran) ?? "") {
                            count(item, in: items)
                        }
                        .tag(Optional(item.id))
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .id(period)
                counterBar(items)
            } else if failed {
                ContentUnavailableView(tr("Adkaarta lama furi karo."), systemImage: "exclamationmark.triangle")
            } else {
                ProgressView(tr("Waa la soo rarayaa…")).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Palette.cardCream)
        .navigationTitle(tr("Adkaar"))
        .tracksUsage(.adhkar)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(trigger: tapTick) { _, _ in settings.hapticsOn ? .impact(weight: .light) : nil }
        .sensoryFeedback(trigger: doneTick) { _, _ in settings.hapticsOn ? .success : nil }
        .task {
            guard quran == nil else { return }
            do {
                quran = try await repository.all()
                page = firstOpenPage(of: period)
            } catch {
                failed = true
            }
        }
    }

    // MARK: - Periods

    private var periodBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(AdhkarPeriod.allCases) { item in
                    let selected = item == period
                    Button {
                        page = firstOpenPage(of: item)
                        period = item
                    } label: {
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selected ? .white : Palette.brownInk)
                            .padding(.horizontal, 18)
                            .frame(minHeight: 48)
                            .background(RoundedRectangle(cornerRadius: 14).fill(selected ? Palette.green : Palette.creamPanel))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? Palette.green : Palette.line))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("adhkar.period.\(item.rawValue)")
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
        }
        .background(Palette.sand)
    }

    /// Starts at the first dhikr that is not done yet today.
    private func firstOpenPage(of period: AdhkarPeriod) -> String? {
        let items = AdhkarCatalog.items(for: period)
        return (items.first { !store.isDone($0) } ?? items.first)?.id
    }

    // MARK: - Counting

    private func count(_ item: AdhkarItem, in items: [AdhkarItem]) {
        guard !store.isDone(item) else { return }
        guard store.tap(item) else {
            tapTick += 1
            return
        }
        doneTick += 1
        guard let index = items.firstIndex(of: item), index + 1 < items.count else { return }
        let next = items[index + 1].id
        Task {
            // The check mark stays visible for a moment.
            try? await Task.sleep(for: .milliseconds(450))
            if page == item.id { withAnimation { page = next } }
        }
    }

    @ViewBuilder
    private func counterBar(_ items: [AdhkarItem]) -> some View {
        let index = items.firstIndex { $0.id == page } ?? 0
        if items.indices.contains(index) {
            let item = items[index]
            let progress = store.count(item), done = store.isDone(item)
            VStack(spacing: 2) {
                HStack {
                    pageButton(tr("‹ Hore"), to: index - 1, in: items).accessibilityIdentifier("adhkar.previous")
                    Button { count(item, in: items) } label: { CounterRing(progress: progress, goal: item.count, done: done) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(done ? tr("Waa la dhammeeyay") : tr("Tiri \(progress) / \(item.count)"))
                        .accessibilityIdentifier("adhkar.tap")
                    pageButton(tr("Xiga ›"), to: index + 1, in: items).accessibilityIdentifier("adhkar.next")
                }
                HStack(spacing: 12) {
                    Text("\(index + 1) / \(items.count)").font(.subheadline.monospacedDigit()).foregroundStyle(Palette.brownInk)
                    Button(tr("Dib u bilow")) { store.setDone(item, false) }
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44)
                        .disabled(progress == 0)
                }
            }
            .tint(Palette.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(Palette.sand)
        }
    }

    private func pageButton(_ title: String, to index: Int, in items: [AdhkarItem]) -> some View {
        Button {
            withAnimation { page = items[index].id }
        } label: {
            Text(title).font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 48).contentShape(Rectangle())
        }
        .disabled(!items.indices.contains(index))
    }
}

/// Round counter: repetitions with a ring around them, or a check mark.
private struct CounterRing: View {
    let progress: Int
    let goal: Int
    let done: Bool

    var body: some View {
        ZStack {
            Circle().fill(done ? Palette.green : Palette.cardCream)
            Circle().strokeBorder(Palette.line, lineWidth: 6)
            Circle().inset(by: 3)
                .trim(from: 0, to: CGFloat(progress) / CGFloat(max(goal, 1)))
                .stroke(Palette.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if done {
                Image(systemName: "checkmark").font(.largeTitle.bold()).foregroundStyle(.white)
            } else {
                Text("\(progress)/\(goal)")
                    .font(.title2.monospacedDigit())
                    .foregroundStyle(Palette.brownInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(12)
            }
        }
        .frame(width: 92, height: 92)
        .contentShape(Circle())
    }
}

private struct AdhkarPage: View {
    let item: AdhkarItem
    let arabic: String
    let onTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
                    // The whole page counts, also below a short text.
                    .contentShape(Rectangle())
                    .onTapGesture(perform: onTap)
                    .accessibilityAction(named: tr("Tiri dikrigan"), onTap)
            }
        }
    }

    private var content: some View {
        VStack(spacing: 14) {
            Text(tr(data: item.title)).font(.headline).foregroundStyle(Palette.green)
            Text(arabic)
                .font(item.isQuran ? .quran(size: 28) : .arabic(size: 28))
                .foregroundStyle(Palette.brownInk)
                .lineSpacing(12)
                .environment(\.layoutDirection, .rightToLeft)
            Text(tr(data: item.detail)).font(.subheadline).foregroundStyle(Palette.brownMid)
            if item.disputed {
                Text(tr("Fiiro: culimadu saxnimada xadiiskan way isku khilaafeen."))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.green)
            }
            if !item.reference.isEmpty {
                Text(item.reference).font(.footnote).foregroundStyle(Palette.brownMid)
            }
            }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: 720)
    }
}
