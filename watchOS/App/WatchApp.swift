import SwiftUI

@main
struct WatchAIChatWatchApp: App {
    @StateObject private var chatViewModel = WatchChatViewModel()

    init() {
        ConnectivityService.shared.activate()
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                SessionListView()
            }
            .environmentObject(chatViewModel)
        }
    }
}
