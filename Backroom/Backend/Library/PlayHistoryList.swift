import Foundation

struct PlayHistoryEntry: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    var item: MediaItem
    let playedAt: Date
    var secondsListened: TimeInterval? = nil
    var completed: Bool? = nil
    var counted: Bool? = nil

    var isCounted: Bool { counted ?? true }
}

enum PlayCount {
    static let shortest: TimeInterval = 10

    static func counts(_ heard: TimeInterval) -> Bool {
        heard >= shortest
    }
}

struct PlayHistoryList {
    static let limit = 50_000

    enum Change {
        case record(PlayHistoryEntry)
        case remove((PlayHistoryEntry) -> Bool)
    }

    let limit: Int
    private(set) var entries: [PlayHistoryEntry] = []
    private(set) var isLoaded = false
    private var held: [Change] = []

    init(limit: Int = Self.limit) {
        self.limit = limit
    }

    static func counted(_ entries: [PlayHistoryEntry]) -> [PlayHistoryEntry] {
        entries.filter(\.isCounted)
    }

    @discardableResult
    mutating func apply(_ change: Change) -> Bool {
        if !isLoaded { held.append(change) }
        return Self.apply(change, to: &entries, limit: limit)
    }

    mutating func land(_ stored: [PlayHistoryEntry]) -> Bool {
        guard !isLoaded else { return false }
        var next = stored
        var changed = false
        for change in held {
            if Self.apply(change, to: &next, limit: limit) { changed = true }
        }
        entries = next
        held = []
        isLoaded = true
        return changed
    }

    private static func apply(_ change: Change, to list: inout [PlayHistoryEntry], limit: Int) -> Bool {
        switch change {
        case .record(let entry):
            if let first = list.first, first.item.id == entry.item.id,
               abs(entry.playedAt.timeIntervalSince(first.playedAt)) < 3.0 {
                guard let seconds = entry.secondsListened, (first.secondsListened ?? 0) < seconds else { return false }
                list[0].secondsListened = seconds
                list[0].completed = entry.completed ?? first.completed
                list[0].counted = entry.counted ?? first.counted
                return true
            }
            list.insert(entry, at: 0)
            if list.count > limit { list.removeLast(list.count - limit) }
            return true
        case .remove(let isRemoved):
            guard list.contains(where: isRemoved) else { return false }
            list.removeAll(where: isRemoved)
            return true
        }
    }
}
