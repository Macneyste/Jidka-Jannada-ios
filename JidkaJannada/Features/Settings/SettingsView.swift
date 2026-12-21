import SwiftUI

/// Counting vibration, appearance, prayer times and app information (Android: settings/SettingsScreen).
struct SettingsView: View {
    let openPrayer: () -> Void

    @Environment(AppSettings.self) private var settings

    var body: some View {
        List {
            Section {
                NavigationLink {
                    LanguageView()
                } label: {
                    LabeledContent(tr("Luqadda app-ka"), value: settings.language.nativeName)
                }
                .accessibilityIdentifier("settings.language")
                Toggle(tr("Gariirka marka la tirinayo"), isOn: Binding(
                    get: { settings.hapticsOn },
                    set: { settings.setHaptics($0) }
                ))
                .accessibilityIdentifier("settings.haptics")
                Picker(tr("Habka Madow (Dark Mode)"), selection: Binding(
                    get: { settings.appearance },
                    set: { settings.setAppearance($0) }
                )) {
                    ForEach(AppAppearance.allCases) { Text($0.title).tag($0) }
                }
                .accessibilityIdentifier("settings.appearance")
            }

            Section(tr("Xusuusinta salaadda")) {
                Button(tr("Fur waqtiyada salaadda"), action: openPrayer)
                    .accessibilityIdentifier("settings.prayer")
            }

            Section {
                NavigationLink(tr("Ku saabsan")) { AboutView() }
            } footer: {
                Text(tr("Tirinta iyo dejimaha qalabka ayay ku kaydsan yihiin. Server nooma lihid xogtaada, akoonna looma baahna."))
            }
        }
        .tint(Palette.green)
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Dejimaha"))
    }
}
