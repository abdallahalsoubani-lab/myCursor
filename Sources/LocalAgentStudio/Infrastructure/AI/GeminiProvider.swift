import Foundation

class GeminiProvider: AIProvider {
    let type: AIProviderType = .gemini
    private let apiKey: String
    private let modelStrong: String
    private let modelFast: String
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models"

    var isConfigured: Bool {
        !apiKey.isEmpty && apiKey != "AIza-your-key-here"
    }

    init() {
        self.apiKey = AppConfig.shared.geminiApiKey
        self.modelStrong = AppConfig.shared.geminiModelStrong
        self.modelFast = AppConfig.shared.geminiModelFast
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
            throw AIProviderError.notConfigured("Gemini API key not configured")
        }

        let model = selectModel(for: request.modelSize)
        let urlString = "\(baseURL)/\(model):generateContent?key=\(apiKey)"

        guard let url = URL(string: urlString) else {
            throw AIProviderError.invalidResponse("Invalid URL")
        }

        var contents: [[String: Any]] = []

        if let systemPrompt = request.systemPrompt {
            contents.append(["role": "user", "parts": [["text": systemPrompt]]])
        }

        for msg in request.messages {
            let role = msg.role == "assistant" ? "model" : "user"
            contents.append(["role": role, "parts": [["text": msg.content]]])
        }

        let payload: [String: Any] = [
            "contents": contents,
            "generationConfig": [
                "temperature": request.temperature,
                "maxOutputTokens": request.maxTokens ?? 4096
            ]
        ]

        let jsonData = try JSONSerialization.data(withJSONObject: payload)

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = jsonData

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIProviderError.invalidResponse("Not an HTTP response")
        }

        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AIProviderError.apiError("HTTP \(httpResponse.statusCode): \(errorMessage)")
        }

        let result = try JSONDecoder().decode(GeminiResponse.self, from: data)

        guard let content = result.candidates?.first?.content?.parts?.first?.text else {
            throw AIProviderError.invalidResponse("No content in response")
        }

        return AIResponse(
            content: content,
            tokensUsed: result.usageMetadata?.totalTokenCount ?? 0,
            model: model,
            stopReason: result.candidates?.first?.finishReason ?? "unknown"
        )
    }
}

// MARK: - Response Models

private struct GeminiResponse: Decodable {
    let candidates: [Candidate]?
    let usageMetadata: UsageMetadata?

    struct Candidate: Decodable {
        let content: Content?
        let finishReason: String?

        struct Content: Decodable {
            let parts: [Part]?

            struct Part: Decodable {
                let text: String?
            }
        }
    }

    struct UsageMetadata: Decodable {
        let promptTokenCount: Int?
        let candidatesTokenCount: Int?
        let totalTokenCount: Int?
    }
}
