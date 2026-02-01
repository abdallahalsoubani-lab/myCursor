import XCTest

final class IntegrationTests: XCTestCase {
    func testAppConfigLoads() {
        let config = AppConfig.shared
        XCTAssertNotNil(config)
        XCTAssertGreater(config.maxIterations, 0)
        XCTAssertGreater(config.commandTimeoutSeconds, 0)
    }

    func testEnvLoaderIntegration() {
        let env = EnvLoader.shared
        XCTAssertNotNil(env)

        // Verify defaults are loaded
        let model = env.getString("OPENAI_MODEL_STRONG", default: "")
        XCTAssertFalse(model.isEmpty)
    }

    func testAIRouterConfigures() {
        let router = AIRouter.shared
        XCTAssertNotNil(router)

        // At least one provider should be available (even if not configured)
        // This tests the routing system is initialized
    }

    func testFileSystemToolsInitializes() {
        let tools = FileSystemTools.shared
        XCTAssertNotNil(tools)
    }

    func testProjectAnalyzerInitializes() {
        let analyzer = ProjectAnalyzer.shared
        XCTAssertNotNil(analyzer)
    }

    func testCommandRunnerInitializes() {
        let runner = CommandRunner.shared
        XCTAssertNotNil(runner)
    }

    func testCommandSafetyCheckerInitializes() {
        let checker = CommandSafetyChecker.shared
        XCTAssertNotNil(checker)
    }

    func testDiffGeneratorInitializes() {
        let generator = DiffGenerator.shared
        XCTAssertNotNil(generator)
    }

    func testBackupServiceInitializes() {
        let service = BackupService.shared
        XCTAssertNotNil(service)
    }

    func testProjectCreation() {
        let project = Project(
            name: "TestProject",
            path: "/tmp/test",
            type: .swiftPackage,
            frameworks: ["Swift"],
            buildCommands: ["swift build"],
            testCommands: ["swift test"]
        )

        XCTAssertEqual(project.name, "TestProject")
        XCTAssertEqual(project.type, .swiftPackage)
        XCTAssertEqual(project.frameworks.count, 1)
    }

    func testMessageCreation() {
        let message = Message(
            role: .user,
            content: "Test message"
        )

        XCTAssertEqual(message.role, .user)
        XCTAssertEqual(message.content, "Test message")
    }

    func testTaskCreation() {
        let task = AgentTask(
            description: "Test task",
            type: "generic",
            projectId: UUID()
        )

        XCTAssertEqual(task.description, "Test task")
        XCTAssertEqual(task.type, "generic")
        XCTAssertEqual(task.status, TaskStatus.pending.rawValue)
    }

    func testCommandCreation() {
        let command = Command(
            command: "ls",
            args: ["-la"],
            workingDirectory: "/tmp"
        )

        XCTAssertEqual(command.command, "ls")
        XCTAssertEqual(command.args.count, 1)
        XCTAssertTrue(command.fullCommand.contains("ls"))
    }

    func testProjectTypeDetection() {
        let type = ProjectType.xcodeIOS
        XCTAssertEqual(type.displayName, "Xcode iOS")
        XCTAssertFalse(type.icon.isEmpty)
    }
}
