// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TaskManagerPro",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(name: "TaskManagerPro", targets: ["App"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "App",
            dependencies: ["Core", "MockData"],
            path: "Sources/App"
        ),
        .target(
            name: "Core",
            dependencies: [],
            path: "Sources/Core"
        ),
        .target(
            name: "MockData",
            dependencies: ["Core"],
            path: "Sources/MockData"
        )
    ]
)
