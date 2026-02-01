import Foundation

class DiffGenerator {
    static let shared = DiffGenerator()

    func generateUnifiedDiff(
        filePath: String,
        oldContent: String,
        newContent: String
    ) -> String {
        let oldLines = oldContent.components(separatedBy: .newlines)
        let newLines = newContent.components(separatedBy: .newlines)

        var diff = ""
        diff += "--- \(filePath)\n"
        diff += "+++ \(filePath)\n"

        let hunks = generateHunks(oldLines: oldLines, newLines: newLines)

        for hunk in hunks {
            diff += hunk
        }

        return diff
    }

    private func generateHunks(oldLines: [String], newLines: [String]) -> [String] {
        var hunks: [String] = []

        // Simple implementation: show all differences
        // A more sophisticated implementation would use LCS algorithm
        let maxOldLine = oldLines.count
        let maxNewLine = newLines.count
        let maxLine = max(maxOldLine, maxNewLine)

        var currentHunk: [String] = []
        var hunkStart = 0
        var inHunk = false

        for i in 0..<maxLine {
            let oldLine = i < oldLines.count ? oldLines[i] : nil
            let newLine = i < newLines.count ? newLines[i] : nil

            if oldLine != newLine {
                if !inHunk {
                    hunkStart = i
                    inHunk = true
                }

                currentHunk.append("@@ -\(hunkStart + 1),\(oldLines.count) +\(hunkStart + 1),\(newLines.count) @@")

                if let old = oldLine {
                    currentHunk.append("- \(old)")
                }
                if let new = newLine {
                    currentHunk.append("+ \(new)")
                }
            } else {
                if inHunk {
                    if let line = oldLine {
                        currentHunk.append("  \(line)")
                    }
                    hunks.append(currentHunk.joined(separator: "\n") + "\n")
                    currentHunk = []
                    inHunk = false
                }
            }
        }

        if !currentHunk.isEmpty {
            hunks.append(currentHunk.joined(separator: "\n") + "\n")
        }

        return hunks
    }

    func parseUnifiedDiff(_ diff: String) -> [DiffChange] {
        let lines = diff.components(separatedBy: .newlines)
        var changes: [DiffChange] = []
        var currentFile: String?
        var currentHunks: [DiffChange.DiffHunk] = []
        var currentLines: [DiffChange.DiffLine] = []
        var oldStart = 0
        var newStart = 0

        for line in lines {
            if line.hasPrefix("---") {
                // Old file marker
                if let filePath = extractFilePath(from: line) {
                    currentFile = filePath
                }
            } else if line.hasPrefix("+++") {
                // New file marker
                continue
            } else if line.hasPrefix("@@") {
                // Hunk header
                if !currentLines.isEmpty, let file = currentFile {
                    let hunk = DiffChange.DiffHunk(
                        oldStart: oldStart,
                        oldLines: 1,
                        newStart: newStart,
                        newLines: 1,
                        lines: currentLines
                    )
                    currentHunks.append(hunk)
                    currentLines = []
                }

                let parts = line.components(separatedBy: " ")
                if parts.count >= 3 {
                    if let oldRange = parseRange(parts[1]) {
                        oldStart = oldRange.0
                    }
                    if let newRange = parseRange(parts[2]) {
                        newStart = newRange.0
                    }
                }
            } else if line.hasPrefix("-") {
                let content = String(line.dropFirst())
                currentLines.append(DiffChange.DiffLine(
                    type: "remove",
                    content: content,
                    lineNumber: oldStart
                ))
            } else if line.hasPrefix("+") {
                let content = String(line.dropFirst())
                currentLines.append(DiffChange.DiffLine(
                    type: "add",
                    content: content,
                    lineNumber: newStart
                ))
            } else if line.hasPrefix(" ") {
                let content = String(line.dropFirst())
                currentLines.append(DiffChange.DiffLine(
                    type: "context",
                    content: content,
                    lineNumber: oldStart
                ))
            }
        }

        if let file = currentFile {
            if !currentLines.isEmpty {
                let hunk = DiffChange.DiffHunk(
                    oldStart: oldStart,
                    oldLines: 1,
                    newStart: newStart,
                    newLines: 1,
                    lines: currentLines
                )
                currentHunks.append(hunk)
            }

            changes.append(DiffChange(
                filePath: file,
                operation: "modify",
                hunks: currentHunks
            ))
        }

        return changes
    }

    private func extractFilePath(from line: String) -> String? {
        let parts = line.components(separatedBy: "\t")
        if let path = parts.first {
            return String(path.dropFirst(4)) // Remove "--- " prefix
        }
        return nil
    }

    private func parseRange(_ range: String) -> (Int, Int)? {
        let parts = range.components(separatedBy: ",")
        guard let firstPart = parts.first, let start = Int(firstPart) else {
            return nil
        }

        let count = parts.count > 1 ? Int(parts[1]) ?? 1 : 1
        return (start, count)
    }

    func applyDiffPatch(
        originalContent: String,
        diff: String
    ) -> String? {
        let lines = originalContent.components(separatedBy: .newlines)
        let diffLines = diff.components(separatedBy: .newlines)

        var result = lines
        var lineOffset = 0

        for diffLine in diffLines {
            if diffLine.hasPrefix("-") && !diffLine.hasPrefix("---") {
                // Remove line
                let content = String(diffLine.dropFirst())
                // Find and remove the matching line
                if let index = result.firstIndex(of: content) {
                    result.remove(at: index)
                    lineOffset -= 1
                }
            } else if diffLine.hasPrefix("+") && !diffLine.hasPrefix("+++") {
                // Add line
                let content = String(diffLine.dropFirst())
                // Find where to insert
                // This is simplified; a full implementation would use hunk headers
                result.append(content)
                lineOffset += 1
            }
        }

        return result.joined(separator: "\n")
    }
}
