import SwiftUI

/// チャット履歴一覧画面（iOS）
struct ChatHistoryView: View {
    @EnvironmentObject private var viewModel: ChatHistoryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.sessions.isEmpty {
                    ContentUnavailableView(
                        "No Chats Yet",
                        systemImage: "message",
                        description: Text("Start a conversation on your Apple Watch to see chat history here.")
                    )
                } else {
                    sessionList
                }
            }
            .navigationTitle("Chat History")
            .toolbar {
                if !viewModel.sessions.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear All", role: .destructive) {
                            viewModel.clearAll()
                        }
                    }
                }
            }
        }
    }

    private var sessionList: some View {
        List {
            ForEach(viewModel.sessions) { session in
                NavigationLink {
                    ChatDetailView(session: session)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.title)
                            .font(.headline)

                        HStack {
                            Text("\(session.messages.count) messages")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Spacer()

                            Text(session.updatedAt.formatted(.relative(presentation: .named)))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .onDelete { indexSet in
                for index in indexSet {
                    viewModel.deleteSession(viewModel.sessions[index])
                }
            }
        }
    }
}
