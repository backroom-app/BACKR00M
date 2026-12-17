import Foundation

struct SessionOrigin: Codable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable { case playlist, album, songs }

    let kind: Kind
    let id: String?
    let name: String

    static func kept(_ first: SessionOrigin?, now: SessionOrigin?) -> SessionOrigin? {
        guard let first else { return now }
        guard let now, first.kind == .playlist, now.kind == .playlist, first.id != nil, now.id == first.id else { return first }
        return now
    }
}

enum SessionRepeat: String, Codable, Sendable {
    case off, all, one
}

struct SessionPlay: Codable, Equatable, Sendable {
    let id: String
    let at: Date
    var heard: TimeInterval
}

struct SessionPlace: Codable, Equatable, Sendable {
    static let fresh: TimeInterval = 15 * 60

    let name: String
    let at: Date
}

struct ListeningSession: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var parent: UUID?
    var startedAt: Date
    var endedAt: Date
    var heard: TimeInterval = 0
    var origin: SessionOrigin?
    var queue: [String] = []
    var listOrder: [String] = []
    var position = 0
    var elapsed: TimeInterval = 0
    var shuffled = false
    var repeatMode = SessionRepeat.off
    var plays: [SessionPlay] = []
    var edits = 0
    var startPlace: SessionPlace?
    var endPlace: SessionPlace?
    var schema = HistorySchema.version

    var playedIDs: [String] { plays.map(\.id) }
    var upNext: [String] { queue.indices.contains(position) ? Array(queue[(position + 1)...]) : [] }
    var current: String? { queue.indices.contains(position) ? queue[position] : nil }
}

struct SessionHeader: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var parent: UUID?
    var startedAt: Date
    var endedAt: Date
    var heard: TimeInterval
    var origin: SessionOrigin?
    var songs: Int
    var played: Int
    var artworkID: String?
    var startPlace: SessionPlace?
    var endPlace: SessionPlace?
    var chunk: String

    init(_ session: ListeningSession, chunk: String) {
        id = session.id
        parent = session.parent
        startedAt = session.startedAt
        endedAt = session.endedAt
        heard = session.heard
        origin = session.origin
        songs = session.queue.count
        played = Set(session.playedIDs).count
        artworkID = session.plays.first?.id ?? session.current
        startPlace = session.startPlace
        endPlace = session.endPlace
        self.chunk = chunk
    }
}

struct SessionIndex: Codable, Equatable, Sendable {
    var schema = HistorySchema.version
    var sessions: [SessionHeader] = []
}

struct PlayerSnapshot: Equatable, Sendable {
    var queue: [String]
    var listOrder: [String]
    var position: Int
    var elapsed: TimeInterval
    var shuffled: Bool
    var repeatMode: SessionRepeat
    var isPlaying: Bool
    var origin: SessionOrigin?

    var current: String? { queue.indices.contains(position) ? queue[position] : nil }
}

struct SessionTracker: Sendable {
    static let idleGap: TimeInterval = 30 * 60
    static let minimumHeard: TimeInterval = 30
    static let longestStep: TimeInterval = 120

    private(set) var active: ListeningSession?
    private var wasPlaying = false
    private var lastSeen: Date?
    private var continuing: UUID?
    private var lastQueue: [String] = []

    init(active: ListeningSession? = nil) {
        self.active = active
        lastSeen = active?.endedAt
        lastQueue = active?.queue ?? []
    }

    static func keeps(_ session: ListeningSession) -> Bool {
        session.heard >= minimumHeard
    }

    mutating func observe(_ snapshot: PlayerSnapshot, at now: Date) -> ListeningSession? {
        var closed: ListeningSession?
        if var session = active {
            let step = lastSeen.map { now.timeIntervalSince($0) } ?? 0
            if wasPlaying, step > 0 { add(min(step, Self.longestStep), to: &session) }
            let idle = now.timeIntervalSince(session.endedAt)
            if snapshot.isPlaying, !wasPlaying, idle > Self.idleGap {
                active = session
                closed = close()
                if closed != nil, session.queue == snapshot.queue { continuing = session.id }
            } else {
                active = session
            }
        }
        if active == nil {
            guard snapshot.isPlaying, snapshot.current != nil else {
                wasPlaying = false
                lastSeen = now
                return closed
            }
            active = ListeningSession(id: UUID(), parent: continuing, startedAt: now, endedAt: now)
            continuing = nil
            lastQueue = snapshot.queue
        }
        if var session = active {
            update(&session, with: snapshot, at: now)
            active = session
        }
        wasPlaying = snapshot.isPlaying
        lastSeen = now
        return closed
    }

    mutating func replaceQueue(at now: Date) -> ListeningSession? {
        if var session = active, wasPlaying, let seen = lastSeen {
            add(min(max(now.timeIntervalSince(seen), 0), Self.longestStep), to: &session)
            active = session
        }
        wasPlaying = false
        lastSeen = now
        return close()
    }

    mutating func continueFrom(_ parent: UUID, at now: Date) -> ListeningSession? {
        let closed = replaceQueue(at: now)
        continuing = parent
        return closed
    }

    mutating func place(_ place: SessionPlace, end: Bool, for id: UUID) -> Bool {
        guard var session = active, session.id == id else { return false }
        if end { session.endPlace = place } else { session.startPlace = place }
        active = session
        return true
    }

    mutating func close() -> ListeningSession? {
        defer {
            active = nil
            lastQueue = []
        }
        guard let session = active, Self.keeps(session) else { return nil }
        return session
    }

    private func add(_ seconds: TimeInterval, to session: inout ListeningSession) {
        session.heard += seconds
        if !session.plays.isEmpty { session.plays[session.plays.count - 1].heard += seconds }
    }

    private mutating func update(_ session: inout ListeningSession, with snapshot: PlayerSnapshot, at now: Date) {
        if let current = snapshot.current, session.plays.last?.id != current {
            session.plays.append(SessionPlay(id: current, at: now, heard: 0))
        }
        if !lastQueue.isEmpty, lastQueue != snapshot.queue, !Self.isPlaybackStep(lastQueue, snapshot.queue) {
            session.edits += 1
        }
        lastQueue = snapshot.queue
        session.queue = snapshot.queue
        session.listOrder = snapshot.shuffled ? snapshot.listOrder : []
        session.position = snapshot.position
        session.elapsed = snapshot.elapsed
        session.shuffled = snapshot.shuffled
        session.repeatMode = snapshot.repeatMode
        session.origin = SessionOrigin.kept(session.origin, now: snapshot.origin)
        if snapshot.isPlaying || wasPlaying { session.endedAt = now }
    }

    private static func isPlaybackStep(_ old: [String], _ new: [String]) -> Bool {
        old.count > new.count && Set(new).isSubset(of: Set(old))
    }
}

enum SessionCalendar {
    enum Period: String, Sendable {
        case morning = "Morning"
        case afternoon = "Afternoon"
        case evening = "Evening"
        case lateNight = "Late Night"
    }

    static func period(of date: Date, calendar: Calendar = .current) -> Period {
        switch calendar.component(.hour, from: date) {
        case 5..<12: .morning
        case 12..<17: .afternoon
        case 17..<22: .evening
        default: .lateNight
        }
    }

    static func place(_ header: SessionHeader) -> String? {
        let start = header.startPlace?.name
        let end = header.endPlace.flatMap { header.endedAt.timeIntervalSince($0.at) <= SessionPlace.fresh ? $0.name : nil }
        switch (start, end) {
        case let (start?, end?) where start != end: return "\(start) to \(end)"
        case let (start?, _): return start
        case let (nil, end?): return end
        case (nil, nil): return nil
        }
    }

    static func title(_ header: SessionHeader, places: Bool = false, calendar: Calendar = .current) -> String {
        if places, let place = place(header) { return place }
        if let origin = header.origin, !origin.name.isEmpty { return origin.name }
        return "\(period(of: header.startedAt, calendar: calendar).rawValue) Session"
    }

    static func day(of header: SessionHeader, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: header.startedAt)
    }

    static func byDay(_ headers: [SessionHeader], calendar: Calendar = .current) -> [(day: Date, sessions: [SessionHeader])] {
        let sorted = headers.sorted { $0.startedAt > $1.startedAt }
        var groups: [(day: Date, sessions: [SessionHeader])] = []
        for header in sorted {
            let day = day(of: header, calendar: calendar)
            if let last = groups.last, last.day == day {
                groups[groups.count - 1].sessions.append(header)
            } else {
                groups.append((day, [header]))
            }
        }
        return groups
    }

    static func activeDays(_ headers: [SessionHeader], calendar: Calendar = .current) -> Set<Date> {
        Set(headers.map { day(of: $0, calendar: calendar) })
    }

    static func within(_ headers: [SessionHeader], from start: Date, to end: Date) -> [SessionHeader] {
        headers.filter { $0.startedAt < end && $0.endedAt >= start }.sorted { $0.startedAt > $1.startedAt }
    }

    static func continuations(of id: UUID, in headers: [SessionHeader]) -> [SessionHeader] {
        headers.filter { $0.parent == id }.sorted { $0.startedAt < $1.startedAt }
    }

    static func ancestry(of header: SessionHeader, in headers: [SessionHeader]) -> [SessionHeader] {
        let byID = Dictionary(headers.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var chain: [SessionHeader] = []
        var seen: Set<UUID> = [header.id]
        var next = header.parent.flatMap { byID[$0] }
        while let step = next, seen.insert(step.id).inserted {
            chain.append(step)
            next = step.parent.flatMap { byID[$0] }
        }
        return chain
    }

    static func chunk(for date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> String {
        var utc = calendar
        utc.timeZone = TimeZone(identifier: "UTC") ?? utc.timeZone
        let parts = utc.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d", parts.year ?? 0, parts.month ?? 0)
    }
}
