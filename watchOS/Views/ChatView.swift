import SwiftUI

/// メインチャット画面（watchOS）
struct ChatView: View {
    @EnvironmentObject private var viewModel: WatchChatViewModel
    @State private var showingInput = false
    let initialSession: ChatSession

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                messageList(proxy: proxy)
                inputBar
            }
        }
        .navigationTitle(viewModel.currentSession?.title ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.currentSession = initialSession
        }
    }

    // MARK: - Message List

    private func messageList(proxy: ScrollViewProxy) -> some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                if let session = viewModel.currentSession {
                    ForEach(session.messages) { message in
                        MessageBubble(message: message)
                            .id(message.id)
                    }
                }

                if viewModel.isLoading {
                    TypingIndicator()
                        .id("typing")
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                        .id("error")
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 8)
        }
        .onChange(of: viewModel.currentSession?.messages.count) { _, _ in
            withAnimation {
                if let lastMessage = viewModel.currentSession?.messages.last {
                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                }
            }
        }
        .onChange(of: viewModel.isLoading) { _, isLoading in
            if isLoading {
                withAnimation {
                    proxy.scrollTo("typing", anchor: .bottom)
                }
            }
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 8) {
            // 音声入力ボタン
            Button {
                showingInput = true
            } label: {
                Image(systemName: "mic.fill")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)

            // クイック返信ボタン
            NavigationLink {
                QuickRepliesView()
                    .environmentObject(viewModel)
            } label: {
                Image(systemName: "text.bubble.fill")
                    .font(.title3)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 4)
        .disabled(viewModel.isLoading || !viewModel.hasAPIKey)
        .sheet(isPresented: $showingInput) {
            DictationInputView { text in
                Task {
                    await viewModel.sendMessage(text)
                }
            }
        }
    }
}
