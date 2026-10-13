// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ArtistGridKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9),
    ],
    products: [
        .library(name: "ArtistGridKit", targets: ["ArtistGridKit"]),
    ],
    targets: [
        .target(name: "ArtistGridKit"),
        .testTarget(name: "ArtistGridKitTests", dependencies: ["ArtistGridKit"]),
    ]
)
