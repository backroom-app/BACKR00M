// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Backroom",
    platforms: [.iOS(.v26), .macOS(.v26)],
    targets: [
        .target(name: "BackroomCore", path: "Backroom/Core"),
        .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
    ]
)
