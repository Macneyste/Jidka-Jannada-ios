import SwiftUI

struct RootView: View {
    let container: AppContainer
    @State private var selection: AppTab = .home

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
