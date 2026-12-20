// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Far20",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "Far20Core", targets: ["Far20Core"]),
        .executable(name: "Far20App", targets: ["Far20App"])
    ],
    targets: [
        .target(
            name: "Far20Core",
            path: "Sources/Far20Core"
        ),
        .executableTarget(
            name: "Far20App",
            dependencies: ["Far20Core"],
            path: "Sources/Far20App"
        ),
        .testTarget(
            name: "Far20CoreTests",
            dependencies: ["Far20Core"],
            path: "Tests/Far20CoreTests"
        )
    ]
)
