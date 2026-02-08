import SwiftUI

/// 音声入力 + テキスト入力画面
struct DictationInputView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var inputText = ""
    let onSubmit: (String) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("Message")
                .font(.headline)

            TextField("Type or dictate...", text: $inputText)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)

            Button("Send") {
                guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                onSubmit(inputText)
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding()
    }
}
