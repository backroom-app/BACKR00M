// swift-tools-version: 6.2
import PackageDescription

#if os(Linux)
let crypto: [Package.Dependency] = [.package(url: "https://github.com/apple/swift-crypto.git", exact: "3.10.0")]
let coreDependencies: [Target.Dependency] = [.product(name: "Crypto", package: "swift-crypto")]
#else
let crypto: [Package.Dependency] = []
let coreDependencies: [Target.Dependency] = []
#endif

let package = Package(
    name: "Backroom",
    platforms: [.iOS(.v26), .macOS(.v26)],
    dependencies: crypto,
    targets: [
        .target(
            name: "BackroomCore",
            dependencies: coreDependencies,
            path: "Backroom/Core",
            swiftSettings: [.enableUpcomingFeature("MemberImportVisibility")]
        ),
        .testTarget(name: "BackroomCoreTests", dependencies: ["BackroomCore"], path: "Tests/BackroomCoreTests"),
    ]
)
