import Foundation

enum LockScreenSync {
    struct State: Equatable, Sendable {
        let trackID: String
        let rate: Float
        let second: Int
    }

    enum Command: Equatable, Sendable {
        case play
        case pause
        case toggle
    }

    static func state(trackID: String, showsPlaying: Bool, playbackRate: Float, elapsed: TimeInterval) -> State {
        State(trackID: trackID, rate: showsPlaying ? playbackRate : 0, second: Int(elapsed))
    }

    static func pushesOnTick(_ new: State, over last: State?, showsPlaying: Bool, advancing: Bool) -> Bool {
        guard showsPlaying else { return false }
        return new != last
    }

    static func wantsPlaying(after command: Command, showsPlaying: Bool) -> Bool {
        switch command {
        case .play: true
        case .pause: false
        case .toggle: !showsPlaying
        }
    }
}
