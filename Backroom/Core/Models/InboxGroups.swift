import Foundation

struct InboxEvent: Hashable, Sendable {
    enum Kind: String, Sendable {
        case reaction, reply, mention
    }

    let id: String
    let kind: Kind
    let subject: String
    let person: String
    let at: Date
}

struct InboxGroup: Hashable, Sendable, Identifiable {
    let kind: InboxEvent.Kind
    let subject: String
    let people: [String]
    let events: [String]
    let latest: Date

    var id: String { kind.rawValue + "|" + subject }
    var others: Int { max(0, people.count - 1) }
}

enum InboxGroups {
    static let alertAt = [1, 10, 100, 1000, 10000]

    static func grouped(_ events: [InboxEvent]) -> [InboxGroup] {
        var order: [String] = []
        var buckets: [String: [InboxEvent]] = [:]
        for event in events.sorted(by: { $0.at > $1.at }) {
            let key = event.kind.rawValue + "|" + event.subject
            if buckets[key] == nil { order.append(key) }
            buckets[key, default: []].append(event)
        }
        return order.compactMap { key in
            guard let bucket = buckets[key], let newest = bucket.first else { return nil }
            var seen = Set<String>()
            let people = bucket.map(\.person).filter { seen.insert($0).inserted }
            return InboxGroup(kind: newest.kind, subject: newest.subject, people: people, events: bucket.map(\.id), latest: newest.at)
        }
    }

    static func names(_ first: String, others: Int) -> String {
        switch others {
        case 0: first
        case 1: "\(first) and 1 other"
        default: "\(first) and \(others) others"
        }
    }

    static func alerts(before: Int, after: Int) -> Bool {
        alertAt.contains { before < $0 && after >= $0 }
    }
}
