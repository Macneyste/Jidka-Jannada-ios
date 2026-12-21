import MediaPlayer
import StoreKit
import SwiftUI

/// The menu button on the root page of every tab (Android: ic_nav_menu in AppNav).
struct DrawerButton: View {
    var color: Color = Palette.green
    @Environment(DrawerState.self) private var drawer

    var body: some View {
        Button {
            withAnimation(.easeOut(duration: 0.25)) { drawer.open() }
        } label: {
            Image(systemName: "line.3.horizontal").font(.title3.weight(.semibold)).foregroundStyle(color)
        }
        .accessibilityLabel("Menu")
        .accessibilityIdentifier("drawer.open")
    }
}

/// Dimmed page with the side menu sliding in from the leading edge.
struct DrawerOverlay: View {
    @Environment(DrawerState.self) private var drawer
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                if drawer.isOpen {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .onTapGesture(perform: close)
                        .accessibilityElement()
                        .accessibilityLabel(tr("Xir"))
                        .accessibilityAddTraits(.isButton)
                        .accessibilityIdentifier("drawer.dismiss")
                        .transition(.opacity)
                    DrawerView()
                        .frame(width: min(proxy.size.width * 0.78, 360))
                        .transition(.move(edge: .leading))
                        .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in
                            let outward = layoutDirection == .rightToLeft ? value.translation.width : -value.translation.width
                            if outward > 60, outward > abs(value.translation.height) { close() }
                        })
                        .accessibilityAction(.escape, close)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .allowsHitTesting(drawer.isOpen)
    }

    private func close() {
        withAnimation(.easeIn(duration: 0.2)) { drawer.close() }
    }
}

/// Side menu: location, volume, settings and app information (Android: more/DrawerMenu).
/// Rows are added here only once the page behind them works.
struct DrawerView: View {
    @Environment(DrawerState.self) private var drawer
    @Environment(PrayerSettings.self) private var prayer
    @Environment(AppSettings.self) private var settings
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var noApp = false

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    row("location", icon: "mappin.circle.fill", title: prayer.city.nameSomali, highlighted: true) { show(.location) }
                    row("language", icon: "globe", title: tr("Luqadda (Language)")) { show(.language) }
                    row("volume", icon: "speaker.wave.2", title: tr("Codka (Volume)")) { show(.volume) }
                    row("settings", icon: "gearshape.fill", title: tr("Dejinta (Settings)")) { show(.settings) }
                    row("mosques", icon: "building.columns", title: tr("Masjidka ku dhow"), subtitle: "(Mosque Near Me)") { show(.mosques) }
                    darkSwitch

                    DrawerDivider()
                    shareRow("share", icon: "square.and.arrow.up", title: tr("La wadaag"), subtitle: "(Social Network Sharing)")
                    row("calendar", icon: "calendar", title: tr("Ku dar Calendar")) { show(.calendar) }

                    DrawerSectionTitle(tr("NALA SOO XIRIIR"))
                    row("email", icon: "envelope.fill", title: tr("Noo soo dir iimayl"), subtitle: "(Send us an email)") {
                        open(AppLinks.email(subject: "Jidka Jannada"))
                    }
                    row("report", icon: "exclamationmark.triangle.fill", title: tr("Soo sheeg dhibaatada"), subtitle: "(Report an issue)") {
                        open(AppLinks.email(subject: "Jidka Jannada: \(tr("Soo sheeg dhibaatada"))"))
                    }
                    row("suggest", icon: "lightbulb", title: tr("Soo jeedi muuqaal cusub"), subtitle: "(Suggest a feature)") {
                        open(AppLinks.email(subject: "Jidka Jannada: \(tr("Soo jeedi muuqaal cusub"))"))
                    }

                    DrawerDivider()
                    DrawerSectionTitle("JIDKA JANNADA")
                    row("about", icon: "info.circle.fill", title: tr("Ku saabsan")) { show(.about) }
                    row("rate", icon: "star.fill", title: tr("Qiimee app-ka")) { requestReview() }
                    shareRow("invite", icon: "person.fill", title: tr("Saaxiibbadaa ku casuum"))
                    row("privacy", icon: "lock.fill", title: tr("Asturnaanta (Privacy)")) { open(AppLinks.privacy) }
                    Text(tr("Nooca hadda: \(AboutContent.versionLabel())"))
                        .font(.subheadline)
                        .foregroundStyle(Palette.brownMid)
                        .padding(.horizontal, 26)
                        .padding(.vertical, 12)
                        .accessibilityIdentifier("drawer.version")

                    DrawerDivider()
                    DrawerSectionTitle("SOMAST")
                    row("website", icon: "link", title: tr("Website-keena")) { open(AppLinks.website) }
                    row("androidApps", icon: "play.fill", title: tr("App-yadeena Android")) { open(AppLinks.androidApps) }
                }
                .padding(.vertical, 12)
            }
            .background(alignment: .bottom) {
                MosqueSkyline(color: Palette.green.opacity(0.18))
                    .frame(height: 130)
                    .ignoresSafeArea(edges: .bottom)
            }
            .background(Palette.creamPanel)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 20, topTrailingRadius: 20))
            .padding(.top, -14)
        }
        .background(alignment: .bottom) { Palette.creamPanel.ignoresSafeArea() }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("drawer.menu")
        .alert(tr("App qaban kara lama helin."), isPresented: $noApp) {
            Button(tr("Hagaag"), role: .cancel) {}
        }
    }

    private var darkSwitch: some View {
        Toggle(isOn: Binding(
            get: { colorScheme == .dark },
            set: { settings.setAppearance($0 ? .dark : .light) }
        )) {
            HStack(spacing: 18) {
                Image(systemName: "moon").font(.title3).foregroundStyle(Palette.green).frame(width: 28)
                    .accessibilityHidden(true)
                Text(tr("Habka Madow (Dark Mode)")).font(.body.bold()).foregroundStyle(Palette.brownInk)
            }
        }
        .tint(Palette.green)
        .padding(.horizontal, 26)
        .frame(minHeight: 56)
        .accessibilityIdentifier("drawer.dark")
    }

    private var header: some View {
        Text("Jidka Jannada")
            .font(.title2.bold())
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .leading)
            .padding(.horizontal, 26)
            .padding(.bottom, 14)
            .background {
                ZStack(alignment: .bottom) {
                    Color(rgb: 0x004B28)
                    MosqueSkyline(color: .white.opacity(0.10)).frame(height: 96)
                }
                .ignoresSafeArea(edges: .top)
            }
            .accessibilityAddTraits(.isHeader)
    }

    private func row(
        _ id: String,
        icon: String,
        title: String,
        subtitle: String? = nil,
        highlighted: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            DrawerRowLabel(icon: icon, title: title, subtitle: subtitle, highlighted: highlighted)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("drawer.\(id)")
    }

    private func shareRow(_ id: String, icon: String, title: String, subtitle: String? = nil) -> some View {
        ShareLink(item: AppLinks.shareText) {
            DrawerRowLabel(icon: icon, title: title, subtitle: subtitle)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("drawer.\(id)")
    }

    private func open(_ url: URL) {
        openURL(url) { accepted in
            if !accepted { noApp = true }
        }
    }

    private func show(_ destination: DrawerDestination) {
        withAnimation(.easeIn(duration: 0.2)) { drawer.show(destination) }
    }
}

struct DrawerRowLabel: View {
    let icon: String
    let title: String
    var subtitle: String?
    var highlighted = false

    var body: some View {
        HStack(spacing: 18) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Palette.green)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.bold()).foregroundStyle(Palette.brownInk)
                // The Somali rows explain themselves in English; the other languages do not need it.
                if let subtitle, L10n.language == .somali { Text(subtitle).font(.subheadline).foregroundStyle(Palette.brownMid) }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.forward").font(.footnote).foregroundStyle(Palette.brownMid).accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(minHeight: 56)
        .background(RoundedRectangle(cornerRadius: 14).fill(highlighted ? Palette.green.opacity(0.14) : .clear))
        .contentShape(Rectangle())
        .padding(.horizontal, 12)
        .accessibilityElement(children: .combine)
    }
}

struct DrawerDivider: View {
    var body: some View {
        Rectangle()
            .fill(Palette.line)
            .frame(height: 2)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
    }
}

/// Green heading above a group of menu rows.
struct DrawerSectionTitle: View {
    private let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(.subheadline.bold())
            .foregroundStyle(Palette.green)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14).fill(Palette.sand))
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
    }
}

/// System volume slider. iOS shows it only on a real device.
struct VolumeView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "speaker.fill").foregroundStyle(Palette.green).accessibilityHidden(true)
                SystemVolumeSlider().frame(height: 32)
                Image(systemName: "speaker.wave.3.fill").foregroundStyle(Palette.green).accessibilityHidden(true)
            }
            Text(tr("Codka ogeysiisyada salaadda waxaa laga beddelaa dejimaha iPhone-ka: Settings → Sounds & Haptics."))
                .font(.footnote)
                .foregroundStyle(Palette.brownMid)
            Spacer()
        }
        .padding(20)
        .background(Palette.creamPanel)
        .navigationTitle(tr("Codka (Volume)"))
    }
}

private struct SystemVolumeSlider: UIViewRepresentable {
    func makeUIView(context: Context) -> MPVolumeView { MPVolumeView() }
    func updateUIView(_ view: MPVolumeView, context: Context) {}
}
