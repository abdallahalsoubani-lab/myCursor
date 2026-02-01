import Foundation

class CommandRunner {
    static let shared = CommandRunner()

    private let safetyChecker = CommandSafetyChecker.shared
    private let timeout: TimeInterval

    init() {
        self.timeout = TimeInterval(AppConfig.shared.commandTimeoutSeconds)
    }

    func runCommand(
        _ command: String,
        args: [String] = [],
        workingDirectory: String,
        environment: [String: String] = [:],
        onOutput: ((String) -> Void)? = nil
    ) async throws -> CommandResult {
        // Safety check
        try safetyChecker.validateCommand(command, args: args, workingDirectory: workingDirectory)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.currentDirectoryURL = URL(fileURLWithPath: workingDirectory)

        // Build the full command
        let fullCommand = buildCommand(command, args: args)

        process.arguments = ["-c", fullCommand]

        // Set environment
        var env = ProcessInfo.processInfo.environment
        env.merge(environment) { _, new in new }
        process.environment = env

        // Setup pipes for output
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        let startTime = Date()

        do {
            try process.run()

            // Monitor output asynchronously
            let outputTask = Task {
                while process.isRunning {
                    let availableData = outputPipe.fileHandleForReading.availableData
                    if !availableData.isEmpty {
                        if let output = String(data: availableData, encoding: .utf8) {
                            onOutput?(output)
                        }
                    }
                    try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
                }
            }

            // Wait for process with timeout
            var completed = false
            let deadline = Date().addingTimeInterval(timeout)

            while process.isRunning {
                if Date() > deadline {
                    process.terminate()
                    let result = CommandResult(
                        exitCode: -1,
                        stdout: getOutputData(outputPipe),
                        stderr: getOutputData(errorPipe),
                        duration: Date().timeIntervalSince(startTime),
                        wasKilled: true,
                        commandRun: fullCommand
                    )
                    return result
                }
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            }

            // Get final output
            let stdout = getOutputData(outputPipe)
            let stderr = getOutputData(errorPipe)

            outputTask.cancel()

            let duration = Date().timeIntervalSince(startTime)

            return CommandResult(
                exitCode: process.terminationStatus,
                stdout: stdout,
                stderr: stderr,
                duration: duration,
                wasKilled: false,
                commandRun: fullCommand
            )
        } catch {
            throw CommandExecutionError.launchFailed("Failed to launch process: \(error.localizedDescription)")
        }
    }

    private func buildCommand(_ command: String, args: [String]) -> String {
        let quotedArgs = args.map { arg in
            arg.contains(" ") ? "\"\(arg)\"" : arg
        }.joined(separator: " ")

        if quotedArgs.isEmpty {
            return command
        }
        return "\(command) \(quotedArgs)"
    }

    private func getOutputData(_ pipe: Pipe) -> String {
        let fileHandle = pipe.fileHandleForReading
        let data = fileHandle.readDataToEndOfFile()
        return String(data: data, encoding: .utf8) ?? ""
    }
}

enum CommandExecutionError: LocalizedError {
    case launchFailed(String)
    case timeout
    case terminated

    var errorDescription: String? {
        switch self {
        case .launchFailed(let msg):
            return "Failed to launch command: \(msg)"
        case .timeout:
            return "Command timed out"
        case .terminated:
            return "Command was terminated"
        }
    }
}
