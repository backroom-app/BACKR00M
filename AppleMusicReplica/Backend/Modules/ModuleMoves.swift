import Foundation

enum ModuleMoves {
    static let moved: [String: String] = [
        "https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js":
            "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js",
    ]

    static func current(_ url: String) -> String {
        moved[url] ?? url
    }
}
