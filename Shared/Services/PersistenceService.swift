import Foundation

/// UserDefaultsベースのデータ永続化サービス
final class PersistenceService {
    private let defaults: UserDefaults

    init() {
        self.defaults = UserDefaults(suiteName: AppConstants.appGroupID) ?? .standard
    }

    // MARK: - Settings

    func loadSettings() -> AppSettings {
        guard let data = defaults.data(forKey: AppConstants.settingsKey),
              let settings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return .default
        }
        return settings
    }

    func saveSettings(_ settings: AppSettings) {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: AppConstants.settingsKey)
    }

    // MARK: - Sessions

    func loadSessions() -> [ChatSession] {
        guard let data = defaults.data(forKey: AppConstants.sessionsKey),
              let sessions = try? JSONDecoder().decode([ChatSession].self, from: data) else {
            return []
        }
        return sessions.sorted { $0.updatedAt > $1.updatedAt }
    }

    func saveSessions(_ sessions: [ChatSession]) {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        defaults.set(data, forKey: AppConstants.sessionsKey)
    }
}
