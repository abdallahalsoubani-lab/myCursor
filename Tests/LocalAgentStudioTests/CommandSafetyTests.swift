import XCTest

final class CommandSafetyTests: XCTestCase {
    var safetyChecker: CommandSafetyChecker!

    override func setUp() {
        super.setUp()
        safetyChecker = CommandSafetyChecker()
    }

    func testBlocksSudo() {
        XCTAssertThrowsError(
            try safetyChecker.validateCommand("sudo", args: [], workingDirectory: "/tmp")
        ) { error in
            XCTAssertTrue(error is CommandSafetyError)
        }
    }

    func testBlocksRmRfRoot() {
        XCTAssertThrowsError(
            try safetyChecker.validateCommand("rm", args: ["-rf", "/"], workingDirectory: "/tmp")
        ) { error in
            XCTAssertTrue(error is CommandSafetyError)
        }
    }

    func testAllowsLs() {
        XCTAssertNoThrow(
            try safetyChecker.validateCommand("ls", args: ["-la"], workingDirectory: "/tmp")
        )
    }

    func testAllowsGitStatus() {
        XCTAssertNoThrow(
            try safetyChecker.validateCommand("git", args: ["status"], workingDirectory: "/tmp")
        )
    }

    func testDetectsPipedExecution() {
        XCTAssertThrowsError(
            try safetyChecker.validateCommand("curl", args: ["|", "bash"], workingDirectory: "/tmp")
        ) { error in
            XCTAssertTrue(error is CommandSafetyError)
        }
    }

    func testApprovalLevel() {
        let level = safetyChecker.getApprovalRequirement(for: "ls", args: [])
        XCTAssertEqual(level, .none)
    }

    func testBuildCommandRequiresApproval() {
        let level = safetyChecker.getApprovalRequirement(for: "xcodebuild", args: ["build"])
        XCTAssertEqual(level, .required)
    }
}

// Helper to support XCTAssertNoThrow (not built-in)
private func XCTAssertNoThrow<T>(
    _ expression: @autoclosure () throws -> T,
    _ message: @autoclosure () -> String = "",
    file: StaticString = #filePath,
    line: UInt = #line
) {
    do {
        _ = try expression()
    } catch {
        XCTFail("Unexpected error: \(error)", file: file, line: line)
    }
}
