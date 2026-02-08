import SwiftUI

/// チャット詳細画面（iOS）- 個別セッションの全メッセージを表示
struct ChatDetailView: View {
    let session: ChatSession

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(session.messages) { message in
                    iOSMessageBubble(message: message)
                }
            }
            .padding()
        }
        .navigationTitle(session.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct iOSMessageBubble: View {
    let message: ChatMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(isUser ? Color.blue : Color(.systemGray5))
                    .foregroundStyle(isUser ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }
}
