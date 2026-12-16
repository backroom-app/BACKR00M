import Foundation

enum ShareText {
    static func card(_ title: String, _ artist: String) -> String { "\(title): \(artist)" }

    static func album(_ title: String, _ artist: String, trackTitles: [String]) -> String {
        let list = trackTitles.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")
        return card(title, artist) + "\n\n" + list
    }
}
