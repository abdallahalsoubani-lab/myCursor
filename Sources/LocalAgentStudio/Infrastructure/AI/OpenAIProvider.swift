import Foundation

class OpenAIProvider: AIProvider {
    let type: AIProviderType = .openai
    private let apiKey: String
    private let modelStrong: String
    private let modelFast: String
    private let modelReasoning: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"

    var isConfigured: Bool {
        !apiKey.isEmpty && apiKey != "sk-your-key-here"
    }

    init() {
        self.apiKey = AppConfig.shared.openaiApiKey
        self.modelStrong = AppConfig.shared.openaiModelStrong
        self.modelFast = AppConfig.shared.openaiModelFast
        self.modelReasoning = AppConfig.shared.openaiModelReasoning
    }

    private func selectModel(for size: AIModelSize) -> String {
        switch size {
        case .strong:
            return modelStrong
        case .fast:
            return modelFast
        case .reasoning:
            return modelReasoning
        }
    }

    func sendRequest(_ request: AIRequest) async throws -> AIResponse {
        guard isConfigured else {
            throw AIProviderError.notConfigured("OpenAI API key not configured")
        }

        var messages: [[String: String]] = []

        if let systemPrompt = request.systemPrompt {
            messages.append(["role": "system", "content": systemPrompt])
        }

        for msg in request.messages {
            messages.append(["role": msg.role, "content": msg.content])
        }

        let payload: [String: Any] = [
            "model": selectModel(for: request.modelSize),
            "messages": messages,
            "temperature": request.temperature,
            "max_tokens": request.maxTokens ?? 4096
        ]

        let jsonData = try JSONSerialization.data(withJSONObject: payload)

        var urlRequest = URLRequest(url: URL(string: baseURL)!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.httpBody = jsonData

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIProviderError.invalidResponse("Not an HTTP response")
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AIProviderError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
        }

        let result = try JSONDecoder().decode(OpenAIResponse.self, from: data)

        guard let content = result.choices.first?.message.content else {
            throw AIProviderError.invalidResponse("No content in response")
        }

        return AIResponse(
            content: content,
            tokensUsed: result.usage?.total_tokens ?? 0,
            model: result.model,
            stopReason: result.choices.first?.finish_reason ?? "unknown"
        )
    }
}

// MARK: - Response Models

private struct OpenAIResponse: Decodable {
    let id: String
    let model: String
    let choices: [Choice]
    let usage: Usage?

    struct Choice: Decodable {
        let message: Message
        let finish_reason: String

        struct Message: Decodable {
            let content: String
        }
    }

    struct Usage: Decodable {
        let prompt_tokens: Int
        let completion_tokens: Int
        let total_tokens: Int
    }
}

// MARK: - Errors

enum AIProviderError: LocalizedError {
    case notConfigured(String)
    case apiError(String)
    case invalidResponse(String)
    case networkError(String)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured(let msg):
            return "Not configured: \(msg)"
        case .apiError(let msg):
            return "API error: \(msg)"
        case .invalidResponse(let msg):
            return "Invalid response: \(msg)"
        case .networkError(let msg):
            return "Network error: \(msg)"
        case .decodingError(let msg):
            return "Decoding error: \(msg)"
        }
    }
}
