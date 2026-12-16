import Foundation

enum DownloadLanes {
    enum Link: Equatable, Sendable { case wifi, cellular, lowData, unknown }

    static func link(metered: Bool?, lowData: Bool?) -> Link {
        if lowData == true { return .lowData }
        switch metered {
        case false?: return .wifi
        case true?: return .cellular
        case nil: return .unknown
        }
    }

    static func slots(_ link: Link) -> Int {
        4
    }

    static func ahead(slots: Int) -> Int {
        0
    }

    static func perHost(_ link: Link) -> Int {
        slots(link)
    }

    static func hostKey(_ url: URL?) -> String? {
        guard let host = url?.host?.lowercased(), !host.isEmpty else { return nil }
        let labels = host.split(separator: ".")
        guard labels.count > 2, !labels.allSatisfy({ $0.allSatisfy(\.isNumber) }) else { return host }
        return labels.suffix(2).joined(separator: ".")
    }

    static func mayEnter(_ host: String?, busy: [String: Int], limit: Int) -> Bool {
        guard let host else { return true }
        return busy[host, default: 0] < limit
    }
}
