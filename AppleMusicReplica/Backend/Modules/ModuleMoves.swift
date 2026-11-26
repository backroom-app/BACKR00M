import Foundation

enum ModuleMoves {
    static let youtubeMusicDirect = "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js"

    private static let moved: [String: String] = [
        "https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js": youtubeMusicDirect,
    ]

    private static let removed = ["audius", "torrentio"]

    static let hiddenFromSearch: Set<String> = ["internet-archive-audio"]

    static func isSafeID(_ id: String) -> Bool {
        !id.isEmpty && !id.contains("..")
            && id.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) && $0.isASCII || "._-".unicodeScalars.contains($0) }
    }

    static func downloadProblem(status: Int) -> String? {
        (200..<300).contains(status) ? nil : "That address answered with error \(status)."
    }

    static func admit(_ text: String) -> URL? {
        guard let url = URL(string: current(text.trimmingCharacters(in: .whitespacesAndNewlines))),
              url.scheme?.lowercased() == "https" else { return nil }
        return url
    }

    static func current(_ url: String) -> String {
        moved[url] ?? url
    }

    static func blocked(url: String, moduleID: String) -> Bool {
        let text = (url + " " + moduleID).lowercased()
        return removed.contains { text.contains($0) }
    }
}
