import Foundation

struct PlanState: Equatable, Sendable {
    enum Level: String, Equatable, Sendable {
        case none, dated, lasting
    }

    enum Source: String, Equatable, Sendable {
        case server, storeKit, unknown
    }

    let level: Level
    let until: Date?
    let sandbox: Bool
    let source: Source
    let checked: Date?

    static let unknown = PlanState(level: .none, until: nil, sandbox: false, source: .unknown, checked: nil)

    func active(at now: Date) -> Bool {
        switch level {
        case .lasting: true
        case .dated: until.map { $0 > now } ?? false
        case .none: false
        }
    }

    static func fromServer(_ body: Data, at now: Date) -> PlanState? {
        guard let json = try? JSONSerialization.jsonObject(with: body) else { return nil }
        let row = (json as? [[String: Any]])?.first ?? (json as? [String: Any])
        guard let row, let word = row["level"] as? String, let level = Level(rawValue: word) else { return nil }
        let until = (row["until"] as? String).flatMap(date)
        if level == .dated, until == nil { return nil }
        return PlanState(level: level, until: level == .dated ? until : nil, sandbox: row["sandbox"] as? Bool ?? false,
                         source: .server, checked: now)
    }

    static func date(_ text: String) -> Date? {
        guard text.utf8.count <= 40 else { return nil }
        let plain = text.replacingOccurrences(of: #"\.\d+"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: " ", with: "T")
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: plain)
    }

    struct Held: Equatable, Sendable {
        let level: Level
        let since: Date
        let ends: Date?
        let refunded: Bool
    }

    static func fromStore(_ held: [Held], at now: Date) -> PlanState? {
        let live = held.filter { !$0.refunded }
        if live.contains(where: { $0.level == .lasting }) {
            return PlanState(level: .lasting, until: nil, sandbox: false, source: .storeKit, checked: nil)
        }
        let ends = live.filter { $0.level == .dated }.compactMap(\.ends).filter { $0 > now }
        guard let end = ends.max() else { return nil }
        return PlanState(level: .dated, until: end, sandbox: false, source: .storeKit, checked: nil)
    }

    static func resolve(server: PlanState?, held: [Held], now: Date) -> PlanState {
        let local = fromStore(held, at: now)
        guard let server, server.source == .server else { return local ?? .unknown }
        guard let local, !server.active(at: now), let checked = server.checked else { return server }
        let newer = held.contains { !$0.refunded && $0.since > checked }
        return newer ? local : server
    }
}
