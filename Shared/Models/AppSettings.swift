import Foundation

/// アプリ設定のデータモデル
struct AppSettings: Codable {
    var apiKey: String
    var aiProvider: AIProvider
    var modelName: String
    var systemPrompt: String
    var maxTokens: Int
    var quickReplies: [String]

    enum AIProvider: String, Codable, CaseIterable, Identifiable {
        case openAI = "OpenAI"
        case anthropic = "Anthropic"

        var id: String { rawValue }

        var defaultModel: String {
            switch self {
            case .openAI: return "gpt-4o"
            case .anthropic: return "claude-sonnet-4-20250514"
            }
        }

        var availableModels: [String] {
            switch self {
            case .openAI: return ["gpt-4o", "gpt-4o-mini"]
            case .anthropic: return ["claude-sonnet-4-20250514", "claude-haiku-4-20250414"]
            }
        }
    }

    static let `default` = AppSettings(
        apiKey: "",
        aiProvider: .openAI,
        modelName: AIProvider.openAI.defaultModel,
        systemPrompt: "You are a helpful assistant on Apple Watch. Keep responses concise and clear, ideally under 100 words.",
        maxTokens: 256,
        quickReplies: [
            "Hello!",
            "Thank you",
            "Yes",
            "No",
            "Tell me more",
            "Summarize this"
        ]
    )
}
