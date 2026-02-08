import Foundation

/// チャット履歴のViewModel（iOS）
@MainActor
final class ChatHistoryViewModel: ObservableObject {
    @Published var sessions: [ChatSession] = []

    private let persistence = PersistenceService()

    init() {
        self.sessions = persistence.loadSessions()

        ConnectivityService.shared.onSessionsReceived = { [weak self] sessions in
            self?.sessions = sessions
            self?.persistence.saveSessions(sessions)
        }
    }

    func deleteSession(_ session: ChatSession) {
        sessions.removeAll { $0.id == session.id }
        persistence.saveSessions(sessions)
        ConnectivityService.shared.sendSessions(sessions)
    }

    func clearAll() {
        sessions.removeAll()
        persistence.saveSessions(sessions)
        ConnectivityService.shared.sendSessions(sessions)
    }
}
