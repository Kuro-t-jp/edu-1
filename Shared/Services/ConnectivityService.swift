import Foundation
import WatchConnectivity

/// Watch ↔ iPhone間のデータ同期を管理するサービス
final class ConnectivityService: NSObject, ObservableObject {
    static let shared = ConnectivityService()

    @Published var isReachable = false

    var onSettingsReceived: ((AppSettings) -> Void)?
    var onSessionsReceived: (([ChatSession]) -> Void)?

    private override init() {
        super.init()
    }

    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        session.delegate = self
        session.activate()
    }

    func sendSettings(_ settings: AppSettings) {
        guard WCSession.default.activationState == .activated,
              let data = try? JSONEncoder().encode(settings) else { return }

        let message: [String: Any] = [
            AppConstants.WatchConnectivity.messageTypeKey: AppConstants.WatchConnectivity.settingsUpdateType,
            AppConstants.WatchConnectivity.payloadKey: data
        ]

        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message, replyHandler: nil)
        } else {
            try? WCSession.default.updateApplicationContext(message)
        }
    }

    func sendSessions(_ sessions: [ChatSession]) {
        guard WCSession.default.activationState == .activated,
              let data = try? JSONEncoder().encode(sessions) else { return }

        let message: [String: Any] = [
            AppConstants.WatchConnectivity.messageTypeKey: AppConstants.WatchConnectivity.chatSyncType,
            AppConstants.WatchConnectivity.payloadKey: data
        ]

        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message, replyHandler: nil)
        } else {
            try? WCSession.default.updateApplicationContext(message)
        }
    }
}

// MARK: - WCSessionDelegate

extension ConnectivityService: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        handleMessage(message)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        handleMessage(applicationContext)
    }

    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }
    #endif

    func sessionReachabilityDidChange(_ session: WCSession) {
        DispatchQueue.main.async {
            self.isReachable = session.isReachable
        }
    }

    private func handleMessage(_ message: [String: Any]) {
        guard let type = message[AppConstants.WatchConnectivity.messageTypeKey] as? String,
              let data = message[AppConstants.WatchConnectivity.payloadKey] as? Data else { return }

        DispatchQueue.main.async {
            switch type {
            case AppConstants.WatchConnectivity.settingsUpdateType:
                if let settings = try? JSONDecoder().decode(AppSettings.self, from: data) {
                    self.onSettingsReceived?(settings)
                }
            case AppConstants.WatchConnectivity.chatSyncType:
                if let sessions = try? JSONDecoder().decode([ChatSession].self, from: data) {
                    self.onSessionsReceived?(sessions)
                }
            default:
                break
            }
        }
    }
}
