import SwiftUI

/// Counting vibration, appearance, prayer times and app information (Android: settings/SettingsScreen).
struct SettingsView: View {
    let openPrayer: () -> Void

    @Environment(AppSettings.self) private var settings

    var body: some View {
        List {
            Section {
                Toggle("Gariirka marka la tirinayo", isOn: Binding(
                    get: { settings.hapticsOn },
                    set: { settings.setHaptics($0) }
                ))
                .accessibilityIdentifier("settings.haptics")
                Picker("Habka Madow (Dark Mode)", selection: Binding(
                    get: { settings.appearance },
                    set: { settings.setAppearance($0) }
                )) {
                    ForEach(AppAppearance.allCases) { Text($0.title).tag($0) }
                }
                .accessibilityIdentifier("settings.appearance")
            }

            Section("Xusuusinta salaadda") {
                Button("Fur waqtiyada salaadda", action: openPrayer)
                    .accessibilityIdentifier("settings.prayer")
            }

            Section {
                NavigationLink("Ku saabsan") { AboutView() }
            } footer: {
                Text("Tirinta iyo dejimaha qalabka ayay ku kaydsan yihiin. Server nooma lihid xogtaada, akoonna looma baahna.")
            }
        }
        .tint(Palette.green)
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle("Dejimaha")
    }
}
