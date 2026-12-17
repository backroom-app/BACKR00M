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

    static func barWindow(position: Int, count: Int) -> Range<Int> {
        guard count > 0 else { return 0..<0 }
        let at = min(max(position, 0), count - 1)
        return max(at - 2, 0)..<min(at + 3, count)
    }

    static func cacheOrder<Item>(active: Item, ahead: [Item], behind: [Item], playing: Bool) -> [Item] {
        playing ? ahead + behind + [active] : [active] + ahead + behind
    }

    static func mayPreload(wifiOnly: Bool, metered: Bool?, lowData: Bool?) -> Bool {
        lowData != true && !(wifiOnly && (metered ?? true))
    }

    static func carriedRows(from old: [String], to new: [String]) -> [Int?] {
        var first: [String: Int] = [:]
        first.reserveCapacity(old.count)
        var later = [Int](repeating: -1, count: old.count)
        for index in old.indices.reversed() {
            if let next = first[old[index]] { later[index] = next }
            first[old[index]] = index
        }
        return new.map { id in
            guard let index = first[id], index >= 0 else { return nil }
            first[id] = later[index]
            return index
        }
    }

    enum Engine: Equatable, Sendable { case none, paused, waiting, playing }

    static func showsPlaying(engine: Engine, starting: Bool, pausedByUser: Bool) -> Bool {
        switch engine {
        case .playing: return true
        case .waiting: return !pausedByUser
        case .paused, .none: return starting && !pausedByUser
        }
    }

    static func tapPlays(engine: Engine, starting: Bool, pausedByUser: Bool) -> Bool {
        !showsPlaying(engine: engine, starting: starting, pausedByUser: pausedByUser)
    }

    static func playsList(_ list: [MediaItem], tapped id: String) -> Bool {
        list.count > 1 && list.contains { $0.id == id }
    }

    enum RowTap: Equatable, Sendable {
        case start
        case resume
        case resumeInList(at: TimeInterval)
    }

    static func rowTap(tapped id: String, current: String?, showsPlaying: Bool, at time: TimeInterval,
                       playingFrom listOrder: [String], tappedIn list: [String]) -> RowTap {
        guard current == id, !showsPlaying else { return .start }
        guard list.count > 1, list != listOrder else { return .resume }
        return .resumeInList(at: time)
    }

    enum BarSlide: Equatable, Sendable {
        case forward, back
    }

    static func barSlide(playingFrom listOrder: [String], queue: [String], at position: Int,
                         tappedIn list: [String], tapped id: String) -> BarSlide? {
        guard !list.isEmpty, list == listOrder, queue.indices.contains(position), queue[position] != id,
              let target = queue.firstIndex(of: id) else { return nil }
        return target > position ? .forward : .back
    }
}

struct LoadingSong: Equatable, Sendable {
    let id: String?
    let key: String

    func shows(rowID: String?, rowKey: String?) -> Bool {
        if let rowID { return rowID == id }
        return rowKey == key
    }

    static func barShows(_ song: LoadingSong?, rowsShowing: Int) -> Bool {
        song?.id != nil && rowsShowing == 0
    }
}
