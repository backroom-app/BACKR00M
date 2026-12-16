import Foundation

struct ChatRow: Decodable, Equatable, Sendable {
    let id: Int
    let sender: String
    let recipient: String
    let body: String?
    let reaction: String?
    let songTitle: String?
    let songArtist: String?
    let songID: String?
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, sender, recipient, body, reaction
        case songTitle = "song_title"
        case songArtist = "song_artist"
        case songID = "song_id"
        case createdAt = "created_at"
    }
}

struct ChatLine: Equatable, Identifiable, Sendable {
    enum Kind: Sendable { case text, song, reply, reaction }

    let id: Int
    let fromMe: Bool
    let kind: Kind
    let text: String
    let at: Date
    let time: String
    var day: String?
    var songTitle: String?
    var songArtist: String?
    var songID: String?
}

struct ChatSummary: Equatable, Identifiable, Sendable {
    let person: String
    let preview: String
    let time: String
    var id: String { person }
}

struct ChatSong: Equatable, Sendable {
    let title: String
    let artist: String
    let id: String?
}

struct ChatOutgoing: Equatable, Sendable {
    let fields: [String: String]
}

enum ChatThreads {
    static let headerGap: TimeInterval = 3600

    static func other(_ row: ChatRow, me: String) -> String {
        same(row.sender, me) ? row.recipient : row.sender
    }

    static func lines(_ rows: [ChatRow], me: String, with person: String, now: Date, calendar: Calendar) -> [ChatLine] {
        var dated: [(row: ChatRow, at: Date)] = []
        for row in rows where same(other(row, me: me), person) && !same(row.sender, row.recipient) {
            guard let at = CommentAge.date(row.createdAt) else { continue }
            dated.append((row, at))
        }
        dated.sort { first, second in first.at == second.at ? first.row.id < second.row.id : first.at < second.at }
        var previous: Date?
        return dated.map { row, at in
            var line = ChatLine(id: row.id, fromMe: same(row.sender, me), kind: kind(of: row),
                                text: row.reaction ?? row.body ?? "", at: at, time: clock(at, calendar: calendar))
            line.songTitle = row.songTitle
            line.songArtist = row.songArtist
            line.songID = row.songID
            if let before = previous, at.timeIntervalSince(before) < headerGap, calendar.isDate(before, inSameDayAs: at) {
                line.day = nil
            } else {
                line.day = header(at, now: now, calendar: calendar)
            }
            previous = at
            return line
        }
    }

    static func summaries(_ rows: [ChatRow], me: String, now: Date, calendar: Calendar) -> [ChatSummary] {
        var latest: [String: (ChatRow, Date)] = [:]
        for row in rows {
            guard let at = CommentAge.date(row.createdAt) else { continue }
            let person = other(row, me: me).lowercased()
            if let kept = latest[person], kept.1 > at || (kept.1 == at && kept.0.id > row.id) { continue }
            latest[person] = (row, at)
        }
        return latest
            .sorted { $0.value.1 > $1.value.1 }
            .map { person, kept in
                ChatSummary(person: person, preview: preview(kept.0, me: me),
                            time: InboxNotices.age(kept.1, now: now, calendar: calendar))
            }
    }

    static func people(_ rows: [ChatRow], me: String) -> [String] {
        var seen = Set<String>()
        let newest = rows.sorted { ($0.createdAt, $0.id) > ($1.createdAt, $1.id) }
        return newest.map { other($0, me: me).lowercased() }.filter { seen.insert($0).inserted }
    }

    private static func kind(of row: ChatRow) -> ChatLine.Kind {
        if row.reaction != nil { return .reaction }
        guard row.songTitle != nil else { return .text }
        return row.songID != nil || row.body == nil ? .song : .reply
    }

    private static func preview(_ row: ChatRow, me: String) -> String {
        let mine = same(row.sender, me)
        if let reaction = row.reaction {
            return (mine ? "You reacted " : "Reacted ") + reaction + " to " + (row.songTitle ?? "a song")
        }
        if let body = row.body { return mine ? "You: " + body : body }
        return (mine ? "You sent " : "Sent ") + (row.songTitle ?? "a song")
    }

    private static func same(_ a: String, _ b: String) -> Bool {
        a.caseInsensitiveCompare(b) == .orderedSame
    }

    private static func formatter(_ format: String, calendar: Calendar) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = format
        return formatter
    }

    static func clock(_ at: Date, calendar: Calendar) -> String {
        formatter("h:mm a", calendar: calendar).string(from: at)
    }

    static func header(_ at: Date, now: Date, calendar: Calendar) -> String {
        let time = clock(at, calendar: calendar)
        if calendar.isDate(at, inSameDayAs: now) { return "Today " + time }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(at, inSameDayAs: yesterday) {
            return "Yesterday " + time
        }
        let format = now.timeIntervalSince(at) < 7 * 86400 ? "EEE" : "MMM d"
        return formatter(format, calendar: calendar).string(from: at) + " " + time
    }
}

enum ChatSend {
    static let bodyLimit = 2000
    static let songLimit = 300
    static let keyLimit = 100

    static func message(to person: String, text: String, song: ChatSong? = nil, key: String) -> ChatOutgoing? {
        guard UUID(uuidString: person) != nil else { return nil }
        var fields = ["recipient": person]
        if let body = cut(text, bodyLimit) { fields["body"] = body }
        if let song, let title = cut(song.title, songLimit), let artist = cut(song.artist, songLimit) {
            fields["song_title"] = title
            fields["song_artist"] = artist
            if let id = song.id, !id.isEmpty, id.count <= 20, id.allSatisfy(\.isASCII), id.allSatisfy(\.isNumber) {
                fields["song_id"] = id
            }
        }
        guard fields["body"] != nil || fields["song_title"] != nil else { return nil }
        fields["client_key"] = key.count <= keyLimit ? key : Hashing.sha256Hex(key)
        return ChatOutgoing(fields: fields)
    }

    static func reaction(to person: String, stamp: String, song: ChatSong) -> ChatOutgoing? {
        guard UUID(uuidString: person) != nil, !stamp.isEmpty,
              let title = cut(song.title, songLimit), let artist = cut(song.artist, songLimit) else { return nil }
        return ChatOutgoing(fields: ["recipient": person, "reaction": stamp, "song_title": title, "song_artist": artist])
    }

    private static func cut(_ text: String, _ limit: Int) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return String(String.UnicodeScalarView(trimmed.unicodeScalars.prefix(limit)))
    }
}
