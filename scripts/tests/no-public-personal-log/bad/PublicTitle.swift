import os

struct PublicTitle {
    static let log = Logger(subsystem: "backroom", category: "Test")

    func report(_ track: MediaItem, reason: String) {
        Self.log.error("title=\(track.title, privacy: .private) artist=\(track.artistName, privacy: .public) reason=\(reason, privacy: .public)")
    }
}
