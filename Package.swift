// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "LocalAgentStudio",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "LocalAgentStudio", targets: ["LocalAgentStudio"])
    ],
    dependencies: [
    ],
    targets: [
        .executableTarget(
            name: "LocalAgentStudio",
            dependencies: [],
            path: "Sources/LocalAgentStudio",
            swiftSettings: [
                .unsafeFlags(["-suppress-warnings"], .when(configuration: .debug))
            ]
        ),
        .testTarget(
            name: "LocalAgentStudioTests",
            dependencies: ["LocalAgentStudio"],
            path: "Tests/LocalAgentStudioTests"
        )
    ]
)
