import XCTest

final class DiffGeneratorTests: XCTestCase {
    var diffGenerator: DiffGenerator!

    override func setUp() {
        super.setUp()
        diffGenerator = DiffGenerator()
    }

    func testGenerateUnifiedDiff() {
        let oldContent = "line 1\nline 2\nline 3"
        let newContent = "line 1\nline 2 modified\nline 3"

        let diff = diffGenerator.generateUnifiedDiff(
            filePath: "test.swift",
            oldContent: oldContent,
            newContent: newContent
        )

        XCTAssertTrue(diff.contains("--- test.swift"))
        XCTAssertTrue(diff.contains("+++ test.swift"))
    }

    func testDiffContainsChanges() {
        let oldContent = "let x = 5"
        let newContent = "let x = 10"

        let diff = diffGenerator.generateUnifiedDiff(
            filePath: "test.swift",
            oldContent: oldContent,
            newContent: newContent
        )

        XCTAssertTrue(diff.contains("let x = 5") || diff.contains("let x = 10"))
    }

    func testParseDiff() {
        let diff = """
        --- test.swift
        +++ test.swift
        @@ -1,3 +1,3 @@
         let x = 5
        -let y = 10
        +let y = 20
         let z = 30
        """

        let changes = diffGenerator.parseUnifiedDiff(diff)

        XCTAssertEqual(changes.count, 1)
        XCTAssertEqual(changes.first?.filePath, "test.swift")
        XCTAssertEqual(changes.first?.operation, "modify")
    }

    func testParseMultilineChanges() {
        let diff = """
        --- file.swift
        +++ file.swift
        @@ -1,5 +1,7 @@
         import Foundation
        +import SwiftUI
        +
         struct ContentView: View {
         }
        """

        let changes = diffGenerator.parseUnifiedDiff(diff)

        XCTAssertEqual(changes.count, 1)
        XCTAssertFalse(changes[0].hunks.isEmpty)
    }
}
