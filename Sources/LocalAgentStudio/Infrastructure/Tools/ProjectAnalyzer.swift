import Foundation

class ProjectAnalyzer {
    static let shared = ProjectAnalyzer()

    func detectProjectType(at path: String) -> ProjectInfo {
        let fileManager = FileManager.default

        // Check for Xcode projects
        if hasXcodeProject(at: path) {
            return analyzeXcodeProject(at: path)
        }

        // Check for Swift Package
        if fileManager.fileExists(atPath: "\(path)/Package.swift") {
            return analyzeSwiftPackage(at: path)
        }

        // Check for Node.js projects
        if fileManager.fileExists(atPath: "\(path)/package.json") {
            return analyzeNodeProject(at: path)
        }

        // Check for Python projects
        if fileManager.fileExists(atPath: "\(path)/pyproject.toml") ||
            fileManager.fileExists(atPath: "\(path)/requirements.txt") ||
            fileManager.fileExists(atPath: "\(path)/setup.py") {
            return analyzePythonProject(at: path)
        }

        // Check for Rust projects
        if fileManager.fileExists(atPath: "\(path)/Cargo.toml") {
            return analyzeRustProject(at: path)
        }

        // Check for Go projects
        if fileManager.fileExists(atPath: "\(path)/go.mod") {
            return analyzeGoProject(at: path)
        }

        // Check for Ruby projects
        if fileManager.fileExists(atPath: "\(path)/Gemfile") {
            return analyzeRubyProject(at: path)
        }

        // Check for Java projects
        if fileManager.fileExists(atPath: "\(path)/pom.xml") ||
            fileManager.fileExists(atPath: "\(path)/build.gradle") {
            return analyzeJavaProject(at: path)
        }

        // Default to unknown
        return ProjectInfo(
            type: .unknown,
            frameworks: [],
            buildCommands: [],
            testCommands: [],
            entryPoints: []
        )
    }

    private func analyzeXcodeProject(at path: String) -> ProjectInfo {
        let fileManager = FileManager.default

        // Detect if iOS or macOS
        let type: ProjectType = fileManager.fileExists(atPath: "\(path)/Info.plist") &&
            readFileContent(at: "\(path)/Info.plist")?.contains("UIKit") == true ? .xcodeIOS : .xcodeMacOS

        let frameworks = detectFrameworks(at: path, for: type)
        let buildCommands = ["xcodebuild build"]
        let testCommands = ["xcodebuild test"]

        return ProjectInfo(
            type: type,
            frameworks: frameworks,
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: findEntryPoints(at: path, for: type)
        )
    }

    private func analyzeSwiftPackage(at path: String) -> ProjectInfo {
        let buildCommands = ["swift build"]
        let testCommands = ["swift test"]

        return ProjectInfo(
            type: .swiftPackage,
            frameworks: ["Swift"],
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: []
        )
    }

    private func analyzeNodeProject(at path: String) -> ProjectInfo {
        let content = readFileContent(at: "\(path)/package.json") ?? ""

        // Detect framework type
        var type = ProjectType.nodejs
        if content.contains("\"next\"") {
            type = .nextjs
        } else if content.contains("\"@nestjs") {
            type = .nestjs
        }

        let frameworks = detectNodeFrameworks(content)
        let buildCommands = ["npm install", "npm run build"]
        let testCommands = ["npm test"]

        return ProjectInfo(
            type: type,
            frameworks: frameworks,
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: detectNodeEntryPoints(at: path)
        )
    }

    private func analyzePythonProject(at path: String) -> ProjectInfo {
        let buildCommands = ["pip install -e ."]
        let testCommands = ["pytest", "python -m unittest"]

        return ProjectInfo(
            type: .python,
            frameworks: ["Python"],
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: []
        )
    }

    private func analyzeRustProject(at path: String) -> ProjectInfo {
        let buildCommands = ["cargo build"]
        let testCommands = ["cargo test"]

        return ProjectInfo(
            type: .rust,
            frameworks: ["Rust"],
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: []
        )
    }

    private func analyzeGoProject(at path: String) -> ProjectInfo {
        let buildCommands = ["go build"]
        let testCommands = ["go test ./..."]

        return ProjectInfo(
            type: .go,
            frameworks: ["Go"],
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: []
        )
    }

    private func analyzeRubyProject(at path: String) -> ProjectInfo {
        let buildCommands = ["bundle install"]
        let testCommands = ["bundle exec rake test"]

        return ProjectInfo(
            type: .ruby,
            frameworks: ["Ruby"],
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: []
        )
    }

    private func analyzeJavaProject(at path: String) -> ProjectInfo {
        let buildCommands = ["mvn clean install"]
        let testCommands = ["mvn test"]

        return ProjectInfo(
            type: .java,
            frameworks: ["Java"],
            buildCommands: buildCommands,
            testCommands: testCommands,
            entryPoints: []
        )
    }

    private func detectFrameworks(at path: String, for type: ProjectType) -> [String] {
        var frameworks: [String] = []

        if type == .xcodeIOS {
            frameworks.append("UIKit")
            if readFileContent(at: path)?.contains("SwiftUI") == true {
                frameworks.append("SwiftUI")
            }
        } else if type == .xcodeMacOS {
            frameworks.append("AppKit")
            if readFileContent(at: path)?.contains("SwiftUI") == true {
                frameworks.append("SwiftUI")
            }
        }

        return frameworks
    }

    private func detectNodeFrameworks(_ packageJson: String) -> [String] {
        var frameworks: [String] = []

        if packageJson.contains("\"react\"") {
            frameworks.append("React")
        }
        if packageJson.contains("\"vue\"") {
            frameworks.append("Vue")
        }
        if packageJson.contains("\"next\"") {
            frameworks.append("Next.js")
        }
        if packageJson.contains("\"express\"") {
            frameworks.append("Express")
        }
        if packageJson.contains("\"@nestjs") {
            frameworks.append("NestJS")
        }

        return frameworks
    }

    private func detectNodeEntryPoints(at path: String) -> [String] {
        let fileManager = FileManager.default
        var entryPoints: [String] = []

        // Check for common entry points
        let possibleEntries = ["src/index.ts", "src/index.js", "index.ts", "index.js", "app.ts", "app.js"]

        for entry in possibleEntries {
            if fileManager.fileExists(atPath: "\(path)/\(entry)") {
                entryPoints.append(entry)
            }
        }

        return entryPoints
    }

    private func findEntryPoints(at path: String, for type: ProjectType) -> [String] {
        // Simplified implementation - could be enhanced
        return []
    }

    private func readFileContent(at path: String) -> String? {
        try? String(contentsOfFile: path, encoding: .utf8)
    }

    private func hasXcodeProject(at path: String) -> Bool {
        guard let contents = try? FileManager.default.contentsOfDirectory(atPath: path) else {
            return false
        }

        return contents.contains { $0.hasSuffix(".xcodeproj") || $0.hasSuffix(".xcworkspace") }
    }
}
