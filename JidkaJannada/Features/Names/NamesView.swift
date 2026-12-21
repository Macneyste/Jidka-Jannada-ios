import SwiftUI
import UIKit

/// The 99 names of Allah: search, learning progress and a learning card (Android: NamesScreen).
struct NamesView: View {
    @Environment(NamesProgress.self) private var progress
    @State private var names: [AllahName] = []
    @State private var failed = false
    @State private var query = ""
    @State private var speech = NameSpeech()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollViewReader { proxy in
            list.onChange(of: speech.currentID) { _, id in
                guard speech.isPlayingAll, let id else { return }
                withAnimation { proxy.scrollTo(id, anchor: .center) }
            }
        }
        .background(Palette.creamPanel)
        .navigationTitle(tr("Magacyada Alle"))
        .tracksUsage(.names)
        // Another tab, an opened name or a closed app ends the reading.
        .onDisappear { speech.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { speech.stop() }
        }
        .task {
            guard names.isEmpty else { return }
            do { names = try NamesData.load() } catch { failed = true }
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                summary
                actions
                SearchBox(prompt: tr("Raadi magac ama macne"), text: $query, identifier: "names.search")
                VoiceWarning()
                if failed {
                    Text(tr("Magacyada lama furi karo.")).foregroundStyle(Palette.errorRed)
                }
                ForEach(NamesData.filter(names, query: query)) { name in
                    NameRow(
                        names: names, name: name,
                        learned: progress.learned.contains(name.id),
                        isPlaying: speech.currentID == name.id
                    ) { speech.speak(name) }
                    .id(name.id)
                }
                NamesNote().padding(.top, 8)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.immediately)
        .safeAreaInset(edge: .bottom) {
            if speech.isPlayingAll, let name = names.first(where: { $0.id == speech.currentID }) { nowPlaying(name) }
        }
    }

    /// The list follows the reading, so stopping stays within reach here.
    private func nowPlaying(_ name: AllahName) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name.latin).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.brownInk)
                Text("\(name.id) / \(names.count)").font(.footnote.monospacedDigit()).foregroundStyle(Palette.brownMid)
            }
            Spacer(minLength: 8)
            Text(name.arabic).font(.arabic(size: 22)).foregroundStyle(Palette.brownInk)
            Button(tr("names.stop")) { speech.stop() }
                .buttonStyle(FilledButtonStyle())
                .fixedSize()
                .accessibilityIdentifier("names.stop")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: 720)
        .frame(maxWidth: .infinity)
        .background(Palette.sand)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(tr("Al-Asmaa'ul Xusnaa: 99-ka magac ee Alle")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.brownInk)
            Text(tr("Waxaad baratay \(progress.learned.count) / \(max(names.count, 99))"))
                .font(.subheadline).foregroundStyle(Palette.brownMid)
                .accessibilityIdentifier("names.progress")
            ProgressView(value: Double(progress.learned.count), total: 99)
                .progressViewStyle(BarProgressStyle(height: 6))
        }
    }

    private var actions: some View {
        HStack(spacing: 8) {
            NavigationLink {
                NameCardView(names: names, startID: NamesData.firstToLearn(names, learned: progress.learned))
            } label: {
                Text(tr("Bilow barashada"))
            }
            .buttonStyle(FilledButtonStyle())
            .accessibilityIdentifier("names.start")
            Button(speech.isPlayingAll ? tr("names.stop") : tr("Dhagayso dhammaan")) {
                if speech.isPlayingAll { speech.stop() } else { speech.playAll(names) }
            }
            .buttonStyle(OutlinedButtonStyle())
            .accessibilityIdentifier("names.playAll")
        }
        .disabled(names.isEmpty)
    }
}

/// Number, reading, meaning and Arabic; the speaker reads the name without opening it.
private struct NameRow: View {
    let names: [AllahName]
    let name: AllahName
    let learned: Bool
    let isPlaying: Bool
    let onSpeak: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            NavigationLink {
                NameCardView(names: names, startID: name.id)
            } label: {
                HStack(spacing: 12) {
                    Text(String(name.id))
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                        .foregroundStyle(learned ? .white : Palette.green)
                        .frame(minWidth: 34, minHeight: 34)
                        .background(Circle().fill(learned ? Palette.green : Palette.creamPanel))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name.latin).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.brownInk)
                        Text(name.meaning.text).font(.footnote).foregroundStyle(Palette.brownMid).lineLimit(2)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Text(name.arabic).font(.arabic(size: 22)).foregroundStyle(Palette.brownInk)
                }
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
                .accessibilityValue(learned ? tr("Waan bartay") : "")
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("name.\(name.id)")
            Button(action: onSpeak) {
                Image(systemName: isPlaying ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                    .foregroundStyle(Palette.green)
                   .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(tr("Maqal dhawaaqa \(name.latin)"))
            .accessibilityIdentifier("name.listen.\(name.id)")
        }
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 16).fill(isPlaying ? Palette.sand : Palette.cardCream))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isPlaying ? Palette.jarGold : learned ? Palette.green : Palette.line, lineWidth: isPlaying ? 2 : 1)
        )
    }
}

private struct NamesNote: View {
    var body: some View {
        Text(tr("Liiska caanka ah ee 99-ka magac. Macnaha weli culimo ma hubin."))
            .font(.footnote)
            .foregroundStyle(Palette.brownMid)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
    }
}

/// Shown when the device has no Arabic voice to read the names.
private struct VoiceWarning: View {
    var body: some View {
        if !NameSpeech.hasArabicVoice {
            Text(tr("Magacan duubis ma laha, telefoonkuna ma laha cod Carabi ah. Ku rakib codka Carabiga dejimaha Text-to-speech."))
                .font(.footnote)
                .foregroundStyle(Palette.errorRed)
        }
    }
}

/// Learning card: try to remember the meaning, then tap to hear the name and see it (Android: NameCard).
struct NameCardView: View {
    /// "Ku celcelis" reads each name three times, with time to repeat it, and moves on.
    private static let repeats = 3
    private static let repeatPause: Duration = .seconds(2.5)

    let names: [AllahName]
    @State var startID: Int

    @Environment(NamesProgress.self) private var progress
    @State private var meaningShown = false
    @State private var repeating = false
    @State private var speech = NameSpeech()

    private struct RepeatStep: Equatable {
        let id: Int
        let on: Bool
    }

    private var index: Int { names.firstIndex { $0.id == startID } ?? 0 }
    private var name: AllahName { names[index] }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                card
                VoiceWarning()
                HStack(spacing: 8) {
                    Button(tr("Maqal")) { speech.speak(name) }
                        .buttonStyle(FilledButtonStyle())
                        .accessibilityLabel(tr("Maqal dhawaaqa \(name.latin)"))
                    Button(repeating ? tr("names.stop") : tr("Ku celcelis")) {
                        repeating.toggle()
                        if !repeating { speech.stop() }
                    }
                    .buttonStyle(OutlinedButtonStyle())
                    .accessibilityIdentifier("name.repeat")
                }
                Button(progress.learned.contains(name.id) ? tr("Weli ma baran") : tr("Waan bartay")) { progress.toggle(name.id) }
                    .buttonStyle(OutlinedButtonStyle())
                    .accessibilityIdentifier("name.learned")
                NamesNote()
            }
            .padding(20)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Palette.creamPanel)
        .safeAreaInset(edge: .bottom) { steps }
        .navigationTitle(tr("Magacyada Alle"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Android reads a name when it is opened; VoiceOver already does so by itself.
            if !UIAccessibility.isVoiceOverRunning { speech.speak(name) }
        }
        .onDisappear { speech.stop() }
        .task(id: RepeatStep(id: startID, on: repeating)) {
            guard repeating else { return }
            try? await Task.sleep(for: .milliseconds(500))
            for _ in 0..<Self.repeats {
                guard !Task.isCancelled else { return }
                speech.speak(name)
                try? await Task.sleep(for: Self.repeatPause)
            }
            if !Task.isCancelled { move(1) }
        }
    }

    private var card: some View {
        Button {
            speech.speak(name)
            meaningShown = true
        } label: {
            VStack(spacing: 8) {
                Text("\(name.id) / \(names.count)").font(.subheadline.weight(.semibold).monospacedDigit()).foregroundStyle(Palette.sun)
                Text(name.arabic).font(.arabic(size: 48)).foregroundStyle(.white)
                Text(name.latin).font(.title2).foregroundStyle(.white)
                Text(meaningShown ? name.meaning.text : tr("Taabo si aad u aragto macnaha"))
                    .font(meaningShown ? .title2 : .subheadline)
                    .foregroundStyle(meaningShown ? Palette.sun : .white)
                    .padding(.top, 20)
            }
            .multilineTextAlignment(.center)
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 300)
            .background(RoundedRectangle(cornerRadius: 26).fill(Palette.greenDeep))
            .contentShape(RoundedRectangle(cornerRadius: 26))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("name.meaning")
    }

    private var steps: some View {
        HStack(spacing: 8) {
            Button(tr("‹ Hore")) { step(-1) }
                .buttonStyle(OutlinedButtonStyle())
                .accessibilityIdentifier("name.previous")
            Button(tr("Xiga ›")) { step(1) }
                .buttonStyle(FilledButtonStyle())
                .accessibilityIdentifier("name.next")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background(Palette.cardCream)
    }

    private func step(_ delta: Int) {
        repeating = false
        move(delta)
    }

    /// The last name is followed by the first one.
    private func move(_ delta: Int) {
        startID = names[(index + delta + names.count) % names.count].id
        meaningShown = false
    }
}
