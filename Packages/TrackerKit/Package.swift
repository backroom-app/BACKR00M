// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TrackerKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9),
    ],
    products: [
        .library(name: "TrackerKit", targets: ["TrackerKit"]),
    ],
    targets: [
        .target(name: "TrackerKit"),
        .testTarget(name: "TrackerKitTests", dependencies: ["TrackerKit"]),
    ]
)
