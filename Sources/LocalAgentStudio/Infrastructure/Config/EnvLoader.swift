import Foundation

struct EnvLoader {
    static let shared = EnvLoader()

    private var envVars: [String: String] = [:]

    init() {
        loadEnv()
    }

    private mutating func loadEnv() {
        let fileManager = FileManager.default

        // Try to load .env from multiple locations
        let paths: [String] = [
            "\(fileManager.currentDirectoryPath)/.env",
            NSHomeDirectory() + "/Library/Application Support/LocalAgentStudio/.env",
            Bundle.main.bundlePath + "/.env"
        ]

        for path in paths {
            if let content = try? String(contentsOfFile: path, encoding: .utf8) {
                parseEnvContent(content)
                return
            }
        }

        // If no .env file found, use defaults
        loadDefaults()
    }

    private mutating func parseEnvContent(_ content: String) {
        let lines = content.components(separatedBy: .newlines)

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            // Skip empty lines and comments
            if trimmed.isEmpty || trimmed.hasPrefix("#") {
                continue
            }

            let parts = trimmed.components(separatedBy: "=")
            guard parts.count == 2 else { continue }

            let key = parts[0].trimmingCharacters(in: .whitespaces)
            var value = parts[1].trimmingCharacters(in: .whitespaces)

            // Remove quotes if present
            if value.hasPrefix("\"") && value.hasSuffix("\"") {
                value = String(value.dropFirst().dropLast())
            }
            if value.hasPrefix("'") && value.hasSuffix("'") {
                value = String(value.dropFirst().dropLast())
            }

            envVars[key] = value
        }

        // Fill in any missing values with defaults
        loadDefaults()
    }

    private mutating func loadDefaults() {
        let defaults: [String: String] = [
            "OPENAI_MODEL_STRONG": "gpt-4o",
            "OPENAI_MODEL_FAST": "gpt-4o-mini",
            "OPENAI_MODEL_REASONING": "o3-mini",
            "GEMINI_MODEL_STRONG": "gemini-2.5-pro-preview-05-06",
            "GEMINI_MODEL_FAST": "gemini-2.5-flash-preview-05-20",
            "CLAUDE_MODEL_STRONG": "claude-sonnet-4-20250514",
            "CLAUDE_MODEL_FAST": "claude-haiku-4-5-20251001",
            "AI_ROUTING_MODE": "auto",
            "MAX_ITERATIONS": "6",
            "COMMAND_TIMEOUT_SECONDS": "300",
            "REQUIRE_APPROVAL_FOR": "all",
            "AUTO_BACKUP_ENABLED": "true"
        ]

        for (key, value) in defaults {
            if envVars[key] == nil {
                envVars[key] = value
            }
        }
    }

    func get(_ key: String) -> String? {
        return envVars[key]
    }

    func getString(_ key: String, default defaultValue: String = "") -> String {
        return envVars[key] ?? defaultValue
    }

    func getInt(_ key: String, default defaultValue: Int = 0) -> Int {
        guard let value = envVars[key], let intValue = Int(value) else {
            return defaultValue
        }
        return intValue
    }

    func getBool(_ key: String, default defaultValue: Bool = false) -> Bool {
        guard let value = envVars[key]?.lowercased() else {
            return defaultValue
        }
        return value == "true" || value == "yes" || value == "1"
    }
}
