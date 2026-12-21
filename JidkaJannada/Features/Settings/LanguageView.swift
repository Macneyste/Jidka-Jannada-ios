import SwiftUI

/// Choose the language of the app; it changes at once (Android: LanguageDialog in more/DrawerMenu).
struct LanguageView: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        List(AppLanguage.allCases) { language in
            let selected = language == settings.language
            Button { settings.setLanguage(language) } label: {
                HStack {
                    Text(language.nativeName).foregroundStyle(Palette.brownInk)
                    Spacer()
                    if selected { Image(systemName: "checkmark").foregroundStyle(Palette.green) }
                }
                .contentShape(Rectangle())
            }
            .accessibilityAddTraits(selected ? .isSelected : [])
            .accessibilityIdentifier("language.\(language.rawValue)")
        }
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Dooro luqadda"))
    }
}
