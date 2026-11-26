import Foundation
import Network

enum NetworkPath {
    private static let expensive = Locked(false)
    private static let lane = Work.Lane("app.amr.network-path")
    private static let monitor = NWPathMonitor()

    static var isExpensive: Bool {
        expensive.current
    }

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
