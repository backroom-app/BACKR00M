import Foundation

struct SessionPlaceSteps: Equatable, Sendable {
    enum Access: Equatable, Sendable {
        case unknown, allowed, refused
    }

    enum Step: Equatable, Sendable {
        case ask, locate, stop, refuseLoudly, turnOffQuietly
    }

    enum Failure: Equatable, Sendable {
        case passing, lasting

        static let locationDomain = "kCLErrorDomain"
        static let locationUnknown = 0

        static func of(domain: String, code: Int) -> Failure {
            domain == locationDomain && code == locationUnknown ? .passing : .lasting
        }
    }

    struct Wait: Equatable, Sendable {
        let id: UUID
        let end: Bool
    }

    private struct Waiting: Equatable, Sendable {
        let wait: Wait
        let since: Date
    }

    private struct LastEnd: Equatable, Sendable {
        let id: UUID
        let at: Date
    }

    static let endRefresh: TimeInterval = 2 * 60
    static let fixWindow: TimeInterval = 5 * 60
    static let retries = 2

    private var queue: [Waiting] = []
    private var tries = 0
    private var lastEnd: LastEnd?
    private var asking = false
    private var askedBySwitch = false
    private var locating = false

    var waiting: [Wait] { queue.map(\.wait) }

    mutating func switched(on: Bool, access: Access) -> [Step] {
        on ? turnedOn(access) : turnedOff()
    }

    private mutating func turnedOn(_ access: Access) -> [Step] {
        switch access {
        case .unknown: return ask(bySwitch: true)
        case .refused:
            queue = []
            return [.refuseLoudly]
        case .allowed: return []
        }
    }

    mutating func find(end: Bool, for id: UUID, at now: Date, access: Access, on: Bool, open: Bool) -> [Step] {
        guard on, open, access != .refused else { return [] }
        if end {
            if let last = lastEnd, last.id == id, now.timeIntervalSince(last.at) < Self.endRefresh { return [] }
            lastEnd = LastEnd(id: id, at: now)
        }
        queue.append(Waiting(wait: Wait(id: id, end: end), since: now))
        return access == .allowed ? locate() : ask(bySwitch: false)
    }

    mutating func answered(_ access: Access, on: Bool, open: Bool) -> [Step] {
        guard asking, access != .unknown else { return [] }
        asking = false
        if !on {
            forget()
            return []
        }
        if access == .allowed { return waiting.isEmpty || !open ? [] : locate() }
        queue = []
        return askedBySwitch ? [.refuseLoudly] : [.turnOffQuietly]
    }

    private mutating func turnedOff() -> [Step] {
        (queue, tries, asking, locating) = ([], 0, false, false)
        return [.stop]
    }

    mutating func located(at fix: Date, on: Bool) -> [Wait] {
        defer { forget() }
        guard on else { return [] }
        return queue.filter { abs(fix.timeIntervalSince($0.since)) <= Self.fixWindow }.map(\.wait)
    }

    mutating func failed(domain: String, code: Int, on: Bool, open: Bool) -> [Step] {
        failed(.of(domain: domain, code: code), on: on, open: open)
    }

    private mutating func failed(_ failure: Failure, on: Bool, open: Bool) -> [Step] {
        guard on, open, failure == .passing, tries < Self.retries, !queue.isEmpty else {
            forget()
            return []
        }
        tries += 1
        return [.locate]
    }

    private mutating func forget() {
        (queue, tries, locating) = ([], 0, false)
    }

    private mutating func locate() -> [Step] {
        guard !locating else { return [] }
        locating = true
        return [.locate]
    }

    private mutating func ask(bySwitch: Bool) -> [Step] {
        guard !asking else { return [] }
        asking = true
        askedBySwitch = bySwitch
        return [.ask]
    }
}
