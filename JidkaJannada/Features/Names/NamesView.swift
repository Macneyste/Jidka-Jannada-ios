import AVFoundation
import SwiftUI

/// The 99 names of Allah: search, learning progress and a learning card (Android: NamesScreen).
struct NamesView: View {
    @Environment(NamesProgress.self) private var progress
    @State private var names: [AllahName] = []
    @State private var failed = false
    @State private var query = ""

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(tr("Al-Asmaa'ul Xusnaa: 99-ka magac ee Alle")).font(.headline).foregroundStyle(Palette.green)
                    Text(tr("Waxaad baratay \(progress.learned.count) / \(max(names.count, 99))"))
                        .font(.subheadline).foregroundStyle(Palette.brownMid)
                        .accessibilityIdentifier("names.progress")
                    ProgressView(value: Double(progress.learned.count), total: 99).tint(Palette.green)
                }
            } footer: {
                Text(tr("Liiska caanka ah ee 99-ka magac. Macnaha weli culimo ma hubin."))
            }

            if failed {
                Text(tr("Magacyada lama furi karo.")).foregroundStyle(Palette.errorRed)
            }

            ForEach(NamesData.filter(names, query: query)) { name in
                NavigationLink {
                    NameCardView(names: names, startID: name.id)
                } label: {
                    NameRow(name: name, learned: progress.learned.contains(name.id))
                }
                .accessibilityIdentifier("name.\(name.id)")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Magacyada Alle"))
        .tracksUsage(.names)
        .searchable(text: $query, prompt: tr("Raadi magac ama macne"))
        .task {
            guard names.isEmpty else { return }
            do { names = try NamesData.load() } catch { failed = true }
        }
    }
}

private struct NameRow: View {
    let name: AllahName
    let learned: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text("\(name.id)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(Palette.green)
                .frame(minWidth: 32, minHeight: 32)
                .background(Circle().fill(Palette.sand))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(name.latin).font(.headline).foregroundStyle(Palette.brownInk)
                Text(name.meaning.text).font(.subheadline).foregroundStyle(Palette.brownMid)
            }
            Spacer(minLength: 8)
            if learned {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(Palette.green)
                    .accessibilityLabel(tr("Waan bartay"))
            }
            Text(name.arabic).font(.arabic(size: 24)).foregroundStyle(Palette.green)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Learning card: the meaning is hidden until tapped; previous and next names; Arabic speech.
struct NameCardView: View {
    let names: [AllahName]
    @State var startID: Int

    @Environment(NamesProgress.self) private var progress
    @State private var meaningShown = false
    @State private var speech = NameSpeech()

    private var index: Int { names.firstIndex { $0.id == startID } ?? 0 }
    private var name: AllahName { names[index] }

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text(name.arabic).font(.arabic(size: 56)).foregroundStyle(Palette.green)
            Text(name.latin).font(.title.bold()).foregroundStyle(Palette.brownInk)
            Button {
                meaningShown = true
            } label: {
                Text(meaningShown ? name.meaning.text : tr("Taabo si aad u aragto macnaha"))
                    .font(meaningShown ? .title3 : .subheadline)
                    .foregroundStyle(meaningShown ? Palette.brownInk : Palette.brownMid)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Palette.cardCream))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("name.meaning")

            HStack(spacing: 12) {
                Button {
                    speech.speak(name.arabic)
                } label: {
                    Label(tr("Maqal"), systemImage: "speaker.wave.2.fill")
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(tr("Maqal dhawaaqa \(name.latin)"))

                Button {
                    progress.toggle(name.id)
                } label: {
                    Label(progress.learned.contains(name.id) ? tr("Weli ma baran") : tr("Waan bartay"),
                          systemImage: progress.learned.contains(name.id) ? "arrow.uturn.backward" : "checkmark")
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("name.learned")
            }
            .tint(Palette.green)
            Spacer()
            HStack {
                Button { move(-1) } label: { Image(systemName: "chevron.backward").frame(minWidth: 44, minHeight: 44) }
                    .disabled(index == 0)
                    .accessibilityLabel(tr("‹ Hore"))
                Spacer()
                Text("\(name.id) / \(names.count)").font(.footnote.monospacedDigit()).foregroundStyle(Palette.brownMid)
                Spacer()
                Button { move(1) } label: { Image(systemName: "chevron.forward").frame(minWidth: 44, minHeight: 44) }
                    .disabled(index >= names.count - 1)
                    .accessibilityLabel(tr("Xiga ›"))
            }
            .tint(Palette.green)
        }
        .padding(24)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.creamPanel)
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { speech.stop() }
    }

    private func move(_ step: Int) {
        let next = min(max(index + step, 0), names.count - 1)
        startID = names[next].id
        meaningShown = false
    }
}

/// Speaks Arabic text with the device voice. Android uses CC0 Ogg recordings, which iOS cannot play natively.
@MainActor
final class NameSpeech {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.8
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}
