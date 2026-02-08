import SwiftUI

/// プリセットされたクイック返信一覧画面
struct QuickRepliesView: View {
    @EnvironmentObject private var viewModel: WatchChatViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            ForEach(viewModel.quickReplies, id: \.self) { reply in
                Button(reply) {
                    Task {
                        await viewModel.sendMessage(reply)
                        dismiss()
                    }
                }
            }
        }
        .navigationTitle("Quick Reply")
    }
}
