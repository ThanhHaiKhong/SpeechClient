// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SpeechClient",
    platforms: [
        .iOS(.v17), .macOS(.v14),
    ],
    products: [
        .singleTargetLibrary("SpeechClient"),
        .singleTargetLibrary("SpeechClientLive"),
    ],
    dependencies: [
        .package(
            url: "https://github.com/pointfreeco/swift-composable-architecture.git",
            from: "1.25.5"
        ),
    ],
    targets: [
        .target(
            name: "SpeechClient",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
            ]
        ),
        .target(
            name: "SpeechClientLive",
            dependencies: [
                .product(name: "ComposableArchitecture", package: "swift-composable-architecture"),
                "SpeechClient",
            ]
        ),
        .testTarget(
            name: "SpeechClientTests",
            dependencies: ["SpeechClient"]
        ),
        .testTarget(
            name: "SpeechClientLiveTests",
            dependencies: ["SpeechClient", "SpeechClientLive"]
        ),
    ]
)

extension Product {
    static func singleTargetLibrary(_ name: String) -> Product {
        .library(name: name, targets: [name])
    }
}
