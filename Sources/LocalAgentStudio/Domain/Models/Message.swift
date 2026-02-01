import Foundation

enum MessageRole: String, Codable {
    case user
    case assistant
    case system
}

struct Message: Identifiable, Codable {
    let id: UUID
    let role: MessageRole
    let content: String
    let timestamp: Date
    var metadata: MessageMetadata?

    init(
        role: MessageRole,
        content: String,
        metadata: MessageMetadata? = nil
    ) {
        self.id = UUID()
        self.role = role
        self.content = content
        self.timestamp = Date()
        self.metadata = metadata
    }
}

struct MessageMetadata: Codable {
    let hasAttachments: Bool
    let plan: ExecutionPlan?
    let changes: [FileChange]
    let commands: [Command]
    let errors: [String]
}

struct DiffChange: Codable {
    let filePath: String
    let operation: String // "create", "modify", "delete"
    let hunks: [DiffHunk]

    struct DiffHunk: Codable {
        let oldStart: Int
        let oldLines: Int
        let newStart: Int
        let newLines: Int
        let lines: [DiffLine]
    }

    struct DiffLine: Codable {
        let type: String // "context", "add", "remove"
        let content: String
        let lineNumber: Int?
    }
}

struct BuildResult: Codable {
    let success: Bool
    let output: String
    let errors: [BuildError]
    let warnings: [BuildWarning]
    let duration: Double
    let projectType: String

    struct BuildError: Codable {
        let file: String
        let line: Int
        let column: Int
        let message: String
        let code: String?
    }

    struct BuildWarning: Codable {
        let file: String
        let line: Int
        let message: String
    }
}

struct CommandResult: Codable {
    let exitCode: Int32
    let stdout: String
    let stderr: String
    let duration: Double
    let wasKilled: Bool
    let commandRun: String

    var success: Bool { exitCode == 0 && !wasKilled }
}

struct TestResult: Codable {
    let passed: Int
    let failed: Int
    let skipped: Int
    let coverage: Double?
    let duration: Double
    let output: String
    let projectType: String

    var success: Bool { failed == 0 }
}
