// swift-tools-version: 5.9
import PackageDescription

#if os(Linux)
let crypto: [Package.Dependency] = [.package(url: "https://github.com/apple/swift-crypto.git", exact: "3.10.0")]
let kitDependencies: [Target.Dependency] = [.product(name: "Crypto", package: "swift-crypto")]
#else
let crypto: [Package.Dependency] = []
let kitDependencies: [Target.Dependency] = []
#endif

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
    dependencies: crypto,
    targets: [
        .target(name: "TrackerKit", dependencies: kitDependencies),
        .testTarget(name: "TrackerKitTests", dependencies: ["TrackerKit"]),
    ]
)
