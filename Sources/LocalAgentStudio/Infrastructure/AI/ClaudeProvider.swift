import Foundation

class ClaudeProvider: AIProvider {
    let type: AIProviderType = .claude
    private let apiKey: String
    private let modelStrong: String
    private let modelFast: String
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let apiVersion = "2023-06-01"

    var isConfigured: Bool {
        !apiKey.isEmpty && apiKey != "sk-ant-your-key-here"
    }

    init() {
        self.apiKey = AppConfig.shared.anthropicApiKey
        self.modelStrong = AppConfig.shared.claudeModelStrong
        self.modelFast = AppConfig.shared.claudeModelFast
    }

    private func selectModel(for size: AIModelSize) -> String {
        switch size {
        case .strong:
            return modelStrong
        case .fast:
            return modelFast
        case .reasoning:
            return modelStrong // Use strong for reasoning
        }
    }

    func sendRequest(_ request: AIRequest) async throws -> AIResponse {
        guard isConfigured else {
            throw AIProviderError.notConfigured("Anthropic API key not configured")
        }

        var messages: [[String: String]] = []

        for msg in request.messages {
            messages.append(["role": msg.role, "content": msg.content])
        }

        var payload: [String: Any] = [
            "model": selectModel(for: request.modelSize),
            "max_tokens": request.maxTokens ?? 4096,
            "messages": messages
        ]

        if let systemPrompt = request.systemPrompt {
            payload["system"] = systemPrompt
        }

        let jsonData = try JSONSerialization.data(withJSONObject: payload)

        var urlRequest = URLRequest(url: URL(string: baseURL)!)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        urlRequest.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        urlRequest.httpBody = jsonData

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIProviderError.invalidResponse("Not an HTTP response")
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AIProviderError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
        }

        let result = try JSONDecoder().decode(ClaudeResponse.self, from: data)

        guard let content = result.content.first?.text else {
            throw AIProviderError.invalidResponse("No content in response")
        }

        return AIResponse(
            content: content,
            tokensUsed: result.usage.output_tokens + result.usage.input_tokens,
            model: result.model,
            stopReason: result.stop_reason ?? "unknown"
        )
    }
}

// MARK: - Response Models

private struct ClaudeResponse: Decodable {
    let id: String
    let type: String
    let role: String
    let content: [ContentBlock]
    let model: String
    let stop_reason: String?
    let usage: Usage

    struct ContentBlock: Decodable {
        let type: String
        let text: String?
    }

    struct Usage: Decodable {
        let input_tokens: Int
        let output_tokens: Int
    }
}
