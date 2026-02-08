import Foundation
import SwiftUI

/// 設定画面のViewModel（iOS）
@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var settings: AppSettings
    @Published var isSaved = false

    private let persistence = PersistenceService()

    init() {
        self.settings = persistence.loadSettings()
    }

    func save() {
        persistence.saveSettings(settings)
        ConnectivityService.shared.sendSettings(settings)
        isSaved = true

        Task {
            try? await Task.sleep(for: .seconds(2))
            isSaved = false
        }
    }

    func updateProvider(_ provider: AppSettings.AIProvider) {
        settings.aiProvider = provider
        settings.modelName = provider.defaultModel
    }

    func addQuickReply(_ text: String) {
        guard !text.isEmpty, !settings.quickReplies.contains(text) else { return }
        settings.quickReplies.append(text)
    }

    func removeQuickReply(at offsets: IndexSet) {
        settings.quickReplies.remove(atOffsets: offsets)
    }
}
