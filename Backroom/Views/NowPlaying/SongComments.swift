import SwiftUI

struct SongComment: Identifiable, Hashable {
    var id: String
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
    var replyCount: Int?
    var isEdited = false
    var recordingID: String?

    var shownReplies: Int { max(replyCount ?? 0, replies.filter { !$0.isDeleted }.count) }

    func renamed(_ newID: String) -> SongComment {
        var made = self
        made.id = newID
        return made
    }

    var score: Double {
        Double(likes) + Double(shownReplies * 6) + (isFriend ? 30 : 0) + 40 / (1 + hoursAgo / 24)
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
    let replyID: String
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

    @Published private(set) var shelf = CommentVersionShelf()
    @Published private(set) var comments: [SongComment] = []
    @Published private(set) var moments: [SongCommentMoment] = []
    @Published private(set) var liked: Set<String> = []
    @Published private(set) var matchOptions: [CommentMatchOption] = []
    @Published private(set) var markers: [String: [Int]] = [:]
    @Published var sort: SongCommentSort = .top {
        didSet { if sort != oldValue { reloadPage() } }
    }
    @Published var expanded: Set<String> = []
    @Published var replyTo: SongCommentReplyTarget?
    @Published private(set) var focus: SongCommentFocus?
    @Published private(set) var pendingFocus: String?
    @Published private(set) var isLoading = false

    private let service = CommentsService.shared
    private var songKey = ""
    private var loadedDuration: TimeInterval = 0
    private var item: MediaItem?
    private var song: ResolvedSong?
    private var cursor: String?
    private var loadedReplies: Set<String> = []
    private var load: Task<Void, Never>?
    private var isSample = false

    var versions: [String] { shelf.names }
    var playingVersion: String { shelf.playingName }
    var filter: String? { shelf.filterName }
    var viewedVersion: String? { shelf.viewedVersion?.name }
    var localLength: TimeInterval { loadedDuration }
    var localItem: MediaItem? { item }

    var count: Int {
        comments.reduce(0) { $0 + ($1.isDeleted ? 0 : 1) + $1.shownReplies }
    }

    var shown: [SongComment] {
        let picked = comments.filter { shelf.shows(version: $0.version) }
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
        let current = MusicBackend.shared.player.currentTrack
        item = current?.id == songKey ? current : nil
        song = nil
        cursor = nil
        comments = []
        liked = []
        expanded = []
        loadedReplies = []
        replyTo = nil
        focus = nil
        pendingFocus = nil
        shelf = CommentVersionShelf()
        matchOptions = []
        markers = [:]
        isSample = false
        refreshMoments()
        load?.cancel()
        guard let item else { return }
        load = Task { [weak self] in await self?.fetch(item, duration: duration) }
    }

    func loadMore(after id: String) {
        guard let song, let cursor, !isLoading, comments.last?.id == id else { return }
        let sort = sort
        load = Task { [weak self] in
            guard let self else { return }
            isLoading = true
            defer { isLoading = false }
            guard let rows = try? await service.page(song: song.songID, sort: Self.wire(sort), recording: nil, cursor: cursor),
                  self.song?.songID == song.songID else { return }
            take(rows, appending: true)
        }
    }

    func moment(at time: TimeInterval) -> SongCommentMoment? {
        moments.last { $0.time <= time && time < $0.time + Self.momentLength }
    }

    func likes(of comment: SongComment) -> Int {
        comment.likes + (liked.contains(comment.id) ? 1 : 0)
    }

    func toggleLike(_ id: String) {
        let on = !liked.contains(id)
        if on { liked.insert(id) } else { liked.remove(id) }
        guard !isSample else { return }
        Task { [weak self] in
            guard let self else { return }
            do {
                try await service.like(id, on: on)
            } catch {
                if on { liked.remove(id) } else { liked.insert(id) }
                if !error.isCancellation { Toast.show("Sign in to like comments.") }
            }
        }
    }

    func toggleReplies(_ id: String) {
        if expanded.contains(id) {
            expanded.remove(id)
            return
        }
        expanded.insert(id)
        guard !isSample, !loadedReplies.contains(id) else { return }
        loadedReplies.insert(id)
        Task { [weak self] in
            guard let self, let rows = try? await service.replies(of: id),
                  let index = comments.firstIndex(where: { $0.id == id }) else { return }
            let now = Date()
            comments[index].replies = rows.map { row in
                if row.liked { liked.insert(row.id) }
                return SongComment(id: row.id, user: row.shownName, isMine: row.isMine,
                                   hoursAgo: CommentAge.hours(since: row.createdAt, now: now), text: row.shownText,
                                   likes: row.likeCount - (row.liked ? 1 : 0), isEdited: row.edited)
            }
        }
    }

    func reply(to comment: SongComment, parentID: String) {
        replyTo = SongCommentReplyTarget(parentID: parentID, replyID: comment.id, user: comment.user, isMine: comment.isMine)
    }

    func show(_ id: String) {
        if let comment = comments.first(where: { $0.id == id }), !shelf.shows(version: comment.version) {
            shelf.choose(nil)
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
        guard !trimmed.isEmpty, matchOptions.isEmpty else { return }
        let key = UUID().uuidString.lowercased()
        let recording = song?.recordingID
        let lengthMs = CommentTimeRule.milliseconds(loadedDuration)
        var startMs = time.flatMap { CommentTimeRule.milliseconds($0) }
        if CommentTimeRule.problem(startMs: startMs, endMs: nil, recordingKnown: recording != nil || song == nil,
                                   lengthMs: song?.lengthMs ?? lengthMs) != nil {
            startMs = nil
        }
        let target = replyTo
        if let target, let index = comments.firstIndex(where: { $0.id == target.parentID }) {
            let mention = target.isMine || target.user == comments[index].user ? "" : "@\(target.user) "
            comments[index].replies.append(SongComment(id: key, user: "you", isMine: true, hoursAgo: 0,
                                                       text: mention + trimmed, likes: 0))
            expanded.insert(target.parentID)
        } else {
            comments.insert(SongComment(id: key, user: "you", isMine: true, hoursAgo: 0, text: trimmed, likes: 0,
                                        version: startMs == nil ? nil : playingVersion,
                                        time: startMs.map { TimeInterval($0) / 1000 }, isFresh: true,
                                        recordingID: startMs == nil ? nil : recording),
                            at: 0)
        }
        replyTo = nil
        refreshMoments()
        guard !isSample, let item else { return }
        guard service.isSignedIn else {
            Toast.show("Sign in to comment.")
            return
        }
        let pending = PendingComment(
            clientKey: key, songID: song?.songID, recordingID: startMs == nil ? nil : recording,
            parentID: target?.replyID, body: trimmed,
            startMs: startMs, endMs: nil,
            newSong: song == nil ? .init(title: item.title, artist: item.artistName, lengthMs: lengthMs,
                                         sources: CommentSource.of(item)) : nil)
        let asked = songKey
        Task { [weak self] in
            guard let self else { return }
            let made = await service.post(pending)
            guard asked == songKey else { return }
            guard let made else {
                Toast.show("Your comment will post when you're back online.")
                return
            }
            rename(key, to: made)
            if song == nil, let found = await service.song(madeBy: made, for: item), asked == songKey {
                song = found
                matchOptions = []
                await loadVersions()
            }
        }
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
        guard !isSample else { return }
        Task { [weak self] in try? await self?.service.delete(id) }
    }

    func report(_ id: String) {
        comments.removeAll { $0.id == id }
        for index in comments.indices {
            comments[index].replies.removeAll { $0.id == id }
        }
        refreshMoments()
        guard !isSample else { return }
        Task { [weak self] in
            do {
                try await self?.service.report(id, reason: "reported in the app")
            } catch {
                if !error.isCancellation { Toast.show("Sign in to report comments.") }
            }
        }
    }

    private func fetch(_ item: MediaItem, duration: TimeInterval) async {
        isLoading = true
        defer { isLoading = false }
        await service.sendWaiting()
        do {
            let match = try await service.match(for: item, lengthMs: CommentTimeRule.milliseconds(duration))
            guard !Task.isCancelled, item.id == songKey else { return }
            switch match {
            case .sure(let found):
                try await open(found)
            case .unclear(let options):
                matchOptions = options
                if let shared = match.sharedSong {
                    try await openGeneral(song: shared)
                }
            case .none:
                break
            }
        } catch {
            guard !Task.isCancelled, item.id == songKey else { return }
            #if DEBUG
            isSample = true
            shelf = CommentVersionShelf(names: ["V1", "V2", "V3"], playing: 0,
                                        lengthMs: CommentTimeRule.milliseconds(duration))
            comments = SongCommentSamples.comments(duration: duration)
            markers = sampleMarkers()
            refreshMoments()
            #endif
        }
    }

    private func open(_ found: ResolvedSong) async throws {
        song = found
        matchOptions = []
        await loadVersions()
        let rows = try await service.page(song: found.songID, sort: Self.wire(sort), recording: nil, cursor: nil)
        guard !Task.isCancelled, song?.songID == found.songID else { return }
        take(rows, appending: false)
    }

    private func openGeneral(song shared: String) async throws {
        let rows = try await service.page(song: shared, sort: Self.wire(sort), recording: nil, cursor: nil)
        guard !Task.isCancelled, song == nil, !matchOptions.isEmpty else { return }
        take(rows.filter { $0.recordingID == nil }, appending: false)
    }

    func link(_ option: CommentMatchOption) {
        guard let item else { return }
        let asked = songKey
        matchOptions = []
        load?.cancel()
        load = Task { [weak self] in
            guard let self else { return }
            await service.link(item, to: option.song)
            guard asked == songKey else { return }
            isLoading = true
            defer { isLoading = false }
            try? await open(option.song.linked)
        }
    }

    func refuseMatches() {
        guard let item else { return }
        service.refuseMatches(for: item)
        matchOptions = []
        comments = []
        cursor = nil
        refreshMoments()
    }

    func choose(_ version: String?) {
        shelf.choose(version.flatMap { shelf.index(of: $0) })
        loadMarkers()
    }

    func viewVersion(_ index: Int) {
        shelf.view(index)
        loadMarkers()
    }

    func viewVersion(named name: String) {
        guard let index = shelf.index(of: name) else { return }
        viewVersion(index)
    }

    func tap(_ comment: SongComment) -> CommentTimeTap {
        guard let time = comment.time else { return .unknown }
        return shelf.tap(version: comment.version, time: time)
    }

    func waveBars(for index: Int, count: Int) -> [Float] {
        guard shelf.versions.indices.contains(index) else { return [] }
        let version = shelf.versions[index]
        return CommentWave.bars(markersMs: markers[version.name] ?? [], lengthMs: version.lengthMs, count: count)
    }

    func length(of index: Int) -> TimeInterval? {
        guard shelf.versions.indices.contains(index), let ms = shelf.versions[index].lengthMs else { return nil }
        return TimeInterval(ms) / 1000
    }

    private func loadVersions() async {
        guard let song else { return }
        let rows = (try? await service.recordings(song: song.songID)) ?? []
        guard self.song?.songID == song.songID else { return }
        shelf = CommentVersionShelf(recordings: rows, playingRecording: song.recordingID)
        relabel()
        loadMarkers()
    }

    private func loadMarkers() {
        guard !isSample, let version = shelf.viewedVersion, let recording = version.recordingID,
              markers[version.name] == nil else { return }
        let name = version.name
        Task { [weak self] in
            guard let self, let rows = try? await service.markers(recording: recording, fromMs: nil, toMs: nil),
                  shelf.viewedVersion?.recordingID == recording else { return }
            markers[name] = rows.map(\.startMs)
        }
    }

    private func sampleMarkers() -> [String: [Int]] {
        var found: [String: [Int]] = [:]
        for comment in comments {
            guard let version = comment.version, let time = comment.time,
                  let ms = CommentTimeRule.milliseconds(time) else { continue }
            found[version, default: []].append(ms)
        }
        return found
    }

    private func relabel() {
        for index in comments.indices where comments[index].recordingID != nil {
            comments[index].version = shelf.name(of: comments[index].recordingID)
        }
        refreshMoments()
    }

    private func reloadPage() {
        guard let song, !isSample else { return }
        let sort = sort
        load?.cancel()
        load = Task { [weak self] in
            guard let self, let rows = try? await service.page(song: song.songID, sort: Self.wire(sort), recording: nil, cursor: nil),
                  !Task.isCancelled, self.song?.songID == song.songID else { return }
            cursor = nil
            take(rows, appending: false)
        }
    }

    private func take(_ rows: [CommentRow], appending: Bool) {
        let now = Date()
        let made = rows.map { row -> SongComment in
            if row.liked { liked.insert(row.id) }
            let version = shelf.name(of: row.recordingID)
            return SongComment(id: row.id, user: row.shownName, isFriend: row.isFriend, isMine: row.isMine,
                               hoursAgo: CommentAge.hours(since: row.createdAt, now: now), text: row.body,
                               likes: row.likeCount - (row.liked ? 1 : 0), version: version,
                               time: row.startMs.map { TimeInterval($0) / 1000 },
                               end: row.endMs.map { TimeInterval($0) / 1000 },
                               isDeleted: row.isDeleted, replyCount: row.replyCount, isEdited: row.edited,
                               recordingID: row.recordingID)
        }
        let known = Set(comments.map(\.id))
        comments = appending ? comments + made.filter { !known.contains($0.id) } : made
        cursor = rows.last?.nextCursor
        if !appending { loadedReplies = [] }
        refreshMoments()
    }

    private func rename(_ key: String, to id: String) {
        if let index = comments.firstIndex(where: { $0.id == key }) {
            comments[index] = comments[index].renamed(id)
            return
        }
        for index in comments.indices {
            if let reply = comments[index].replies.firstIndex(where: { $0.id == key }) {
                comments[index].replies[reply] = comments[index].replies[reply].renamed(id)
            }
        }
    }

    private static func wire(_ sort: SongCommentSort) -> CommentSort {
        CommentSort(rawValue: sort.rawValue) ?? .top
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
