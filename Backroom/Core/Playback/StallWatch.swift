import Foundation

struct StallWatch: Equatable, Sendable {
    enum Step: Equatable, Sendable {
        case none
        case wait
        case retry
        case giveUp
    }

    static let giveUpAfter: TimeInterval = 20
    static let retryGap: TimeInterval = 1

    private(set) var since: TimeInterval?
    private(set) var lastRetry: TimeInterval?
    private(set) var tries = 0

    var isStalled: Bool { since != nil }

    mutating func step(engine: PlaybackRules.Engine, wantsToPlay: Bool, buffered: Bool,
                       atEnd: Bool, now: TimeInterval) -> Step {
        guard wantsToPlay, !atEnd, engine != .playing else {
            self = StallWatch()
            return .none
        }
        let start = since ?? now
        since = start
        if now - start >= Self.giveUpAfter {
            self = StallWatch()
            return .giveUp
        }
        guard engine != .waiting, buffered || now - start >= Self.retryGap else { return .wait }
        if let lastRetry, now - lastRetry < Self.retryGap { return .wait }
        lastRetry = now
        tries += 1
        return .retry
    }
}

struct StallError: ListenerFacingError, LocalizedError {
    var errorDescription: String? { "The song stopped loading." }
}
