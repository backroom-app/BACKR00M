import Foundation

enum DownloadHandoff {
    enum Keep: Equatable, Sendable { case continuedTask, backgroundTime }

    static let permittedSuffix = ".downloads."

    static func keep(songs: Int, userStarted: Bool) -> Keep {
        userStarted && songs > 1 ? .continuedTask : .backgroundTime
    }

    static func identifier(bundle: String, run: UUID) -> String {
        bundle + permittedSuffix + run.uuidString.lowercased()
    }

    static func title(label: String) -> String {
        "Downloading " + label
    }

    static func subtitle(done: Int, of total: Int) -> String {
        "\(done) of \(total)"
    }
}
