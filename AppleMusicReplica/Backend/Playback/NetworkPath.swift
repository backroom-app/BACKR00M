import Foundation
import Network

/// Whether the current connection is metered (cellular / personal hotspot), for
/// the "Only preload on Wi-Fi" setting. Read from any thread.
enum NetworkPath {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var expensive = false
    private static let monitor = NWPathMonitor()

    static var isExpensive: Bool {
        lock.lock(); defer { lock.unlock() }
        return expensive
    }

    /// Start watching; posts `.AMRNetworkPathChanged` (on main) when metered-ness flips,
    /// so a Wi-Fi-only preload that was waiting resumes the moment Wi-Fi returns.
    static func start() {
        monitor.pathUpdateHandler = { path in
            lock.lock()
            let changed = expensive != path.isExpensive
            expensive = path.isExpensive
            lock.unlock()
            if changed {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .AMRNetworkPathChanged, object: nil)
                }
            }
        }
        monitor.start(queue: DispatchQueue(label: "app.amr.network-path"))
    }
}

extension Notification.Name {
    static let AMRNetworkPathChanged = Notification.Name("AMRNetworkPathChanged")
}
