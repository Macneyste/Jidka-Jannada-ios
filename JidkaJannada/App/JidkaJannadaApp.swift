import SwiftUI

@main
struct JidkaJannadaApp: App {
    @State private var container: AppContainer

    init() {
        AppFonts.registerAll()
        _container = State(initialValue: AppContainer.live())
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
    }
}
