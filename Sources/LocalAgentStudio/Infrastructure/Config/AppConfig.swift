import Foundation

struct AppConfig {
    static let shared = AppConfig()

    let env = EnvLoader.shared

    // OpenAI
    var openaiApiKey: String { env.getString("OPENAI_API_KEY") }
    var openaiModelStrong: String { env.getString("OPENAI_MODEL_STRONG", default: "gpt-4o") }
    var openaiModelFast: String { env.getString("OPENAI_MODEL_FAST", default: "gpt-4o-mini") }
    var openaiModelReasoning: String { env.getString("OPENAI_MODEL_REASONING", default: "o3-mini") }

    // Gemini
    var geminiApiKey: String { env.getString("GEMINI_API_KEY") }
    var geminiModelStrong: String { env.getString("GEMINI_MODEL_STRONG", default: "gemini-2.5-pro-preview-05-06") }
    var geminiModelFast: String { env.getString("GEMINI_MODEL_FAST", default: "gemini-2.5-flash-preview-05-20") }

    // Claude
    var anthropicApiKey: String { env.getString("ANTHROPIC_API_KEY") }
    var claudeModelStrong: String { env.getString("CLAUDE_MODEL_STRONG", default: "claude-sonnet-4-20250514") }
    var claudeModelFast: String { env.getString("CLAUDE_MODEL_FAST", default: "claude-haiku-4-5-20251001") }

    // Agent Behavior
    var aiRoutingMode: String { env.getString("AI_ROUTING_MODE", default: "auto") }
    var maxIterations: Int { env.getInt("MAX_ITERATIONS", default: 6) }
    var commandTimeoutSeconds: Int { env.getInt("COMMAND_TIMEOUT_SECONDS", default: 300) }
    var requireApprovalFor: String { env.getString("REQUIRE_APPROVAL_FOR", default: "all") }
    var autoBackupEnabled: Bool { env.getBool("AUTO_BACKUP_ENABLED", default: true) }

    // Paths
    var supportDirectoryPath: String {
        let path = NSHomeDirectory() + "/Library/Application Support/LocalAgentStudio"
        try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        return path
    }

    var backupsPath: String {
        let path = supportDirectoryPath + "/backups"
        try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        return path
    }
}
