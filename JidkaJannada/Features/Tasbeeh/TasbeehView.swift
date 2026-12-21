import SwiftUI

/// Tasbeeh: one tap is one count, 33 per dhikr, with beads and three jars (Android: TasbeehScreen).
struct TasbeehView: View {
    @Environment(TasbeehStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmReset = false
    @State private var tapTick = 0
    @State private var fillTick = 0

    var body: some View {
        let state = store.state
        let color = Color(rgb: store.current.colorRGB)
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 10) {
                    if state.isComplete {
                        GrowingTree().frame(minHeight: 200, maxHeight: .infinity)
                        completion(state)
                    } else {
                        counting(state, color: color)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            // The page takes a little of the colour of the dhikr; it changes slowly and never flashes.
            Palette.creamPanel.overlay(color.opacity(0.10))
                .animation(.easeInOut(duration: 0.8), value: state.index)
                .ignoresSafeArea()
        }
        .navigationTitle(tr("Tasbeeh"))
        .tracksUsage(.tasbeeh)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(trigger: tapTick) { _, _ in settings.hapticsOn ? .impact(weight: .light) : nil }
        .sensoryFeedback(trigger: fillTick) { _, _ in settings.hapticsOn ? .success : nil }
        .alert(tr("Dib u bilow?"), isPresented: $confirmReset) {
            Button(tr("Dib u bilow"), role: .destructive) { store.reset() }
            Button(tr("Jooji"), role: .cancel) {}
        } message: {
            Text(tr("Saddexda dhikri ee silsiladda waa eber noqonayaan. Taariikhda maalinlaha ah ma baabbi'ayso."))
        }
    }

    @ViewBuilder
    private func counting(_ state: TasbeehState, color: Color) -> some View {
        let dhikr = store.current
        Text(tr("DHIKRI \(state.index + 1) / \(Dhikrs.all.count) · \(state.counts[state.index])/\(dhikr.goal)"))
            .font(.subheadline.weight(.semibold).monospacedDigit())
            .foregroundStyle(Color(rgb: 0x2F2418))
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .background(Capsule().fill(Palette.jarGold))
        ZStack { DhikrHeader(dhikr: dhikr).id(dhikr.id).transition(.opacity) }
            .animation(.easeInOut(duration: 0.8), value: dhikr.id)
        BeadString(shift: Double(state.total), color: color)
            .frame(minHeight: 84, maxHeight: .infinity)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: state.total)
        jars(state).frame(minHeight: 132, maxHeight: .infinity)

        let count = state.counts[state.index]
        Button {
            guard let outcome = store.tap() else { return }
            if outcome.jarFilled { fillTick += 1 } else { tapTick += 1 }
        } label: {
            Text(tr("Taabo si aad u tirisid"))
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(RoundedRectangle(cornerRadius: 26).fill(Palette.green))
                .contentShape(RoundedRectangle(cornerRadius: 26))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tr("Tasbeeh. Taabo si aad u tirisid. \(dhikr.name), \(count) ka mid ah \(dhikr.goal)"))
        .accessibilityIdentifier("tasbeeh.tap")

        HStack(spacing: 12) {
            Button(tr("Dib u bilow")) { confirmReset = true }.disabled(state.total == 0)
            Button(tr("Xiga ›")) { store.skipToNext() }
        }
        .buttonStyle(OutlinedButtonStyle())
    }

    private func jars(_ state: TasbeehState) -> some View {
        HStack(spacing: 12) {
            ForEach(Array(Dhikrs.all.enumerated()), id: \.element.id) { index, dhikr in
                let count = state.counts[index], full = state.isFull(index)
                let color = Color(rgb: dhikr.colorRGB)
                VStack(spacing: 2) {
                    JarArt(count: count, goal: dhikr.goal, color: color, drop: Double(count))
                        .animation(reduceMotion ? nil : .spring(response: 0.35, dampingFraction: 0.6), value: count)
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(color).opacity(full ? 1 : 0)
                    Text(full ? tr("Dhammaad") : dhikr.name).font(.caption).lineLimit(1).minimumScaleFactor(0.7)
                    Text("\(count) / \(dhikr.goal)").font(.subheadline.weight(.semibold).monospacedDigit())
                }
                .foregroundStyle(Palette.brownInk)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(tr("\(dhikr.name): \(count) ka mid ah \(dhikr.goal)"))
            }
        }
    }

    private func completion(_ state: TasbeehState) -> some View {
        VStack(spacing: 6) {
            Text(tr("DHAMMAYSTIRAN · \(state.total) / \(state.totalGoal)")).font(.headline).foregroundStyle(Palette.sun)
            Text(verbatim: "تَقَبَّلَ ٱللَّهُ مِنَّا وَمِنْكُمْ").font(.arabic(size: 30))
            Text(tr("Taqabbal Allaahu minnaa wa minkum")).font(.subheadline.weight(.semibold))
            Text(tr("Allaah ha na aqbalo, idinkana ha aqbalo")).font(.subheadline)
            Text(tr("Wareegyada la dhammeeyay: \(state.totalCompleted)")).font(.footnote)
            Button(tr("Dib u bilow")) { store.reset() }
                .buttonStyle(FilledButtonStyle())
                .fixedSize()
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 26).fill(Palette.greenDeep))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tasbeeh.complete")
    }
}

/// Arabic, English and local names with the meaning (Android: DhikrHeader).
private struct DhikrHeader: View {
    let dhikr: Dhikr

    var body: some View {
        VStack(spacing: 2) {
            Text(dhikr.arabic).font(.arabic(size: 32))
            Text(dhikr.english).font(.title2.bold())
            if dhikr.name.lowercased() != dhikr.english.lowercased() { Text(dhikr.name).font(.callout) }
            Text(dhikr.meaning == dhikr.meaningEnglish ? dhikr.meaning : "\(dhikr.meaningEnglish) · \(dhikr.meaning)")
                .font(.footnote)
                .foregroundStyle(Palette.brownMid)
        }
        .foregroundStyle(Palette.brownInk)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}
