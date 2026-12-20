import SwiftUI

struct RootView: View {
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
    }

    @ViewBuilder
    private func rootContent(for tab: AppTab) -> some View {
        ComingSoonView(title: tab.title)
    }
}

#Preview {
    RootView()
}
