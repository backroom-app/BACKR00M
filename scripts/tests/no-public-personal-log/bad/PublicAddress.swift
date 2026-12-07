import os

struct PublicAddress {
    static let log = Logger(subsystem: "backroom", category: "Test")

    func report(_ remote: URL) {
        Self.log.error("could not load \(remote.absoluteString, privacy: .public)")
    }
}
