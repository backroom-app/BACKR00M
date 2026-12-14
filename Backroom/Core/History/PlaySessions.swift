import Foundation

struct PlaySession<Play: ListenedPlay & Identifiable & Sendable>: Identifiable, Sendable where Play.ID == UUID {
    let id: String
    let header: SessionHeader?
    var plays: [Play]
    var start: Date
    var end: Date

    var heard: TimeInterval { plays.reduce(0) { $0 + $1.heardSeconds } }
}

enum PlaySessions {
    enum Order: String, CaseIterable, Identifiable, Sendable {
        case newest = "Most Recent"
        case oldest = "Oldest"
        case listening = "Most Listening"

        var id: String { rawValue }
    }

    struct Key: Equatable, Sendable {
        let plays: Int
        let sessions: Int
        let current: SessionHeader?
        let order: Order
        let artist: String?
        var places = false
    }

    struct Listing<Play: ListenedPlay & Identifiable & Sendable>: Sendable where Play.ID == UUID {
        let key: Key
        let sessions: [PlaySession<Play>]
        let titles: [String: String]
        let places: [String: String]
        let continued: [String: String]
        let heads: [String: Date]
        let currentID: String?
    }

    static func listing<Play>(_ plays: [Play], headers: [SessionHeader], key: Key,
                              calendar: Calendar = .current) -> Listing<Play> {
        let all = headers + (key.current.map { [$0] } ?? [])
        let grouped = group(plays, headers: all)
        let shown = order(filter(grouped, artist: key.artist), by: key.order)
        let byID = Dictionary(all.map { ($0.id, $0) }) { first, _ in first }
        var titles: [String: String] = [:]
        var places: [String: String] = [:]
        var continued: [String: String] = [:]
        for session in shown {
            titles[session.id] = HistoryText.day(session.start, calendar: calendar)
            if key.places, let header = session.header, let place = SessionCalendar.place(header) { places[session.id] = place }
            if let header = session.header,
               let line = HistoryText.continued(header, parent: header.parent.flatMap { byID[$0] }, places: key.places) {
                continued[session.id] = line
            }
        }
        return Listing(key: key, sessions: shown, titles: titles, places: places, continued: continued,
                       heads: dayHeads(shown, order: key.order, calendar: calendar),
                       currentID: key.current?.id.uuidString)
    }

    static func group<Play>(_ plays: [Play], headers: [SessionHeader],
                            gap: TimeInterval = SessionTracker.idleGap) -> [PlaySession<Play>] {
        let windows = headers.sorted { $0.startedAt < $1.startedAt }
        var result: [PlaySession<Play>] = []
        var open: (header: SessionHeader?, plays: [Play], start: Date, end: Date)?
        func close() {
            guard let done = open, let oldest = done.plays.last else { return }
            let id = done.header?.id.uuidString ?? "plays-\(oldest.id.uuidString)"
            result.append(PlaySession(id: id, header: done.header, plays: done.plays, start: done.start, end: done.end))
            open = nil
        }
        for play in plays.sorted(by: { $0.playedAt > $1.playedAt }) {
            let header = session(of: play.playedAt, in: windows)
            let began = play.playedAt.addingTimeInterval(-play.heardSeconds)
            if var current = open, joins(current.header, current.start, header, play.playedAt, gap: gap) {
                current.plays.append(play)
                current.start = min(current.start, began)
                open = current
                continue
            }
            close()
            open = (header, [play], min(header?.startedAt ?? began, began),
                    max(header?.endedAt ?? play.playedAt, play.playedAt))
        }
        close()
        return result
    }

    static func filter<Play>(_ sessions: [PlaySession<Play>], artist: String?) -> [PlaySession<Play>] {
        guard let wanted = artist?.lowercased() else { return sessions }
        return sessions.compactMap { session in
            var kept = session
            kept.plays = session.plays.filter { $0.listenedArtist.lowercased() == wanted }
            return kept.plays.isEmpty ? nil : kept
        }
    }

    static func order<Play>(_ sessions: [PlaySession<Play>], by order: Order) -> [PlaySession<Play>] {
        switch order {
        case .newest: sessions.sorted { $0.end > $1.end }
        case .oldest: sessions.sorted { $0.end < $1.end }
        case .listening: sessions.sorted { $0.heard != $1.heard ? $0.heard > $1.heard : $0.end > $1.end }
        }
    }

    static func cover<Play>(_ plays: [Play], album: (Play) -> String?) -> Play? {
        var counts: [String: Int] = [:]
        var newest: [String: Int] = [:]
        for (index, play) in plays.enumerated() {
            guard let key = album(play) else { continue }
            counts[key, default: 0] += 1
            if newest[key] == nil { newest[key] = index }
        }
        let best = counts.max { a, b in a.value != b.value ? a.value < b.value : newest[a.key, default: 0] > newest[b.key, default: 0] }
        return best.flatMap { newest[$0.key] }.map { plays[$0] } ?? plays.first
    }

    static func jump<Play>(_ sessions: [PlaySession<Play>], to range: DateInterval) -> String? {
        if let inside = sessions.first(where: { $0.start < range.end && $0.end >= range.start }) { return inside.id }
        func distance(_ session: PlaySession<Play>) -> TimeInterval {
            max(range.start.timeIntervalSince(session.end), session.start.timeIntervalSince(range.end), 0)
        }
        return sessions.min { distance($0) < distance($1) }?.id
    }

    static func dayHeads<Play>(_ sessions: [PlaySession<Play>], order: Order,
                               calendar: Calendar = .current) -> [String: Date] {
        guard order != .listening else { return [:] }
        var heads: [String: Date] = [:]
        var last: Date?
        for session in sessions {
            let day = calendar.startOfDay(for: session.start)
            if day != last { heads[session.id] = day }
            last = day
        }
        return heads
    }

    private static func session(of moment: Date, in windows: [SessionHeader]) -> SessionHeader? {
        var low = 0
        var high = windows.count
        while low < high {
            let mid = (low + high) / 2
            if windows[mid].startedAt <= moment { low = mid + 1 } else { high = mid }
        }
        return windows[max(0, low - 2)..<low].reversed().first { SessionArtists.window($0).contains(moment) }
    }

    private static func joins(_ openHeader: SessionHeader?, _ openStart: Date, _ header: SessionHeader?,
                              _ playedAt: Date, gap: TimeInterval) -> Bool {
        switch (openHeader, header) {
        case let (open?, next?): open.id == next.id
        case (nil, nil): openStart.timeIntervalSince(playedAt) <= gap
        default: false
        }
    }
}

struct SessionFolds: Equatable, Sendable {
    private var flipped: Set<String> = []

    static func startsOpen(_ end: Date, now: Date, calendar: Calendar = .current) -> Bool {
        calendar.dateInterval(of: .weekOfYear, for: now)?.contains(end) ?? calendar.isDate(end, inSameDayAs: now)
    }

    func isOpen(_ id: String, end: Date, now: Date, calendar: Calendar = .current) -> Bool {
        Self.startsOpen(end, now: now, calendar: calendar) != flipped.contains(id)
    }

    mutating func toggle(_ id: String) {
        if flipped.contains(id) { flipped.remove(id) } else { flipped.insert(id) }
    }
}
