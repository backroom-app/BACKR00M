import Foundation

enum CommentNoticeKind: String, Codable, Sendable {
    case reply = "comment_reply"
    case mention = "comment_mention"
    case like = "comment_like"
}

struct CommentNotice: Decodable, Equatable, Identifiable, Sendable {
    let id: Int
    let kind: CommentNoticeKind
    let commentID: String
    let songID: String
    let songTitle: String
    let songArtist: String
    let body: String?
    let actorHandle: String?
    let actorName: String?
    let others: Int
    let createdAt: String
    let seen: Bool

    enum CodingKeys: String, CodingKey {
        case id, kind, body, others, seen
        case commentID = "comment_id"
        case songID = "song_id"
        case songTitle = "song_title"
        case songArtist = "song_artist"
        case actorHandle = "actor_handle"
        case actorName = "actor_name"
        case createdAt = "created_at"
    }

    var actor: String { CommentNames.shown(handle: actorHandle, displayName: actorName) }

    var line: String { CommentNoticeText.line(kind: kind, actor: actor, others: others) }
}

enum CommentNoticeText {
    static func verb(_ kind: CommentNoticeKind) -> String {
        switch kind {
        case .like: "liked your comment"
        case .reply: "replied to your comment"
        case .mention: "mentioned you in a reply"
        }
    }

    static func line(kind: CommentNoticeKind, actor: String, others: Int) -> String {
        InboxGroups.names(actor, others: others) + " " + verb(kind)
    }
}
