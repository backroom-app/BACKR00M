import Foundation

extension PlaybackRules {
    static func upcomingIndex(position: Int, count: Int, repeatMode: PlaybackCoordinator.RepeatMode) -> Int? {
        guard count > 0, repeatMode != .one else { return nil }
        let candidate = position + 1
        if candidate < count { return candidate }
        return repeatMode == .all ? 0 : nil
    }
}
