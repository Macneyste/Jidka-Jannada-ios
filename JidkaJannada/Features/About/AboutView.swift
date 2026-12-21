import SwiftUI

/// About, privacy, sources and licences (Android: AboutScreen in feature/more).
struct AboutView: View {
    var body: some View {
        List {
            Section {
                Text(AboutContent.app)
            }

            Section(tr("Asturnaanta")) {
                Text(AboutContent.privacy)
            }

            Section {
                ForEach(AboutContent.sources, id: \.self) { source in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(source.title).font(.headline).foregroundStyle(Palette.brownInk)
                        Text(source.detail).font(.subheadline).foregroundStyle(Palette.brownMid)
                    }
                }
            } header: {
                Text(tr("Ilaha"))
            } footer: {
                Text(AboutContent.reviewNote)
            }

            Section(tr("Shatiyada")) {
                ForEach(BundledLicense.allCases) { license in
                    NavigationLink(license.title) { LicenseTextView(license: license) }
                        .accessibilityIdentifier("about.license.\(license.rawValue)")
                }
            }

            Section {
                VStack(spacing: 4) {
                    Text(tr("Nooca hadda: \(AboutContent.versionLabel())"))
                        .accessibilityIdentifier("about.version")
                    Text("© 2026 [Somast](https://somast.so). \(tr("Dhammaan xuquuqdu way dhowran yihiin."))")
                }
                .font(.footnote)
                .foregroundStyle(Palette.brownMid)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Ku saabsan"))
    }
}

/// Full text of one bundled licence.
struct LicenseTextView: View {
    let license: BundledLicense

    var body: some View {
        ScrollView {
            Text(license.text() ?? tr("Qoraalka shatiga lama helin."))
                .font(.footnote.monospaced())
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, .leftToRight)
                .accessibilityIdentifier("about.licenseText")
        }
        .background(Palette.creamPanel)
        .navigationTitle(license.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
