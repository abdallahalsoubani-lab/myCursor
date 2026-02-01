import Foundation

class CommandSafetyChecker {
    static let shared = CommandSafetyChecker()

    private let blockedCommands = [
        "sudo", "su", "doas", "chmod", "chown", "mkfs", "dd", "fdisk",
        "shutdown", "reboot", "halt", "poweroff", "init"
    ]

    private let blockedPaths = [
        "/System", "/Library", "/usr", "/bin", "/sbin", "/etc",
        "/var", "/private", "/Volumes"
    ]

    func validateCommand(
        _ command: String,
        args: [String],
        workingDirectory: String
    ) throws {
        // Check if command is blocked
        if isBlockedCommand(command) {
            throw CommandSafetyError.blockedCommand("Command '\(command)' is blocked")
        }

        // Check for rm -rf with dangerous paths
        if command == "rm" {
            if args.contains("-rf") || args.contains("-r") {
                for arg in args {
                    if isDangerousPath(arg) {
                        throw CommandSafetyError.dangerousPath("Dangerous path in rm command: \(arg)")
                    }
                }
            }
        }

        // Check for piped execution (curl | bash, wget | sh)
        let allArgs = [command] + args
        let joined = allArgs.joined(separator: " ")

        if joined.contains("|") {
            if (command.contains("curl") || command.contains("wget")) &&
                (joined.contains("bash") || joined.contains("sh")) {
                throw CommandSafetyError.pipedExecution("Piped command execution is blocked for security")
            }
        }

        // Verify working directory is valid
        if !isValidWorkingDirectory(workingDirectory) {
            throw CommandSafetyError.invalidWorkingDirectory("Working directory outside project scope")
        }
    }

    private func isBlockedCommand(_ command: String) -> Bool {
        let baseName = (command as NSString).lastPathComponent

        for blocked in blockedCommands {
            if baseName.contains(blocked) {
                return true
            }
        }

        // Block commands that try to modify system
        if baseName.contains("chmod") && baseName.contains("777") {
            return true
        }

        return false
    }

    private func isDangerousPath(_ path: String) -> Bool {
        let expanded = expandPath(path)

        // Check for root directory and common system paths
        if expanded == "/" || expanded == "~" || expanded.hasPrefix("~") {
            return true
        }

        for blockedPath in blockedPaths {
            if expanded.hasPrefix(blockedPath) {
                return true
            }
        }

        return false
    }

    private func expandPath(_ path: String) -> String {
        if path.hasPrefix("~") {
            return path.replacingOccurrences(of: "~", with: NSHomeDirectory())
        }
        return path
    }

    private func isValidWorkingDirectory(_ directory: String) -> Bool {
        // Always allow project directories
        return !directory.isEmpty
    }

    func getApprovalRequirement(for command: String, args: [String]) -> ApprovalLevel {
        let safeCommands = [
            "ls", "cat", "head", "tail", "grep", "find", "tree",
            "git status", "git diff", "git log", "git branch",
            "npm run", "yarn", "pnpm",
            "swift test", "swift build"
        ]

        let baseName = (command as NSString).lastPathComponent

        // Check safe list
        for safe in safeCommands {
            if baseName.contains(safe) {
                return .none
            }
        }

        // Git commands that need approval
        if baseName == "git" {
            if args.contains("push") || args.contains("reset") || args.contains("rebase") {
                return .required
            }
            return .none
        }

        // Build commands need approval
        if baseName == "xcodebuild" || baseName == "swift" {
            return .required
        }

        // Package managers need approval
        if baseName.contains("npm") || baseName.contains("pip") || baseName.contains("yarn") {
            if args.contains("install") {
                return .required
            }
            return .none
        }

        // Default: require approval
        return .required
    }
}

enum ApprovalLevel {
    case none // No approval needed
    case warning // Show warning but can be skipped
    case required // Must be approved
}

enum CommandSafetyError: LocalizedError {
    case blockedCommand(String)
    case dangerousPath(String)
    case pipedExecution(String)
    case invalidWorkingDirectory(String)

    var errorDescription: String? {
        switch self {
        case .blockedCommand(let msg):
            return msg
        case .dangerousPath(let msg):
            return msg
        case .pipedExecution(let msg):
            return msg
        case .invalidWorkingDirectory(let msg):
            return msg
        }
    }
}
