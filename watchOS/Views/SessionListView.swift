import SwiftUI

/// チャットセッション一覧画面（watchOS）
struct SessionListView: View {
    @EnvironmentObject private var viewModel: WatchChatViewModel

    var body: some View {
        List {
            if !viewModel.hasAPIKey {
                Section {
                    Label("Set API key on iPhone", systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                }
            }

            Section {
                Button {
                    let session = viewModel.createNewSession()
                    viewModel.currentSession = session
                } label: {
                    Label("New Chat", systemImage: "plus.circle.fill")
                }
                .disabled(!viewModel.hasAPIKey)
            }

            if !viewModel.sessions.isEmpty {
                Section("Recent") {
                    ForEach(viewModel.sessions) { session in
                        NavigationLink(value: session.id) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(session.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                Text(session.updatedAt.formatted(.relative(presentation: .named)))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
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
        .navigationTitle("AI Chat")
        .navigationDestination(for: UUID.self) { sessionID in
            if let session = viewModel.sessions.first(where: { $0.id == sessionID }) {
                ChatView(initialSession: session)
                    .environmentObject(viewModel)
            }
        }
    }
}
