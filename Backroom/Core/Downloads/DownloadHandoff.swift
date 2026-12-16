import Foundation

enum DownloadHandoff {
    enum Keep: Equatable, Sendable { case continuedTask, backgroundTime }

    static func keep(songs: Int, userStarted: Bool) -> Keep {
        .backgroundTime
    }

    static func identifier(bundle: String, run: UUID) -> String {
        bundle
    }

    static func title(label: String) -> String {
        label
    }

    static func subtitle(done: Int, of total: Int) -> String {
        ""
    }
}
