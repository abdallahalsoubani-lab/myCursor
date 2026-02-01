import Foundation

struct ToolParameter {
    let name: String
    let type: String // "string", "int", "bool", "array"
    let required: Bool
    let description: String
}

struct ToolResult {
    let success: Bool
    let data: [String: Any]
    let error: String?
}

protocol AgentTool {
    var name: String { get }
    var description: String { get }
    var parameters: [ToolParameter] { get }

    func execute(arguments: [String: Any]) async throws -> ToolResult
}
