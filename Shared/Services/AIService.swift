import Foundation

/// AI APIとの通信を管理するサービス
final class AIService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// メッセージを送信してAIからの応答を取得
    func sendMessage(
        messages: [ChatMessage],
        settings: AppSettings
    ) async throws -> String {
        switch settings.aiProvider {
        case .openAI:
            return try await sendOpenAIRequest(messages: messages, settings: settings)
        case .anthropic:
            return try await sendAnthropicRequest(messages: messages, settings: settings)
        }
    }

    // MARK: - OpenAI

    private func sendOpenAIRequest(
        messages: [ChatMessage],
        settings: AppSettings
    ) async throws -> String {
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(settings.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": settings.modelName,
            "messages": buildOpenAIMessages(messages: messages, systemPrompt: settings.systemPrompt),
            "max_tokens": settings.maxTokens
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        try validateHTTPResponse(response)

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = json?["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIServiceError.invalidResponse
        }
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func buildOpenAIMessages(messages: [ChatMessage], systemPrompt: String) -> [[String: String]] {
        var result: [[String: String]] = [
            ["role": "system", "content": systemPrompt]
        ]
        for message in messages where message.role != .system {
            result.append([
                "role": message.role.rawValue,
                "content": message.content
            ])
        }
        return result
    }

    // MARK: - Anthropic

    private func sendAnthropicRequest(
        messages: [ChatMessage],
        settings: AppSettings
    ) async throws -> String {
        let url = URL(string: "https://api.anthropic.com/v1/messages")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(settings.apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        let body: [String: Any] = [
            "model": settings.modelName,
            "max_tokens": settings.maxTokens,
            "system": settings.systemPrompt,
            "messages": buildAnthropicMessages(messages: messages)
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        try validateHTTPResponse(response)

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let content = json?["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            throw AIServiceError.invalidResponse
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func buildAnthropicMessages(messages: [ChatMessage]) -> [[String: String]] {
        messages
            .filter { $0.role != .system }
            .map { ["role": $0.role.rawValue, "content": $0.content] }
    }

    // MARK: - Helpers

    private func validateHTTPResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }
        switch httpResponse.statusCode {
        case 200...299:
            return
        case 401:
            throw AIServiceError.unauthorized
        case 429:
            throw AIServiceError.rateLimited
        case 500...599:
            throw AIServiceError.serverError(httpResponse.statusCode)
        default:
            throw AIServiceError.httpError(httpResponse.statusCode)
        }
    }
}

enum AIServiceError: LocalizedError {
    case unauthorized
    case rateLimited
    case invalidResponse
    case serverError(Int)
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .unauthorized: return "Invalid API key. Please check your settings."
        case .rateLimited: return "Rate limited. Please wait a moment."
        case .invalidResponse: return "Unexpected response from AI service."
        case .serverError(let code): return "Server error (\(code)). Please try again."
        case .httpError(let code): return "Request failed (\(code))."
        }
    }
}
