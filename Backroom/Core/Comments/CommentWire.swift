import Foundation

struct CommentSource: Hashable, Sendable, Codable {
    let namespace: String
    let id: String

    var json: [String: String] { ["namespace": namespace, "id": id] }

    var isValid: Bool {
        Self.matches(namespace, #"^[a-z][a-z0-9._-]{0,40}(:[A-Za-z0-9._-]{1,80})?$"#)
            && !id.isEmpty && id.count <= 200
    }

    static func of(_ item: MediaItem) -> [CommentSource] {
        var found: [CommentSource] = []
        if let isrc = item.isrc?.trimmingCharacters(in: .whitespaces).uppercased(), !isrc.isEmpty {
            found.append(CommentSource(namespace: "isrc", id: isrc))
        }
        switch item.source {
        case .catalogTrack(let provider, let trackID, _):
            found.append(CommentSource(namespace: catalogSpace(provider), id: trackID))
        case .moduleTrack(let moduleID, let trackID):
            found.append(CommentSource(namespace: "module:" + safePart(moduleID), id: trackID))
        case .createTrack(let trackID):
            found.append(CommentSource(namespace: "backroom", id: trackID))
        case .localFile:
            break
        }
        return found.filter(\.isValid)
    }

    private static func catalogSpace(_ provider: String) -> String {
        let folded = provider.lowercased()
        if folded.isEmpty || folded == "apple" || folded == "itunes" || folded == "applemusic" { return "apple" }
        return "catalog:" + safePart(folded)
    }

    private static func safePart(_ text: String) -> String {
        let allowed = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-")
        let cut = String(text.map { allowed.contains($0) ? $0 : "-" }.prefix(80))
        return cut.isEmpty ? "-" : cut
    }

    private static func matches(_ text: String, _ pattern: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }
}

enum CommentTimeProblem: Equatable, Sendable {
    case needsRecording
    case endBeforeStart
    case pastEnd
}

enum CommentTimeRule {
    static func problem(startMs: Int?, endMs: Int?, recordingKnown: Bool, lengthMs: Int?) -> CommentTimeProblem? {
        guard let startMs else { return endMs == nil ? nil : .endBeforeStart }
        if !recordingKnown { return .needsRecording }
        if let endMs, endMs < startMs { return .endBeforeStart }
        if startMs < 0 { return .pastEnd }
        if let lengthMs, (endMs ?? startMs) > lengthMs { return .pastEnd }
        return nil
    }

    static func milliseconds(_ seconds: TimeInterval?) -> Int? {
        guard let seconds, seconds.isFinite, seconds >= 0 else { return nil }
        return Int((seconds * 1000).rounded())
    }
}

enum CommentSort: String, CaseIterable, Sendable {
    case top, newest, friends, timeline
}

struct CommentRow: Decodable, Equatable, Sendable {
    let id: String
    let authorID: String?
    let handle: String?
    let displayName: String?
    let body: String
    let recordingID: String?
    let startMs: Int?
    let endMs: Int?
    let status: String
    let likeCount: Int
    let replyCount: Int
    let liked: Bool
    let isFriend: Bool
    let isMine: Bool
    let edited: Bool
    let createdAt: String
    let nextCursor: String?

    enum CodingKeys: String, CodingKey {
        case id, handle, body, status, liked, edited
        case authorID = "author_id"
        case displayName = "display_name"
        case recordingID = "recording_id"
        case startMs = "start_ms"
        case endMs = "end_ms"
        case likeCount = "like_count"
        case replyCount = "reply_count"
        case isFriend = "is_friend"
        case isMine = "is_mine"
        case createdAt = "created_at"
        case nextCursor = "next_cursor"
    }

    var isDeleted: Bool { status == "deleted" || authorID == nil }
    var shownName: String { CommentNames.shown(handle: handle, displayName: displayName) }
}

struct CommentReplyRow: Decodable, Equatable, Sendable {
    let id: String
    let authorID: String?
    let handle: String?
    let displayName: String?
    let replyToHandle: String?
    let body: String
    let likeCount: Int
    let liked: Bool
    let isMine: Bool
    let edited: Bool
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id, handle, body, liked, edited
        case authorID = "author_id"
        case displayName = "display_name"
        case replyToHandle = "reply_to_handle"
        case likeCount = "like_count"
        case isMine = "is_mine"
        case createdAt = "created_at"
    }

    var shownName: String { CommentNames.shown(handle: handle, displayName: displayName) }
    var shownText: String { replyToHandle.map { "@\($0) " + body } ?? body }
}

struct ResolvedSong: Decodable, Equatable, Sendable {
    let songID: String
    let recordingID: String?
    let title: String
    let artist: String
    let label: String?
    let lengthMs: Int?
    let commentCount: Int
    let sure: Bool

    enum CodingKeys: String, CodingKey {
        case title, artist, label, sure
        case songID = "song_id"
        case recordingID = "recording_id"
        case lengthMs = "length_ms"
        case commentCount = "comment_count"
    }

    static func best(_ rows: [ResolvedSong], lengthMs: Int?) -> ResolvedSong? {
        if let sure = rows.first(where: \.sure) { return sure }
        guard let lengthMs else { return nil }
        let close = rows.filter { row in row.lengthMs.map { abs($0 - lengthMs) <= 2000 } ?? false }
        let songs = Set(close.map(\.songID))
        return songs.count == 1 ? close.first : nil
    }
}

struct CommentMarkerRow: Decodable, Equatable, Sendable {
    let startMs: Int
    let commentID: String
    let body: String
    let likeCount: Int
    let inCluster: Int

    enum CodingKeys: String, CodingKey {
        case body
        case startMs = "start_ms"
        case commentID = "comment_id"
        case likeCount = "like_count"
        case inCluster = "in_cluster"
    }
}

enum CommentNames {
    static func shown(handle: String?, displayName: String?) -> String {
        if let handle, !handle.isEmpty { return handle }
        if let displayName, !displayName.isEmpty { return displayName }
        return "deleted account"
    }
}

enum CommentAge {
    static func hours(since stamp: String, now: Date) -> Double {
        guard let date = date(stamp) else { return 0 }
        return max(now.timeIntervalSince(date) / 3600, 0)
    }

    static func date(_ stamp: String) -> Date? {
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = fractional.date(from: stamp) { return date }
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        return plain.date(from: stamp)
    }
}

struct PendingComment: Codable, Equatable, Sendable {
    let clientKey: String
    let songID: String?
    let recordingID: String?
    let parentID: String?
    let body: String
    let startMs: Int?
    let endMs: Int?
    let newSong: NewSong?
    var tries: Int = 0

    struct NewSong: Codable, Equatable, Sendable {
        let title: String
        let artist: String
        let lengthMs: Int?
        let sources: [CommentSource]
    }

    var rpcBody: [String: Any] {
        var song: Any = NSNull()
        if let newSong {
            var made: [String: Any] = ["title": newSong.title, "artist": newSong.artist,
                                       "sources": newSong.sources.map(\.json)]
            if let lengthMs = newSong.lengthMs { made["length_ms"] = lengthMs }
            song = made
        }
        return [
            "p_client_key": clientKey,
            "p_song": songID ?? NSNull(),
            "p_recording": recordingID ?? NSNull(),
            "p_parent": parentID ?? NSNull(),
            "p_body": body,
            "p_start_ms": startMs ?? NSNull(),
            "p_end_ms": endMs ?? NSNull(),
            "p_new_song": song,
        ]
    }
}

enum CommentSendOutcome: Equatable, Sendable {
    case sent
    case keep
    case drop
}

struct CommentOutbox: Codable, Equatable, Sendable {
    static let maxTries = 8
    private(set) var pending: [PendingComment] = []

    mutating func add(_ comment: PendingComment) {
        guard !pending.contains(where: { $0.clientKey == comment.clientKey }) else { return }
        pending.append(comment)
    }

    mutating func finish(_ clientKey: String, status: Int?) -> CommentSendOutcome {
        guard let index = pending.firstIndex(where: { $0.clientKey == clientKey }) else { return .sent }
        let outcome = Self.outcome(status: status)
        switch outcome {
        case .sent, .drop:
            pending.remove(at: index)
        case .keep:
            pending[index].tries += 1
            if pending[index].tries >= Self.maxTries {
                pending.remove(at: index)
                return .drop
            }
        }
        return outcome
    }

    static func outcome(status: Int?) -> CommentSendOutcome {
        guard let status else { return .keep }
        switch status {
        case 200..<300: return .sent
        case 401, 408, 429, 500...: return .keep
        default: return .drop
        }
    }
}
