import Foundation

enum TapShare {
    static let closeMeters = 0.10
    static let closeSignal = -38
    static let closeReadings = 2
    static let serviceType = "backroom-tap"

    enum Message: Codable, Equatable, Sendable {
        case hello(uwb: Data?)
        case accept
        case decline
        case profile(id: String)
    }

    enum Phase: Equatable, Sendable {
        case looking
        case asking
        case waiting
        case shared(String)
        case declined
    }

    struct Session: Equatable, Sendable {
        private(set) var phase: Phase = .looking
        private(set) var mine = false
        private(set) var theirs = false
        private(set) var sent = false
        private var closeRun = 0

        init() {}

        mutating func distance(_ meters: Double?) {
            reading(meters.map { $0 <= TapShare.closeMeters } ?? false)
        }

        mutating func signal(_ dBm: Int) {
            reading(dBm >= TapShare.closeSignal && dBm < 0)
        }

        mutating func accept(me: String) -> [Message] {
            guard phase == .asking || phase == .waiting, !mine else { return [] }
            mine = true
            phase = .waiting
            return [.accept] + swap(me: me)
        }

        mutating func decline() -> [Message] {
            guard phase != .declined, !sent else { return [] }
            phase = .declined
            return [.decline]
        }

        mutating func received(_ message: Message, me: String) -> [Message] {
            guard phase != .declined else { return [] }
            switch message {
            case .hello:
                return []
            case .accept:
                guard phase != .looking else { return [] }
                theirs = true
                return swap(me: me)
            case .decline:
                if case .shared = phase { return [] }
                phase = .declined
                return []
            case .profile(let id):
                guard mine, theirs, UUID(uuidString: id) != nil else { return [] }
                phase = .shared(id.lowercased())
                return []
            }
        }

        private mutating func reading(_ close: Bool) {
            guard phase == .looking else { return }
            closeRun = close ? closeRun + 1 : 0
            if closeRun >= TapShare.closeReadings { phase = .asking }
        }

        private mutating func swap(me: String) -> [Message] {
            guard mine, theirs, !sent, UUID(uuidString: me) != nil else { return [] }
            sent = true
            return [.profile(id: me.lowercased())]
        }
    }
}
