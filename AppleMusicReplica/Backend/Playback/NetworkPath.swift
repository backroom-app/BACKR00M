import Foundation
import Network

enum NetworkPath {
    private static let expensive = Locked<Bool?>(false)
    private static let lane = Work.Lane("app.amr.network-path")
    private static let monitor = NWPathMonitor()
    private static let watching: Void = {
        monitor.pathUpdateHandler = { path in
            let metered = path.isExpensive
            let changed = expensive.withLock { value in
                defer { value = metered }
                return value != metered
            }
            if changed {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .AMRNetworkPathChanged, object: nil)
                }
            }
        }
        monitor.start(queue: lane.queue)
    }()

    static func mayPreload(wifiOnly: Bool, metered: Bool?) -> Bool {
        !(wifiOnly && (metered ?? false))
    }

    static func mayPreload(wifiOnly: Bool) -> Bool {
        _ = watching
        return mayPreload(wifiOnly: wifiOnly, metered: expensive.current)
    }

    static func start() {
        _ = watching
    }
}

extension Notification.Name {
    static let AMRNetworkPathChanged = Notification.Name("AMRNetworkPathChanged")
}
