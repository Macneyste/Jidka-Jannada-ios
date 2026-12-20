import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var selection: AppTab = .home
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $selection) {
            ForEach(AppTab.allCases) { tab in
                NavigationStack {
                    rootContent(for: tab)
                }
                .tabItem { Label(tab.title, systemImage: tab.systemImage) }
                .tag(tab)
            }
        }
        .tint(Palette.green)
        .environment(container.reading)
        .environment(container.prayer)
        .environment(container.tasbeeh)
        .environment(container.names)
        .environment(container.dua)
        .environment(container.adhkar)
        .environment(container.reminders)
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            // Keep the rolling window of reminders filled and the permission state current.
            Task {
                await container.reminders.refreshAuthorization()
                await container.reminders.reschedule(settings: container.prayer)
            }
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
