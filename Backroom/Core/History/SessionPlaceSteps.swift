import Foundation

struct SessionPlaceSteps: Equatable, Sendable {
    enum Access: Equatable, Sendable {
        case unknown, allowed, refused
    }

    enum Step: Equatable, Sendable {
        case ask, locate, refuseLoudly, turnOffQuietly
    }

    enum Failure: Equatable, Sendable {
        case passing, lasting
    }

    struct Wait: Equatable, Sendable {
        let id: UUID
        let end: Bool
    }

    private struct LastEnd: Equatable, Sendable {
        let id: UUID
        let at: Date
    }

    static let endRefresh: TimeInterval = 2 * 60

    private(set) var waiting: [Wait] = []
    private var lastEnd: LastEnd?
    private var asking = false
    private var askedBySwitch = false

    mutating func turnedOn(_ access: Access) -> [Step] {
        switch access {
        case .unknown: return ask(bySwitch: true)
        case .refused:
            waiting = []
            return [.refuseLoudly]
        case .allowed: return []
        }
    }

    mutating func find(end: Bool, for id: UUID, at now: Date, access: Access) -> [Step] {
        guard access != .refused else { return [] }
        if end {
            if let last = lastEnd, last.id == id, now.timeIntervalSince(last.at) < Self.endRefresh { return [] }
            lastEnd = LastEnd(id: id, at: now)
        }
        waiting.append(Wait(id: id, end: end))
        return access == .allowed ? [.locate] : ask(bySwitch: false)
    }

    mutating func answered(_ access: Access) -> [Step] {
        guard asking, access != .unknown else { return [] }
        asking = false
        if access == .allowed { return waiting.isEmpty ? [] : [.locate] }
        waiting = []
        return askedBySwitch ? [.refuseLoudly] : [.turnOffQuietly]
    }

    mutating func located(at fix: Date) -> [Wait] {
        let found = waiting
        waiting = []
        return found
    }

    mutating func failed(_ failure: Failure) -> [Step] {
        waiting = []
        return []
    }

    private mutating func ask(bySwitch: Bool) -> [Step] {
        guard !asking else { return [] }
        asking = true
        askedBySwitch = bySwitch
        return [.ask]
    }
}
