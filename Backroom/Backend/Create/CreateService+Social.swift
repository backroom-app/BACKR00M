import AVFoundation
import Foundation
import os

extension CreateService {
    func myStorage() async throws -> AccountStorage? {
        let rows: [AccountStorage] = try await get("rest/v1/rpc/my_storage", method: "POST", body: [String: Any]())
        return rows.first
    }

    var socialUserID: String? {
        session.flatMap { SocialFriends.userID(fromAccessToken: $0.accessToken) }
    }

    func findPeople(_ text: String) async throws -> [SocialFriends.Person] {
        guard let me = socialUserID else { throw APIError.signInFirst }
        return try await profileRows { SocialFriends.searchPath(for: text, me: me, avatar: $0) }
    }

    func people(ids: [String]) async throws -> [SocialFriends.Person] {
        try await profileRows { SocialFriends.profilesPath(ids: ids, avatar: $0) }
    }

    func socialProfile(_ id: String) async throws -> SocialFriends.Person? {
        try await profileRows { SocialFriends.profilePath(id: id, avatar: $0) }.first
    }

    private func profileRows(_ path: (Bool) -> String?) async throws -> [SocialFriends.Person] {
        if avatarsAvailable, let withAvatar = path(true) {
            do {
                let found: SocialFriends.People = try await get(withAvatar)
                return found.list
            } catch let failure as APIError where failure.status == 400 {
                avatarsAvailable = false
            }
        }
        guard let plain = path(false) else { return [] }
        let found: SocialFriends.People = try await get(plain)
        return found.list
    }

    func saveSocialProfile(favorites: [SocialFriends.Song]) async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("profiles", column: "id", me: me)), method: "PATCH",
                           body: SocialFriends.profileChange(favorites: favorites))
    }

    func shareListening(title: String, artist: String) async throws {
        _ = try await call("rest/v1/listening_now?on_conflict=user_id",
                           body: ["title": String(title.prefix(300)), "artist": String(artist.prefix(300)),
                                  "started_at": SocialFriends.stamp(Date())],
                           extraHeaders: ["Prefer": "resolution=merge-duplicates"])
    }

    func chatRows(with person: String? = nil) async throws -> [ChatRow] {
        var path = "rest/v1/messages?order=created_at.desc&limit=200&select=id,sender,recipient,body,reaction,song_title,song_artist,created_at"
        if let person {
            guard let id = SocialFriends.checkedID(person) else { return [] }
            path += "&or=(sender.eq.\(id),recipient.eq.\(id))"
        }
        if chatSongIDsAvailable {
            do {
                return try await get(path + ",song_id")
            } catch let failure as APIError where failure.status == 400 {
                chatSongIDsAvailable = false
            }
        }
        return try await get(path)
    }

    func send(_ message: ChatOutgoing) async throws {
        do {
            if message.fields["client_key"] != nil {
                _ = try await call("rest/v1/messages?on_conflict=sender,client_key", body: message.fields,
                                   extraHeaders: ["Prefer": "resolution=ignore-duplicates"])
            } else {
                _ = try await call("rest/v1/messages", body: message.fields)
            }
        } catch let failure as APIError where failure.status == 409 && message.fields["reaction"] != nil {
            return
        } catch let failure as APIError where failure.status == 400 && message.fields["client_key"] != nil {
            var older = message.fields
            older["client_key"] = nil
            older["song_id"] = nil
            _ = try await call("rest/v1/messages", body: older)
        }
    }

    func inboxNotices() async throws -> [InboxNotice] {
        let base = "rest/v1/notifications?kind=in.(reaction,friend_request,friend_accept)&order=created_at.desc&limit=100&select=id,kind,created_at,seen_at,message:messages(sender,reaction,song_title,song_artist)"
        if inboxActorsAvailable {
            do {
                let rows: [InboxNoticeRow] = try await get(base + ",actor_id")
                return InboxNotices.notices(from: rows)
            } catch let failure as APIError where failure.status == 400 {
                inboxActorsAvailable = false
            }
        }
        let rows: [InboxNoticeRow] = try await get(base)
        return InboxNotices.notices(from: rows)
    }

    func inboxSeen(_ ids: [Int]) async throws {
        guard !ids.isEmpty else { return }
        let list = ids.map(String.init).joined(separator: ",")
        _ = try await call("rest/v1/notifications?id=in.(\(list))&seen_at=is.null", method: "PATCH",
                           body: ["seen_at": SocialFriends.stamp(Date())])
    }

    func sharePlay(_ play: PlayShare.Row) async throws {
        _ = try await call("rest/v1/plays",
                           body: ["title": play.title, "artist": play.artist, "seconds": play.seconds,
                                  "played_at": SocialFriends.stamp(play.playedAt), "local_hour": play.localHour])
    }

    func pastRecaps() async throws -> [PastRecap] {
        let rows: [PastRecapRow] = try await get("rest/v1/notifications?select=client_id,ready_at,payload&kind=eq.past_recap&order=ready_at.desc&limit=200")
        return rows.compactMap(\.recap)
    }

    func savePastRecaps(_ recaps: [PastRecap]) async throws {
        guard !recaps.isEmpty else { return }
        _ = try await call("rest/v1/notifications?on_conflict=user_id,client_id",
                           body: recaps.map(PastRecapRow.body),
                           extraHeaders: ["Prefer": "resolution=ignore-duplicates"])
    }

    func clearListening() async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("listening_now", column: "user_id", me: me)),
                           method: "DELETE", body: nil)
    }

    func saveGhost(until: String?) async throws {
        _ = try await call("rest/v1/social_settings?on_conflict=user_id",
                           body: ["ghost_until": until.map { $0 as Any } ?? NSNull()],
                           extraHeaders: ["Prefer": "resolution=merge-duplicates"])
    }

    func socialSettings() async throws -> SocialFriends.Settings? {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let rows: [SocialFriends.Settings] = try await get(try Self.checked(SocialFriends.settingsPath(me: me)))
        return rows.first
    }

    func saveSocialSettings(_ settings: SocialFriends.Settings) async throws {
        _ = try await call("rest/v1/social_settings?on_conflict=user_id", body: settings.row,
                           extraHeaders: ["Prefer": "resolution=merge-duplicates"])
    }

    func friendsListening() async throws -> [SocialFriends.Listen] {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let all: [SocialFriends.Listen] = try await get(SocialFriends.friendsListeningPath)
        return all.filter { $0.userID != me }
    }

    func friendships() async throws -> [SocialFriends.Friendship] {
        try await get("rest/v1/friendships?select=requester,addressee,status")
    }

    func requestFriend(_ id: String) async throws {
        _ = try await call("rest/v1/friendships", body: ["addressee": id])
    }

    func acceptFriend(_ id: String) async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let now = ISO8601DateFormatter().string(from: Date())
        _ = try await call(try Self.checked(SocialFriends.acceptPath(from: id, me: me)), method: "PATCH",
                           body: ["status": "accepted", "accepted_at": now])
    }

    func endFriendship(_ id: String) async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.pairPath(me: me, other: id)), method: "DELETE", body: nil)
    }

    func block(_ id: String) async throws {
        guard let id = SocialFriends.checkedID(id) else { throw APIError(message: APIError.somethingWentWrong) }
        _ = try await call("rest/v1/blocks?on_conflict=blocker,blocked", body: ["blocked": id],
                           extraHeaders: ["Prefer": "resolution=ignore-duplicates"])
    }

    func unblock(_ id: String) async throws {
        _ = try await call(try Self.checked(SocialFriends.blockPath(other: id)), method: "DELETE", body: nil)
    }

    func blockedPeople() async throws -> [BlockedPerson] {
        try await get("rest/v1/rpc/blocked_people", method: "POST", body: [String: Any]())
    }

    func compareTaste(_ id: String) async throws -> TasteMatch {
        guard let id = SocialFriends.checkedID(id) else { throw APIError(message: APIError.somethingWentWrong) }
        return try await get("rest/v1/rpc/compare_taste", method: "POST", body: ["other": id])
    }

    func avatarURL(_ path: String) -> URL? {
        guard SocialFriends.isAvatarPath(path) else { return nil }
        return URL(string: "storage/v1/object/public/avatars/\(path)", relativeTo: base)?.absoluteURL
    }

    func uploadAvatar(_ jpeg: Data) async throws -> String {
        guard let me = socialUserID else { throw APIError.signInFirst }
        let path = "\(me)/\(UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()).jpg"
        _ = try await call("storage/v1/object/avatars/\(path)", body: nil, photo: jpeg)
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("profiles", column: "id", me: me)), method: "PATCH",
                           body: ["avatar_path": path])
        return path
    }

    func deleteAvatar(_ path: String) async throws {
        guard socialUserID != nil, SocialFriends.isAvatarPath(path) else { throw APIError.signInFirst }
        _ = try await call("storage/v1/object/avatars/\(path)", method: "DELETE", body: nil)
    }

    func clearAvatarPath() async throws {
        guard let me = socialUserID else { throw APIError.signInFirst }
        _ = try await call(try Self.checked(SocialFriends.ownRowPath("profiles", column: "id", me: me)), method: "PATCH",
                           body: ["avatar_path": NSNull()])
    }

    private static func checked(_ path: String?) throws -> String {
        guard let path else { throw APIError(message: APIError.somethingWentWrong) }
        return path
    }
}

struct CleanMapRow: Decodable, Equatable, Sendable {
    let id: String
    let lengthMs: Int
    let print: String
    let fades: [CleanFade]
    let wordCount: Int
    let confirmations: Int
    let listVersion: Int

    enum CodingKeys: String, CodingKey {
        case id, print, fades, confirmations
        case lengthMs = "length_ms"
        case wordCount = "word_count"
        case listVersion = "list_version"
    }
}
