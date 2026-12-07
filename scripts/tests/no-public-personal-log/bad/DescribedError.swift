import os

struct DescribedError {
    static let log = Logger(subsystem: "backroom", category: "Test")

    func report(_ error: Error) {
        Self.log.error("Preload failed: \(String(describing: error), privacy: .private)")
    }
}
