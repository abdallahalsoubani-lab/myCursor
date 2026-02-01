import Foundation

class BackupService {
    static let shared = BackupService()

    private let fileManager = FileManager.default

    func createBackup(for project: Project) throws -> BackupPoint {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let backupName = "backup-\(timestamp)"

        // Check if git repo
        if isGitRepository(at: project.path) {
            return try createGitBackup(for: project, named: backupName)
        } else {
            return try createZipBackup(for: project, named: backupName)
        }
    }

    private func createGitBackup(for project: Project, named backupName: String) throws -> BackupPoint {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.currentDirectoryURL = URL(fileURLWithPath: project.path)

        process.arguments = ["-c", "git stash push -m 'agent-\(backupName)'"]

        try process.run()
        process.waitUntilExit()

        return BackupPoint(
            id: UUID(),
            projectId: project.id,
            timestamp: Date(),
            type: .gitStash,
            identifier: "agent-\(backupName)",
            location: project.path
        )
    }

    private func createZipBackup(for project: Project, named backupName: String) throws -> BackupPoint {
        let backupDir = "\(AppConfig.shared.backupsPath)/\(project.id.uuidString)"

        // Create backup directory if needed
        try fileManager.createDirectory(atPath: backupDir, withIntermediateDirectories: true)

        let backupPath = "\(backupDir)/\(backupName).zip"

        // Create zip file (simplified - in production use ZipFoundation or similar)
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-c", "-k", "--sequesterRsrc", "--keepParent", project.path, backupPath]

        try process.run()
        process.waitUntilExit()

        if process.terminationStatus == 0 {
            return BackupPoint(
                id: UUID(),
                projectId: project.id,
                timestamp: Date(),
                type: .zipArchive,
                identifier: backupPath,
                location: backupPath
            )
        } else {
            throw BackupError.backupFailed("Failed to create backup")
        }
    }

    func restore(backup: BackupPoint, to project: Project) throws {
        switch backup.type {
        case .gitStash:
            try restoreGitBackup(backup: backup, project: project)
        case .zipArchive:
            try restoreZipBackup(backup: backup, project: project)
        }
    }

    private func restoreGitBackup(backup: BackupPoint, project: Project) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/bash")
        process.currentDirectoryURL = URL(fileURLWithPath: project.path)

        process.arguments = ["-c", "git stash pop"]

        try process.run()
        process.waitUntilExit()

        if process.terminationStatus != 0 {
            throw BackupError.restoreFailed("Failed to restore git backup")
        }
    }

    private func restoreZipBackup(backup: BackupPoint, project: Project) throws {
        // Delete current project content
        try fileManager.removeItem(atPath: project.path)

        // Extract backup
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-x", "-k", backup.identifier, project.path]

        try process.run()
        process.waitUntilExit()

        if process.terminationStatus != 0 {
            throw BackupError.restoreFailed("Failed to restore zip backup")
        }
    }

    func listBackups(for project: Project) -> [BackupPoint] {
        var backups: [BackupPoint] = []

        // List zip backups
        let backupDir = "\(AppConfig.shared.backupsPath)/\(project.id.uuidString)"

        if let contents = try? fileManager.contentsOfDirectory(atPath: backupDir) {
            for item in contents where item.hasSuffix(".zip") {
                let backupPath = "\(backupDir)/\(item)"
                if let attributes = try? fileManager.attributesOfItem(atPath: backupPath),
                   let modDate = attributes[.modificationDate] as? Date {
                    let backup = BackupPoint(
                        id: UUID(),
                        projectId: project.id,
                        timestamp: modDate,
                        type: .zipArchive,
                        identifier: backupPath,
                        location: backupPath
                    )
                    backups.append(backup)
                }
            }
        }

        return backups.sorted { $0.timestamp > $1.timestamp }
    }

    private func isGitRepository(at path: String) -> Bool {
        fileManager.fileExists(atPath: "\(path)/.git")
    }
}

struct BackupPoint: Identifiable {
    let id: UUID
    let projectId: UUID
    let timestamp: Date
    let type: BackupType
    let identifier: String // Git stash name or zip file path
    let location: String

    var displayName: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
        return "Backup - \(formatter.string(from: timestamp))"
    }
}

enum BackupType {
    case gitStash
    case zipArchive
}

enum BackupError: LocalizedError {
    case backupFailed(String)
    case restoreFailed(String)

    var errorDescription: String? {
        switch self {
        case .backupFailed(let msg):
            return "Backup failed: \(msg)"
        case .restoreFailed(let msg):
            return "Restore failed: \(msg)"
        }
    }
}
