import SwiftUI

struct DiffReviewView: View {
    let change: FileChange
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(change.filePath)
                        .font(.headline)

                    Text("Operation: \(change.operation)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .border(Color(.separator), width: 1)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(change.unifiedDiff.components(separatedBy: .newlines).indices, id: \.self) { index in
                        let line = change.unifiedDiff.components(separatedBy: .newlines)[index]
                        DiffLineView(line: line)
                    }
                }
                .font(.system(.caption, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .background(Color(.controlBackgroundColor))

            HStack(spacing: 12) {
                Button(action: { dismiss() }) {
                    Label("Cancel", systemImage: "xmark")
                }
                .buttonStyle(.bordered)

                Spacer()

                Button(action: { dismiss() }) {
                    Label("Apply", systemImage: "checkmark")
                }
                .buttonStyle(.bordered)
                .tint(.green)
            }
            .padding()
            .background(Color(.systemBackground))
        }
    }
}

struct DiffLineView: View {
    let line: String

    var body: some View {
        HStack(spacing: 0) {
            if line.hasPrefix("+") && !line.hasPrefix("+++") {
                // Added line
                HStack(spacing: 8) {
                    Text("+")
                        .foregroundColor(.green)
                        .font(.system(.caption, design: .monospaced))
                        .frame(width: 16)

                    Text(String(line.dropFirst()))
                        .foregroundColor(.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(Color.green.opacity(0.1))

            } else if line.hasPrefix("-") && !line.hasPrefix("---") {
                // Removed line
                HStack(spacing: 8) {
                    Text("-")
                        .foregroundColor(.red)
                        .font(.system(.caption, design: .monospaced))
                        .frame(width: 16)

                    Text(String(line.dropFirst()))
                        .foregroundColor(.red)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(Color.red.opacity(0.1))

            } else {
                // Context line
                HStack(spacing: 8) {
                    Text(" ")
                        .font(.system(.caption, design: .monospaced))
                        .frame(width: 16)

                    Text(line)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 2)
                .padding(.horizontal, 8)
            }
        }
    }
}

#Preview {
    let change = FileChange(
        filePath: "Sources/App.swift",
        operation: "modify",
        unifiedDiff: "--- a/Sources/App.swift\n+++ b/Sources/App.swift\n@@ -1,5 +1,6 @@\n import Foundation\n-let x = 5\n+let x = 10\n+let y = 15\n func main() {\n     print(x)\n",
        lineCount: 5
    )

    DiffReviewView(change: change)
}
