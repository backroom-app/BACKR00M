import Foundation

enum SourceBlock {
    struct Blocked: ListenerFacingError, LocalizedError {
        let triedOthers: Bool

        var notice: Notice {
            triedOthers
                ? "YouTube is blocking playback on this network right now, and your other modules didn't have this song. Try again later."
                : "YouTube is blocking playback on this network right now. Add another streaming module in Settings › Modules, or try again later."
        }

        var errorDescription: String? { notice.text }
    }

    static func isBotCheck(_ text: String) -> Bool {
        text.replacingOccurrences(of: "’", with: "'").localizedCaseInsensitiveContains("confirm you're not a bot")
    }

    static func fallbacks(order: [String], blocked: String) -> [String] {
        var seen: Set<String> = [blocked]
        return order.filter { seen.insert($0).inserted }
    }
}
