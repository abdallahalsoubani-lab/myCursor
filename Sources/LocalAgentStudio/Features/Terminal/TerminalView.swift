import SwiftUI

struct TerminalView: View {
    @StateObject private var viewModel = TerminalViewModel()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 8) {
                    Text("💻")

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Terminal")
                            .font(.headline)

                        Text(viewModel.currentCommand)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                if viewModel.isRunning {
                    ProgressView()
                        .scaleEffect(0.8)
                }

                Button(action: viewModel.clear) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.output.isEmpty)

                Button(action: viewModel.stop) {
                    Image(systemName: "stop.fill")
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .disabled(!viewModel.isRunning)
            }
            .padding()
            .background(Color(.controlBackgroundColor))
            .border(Color(.separator), width: 1)

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(viewModel.output)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.green)
                            .textSelection(.enabled)
                            .padding()
                            .id("bottom")
                    }
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .onChange(of: viewModel.output) { _ in
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
                .background(Color.black.opacity(0.8))
            }

            Divider()

            HStack(spacing: 8) {
                Text("$")
                    .foregroundColor(.green)
                    .font(.system(.caption, design: .monospaced))

                TextField("Enter command", text: $viewModel.commandInput)
                    .font(.system(.caption, design: .monospaced))
                    .textFieldStyle(.roundedBorder)
                    .disabled(viewModel.isRunning)
                    .onSubmit {
                        Task {
                            await viewModel.executeCommand()
                        }
                    }

                Button(action: {
                    Task {
                        await viewModel.executeCommand()
                    }
                }) {
                    Image(systemName: "arrow.right")
                }
                .disabled(viewModel.isRunning || viewModel.commandInput.isEmpty)
            }
            .padding()
            .background(Color(.controlBackgroundColor))
        }
        .background(Color(.systemBackground))
    }
}

@MainActor
class TerminalViewModel: ObservableObject {
    @Published var output: String = ""
    @Published var commandInput: String = ""
    @Published var currentCommand: String = ""
    @Published var isRunning = false

    func executeCommand() async {
        guard !commandInput.isEmpty else { return }

        let command = commandInput
        commandInput = ""
        currentCommand = command
        isRunning = true

        output += "$ \(command)\n"

        // Simulate command execution
        let runner = CommandRunner.shared

        do {
            let result = try await runner.runCommand(
                "echo",
                args: [command],
                workingDirectory: NSHomeDirectory()
            ) { chunk in
                Task { @MainActor in
                    self.output += chunk
                }
            }

            if result.success {
                output += result.stdout + "\n"
            } else {
                output += result.stderr + "\n"
            }
        } catch {
            output += "Error: \(error.localizedDescription)\n"
        }

        isRunning = false
    }

    func stop() {
        // Implementation to stop current command
        isRunning = false
    }

    func clear() {
        output = ""
        currentCommand = ""
    }
}

#Preview {
    TerminalView()
        .frame(height: 300)
}
