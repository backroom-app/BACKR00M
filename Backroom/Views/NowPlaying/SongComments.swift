import SwiftUI

struct SongComment: Identifiable, Hashable {
    let id: String
    var user: String
    var isFriend = false
    var isMine = false
    var hoursAgo: Double
    var text: String
    var likes: Int
    var version: String?
    var time: TimeInterval?
    var end: TimeInterval?
    var replies: [SongComment] = []
    var isDeleted = false
    var isFresh = false

    var shownReplies: Int { replies.filter { !$0.isDeleted }.count }

    var score: Double {
        Double(likes) + Double(replies.count * 6) + (isFriend ? 30 : 0) + 40 / (1 + hoursAgo / 24)
    }

    var agoText: String {
        switch hoursAgo {
        case ..<1: "now"
        case ..<24: "\(Int(hoursAgo)) h"
        case ..<168: "\(Int((hoursAgo / 24).rounded())) d"
        case ..<720: "\(Int((hoursAgo / 168).rounded())) w"
        default: "\(Int((hoursAgo / 720).rounded())) mo"
        }
    }
}

enum SongCommentSort: String, CaseIterable, Identifiable {
    case top, newest, friends, timeline

    var id: String { rawValue }

    var title: String {
        switch self {
        case .top: "Top"
        case .newest: "Newest"
        case .friends: "Friends"
        case .timeline: "Timeline"
        }
    }
}

struct SongCommentMoment: Equatable {
    let time: TimeInterval
    let comment: SongComment
}

struct SongCommentReplyTarget: Equatable {
    let parentID: String
    let user: String
    let isMine: Bool
}

struct SongCommentFocus: Equatable {
    let id: String
    let token: Int
}

@MainActor
final class SongComments: ObservableObject {
    static let shared = SongComments()
    #if DEBUG
    nonisolated static let enabled = true
    #else
    nonisolated static let enabled = false
    #endif
    static let popularLikes = 30
    static let momentLength: TimeInterval = 5

    let versions = ["V1", "V2", "V3"]
    let playingVersion = "V1"

    @Published private(set) var comments: [SongComment] = []
    @Published private(set) var moments: [SongCommentMoment] = []
    @Published private(set) var liked: Set<String> = []
    @Published var filter: String?
    @Published var sort: SongCommentSort = .top
    @Published var expanded: Set<String> = []
    @Published var replyTo: SongCommentReplyTarget?
    @Published private(set) var focus: SongCommentFocus?
    @Published private(set) var pendingFocus: String?

    private var songKey = ""
    private var loadedDuration: TimeInterval = 0
    private var posted = 0

    var count: Int {
        comments.reduce(0) { $0 + ($1.isDeleted ? 0 : 1) + $1.shownReplies }
    }

    var shown: [SongComment] {
        let picked = comments.filter { filter == nil || $0.version == nil || $0.version == filter }
        return picked.sorted { a, b in
            if a.isFresh != b.isFresh { return a.isFresh }
            switch sort {
            case .top:
                if a.score != b.score { return a.score > b.score }
            case .newest:
                if a.hoursAgo != b.hoursAgo { return a.hoursAgo < b.hoursAgo }
            case .friends:
                if a.isFriend != b.isFriend { return a.isFriend }
                if a.score != b.score { return a.score > b.score }
            case .timeline:
                let ka = timelineKey(a), kb = timelineKey(b)
                if ka != kb { return ka < kb }
                if a.score != b.score { return a.score > b.score }
            }
            return a.id < b.id
        }
    }

    func load(songKey: String, duration: TimeInterval) {
        guard Self.enabled else { return }
        if songKey == self.songKey, loadedDuration > 0 || duration <= 0 { return }
        self.songKey = songKey
        loadedDuration = duration
        comments = SongCommentSamples.comments(duration: duration)
        liked = []
        filter = nil
        expanded = []
        replyTo = nil
        focus = nil
        pendingFocus = nil
        refreshMoments()
    }

    func moment(at time: TimeInterval) -> SongCommentMoment? {
        moments.last { $0.time <= time && time < $0.time + Self.momentLength }
    }

    func likes(of comment: SongComment) -> Int {
        comment.likes + (liked.contains(comment.id) ? 1 : 0)
    }

    func toggleLike(_ id: String) {
        if liked.contains(id) { liked.remove(id) } else { liked.insert(id) }
    }

    func toggleReplies(_ id: String) {
        if expanded.contains(id) { expanded.remove(id) } else { expanded.insert(id) }
    }

    func reply(to comment: SongComment, parentID: String) {
        replyTo = SongCommentReplyTarget(parentID: parentID, user: comment.user, isMine: comment.isMine)
    }

    func show(_ id: String) {
        if let comment = comments.first(where: { $0.id == id }),
           let filter, comment.version != nil, comment.version != filter {
            self.filter = nil
        }
        pendingFocus = id
    }

    func takePendingFocus() {
        guard let id = pendingFocus else { return }
        pendingFocus = nil
        focus = SongCommentFocus(id: id, token: (focus?.token ?? 0) + 1)
    }

    func post(_ text: String, at time: TimeInterval?) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        posted += 1
        let id = "mine-\(posted)"
        if let target = replyTo, let index = comments.firstIndex(where: { $0.id == target.parentID }) {
            let mention = target.isMine || target.user == comments[index].user ? "" : "@\(target.user) "
            comments[index].replies.append(SongComment(id: id, user: "you", isMine: true, hoursAgo: 0,
                                                       text: mention + trimmed, likes: 0))
            expanded.insert(target.parentID)
        } else {
            comments.insert(SongComment(id: id, user: "you", isMine: true, hoursAgo: 0, text: trimmed, likes: 0,
                                        version: time == nil ? nil : playingVersion, time: time, isFresh: true),
                            at: 0)
        }
        replyTo = nil
        refreshMoments()
    }

    func delete(_ id: String) {
        if let index = comments.firstIndex(where: { $0.id == id }) {
            if comments[index].shownReplies > 0 {
                comments[index].isDeleted = true
            } else {
                comments.remove(at: index)
            }
        } else {
            for index in comments.indices {
                comments[index].replies.removeAll { $0.id == id && $0.isMine }
            }
        }
        refreshMoments()
    }

    private func timelineKey(_ comment: SongComment) -> Double {
        guard let time = comment.time, let version = comment.version,
              let index = versions.firstIndex(of: version) else { return .greatestFiniteMagnitude }
        return Double(index) * 100_000 + time
    }

    private func refreshMoments() {
        let timed = comments
            .filter { !$0.isDeleted && $0.version == playingVersion }
            .compactMap { comment in comment.time.map { (time: $0, comment: comment) } }
            .sorted { $0.time < $1.time }
        var groups: [[(time: TimeInterval, comment: SongComment)]] = []
        for item in timed {
            if let last = groups.last?.last, item.time - last.time <= Self.momentLength {
                groups[groups.count - 1].append(item)
            } else {
                groups.append([item])
            }
        }
        let all = groups.compactMap { group -> SongCommentMoment? in
            guard let first = group.first,
                  let top = group.max(by: { $0.comment.likes < $1.comment.likes }) else { return nil }
            return SongCommentMoment(time: first.time, comment: top.comment)
        }
        let popular = all.filter { $0.comment.likes >= Self.popularLikes }
        moments = popular.isEmpty ? all : popular
    }
}

enum SongCommentSamples {
    static func comments(duration: TimeInterval) -> [SongComment] {
        func at(_ fraction: Double) -> TimeInterval? {
            guard duration > 20 else { return nil }
            return min((duration * fraction).rounded(), duration - 6)
        }
        return [
            SongComment(id: "s1", user: "archive", hoursAgo: 1440, text: "this should've made the album", likes: 142,
                        replies: [
                            SongComment(id: "s1r1", user: "deadwax", hoursAgo: 1400,
                                        text: "it was on the first tracklist for months", likes: 21),
                            SongComment(id: "s1r2", user: "mira", isFriend: true, hoursAgo: 500,
                                        text: "@deadwax the alt take is better than what they put out", likes: 9)
                        ]),
            SongComment(id: "s2", user: "session", hoursAgo: 720, text: "the original verse is so much better",
                        likes: 86, version: "V1", time: at(0.24)),
            SongComment(id: "s3", user: "reel2reel", hoursAgo: 290, text: "that drum entry is on the session files too",
                        likes: 11, version: "V1", time: at(0.24).map { $0 + 3 }),
            SongComment(id: "s4", user: "saltair", hoursAgo: 80,
                        text: "her voice cracks on purpose here and it works", likes: 34, version: "V1", time: at(0.43),
                        replies: [
                            SongComment(id: "s4r1", user: "kitefield", hoursAgo: 12,
                                        text: "you can hear the room mic bleed in", likes: 6)
                        ]),
            SongComment(id: "s5", user: "nightbus", hoursAgo: 96, text: "bridge hits different at 2am", likes: 27,
                        version: "V1", time: at(0.58)),
            SongComment(id: "s6", user: "untitled", hoursAgo: 504, text: "this beat switch is insane", likes: 64,
                        version: "V1", time: at(0.69)),
            SongComment(id: "s7", user: "mira", isFriend: true, hoursAgo: 48,
                        text: "the ad-lib here lives in my head", likes: 38, version: "V1", time: at(0.85)),
            SongComment(id: "s8", user: "vault", hoursAgo: 120, text: "skip the studio chatter at the beginning",
                        likes: 32, version: "V3", time: at(0), end: at(0.1)),
            SongComment(id: "s9", user: "lowend", hoursAgo: 168, text: "V2 has the longer outro and it isn't close",
                        likes: 40, version: "V2"),
            SongComment(id: "s10", user: "okdrums", hoursAgo: 300, text: "drums come in a bar early on this one",
                        likes: 48, version: "V2", time: at(0.2)),
            SongComment(id: "s11", user: "ghost", hoursAgo: 720, text: "", likes: 0,
                        replies: [
                            SongComment(id: "s11r1", user: "tapehiss", hoursAgo: 700,
                                        text: "you can hear the room mic bleed in all three", likes: 6)
                        ],
                        isDeleted: true),
            SongComment(id: "s12", user: "tapehiss", hoursAgo: 6, text: "snare is crunchy in every version and I love it",
                        likes: 18),
            SongComment(id: "s13", user: "jules", isFriend: true, hoursAgo: 1,
                        text: "played this four times on the way home", likes: 3)
        ]
    }
}
