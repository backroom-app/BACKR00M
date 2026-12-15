import Foundation

struct InboxNoticeRow: Decodable, Equatable, Sendable {
    struct Message: Decodable, Equatable, Sendable {
        let sender: String
        let reaction: String?
        let songTitle: String?
        let songArtist: String?

        enum CodingKeys: String, CodingKey {
            case sender, reaction
            case songTitle = "song_title"
            case songArtist = "song_artist"
        }
    }

    let id: Int
    let kind: String
    let createdAt: String
    let seenAt: String?
    let actorID: String?
    let message: Message?

    enum CodingKeys: String, CodingKey {
        case id, kind, message
        case createdAt = "created_at"
        case seenAt = "seen_at"
        case actorID = "actor_id"
    }
}

struct InboxNotice: Equatable, Identifiable, Sendable {
    enum Kind: String, Sendable {
        case reaction
        case friendRequest = "friend_request"
        case friendAccept = "friend_accept"
    }

    let id: Int
    let kind: Kind
    let person: String
    let at: Date
    let seen: Bool
    var stamp: String?
    var songTitle: String?
    var songArtist: String?
}

struct InboxNoticeDay: Equatable, Identifiable, Sendable {
    let title: String
    let notices: [InboxNotice]
    var id: String { title }
}

enum InboxNotices {
    static func notices(from rows: [InboxNoticeRow]) -> [InboxNotice] {
        rows.compactMap(notice)
    }

    private static func notice(_ row: InboxNoticeRow) -> InboxNotice? {
        guard let kind = InboxNotice.Kind(rawValue: row.kind), let at = CommentAge.date(row.createdAt) else { return nil }
        let seen = row.seenAt != nil
        switch kind {
        case .reaction:
            guard let message = row.message, let stamp = message.reaction,
                  let title = message.songTitle, let artist = message.songArtist else { return nil }
            return InboxNotice(id: row.id, kind: kind, person: message.sender, at: at, seen: seen,
                               stamp: stamp, songTitle: title, songArtist: artist)
        case .friendRequest, .friendAccept:
            guard let actor = row.actorID else { return nil }
            return InboxNotice(id: row.id, kind: kind, person: actor, at: at, seen: seen)
        }
    }

    static func unseen(_ notices: [InboxNotice]) -> [Int] {
        notices.filter { !$0.seen }.map(\.id)
    }

    static func people(_ notices: [InboxNotice]) -> [String] {
        var seen = Set<String>()
        return notices.map(\.person).filter { seen.insert($0).inserted }
    }

    static func days(_ notices: [InboxNotice], now: Date, calendar: Calendar) -> [InboxNoticeDay] {
        let titles = ["Today", "This week", "Earlier"]
        var buckets: [[InboxNotice]] = [[], [], []]
        for notice in notices.sorted(by: { $0.at > $1.at }) {
            if calendar.isDate(notice.at, inSameDayAs: now) || notice.at > now {
                buckets[0].append(notice)
            } else if now.timeIntervalSince(notice.at) < 7 * 86400 {
                buckets[1].append(notice)
            } else {
                buckets[2].append(notice)
            }
        }
        return zip(titles, buckets).filter { !$0.1.isEmpty }.map { InboxNoticeDay(title: $0.0, notices: $0.1) }
    }

    static func age(_ at: Date, now: Date, calendar: Calendar) -> String {
        let seconds = now.timeIntervalSince(at)
        if seconds < 60 { return "now" }
        if seconds < 3600 { return "\(Int(seconds / 60))m" }
        if seconds < 86400 { return "\(Int(seconds / 3600))h" }
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = calendar.timeZone
        format.dateFormat = seconds < 7 * 86400 ? "EEE" : "MMM d"
        return format.string(from: at)
    }

    static func verb(_ kind: InboxNotice.Kind) -> String {
        switch kind {
        case .reaction: "reacted to your listen"
        case .friendRequest: "sent you a friend request"
        case .friendAccept: "accepted your friend request"
        }
    }
}
