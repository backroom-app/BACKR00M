import Foundation
import Network

enum NetworkPath {
    private static let expensive = Locked<Bool?>(nil)
    private static let lowData = Locked<Bool?>(nil)
    private static let online = Locked<Bool?>(nil)
    private static let constrained = Locked<Bool?>(nil)
    private static let lane = Work.Lane("app.amr.network-path")
    private static let monitor = NWPathMonitor()
    private static let watching: Void = {
        monitor.pathUpdateHandler = { path in
            let metered = path.isExpensive
            let constrained = path.isConstrained
            let reachable = path.status == .satisfied
            constrained.set(path.isConstrained)
            let meteredChanged = expensive.withLock { value in
                defer { value = metered }
                return value != metered
            }
            let constrainedChanged = lowData.withLock { value in
                defer { value = constrained }
                return value != constrained
            }
            let reachableChanged = online.withLock { value in
                defer { value = reachable }
                return value != reachable
            }
            if meteredChanged || constrainedChanged || reachableChanged {
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .AMRNetworkPathChanged, object: nil)
                }
            }
        }
        monitor.start(queue: lane.queue)
    }()

    static func mayPreload(wifiOnly: Bool) -> Bool {
        _ = watching
        return PlaybackRules.mayPreload(wifiOnly: wifiOnly, metered: expensive.current, lowData: lowData.current)
    }

    static var isOnline: Bool? {
        _ = watching
        return online.current
    }

    static var isConstrained: Bool? {
        _ = watching
        return constrained.current
    }

    static func start() {
        _ = watching
    }
}

extension Notification.Name {
    static let AMRNetworkPathChanged = Notification.Name("AMRNetworkPathChanged")
}
