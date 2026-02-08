import Foundation

enum AppConstants {
    static let appGroupID = "group.com.watchaichat.shared"
    static let settingsKey = "app_settings"
    static let sessionsKey = "chat_sessions"

    enum WatchConnectivity {
        static let messageTypeKey = "type"
        static let settingsUpdateType = "settings_update"
        static let chatSyncType = "chat_sync"
        static let newMessageType = "new_message"
        static let payloadKey = "payload"
    }
}
