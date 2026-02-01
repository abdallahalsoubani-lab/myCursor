import Foundation

enum AIProviderType: String, CaseIterable {
    case openai
    case gemini
    case claude
}

enum AIModelSize {
    case strong // Most capable, slower, more expensive
    case fast   // Quick, suitable for simple tasks
    case reasoning // For complex multi-step reasoning
}

struct AIRequest {
    let messages: [AIMessage]
    let modelSize: AIModelSize
    let maxTokens: Int?
    let temperature: Double
    let systemPrompt: String?

    init(
        messages: [AIMessage],
        modelSize: AIModelSize = .strong,
        maxTokens: Int? = nil,
        temperature: Double = 0.7,
        systemPrompt: String? = nil
    ) {
        self.messages = messages
        self.modelSize = modelSize
        self.maxTokens = maxTokens
        self.temperature = temperature
        self.systemPrompt = systemPrompt
    }
}

struct AIMessage {
    let role: String // "user", "assistant", "system"
    let content: String
}

struct AIResponse {
    let content: String
    let tokensUsed: Int
    let model: String
    let stopReason: String
}

protocol AIProvider {
    var type: AIProviderType { get }
    var isConfigured: Bool { get }
    func sendRequest(_ request: AIRequest) async throws -> AIResponse
    func streamRequest(_ request: AIRequest, onChunk: @escaping (String) -> Void) async throws -> AIResponse
}

extension AIProvider {
    func streamRequest(_ request: AIRequest, onChunk: @escaping (String) -> Void) async throws -> AIResponse {
        // Default implementation: just get the full response and pass it as one chunk
        return try await sendRequest(request)
    }
}
