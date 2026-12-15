import Foundation

struct NetworkVisit: Codable, Equatable, Sendable {
    let host: String
    let purpose: String
    let requests: Int
    let bytes: Int
    let at: Date
}

struct NetworkHost: Equatable, Sendable {
    let host: String
    let purpose: String
    let requests: Int
    let bytes: Int
}

enum NetworkLedger {
    static let kept = 200

    static func adding(_ visit: NetworkVisit, to visits: [NetworkVisit]) -> [NetworkVisit] {
        Array(([visit] + visits).sorted { $0.at > $1.at }.prefix(kept))
    }

    static func month(_ visits: [NetworkVisit], now: Date, calendar: Calendar) -> [NetworkHost] {
        var hosts: [String: NetworkHost] = [:]
        for visit in visits where calendar.isDate(visit.at, equalTo: now, toGranularity: .month) {
            let found = hosts[visit.host] ?? NetworkHost(host: visit.host, purpose: visit.purpose, requests: 0, bytes: 0)
            hosts[visit.host] = NetworkHost(host: found.host, purpose: found.purpose,
                                            requests: found.requests + visit.requests, bytes: found.bytes + visit.bytes)
        }
        return hosts.values.sorted { $0.requests != $1.requests ? $0.requests > $1.requests : $0.host < $1.host }
    }

    static func total(_ visits: [NetworkVisit], now: Date, calendar: Calendar) -> Int {
        month(visits, now: now, calendar: calendar).reduce(0) { $0 + $1.requests }
    }

    static func size(_ bytes: Int) -> String {
        bytes >= 1_000_000 ? "\(Int((Double(bytes) / 1_000_000).rounded())) MB" : "\(Int((Double(bytes) / 1_000).rounded())) KB"
    }
}
