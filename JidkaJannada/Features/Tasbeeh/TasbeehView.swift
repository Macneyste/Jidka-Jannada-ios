import SwiftUI

/// Tasbeeh: one tap is one count, 33 per dhikr, three jars (Android: TasbeehScreen).
struct TasbeehView: View {
    @Environment(TasbeehStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @State private var confirmReset = false
    @State private var tapTick = 0
    @State private var fillTick = 0

    var body: some View {
        let state = store.state
        let dhikr = store.current
        VStack(spacing: 16) {
            Text("DHIKRI \(state.index + 1) / \(Dhikrs.all.count) · \(state.counts[state.index])/\(dhikr.goal)")
                .font(.caption.weight(.bold))
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Capsule().fill(Palette.jarGold))
                .foregroundStyle(Palette.brownInk)

            if state.isComplete {
                completion(state)
            } else {
                counter(dhikr: dhikr, count: state.counts[state.index])
            }

            jars(state)

            HStack(spacing: 12) {
                Button("Dib u bilow") { confirmReset = true }
                    .buttonStyle(.bordered)
                    .disabled(state.total == 0)
                Button("Xiga ›") { store.skipToNext() }
                    .buttonStyle(.borderedProminent)
                    .disabled(state.isComplete)
            }
            .tint(Palette.green)
        }
        .padding(20)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.creamPanel)
        .navigationTitle("Tasbeeh")
        .tracksUsage(.tasbeeh)
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(trigger: tapTick) { _, _ in settings.hapticsOn ? .impact(weight: .light) : nil }
        .sensoryFeedback(trigger: fillTick) { _, _ in settings.hapticsOn ? .success : nil }
        .alert("Dib u bilow?", isPresented: $confirmReset) {
            Button("Dib u bilow", role: .destructive) { store.reset() }
            Button("Jooji", role: .cancel) {}
        } message: {
            Text("Saddexda dhikri ee silsiladda waa eber noqonayaan. Taariikhda maalinlaha ah ma baabbi'ayso.")
        }
    }

    private func counter(dhikr: Dhikr, count: Int) -> some View {
        Button {
            guard let outcome = store.tap() else { return }
            if outcome.jarFilled { fillTick += 1 } else { tapTick += 1 }
        } label: {
            VStack(spacing: 10) {
                Text(dhikr.arabic)
                    .font(.arabic(size: 40))
                    .foregroundStyle(Palette.green)
                Text(dhikr.nameSomali).font(.title2.bold()).foregroundStyle(Palette.brownInk)
                Text(dhikr.meaningSomali).font(.subheadline).foregroundStyle(Palette.brownMid)
                    .multilineTextAlignment(.center)
                Text("\(count)")
                    .font(.system(size: 64, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Palette.green)
                Text("Taabo si aad u tirisid").font(.footnote).foregroundStyle(Palette.brownMid)
            }
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 300)
            .background(RoundedRectangle(cornerRadius: 26).fill(Palette.cardCream))
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(Palette.line))
            .contentShape(RoundedRectangle(cornerRadius: 26))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Tasbeeh. Taabo si aad u tirisid. \(dhikr.nameSomali), \(count) ka mid ah \(dhikr.goal)")
        .accessibilityIdentifier("tasbeeh.tap")
    }

    private func completion(_ state: TasbeehState) -> some View {
        VStack(spacing: 10) {
            Text("DHAMMAYSTIRAN · \(state.total) / \(state.totalGoal)").font(.headline).foregroundStyle(Palette.green)
            Text("Taqabbal Allaahu minnaa wa minkum").font(.title3.italic()).foregroundStyle(Palette.brownInk)
            Text("Allaah ha na aqbalo, idinkana ha aqbalo").font(.subheadline).foregroundStyle(Palette.brownMid)
            Button("Dib u bilow") { store.reset() }
                .buttonStyle(.borderedProminent)
                .tint(Palette.green)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, minHeight: 300)
        .background(RoundedRectangle(cornerRadius: 26).fill(Palette.cardCream))
        .accessibilityIdentifier("tasbeeh.complete")
    }

    private func jars(_ state: TasbeehState) -> some View {
        HStack(spacing: 12) {
            ForEach(Array(Dhikrs.all.enumerated()), id: \.element.id) { index, dhikr in
                let fraction = Double(state.counts[index]) / Double(dhikr.goal)
                VStack(spacing: 4) {
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 12).stroke(Palette.line, lineWidth: 2)
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(rgb: dhikr.colorRGB))
                            .frame(height: 70 * fraction)
                    }
                    .frame(width: 52, height: 70)
                    Text("\(state.counts[index])/\(dhikr.goal)").font(.caption.monospacedDigit())
                        .foregroundStyle(index == state.index ? Palette.green : Palette.brownMid)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(dhikr.nameSomali): \(state.counts[index]) ka mid ah \(dhikr.goal)")
            }
        }
    }
}
