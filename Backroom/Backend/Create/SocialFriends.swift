import Foundation

enum SocialFriends {
    struct Song: Codable, Hashable {
        let title: String
        let artist: String
    }

    struct Person: Decodable, Hashable, Identifiable {
        let id: String
        let handle: String?
        let displayName: String?
        var profileSong: Song? = nil
        var favorites: [Song]? = nil
        var avatarPath: String? = nil

        enum CodingKeys: String, CodingKey {
            case id, handle, favorites
            case avatarPath = "avatar_path"
            case displayName = "display_name"
            case profileSong = "profile_song"
        }

        var name: String { displayName ?? handle.map { "@\($0)" } ?? "No name yet" }
    }

    struct People: Decodable {
        let list: [Person]

        init(from decoder: Decoder) throws {
            list = try [Lossy<Person>](from: decoder).compactMap(\.value)
        }
    }

    struct Lossy<Value: Decodable>: Decodable {
        let value: Value?

        init(from decoder: Decoder) throws {
            value = try? Value(from: decoder)
        }
    }

    struct Friendship: Decodable, Hashable {
        let requester: String
        let addressee: String
        let status: String
    }

    enum State: Equatable {
        case none, requested, incoming, friends
    }

    struct Settings: Decodable, Equatable {
        var friendRequests: Bool
        var messagesFromNobody: Bool
        var schoolRankings: Bool

        enum CodingKeys: String, CodingKey {
            case friendRequests = "friend_requests"
            case whoCanMessage = "who_can_message"
            case schoolRankings = "school_rankings"
        }

        init(friendRequests: Bool, messagesFromNobody: Bool, schoolRankings: Bool) {
            self.friendRequests = friendRequests
            self.messagesFromNobody = messagesFromNobody
            self.schoolRankings = schoolRankings
        }

        init(from decoder: Decoder) throws {
            let row = try decoder.container(keyedBy: CodingKeys.self)
            friendRequests = try row.decode(Bool.self, forKey: .friendRequests)
            messagesFromNobody = try row.decode(String.self, forKey: .whoCanMessage) == "nobody"
            schoolRankings = try row.decode(Bool.self, forKey: .schoolRankings)
        }

        var row: [String: Any] {
            ["friend_requests": friendRequests,
             "who_can_message": messagesFromNobody ? "nobody" : "friends",
             "school_rankings": schoolRankings]
        }
    }

    struct Listen: Decodable, Hashable {
        let userID: String
        let title: String
        let artist: String
        let startedAt: String

        enum CodingKeys: String, CodingKey {
            case title, artist
            case userID = "user_id"
            case startedAt = "started_at"
        }
    }

    static let ghostForever = "2100-01-01T00:00:00Z"
    static let friendsListeningPath = "rest/v1/listening_now?select=user_id,title,artist,started_at&order=started_at.desc"

    static func date(_ text: String) -> Date? {
        let whole = text.replacingOccurrences(of: #"\.\d+"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: " ", with: "T")
        return ISO8601DateFormatter().date(from: whole)
    }

    static func ghostToSend(choice: String, until: String, now: Date) -> String? {
        if choice == "untilOff" { return ghostForever }
        guard ["hour", "day", "twoDays"].contains(choice), let end = Double(until),
              now.timeIntervalSince1970 < end else { return nil }
        return stamp(Date(timeIntervalSince1970: end))
    }

    static func stamp(_ date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }

    static func ago(_ started: Date, now: Date) -> String {
        let minutes = Int(max(0, now.timeIntervalSince(started)) / 60)
        if minutes < 1 { return "Now" }
        if minutes < 60 { return "\(minutes)m" }
        if minutes < 24 * 60 { return "\(minutes / 60)h" }
        return "\(minutes / (24 * 60))d"
    }

    static let searchLimit = 25
    static let baseFields = "id,handle,display_name,profile_song,favorites"

    static func fields(avatar: Bool) -> String {
        avatar ? baseFields + ",avatar_path" : baseFields
    }

    static func cleaned(_ text: String) -> String {
        let kept = text.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) || $0 == " " || $0 == "." || $0 == "-" || $0 == "'" }
        return String(String.UnicodeScalarView(kept))
            .split(separator: " ", omittingEmptySubsequences: true)
            .joined(separator: " ")
    }

    static func searchPath(for text: String, me: String, avatar: Bool = true) -> String? {
        let typed = cleaned(text)
        guard typed.count >= 2, let me = checkedID(me) else { return nil }
        let pattern = "\"*\(typed)*\""
        let filter = "(handle.ilike.\(pattern),display_name.ilike.\(pattern))"
        return path("profiles", [
            URLQueryItem(name: "select", value: fields(avatar: avatar)),
            URLQueryItem(name: "or", value: filter),
            URLQueryItem(name: "id", value: "neq.\(me)"),
            URLQueryItem(name: "limit", value: String(searchLimit)),
        ])
    }

    static func isAvatarPath(_ text: String) -> Bool {
        text.range(of: #"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/[A-Za-z0-9_-]{8,64}\.jpg$"#,
                   options: .regularExpression) != nil
    }

    static func checkedID(_ text: String) -> String? {
        UUID(uuidString: text)?.uuidString.lowercased()
    }

    private static func path(_ table: String, _ items: [URLQueryItem]) -> String? {
        var parts = URLComponents()
        parts.queryItems = items
        guard let query = parts.plusSafeQuery else { return nil }
        return "rest/v1/\(table)?" + query
    }

    static func profilesPath(ids: [String], avatar: Bool = true) -> String? {
        let kept = ids.compactMap(checkedID)
        guard !kept.isEmpty else { return nil }
        return path("profiles", [
            URLQueryItem(name: "select", value: fields(avatar: avatar)),
            URLQueryItem(name: "id", value: "in.(\(kept.joined(separator: ",")))"),
        ])
    }

    static func profilePath(id: String, avatar: Bool = true) -> String? {
        guard let id = checkedID(id) else { return nil }
        return path("profiles", [URLQueryItem(name: "select", value: fields(avatar: avatar)), URLQueryItem(name: "id", value: "eq.\(id)")])
    }

    static func ownRowPath(_ table: String, column: String, me: String) -> String? {
        guard let me = checkedID(me) else { return nil }
        return path(table, [URLQueryItem(name: column, value: "eq.\(me)")])
    }

    static func acceptPath(from requester: String, me: String) -> String? {
        guard let requester = checkedID(requester), let me = checkedID(me) else { return nil }
        return path("friendships", [
            URLQueryItem(name: "requester", value: "eq.\(requester)"),
            URLQueryItem(name: "addressee", value: "eq.\(me)"),
        ])
    }

    static func profileChange(song: Song?, favorites: [Song]) -> [String: Any] {
        func row(_ song: Song) -> [String: String] { ["title": song.title, "artist": song.artist] }
        return ["profile_song": song.map(row) ?? NSNull(), "favorites": favorites.prefix(4).map(row)]
    }

    static func settingsPath(me: String) -> String? {
        guard let me = checkedID(me) else { return nil }
        return path("social_settings", [
            URLQueryItem(name: "select", value: "friend_requests,who_can_message,school_rankings"),
            URLQueryItem(name: "user_id", value: "eq.\(me)"),
        ])
    }

    static func pairPath(me: String, other: String) -> String? {
        guard let me = checkedID(me), let other = checkedID(other) else { return nil }
        let pair = "(and(requester.eq.\(me),addressee.eq.\(other)),and(requester.eq.\(other),addressee.eq.\(me)))"
        return path("friendships", [URLQueryItem(name: "or", value: pair)])
    }

    static func state(of other: String, me: String, in rows: [Friendship]) -> State {
        guard let row = rows.first(where: {
            ($0.requester == me && $0.addressee == other) || ($0.requester == other && $0.addressee == me)
        }) else { return .none }
        if row.status == "accepted" { return .friends }
        return row.requester == me ? .requested : .incoming
    }

    static func others(me: String, in rows: [Friendship]) -> [String] {
        rows.map { $0.requester == me ? $0.addressee : $0.requester }
    }

    static func userID(fromAccessToken token: String) -> String? {
        (claims(of: token)?["sub"] as? String).flatMap(checkedID)
    }

    static func expiry(fromAccessToken token: String) -> Date? {
        guard let exp = claims(of: token)?["exp"] else { return nil }
        guard let seconds = (exp as? Double) ?? (exp as? Int).map(Double.init), seconds.isFinite else { return nil }
        return Date(timeIntervalSince1970: seconds)
    }

    private static func claims(of token: String) -> [String: Any]? {
        let parts = token.split(separator: ".")
        guard parts.count == 3 else { return nil }
        var body = parts[1].replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        body += String(repeating: "=", count: (4 - body.count % 4) % 4)
        guard let data = Data(base64Encoded: body) else { return nil }
        return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }
}

extension SocialFriends.Person {
    init(from decoder: Decoder) throws {
        let row = try decoder.container(keyedBy: CodingKeys.self)
        id = try row.decode(String.self, forKey: .id)
        handle = try? row.decodeIfPresent(String.self, forKey: .handle)
        displayName = try? row.decodeIfPresent(String.self, forKey: .displayName)
        profileSong = try? row.decodeIfPresent(SocialFriends.Song.self, forKey: .profileSong)
        avatarPath = (try? row.decodeIfPresent(String.self, forKey: .avatarPath)).flatMap { $0 }.flatMap { SocialFriends.isAvatarPath($0) ? $0 : nil }
        favorites = (try? row.decodeIfPresent([SocialFriends.Lossy<SocialFriends.Song>].self, forKey: .favorites))?
            .compactMap(\.value)
    }
}
