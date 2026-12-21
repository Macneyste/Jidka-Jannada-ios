import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var selection: AppTab = .home
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let language = container.settings.language
        let _ = L10n.use(language)
        @Bindable var drawer = container.drawer
        TabView(selection: $selection) {
            ForEach(AppTab.allCases) { tab in
                NavigationStack {
                    rootContent(for: tab)
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                DrawerButton(color: tab == .quran ? QuranColors.arabic : Palette.green)
                            }
                        }
                }
                .tabItem { Label(tab.title, systemImage: tab.systemImage) }
                .tag(tab)
            }
        }
        // A new language rebuilds every screen, as Android recreates its activity.
        .id(language)
        .accessibilityHidden(drawer.isOpen)
        .overlay { DrawerOverlay().id(language) }
        .sheet(item: $drawer.destination) { destination in
            NavigationStack {
                drawerPage(destination)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(tr("Xir")) { drawer.destination = nil }
                                .accessibilityIdentifier("drawer.page.close")
                        }
                    }
            }
            .id(language)
        }
        .tint(Palette.green)
        .preferredColorScheme(container.settings.appearance.colorScheme)
        .environment(container.reading)
        .environment(container.prayer)
        .environment(container.tasbeeh)
        .environment(container.names)
        .environment(container.dua)
        .environment(container.adhkar)
        .environment(container.reminders)
        .environment(container.locator)
        .environment(container.usage)
        .environment(container.tracker)
        .environment(container.journey)
        .environment(container.settings)
        .environment(container.drawer)
        .environment(\.locale, language.locale)
        .environment(\.layoutDirection, language.isRightToLeft ? .rightToLeft : .leftToRight)
        .task {
            // Save counted time regularly so totals stay current (Android: TrackAppTime, every 15 s).
            while !Task.isCancelled {
                try? await Task.sleep(for: UsageTracker.flushInterval)
                container.tracker.flush()
            }
        }
        .onChange(of: language) {
            // Pending reminders carry texts in the old language.
            Task { await container.reminders.reschedule(settings: container.prayer) }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            container.tracker.setActive(phase == .active)
            guard phase == .active else { return }
            Task {
                // Follow the device when the user chose "Isticmaal goobtayda"; never prompt here (Android: refresh(onlyIfGps)).
                let prayer = container.prayer
                if prayer.usesDeviceLocation, prayer.deviceLocation != nil, container.locator.isAuthorized {
                    await container.locator.locate(into: prayer, prompt: false)
                }
                // Keep the rolling window of reminders filled and the permission state current.
                await container.reminders.refreshAuthorization()
                await container.reminders.reschedule(settings: prayer)
            }
        }
    }

    @ViewBuilder
    private func drawerPage(_ destination: DrawerDestination) -> some View {
        switch destination {
        case .location:
            LocationView()
        case .language:
            LanguageView()
        case .volume:
            VolumeView()
        case .settings:
            SettingsView {
                container.drawer.destination = nil
                selection = .prayer
            }
        case .mosques:
            MosqueView()
        case .calendar:
            CalendarView()
        case .about:
            AboutView()
        }
    }

    @ViewBuilder
    private func rootContent(for tab: AppTab) -> some View {
        switch tab {
        case .home:
            HomeView(repository: container.quran) { selection = $0 }
        case .prayer:
            PrayerView()
        case .quran:
            QuranListView(repository: container.quran)
        case .dua:
            DuaHomeView(repository: container.quran)
        case .names:
            NamesView()
        }
    }
}

#Preview {
    RootView(container: AppContainer(defaults: .standard))
}
