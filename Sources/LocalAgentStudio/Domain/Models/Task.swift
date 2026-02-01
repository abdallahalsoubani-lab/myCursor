import Foundation

enum TaskStatus: String, Codable {
    case pending
    case analyzing
    case planning
    case executing
    case applying
    case completed
    case failed
    case cancelled
}

enum TaskType {
    case fixBuildErrors
    case addFeature
    case refactor
    case createProject
    case addTests
    case generic
}

struct AgentTask: Identifiable, Codable {
    let id: UUID
    let description: String
    let type: String
    let projectId: UUID
    let status: String
    let createdAt: Date
    var updatedAt: Date

    var plan: ExecutionPlan?
    var changes: [FileChange] = []
    var commandsToRun: [Command] = []
    var errors: [String] = []
    var iterationCount: Int = 0

    init(
        description: String,
        type: String,
        projectId: UUID
    ) {
        self.id = UUID()
        self.description = description
        self.type = type
        self.projectId = projectId
        self.status = TaskStatus.pending.rawValue
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

struct ExecutionPlan: Codable {
    let steps: [PlanStep]
    let estimatedDuration: Int // seconds
    let riskLevel: String // low, medium, high
    let requiresApproval: Bool

    struct PlanStep: Codable {
        let index: Int
        let description: String
        let action: String // "analyze", "generate", "execute", "apply"
        let details: String
    }
}

struct FileChange: Codable {
    let filePath: String
    let operation: String // "create", "modify", "delete"
    let unifiedDiff: String
    let lineCount: Int
    let approved: Bool = false
}

struct Command: Codable {
    let id: UUID
    let command: String
    let args: [String]
    let workingDirectory: String
    let requiresApproval: Bool
    let estimatedDuration: Int
    let isSafe: Bool

    init(
        command: String,
        args: [String],
        workingDirectory: String,
        requiresApproval: Bool = true,
        estimatedDuration: Int = 30,
        isSafe: Bool = false
    ) {
        self.id = UUID()
        self.command = command
        self.args = args
        self.workingDirectory = workingDirectory
        self.requiresApproval = requiresApproval
        self.estimatedDuration = estimatedDuration
        self.isSafe = isSafe
    }

    var fullCommand: String {
        let argString = args.map { arg in
            arg.contains(" ") ? "\"\(arg)\"" : arg
        }.joined(separator: " ")
        return "\(command) \(argString)".trimmingCharacters(in: .whitespaces)
    }
}
