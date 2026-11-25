import Foundation
import Network

/// Whether the current connection is metered (cellular / personal hotspot), for
/// the "Only preload on Wi-Fi" setting. Read from any thread.
enum NetworkPath {
    private static let expensive = Locked(false)
    private static let lane = Work.Lane("app.amr.network-path")
    private static let monitor = NWPathMonitor()

    static var isExpensive: Bool {
        expensive.current
    }

    /// Start watching; posts `.AMRNetworkPathChanged` (on main) when metered-ness flips,
    /// so a Wi-Fi-only preload that was waiting resumes the moment Wi-Fi returns.
    static func start() {
        monitor.pathUpdateHandler = { path in
            let isExpensive = path.isExpensive
            let changed = expensive.withLock { value in
                let changed = value != isExpensive
                value = isExpensive
                return changed
            }
            if changed {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .AMRNetworkPathChanged, object: nil)
                }
            }
        }
        monitor.start(queue: lane.queue)
    }
}

extension Notification.Name {
    static let AMRNetworkPathChanged = Notification.Name("AMRNetworkPathChanged")
}
