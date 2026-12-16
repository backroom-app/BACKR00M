import Foundation

struct NetworkVisit: Codable, Equatable, Sendable {
    let host: String
    let purpose: String
    let requests: Int
    let bytes: Int
    let at: Date
    var title: String? = nil
}

struct NetworkHost: Equatable, Sendable {
    let host: String
    let purpose: String
    let requests: Int
    let bytes: Int
}

enum NetworkLedger {
    static let kept = 200
    static let placeNames = "Place names for your sessions"

    static func site(_ host: String) -> String {
        let labels = host.lowercased().split(separator: ".").map(String.init)
        guard labels.count > 2 else { return labels.joined(separator: ".") }
        let shortPair = labels[labels.count - 1].count == 2 && labels[labels.count - 2].count <= 3
        return labels.suffix(shortPair ? 3 : 2).joined(separator: ".")
    }

    static func module(_ name: String) -> String {
        name + " module"
    }

    static func refused(_ name: String) -> String {
        module(name) + ", refused"
    }

    static func adding(_ visit: NetworkVisit, to visits: [NetworkVisit], calendar: Calendar = .current) -> [NetworkVisit] {
        var all = visits
        if visit.title == nil, let index = all.firstIndex(where: {
            $0.title == nil && $0.host == visit.host && $0.purpose == visit.purpose && calendar.isDate($0.at, inSameDayAs: visit.at)
        }) {
            let found = all[index]
            all[index] = NetworkVisit(host: found.host, purpose: found.purpose, requests: found.requests + visit.requests,
                                      bytes: found.bytes + visit.bytes, at: max(found.at, visit.at))
        } else {
            all.append(visit)
        }
        return Array(all.sorted { $0.at > $1.at }.prefix(kept))
    }

    static func title(_ visit: NetworkVisit) -> String {
        if let title = visit.title { return title }
        guard visit.purpose == placeNames else { return visit.purpose }
        return visit.requests == 1 ? "Looked up 1 place name" : "Looked up \(visit.requests) place names"
    }

    static func line(_ visit: NetworkVisit) -> String {
        let requests = visit.requests == 1 ? "1 request" : "\(visit.requests) requests"
        let size = visit.bytes > 0 ? " · " + self.size(visit.bytes) : ""
        return "\(requests) to \(visit.host)\(size)"
    }

    static func month(_ visits: [NetworkVisit], now: Date, calendar: Calendar) -> [NetworkHost] {
        var hosts: [String: NetworkHost] = [:]
        for visit in visits where calendar.isDate(visit.at, equalTo: now, toGranularity: .month) {
            let line = visit.host + "\n" + visit.purpose
            let found = hosts[line] ?? NetworkHost(host: visit.host, purpose: visit.purpose, requests: 0, bytes: 0)
            hosts[line] = NetworkHost(host: found.host, purpose: found.purpose,
                                            requests: found.requests + visit.requests, bytes: found.bytes + visit.bytes)
        }
        return hosts.values.sorted { $0.requests != $1.requests ? $0.requests > $1.requests : ($0.host, $0.purpose) < ($1.host, $1.purpose) }
    }

    static func total(_ visits: [NetworkVisit], now: Date, calendar: Calendar) -> Int {
        month(visits, now: now, calendar: calendar).reduce(0) { $0 + $1.requests }
    }

    static func size(_ bytes: Int) -> String {
        bytes >= 1_000_000 ? "\(Int((Double(bytes) / 1_000_000).rounded())) MB" : "\(Int((Double(bytes) / 1_000).rounded())) KB"
    }
}
