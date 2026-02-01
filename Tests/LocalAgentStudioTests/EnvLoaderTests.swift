import XCTest

final class EnvLoaderTests: XCTestCase {
    var envLoader: EnvLoader!

    override func setUp() {
        super.setUp()
        envLoader = EnvLoader()
    }

    func testDefaultValuesLoaded() {
        XCTAssertEqual(envLoader.getString("MAX_ITERATIONS"), "6")
        XCTAssertEqual(envLoader.getString("COMMAND_TIMEOUT_SECONDS"), "300")
    }

    func testGetString() {
        let value = envLoader.getString("MAX_ITERATIONS", default: "10")
        XCTAssertNotNil(value)
    }

    func testGetInt() {
        let value = envLoader.getInt("MAX_ITERATIONS", default: 10)
        XCTAssertEqual(value, 6)
    }

    func testGetBool() {
        let value = envLoader.getBool("AUTO_BACKUP_ENABLED", default: false)
        XCTAssertTrue(value)
    }

    func testDefaultsWhenKeyMissing() {
        let value = envLoader.getString("NONEXISTENT_KEY", default: "default")
        XCTAssertEqual(value, "default")
    }
}
