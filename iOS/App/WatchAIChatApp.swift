import SwiftUI

@main
struct WatchAIChatApp: App {
    @StateObject private var settingsViewModel = SettingsViewModel()
    @StateObject private var historyViewModel = ChatHistoryViewModel()

    init() {
        ConnectivityService.shared.activate()
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                ChatHistoryView()
                    .tabItem {
                        Label("Chats", systemImage: "message.fill")
                    }
                    .environmentObject(historyViewModel)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                    .environmentObject(settingsViewModel)
            }
        }
    }
}
