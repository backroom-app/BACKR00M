import Foundation

enum PlaybackRules {
    static func queueOrder(_ items: [MediaItem], startingWith track: MediaItem, shuffled: Bool) -> [MediaItem] {
        guard shuffled, let start = items.firstIndex(where: { $0.id == track.id }) else {
            return shuffled ? items.shuffled() : items
        }
        var rest = items
        let first = rest.remove(at: start)
        return [first] + rest.shuffled()
    }

    static func shuffleUpNext(_ queue: [MediaItem], after position: Int) -> [MediaItem] {
        let upNext = min(max(position + 1, 0), queue.count)
        return Array(queue[..<upNext]) + queue[upNext...].shuffled()
    }

    static func unshuffled(_ queue: [MediaItem], original: [MediaItem],
                           position: Int) -> (queue: [MediaItem], position: Int) {
        (queue, position)
    }

    static func listenThreshold(duration: TimeInterval?) -> TimeInterval {
        min((duration ?? 180) / 2, 240)
    }

    enum SleepEnding: Equatable { case stopAtSongEnd, fadeNow }

    static let sleepOverrun: TimeInterval = 5 * 60

    static func sleepEnding(songRemaining: TimeInterval?) -> SleepEnding {
        guard let songRemaining, songRemaining <= sleepOverrun else { return .fadeNow }
        return .stopAtSongEnd
    }

    static func upcomingIndex(position: Int, count: Int, repeatMode: PlaybackCoordinator.RepeatMode) -> Int? {
        guard count > 0, repeatMode != .one else { return nil }
        let candidate = position + 1
        if candidate < count { return candidate }
        return repeatMode == .all ? 0 : nil
    }
}
