import os

struct PrivateValues {
    static let log = Logger(subsystem: "backroom", category: "Test")

    func report(_ track: MediaItem, remote: URL, moduleID: String, trackID: String, error: Error) {
        Self.log.error("Stream of \"\(track.title, privacy: .private)\" died: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
        Self.log.info("\(track.title, privacy: .private) via \(moduleID, privacy: .public) from \(remote.absoluteString, privacy: .private)")
        os_log(.error, "[Modules] %{public}@ failed: %{public}@ %{private}@",
               moduleID, SafeLog.error(error), error.localizedDescription)
        os_log(.info, "[Stream] %{private}@ capped by the CDN — falling back to the module's whole-file URL",
               trackID)
        os_log(.info, "[Stream] %{private}@ for %{private}@", track.title, remote.absoluteString)
    }
}
