import SwiftUI

/// 設定画面（iOS）- APIキーやAIプロバイダーを管理
struct SettingsView: View {
    @EnvironmentObject private var viewModel: SettingsViewModel
    @State private var newQuickReply = ""

    var body: some View {
        NavigationStack {
            Form {
                apiSection
                modelSection
                systemPromptSection
                quickRepliesSection
                saveSection
            }
            .navigationTitle("Settings")
        }
    }

    // MARK: - Sections

    private var apiSection: some View {
        Section {
            Picker("AI Provider", selection: Binding(
                get: { viewModel.settings.aiProvider },
                set: { viewModel.updateProvider($0) }
            )) {
                ForEach(AppSettings.AIProvider.allCases) { provider in
                    Text(provider.rawValue).tag(provider)
                }
            }

            SecureField("API Key", text: $viewModel.settings.apiKey)
                .textContentType(.password)
                .autocorrectionDisabled()
        } header: {
            Text("API Configuration")
        } footer: {
            Text("Your API key is stored locally and sent only to the selected AI provider.")
        }
    }

    private var modelSection: some View {
        Section("Model") {
            Picker("Model", selection: $viewModel.settings.modelName) {
                ForEach(viewModel.settings.aiProvider.availableModels, id: \.self) { model in
                    Text(model).tag(model)
                }
            }

            Stepper("Max tokens: \(viewModel.settings.maxTokens)",
                    value: $viewModel.settings.maxTokens,
                    in: 64...1024,
                    step: 64)
        }
    }

    private var systemPromptSection: some View {
        Section {
            TextEditor(text: $viewModel.settings.systemPrompt)
                .frame(minHeight: 80)
        } header: {
            Text("System Prompt")
        } footer: {
            Text("Instructions given to the AI. Keep it concise for best Watch experience.")
        }
    }

    private var quickRepliesSection: some View {
        Section {
            ForEach(viewModel.settings.quickReplies, id: \.self) { reply in
                Text(reply)
            }
            .onDelete { viewModel.removeQuickReply(at: $0) }

            HStack {
                TextField("Add reply...", text: $newQuickReply)
                Button("Add") {
                    viewModel.addQuickReply(newQuickReply)
                    newQuickReply = ""
                }
                .disabled(newQuickReply.isEmpty)
            }
        } header: {
            Text("Quick Replies")
        } footer: {
            Text("Preset messages available on Apple Watch for quick interaction.")
        }
    }

    private var saveSection: some View {
        Section {
            Button {
                viewModel.save()
            } label: {
                HStack {
                    Spacer()
                    if viewModel.isSaved {
                        Label("Saved!", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Text("Save & Sync to Watch")
                    }
                    Spacer()
                }
            }
            .disabled(viewModel.settings.apiKey.isEmpty)
        }
    }
}
