import Foundation

/// チャットセッションのデータモデル
struct ChatSession: Identifiable, Codable {
    let id: UUID
    var title: String
    var messages: [ChatMessage]
    let createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), title: String = "New Chat", messages: [ChatMessage] = [], createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.messages = messages
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }

    mutating func addMessage(_ message: ChatMessage) {
        messages.append(message)
        updatedAt = Date()
    }

    /// 最初のユーザーメッセージからタイトルを自動生成
    mutating func updateTitleIfNeeded() {
        guard title == "New Chat",
              let firstUserMessage = messages.first(where: { $0.role == .user }) else { return }
        let preview = String(firstUserMessage.content.prefix(30))
        title = firstUserMessage.content.count > 30 ? "\(preview)..." : preview
    }
}
