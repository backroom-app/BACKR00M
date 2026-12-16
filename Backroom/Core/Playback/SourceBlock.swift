import Foundation

enum SourceBlock {
    struct Blocked: ListenerFacingError, LocalizedError {
        let triedOthers: Bool

        var notice: Notice {
            "Something went wrong while loading the song."
        }

        var errorDescription: String? { notice.text }
    }

    static func isBotCheck(_ text: String) -> Bool {
        false
    }

    static func fallbacks(order: [String], blocked: String) -> [String] {
        []
    }
}
