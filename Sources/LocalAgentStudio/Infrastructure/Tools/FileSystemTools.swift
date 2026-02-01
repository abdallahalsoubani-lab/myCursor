import Foundation

struct FileInfo {
    let name: String
    let path: String
    let isDirectory: Bool
    let size: Int64
    let modifiedDate: Date
}

struct FileContent {
    let content: String
    let lineCount: Int
    let encoding: String.Encoding
    let truncated: Bool
}

class FileSystemTools {
    static let shared = FileSystemTools()
    private let fileManager = FileManager.default

    // Default ignore patterns
    private let ignorePatterns = [
        ".git", ".swiftpm", "node_modules", ".build", "DerivedData",
        "__pycache__", ".pytest_cache", ".venv", "dist", "build",
        "target", ".DS_Store", ".vscode", ".idea", "*.xcodeproj"
    ]

    func listFiles(
        at path: String,
        recursive: Bool = false,
        ignorePatterns: [String]? = nil
    ) throws -> [FileInfo] {
        guard fileManager.fileExists(atPath: path) else {
            throw FileSystemError.pathNotFound(path)
        }

        var results: [FileInfo] = []
        let patterns = ignorePatterns ?? self.ignorePatterns

        if recursive {
            results = try listFilesRecursive(at: path, ignorePatterns: patterns)
        } else {
            let contents = try fileManager.contentsOfDirectory(atPath: path)
            for item in contents {
                let fullPath = (path as NSString).appendingPathComponent(item)

                // Check if should ignore
                if shouldIgnore(item, patterns: patterns) {
                    continue
                }

                if let info = getFileInfo(fullPath) {
                    results.append(info)
                }
            }
        }

        return results.sorted { $0.modifiedDate > $1.modifiedDate }
    }

    private func listFilesRecursive(at path: String, ignorePatterns: [String]) throws -> [FileInfo] {
        var results: [FileInfo] = []

        guard let enumerator = fileManager.enumerator(atPath: path) else {
            return []
        }

        for item in enumerator {
            guard let filename = item as? String else { continue }

            // Check if should ignore
            if shouldIgnore(filename, patterns: ignorePatterns) {
                enumerator.skipDescendants()
                continue
            }

            let fullPath = (path as NSString).appendingPathComponent(filename)

            if let info = getFileInfo(fullPath) {
                results.append(info)
            }
        }

        return results
    }

    private func shouldIgnore(_ name: String, patterns: [String]) -> Bool {
        for pattern in patterns {
            if name.contains(pattern) || name == pattern {
                return true
            }
        }
        return false
    }

    private func getFileInfo(_ path: String) -> FileInfo? {
        guard let attributes = try? fileManager.attributesOfItem(atPath: path) else {
            return nil
        }

        let isDir = attributes[.type] as? FileAttributeType == .typeDirectory
        let size = attributes[.size] as? Int64 ?? 0
        let modified = attributes[.modificationDate] as? Date ?? Date()
        let name = (path as NSString).lastPathComponent

        return FileInfo(
            name: name,
            path: path,
            isDirectory: isDir,
            size: size,
            modifiedDate: modified
        )
    }

    func readFile(at path: String, maxLines: Int? = 10000) throws -> FileContent {
        guard fileManager.fileExists(atPath: path) else {
            throw FileSystemError.pathNotFound(path)
        }

        let content = try String(contentsOfFile: path, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)

        let maxLines = maxLines ?? 10000
        let truncated = lines.count > maxLines
        let limitedLines = Array(lines.prefix(maxLines))
        let limitedContent = limitedLines.joined(separator: "\n")

        return FileContent(
            content: limitedContent,
            lineCount: lines.count,
            encoding: .utf8,
            truncated: truncated
        )
    }

    func writeFile(at path: String, content: String) throws {
        let directory = (path as NSString).deletingLastPathComponent

        // Create parent directories if needed
        if !fileManager.fileExists(atPath: directory) {
            try fileManager.createDirectory(atPath: directory, withIntermediateDirectories: true)
        }

        try content.write(toFile: path, atomically: true, encoding: .utf8)
    }

    func deleteFile(at path: String) throws {
        try fileManager.removeItem(atPath: path)
    }

    func fileExists(at path: String) -> Bool {
        fileManager.fileExists(atPath: path)
    }

    func getProjectStructure(at path: String, maxDepth: Int = 3, currentDepth: Int = 0) throws -> ProjectTree {
        guard fileManager.fileExists(atPath: path) else {
            throw FileSystemError.pathNotFound(path)
        }

        let name = (path as NSString).lastPathComponent
        let isDir = try isDirectory(path)

        var children: [ProjectTree] = []

        if isDir && currentDepth < maxDepth {
            let contents = try fileManager.contentsOfDirectory(atPath: path)

            for item in contents where !ignorePatterns.contains(where: { item.contains($0) }) {
                let fullPath = (path as NSString).appendingPathComponent(item)
                let subtree = try getProjectStructure(at: fullPath, maxDepth: maxDepth, currentDepth: currentDepth + 1)
                children.append(subtree)
            }
        }

        let size = try getFileSize(at: path)

        return ProjectTree(
            name: name,
            path: path,
            isDirectory: isDir,
            size: size,
            children: children
        )
    }

    private func isDirectory(_ path: String) throws -> Bool {
        var isDir: ObjCBool = false
        guard fileManager.fileExists(atPath: path, isDirectory: &isDir) else {
            throw FileSystemError.pathNotFound(path)
        }
        return isDir.boolValue
    }

    private func getFileSize(at path: String) throws -> Int64 {
        let attributes = try fileManager.attributesOfItem(atPath: path)
        return attributes[.size] as? Int64 ?? 0
    }
}

struct ProjectTree {
    let name: String
    let path: String
    let isDirectory: Bool
    let size: Int64
    let children: [ProjectTree]
}

enum FileSystemError: LocalizedError {
    case pathNotFound(String)
    case readError(String)
    case writeError(String)

    var errorDescription: String? {
        switch self {
        case .pathNotFound(let path):
            return "Path not found: \(path)"
        case .readError(let msg):
            return "Read error: \(msg)"
        case .writeError(let msg):
            return "Write error: \(msg)"
        }
    }
}
