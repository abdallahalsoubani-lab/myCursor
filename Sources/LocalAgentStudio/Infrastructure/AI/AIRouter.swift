import Foundation

class AIRouter {
    static let shared = AIRouter()

    private let openaiProvider = OpenAIProvider()
    private let geminiProvider = GeminiProvider()
    private let claudeProvider = ClaudeProvider()

    private var forcedProvider: AIProviderType?

    func setForcedProvider(_ provider: AIProviderType?) {
        forcedProvider = provider
    }

    func selectProvider(for taskType: String) -> AIProvider {
        let routingMode = AppConfig.shared.aiRoutingMode

        // If forced provider is set, use it
        if let forced = forcedProvider {
            return getProvider(forced)
        }

        // If routing is disabled, use OpenAI as default
        if routingMode == "manual" {
            return openaiProvider
        }

        // Smart routing based on task type
        let provider = routeByTaskType(taskType)
        let primary = getProvider(provider)

        // Use primary if configured, otherwise fallback
        if primary.isConfigured {
            return primary
        }

        return fallbackProvider(for: provider)
    }

    private func routeByTaskType(_ taskType: String) -> AIProviderType {
        let lowercase = taskType.lowercased()

        // Planning and analysis - prefer Gemini
        if lowercase.contains("plan") || lowercase.contains("analy") {
            return .gemini
        }

        // Code generation - prefer OpenAI
        if lowercase.contains("generat") || lowercase.contains("creat") || lowercase.contains("add") {
            return .openai
        }

        // Code review - prefer Claude
        if lowercase.contains("review") || lowercase.contains("refactor") {
            return .claude
        }

        // Bug fixing - prefer OpenAI (fast)
        if lowercase.contains("fix") || lowercase.contains("error") {
            return .openai
        }

        // Summaries - prefer OpenAI (fast)
        if lowercase.contains("summar") || lowercase.contains("quick") {
            return .openai
        }

        // Complex reasoning - prefer Claude or OpenAI
        if lowercase.contains("reason") || lowercase.contains("complex") {
            return .claude
        }

        // Default to OpenAI
        return .openai
    }

    private func getProvider(_ type: AIProviderType) -> AIProvider {
        switch type {
        case .openai:
            return openaiProvider
        case .gemini:
            return geminiProvider
        case .claude:
            return claudeProvider
        }
    }

    private func fallbackProvider(for preferred: AIProviderType) -> AIProvider {
        let fallbacks: [AIProviderType: [AIProviderType]] = [
            .gemini: [.openai, .claude],
            .openai: [.claude, .gemini],
            .claude: [.openai, .gemini]
        ]

        let alternates = fallbacks[preferred] ?? [.openai, .gemini, .claude]

        for alternate in alternates {
            let provider = getProvider(alternate)
            if provider.isConfigured {
                return provider
            }
        }

        // Last resort: return OpenAI (may not be configured)
        return openaiProvider
    }

    func getAvailableProviders() -> [AIProviderType] {
        var available: [AIProviderType] = []

        if openaiProvider.isConfigured {
            available.append(.openai)
        }
        if geminiProvider.isConfigured {
            available.append(.gemini)
        }
        if claudeProvider.isConfigured {
            available.append(.claude)
        }

        return available
    }

    func isAnyProviderConfigured() -> Bool {
        openaiProvider.isConfigured || geminiProvider.isConfigured || claudeProvider.isConfigured
    }
}
