import Foundation

enum PlaybackRules {
    typealias ShuffleOrder = @Sendable ([MediaItem]) -> [MediaItem]

    static let randomOrder: ShuffleOrder = { $0.shuffled() }

    static func queueOrder(_ items: [MediaItem], startingWith track: MediaItem, shuffled: Bool) -> [MediaItem] {
        guard shuffled, let start = items.firstIndex(where: { $0.id == track.id }) else {
            return shuffled ? items.shuffled() : items
        }
        var rest = items
        let first = rest.remove(at: start)
        return [first] + rest.shuffled()
    }

    static func shuffleUpNext(_ queue: [MediaItem], after position: Int,
                              order: ShuffleOrder = randomOrder) -> [MediaItem] {
        let upNext = min(max(position + 1, 0), queue.count)
        return Array(queue[..<upNext]) + order(Array(queue[upNext...]))
    }

    static func unshuffled(_ queue: [MediaItem], original: [MediaItem],
                           position: Int) -> (queue: [MediaItem], position: Int) {
        guard queue.indices.contains(position) else { return (queue, position) }
        let playing = queue[position]
        let listed = Set(original.map(\.id))
        let inQueue = Set(queue.map(\.id))
        let list = original.filter { inQueue.contains($0.id) }
        let addedBefore = queue[..<position].filter { !listed.contains($0.id) }
        let addedAfter = queue[(position + 1)...].filter { !listed.contains($0.id) }
        let before: [MediaItem]
        let after: [MediaItem]
        if let start = list.firstIndex(where: { $0.id == playing.id }) {
            before = Array(list[..<start])
            after = Array(list[(start + 1)...])
        } else {
            let played = Set(queue[..<position].map(\.id))
            before = list.filter { played.contains($0.id) }
            after = list.filter { !played.contains($0.id) }
        }
        let order = before + addedBefore + [playing] + addedAfter + after
        return (order, before.count + addedBefore.count)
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
