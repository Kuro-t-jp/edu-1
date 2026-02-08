import Foundation
import SwiftUI

/// Watchアプリのメイン ViewModel
@MainActor
final class WatchChatViewModel: ObservableObject {
    @Published var sessions: [ChatSession] = []
    @Published var currentSession: ChatSession?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let aiService = AIService()
    private let persistence = PersistenceService()
    private var settings: AppSettings

    init() {
        self.settings = persistence.loadSettings()
        self.sessions = persistence.loadSessions()

        ConnectivityService.shared.onSettingsReceived = { [weak self] settings in
            self?.settings = settings
            self?.persistence.saveSettings(settings)
        }

        ConnectivityService.shared.onSessionsReceived = { [weak self] sessions in
            self?.sessions = sessions
            self?.persistence.saveSessions(sessions)
        }
    }

    var hasAPIKey: Bool {
        !settings.apiKey.isEmpty
    }

    var quickReplies: [String] {
        settings.quickReplies
    }

    // MARK: - Session Management

    func createNewSession() -> ChatSession {
        let session = ChatSession()
        sessions.insert(session, at: 0)
        currentSession = session
        saveSessions()
        return session
    }

    func deleteSession(_ session: ChatSession) {
        sessions.removeAll { $0.id == session.id }
        if currentSession?.id == session.id {
            currentSession = nil
        }
        saveSessions()
    }

    // MARK: - Messaging

    func sendMessage(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        if currentSession == nil {
            _ = createNewSession()
        }

        guard var session = currentSession else { return }

        let userMessage = ChatMessage(role: .user, content: text)
        session.addMessage(userMessage)
        session.updateTitleIfNeeded()
        updateSession(session)

        isLoading = true
        errorMessage = nil

        do {
            let response = try await aiService.sendMessage(
                messages: session.messages,
                settings: settings
            )
            let assistantMessage = ChatMessage(role: .assistant, content: response)
            session.addMessage(assistantMessage)
            updateSession(session)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Private

    private func updateSession(_ session: ChatSession) {
        currentSession = session
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index] = session
        }
        saveSessions()
    }

    private func saveSessions() {
        persistence.saveSessions(sessions)
        ConnectivityService.shared.sendSessions(sessions)
    }
}
