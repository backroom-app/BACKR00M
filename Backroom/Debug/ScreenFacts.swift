#if DEBUG
import Foundation

struct ScreenFacts: Sendable, Equatable {
    var tab: String
    var nowPlayingOpen: Bool
    var shown: [String]
    var pages: [String]
    var top: String
    var title: String?
    var presentedOnTop: Bool

    var summary: String {
        "\(tab) tab; Now Playing \(nowPlayingOpen ? "open" : "closed"); shown: \(shown.joined(separator: " > "))"
            + (pages.isEmpty ? "" : "; pages: " + pages.joined(separator: ", "))
    }
}
#endif
