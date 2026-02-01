import Foundation

enum ProjectType: String, Codable {
    case xcodeIOS = "xcode_ios"
    case xcodeMacOS = "xcode_macos"
    case swiftPackage = "swift_package"
    case nodejs = "nodejs"
    case nextjs = "nextjs"
    case nestjs = "nestjs"
    case python = "python"
    case rust = "rust"
    case go = "go"
    case ruby = "ruby"
    case java = "java"
    case unknown = "unknown"

    var displayName: String {
        switch self {
        case .xcodeIOS:
            return "Xcode iOS"
        case .xcodeMacOS:
            return "Xcode macOS"
        case .swiftPackage:
            return "Swift Package"
        case .nodejs:
            return "Node.js"
        case .nextjs:
            return "Next.js"
        case .nestjs:
            return "NestJS"
        case .python:
            return "Python"
        case .rust:
            return "Rust"
        case .go:
            return "Go"
        case .ruby:
            return "Ruby"
        case .java:
            return "Java"
        case .unknown:
            return "Unknown"
        }
    }

    var icon: String {
        switch self {
        case .xcodeIOS, .xcodeMacOS:
            return "🔨"
        case .swiftPackage:
            return "📦"
        case .nodejs, .nextjs, .nestjs:
            return "📜"
        case .python:
            return "🐍"
        case .rust:
            return "🦀"
        case .go:
            return "🐹"
        case .ruby:
            return "💎"
        case .java:
            return "☕"
        case .unknown:
            return "❓"
        }
    }
}

struct Project: Identifiable, Codable {
    let id: UUID
    let name: String
    let path: String
    let type: ProjectType
    let frameworks: [String]
    let buildCommands: [String]
    let testCommands: [String]
    let fileCount: Int
    let detectedAt: Date

    init(
        name: String,
        path: String,
        type: ProjectType,
        frameworks: [String] = [],
        buildCommands: [String] = [],
        testCommands: [String] = [],
        fileCount: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.path = path
        self.type = type
        self.frameworks = frameworks
        self.buildCommands = buildCommands
        self.testCommands = testCommands
        self.fileCount = fileCount
        self.detectedAt = Date()
    }
}

struct ProjectInfo {
    let type: ProjectType
    let frameworks: [String]
    let buildCommands: [String]
    let testCommands: [String]
    let entryPoints: [String]
}
