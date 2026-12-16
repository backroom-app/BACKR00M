# Core-Comments

Folder `Backroom/Core/Comments`: 4 files, 33 types, 132 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (2).

Its types are used from: Views-NowPlaying (13), Backend-Comments (12), Core-Models (2), Views-Social (2).

## Files

- `Core/Comments/CommentMatch.swift`: CommentMatch, CommentMatchChoice, CommentMatchMemory, CommentMatchOption, CommentMatchStrength
- `Core/Comments/CommentNotice.swift`: CommentNotice, CommentNotice.CodingKeys, CommentNoticeKind, CommentNoticeText
- `Core/Comments/CommentVersions.swift`: CommentRecording, CommentRecording.CodingKeys, CommentTimeTap, CommentVersion, CommentVersionShelf, CommentWave
- `Core/Comments/CommentWire.swift`: CommentAge, CommentMarkerRow, CommentMarkerRow.CodingKeys, CommentNames, CommentOutbox, CommentReplyRow, CommentReplyRow.CodingKeys, CommentRow, CommentRow.CodingKeys, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, PendingComment, PendingComment.NewSong, ResolvedSong, ResolvedSong.CodingKeys

## Types

### CommentAge (enum)

Declared: `Core/Comments/CommentWire.swift:188`

Used by 3 files: `Core/Models/ChatThreads.swift` 2, `Core/Models/InboxNotices.swift` 1, `Views/NowPlaying/SongComments.swift` 2

Uses: CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static func hours(since stamp: String, now: Date) -> Double` (Core/Comments/CommentWire.swift:189)
- `static func date(_ stamp: String) -> Date?` (Core/Comments/CommentWire.swift:194)

### CommentMarkerRow (struct)

Declared: `Core/Comments/CommentWire.swift:164`

Used by 1 files: `Backend/Comments/CommentsService.swift` 1

Uses: CommentAge, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `let startMs: Int` (Core/Comments/CommentWire.swift:165)
- `let commentID: String` (Core/Comments/CommentWire.swift:166)
- `let body: String` (Core/Comments/CommentWire.swift:167)
- `let likeCount: Int` (Core/Comments/CommentWire.swift:168)
- `let inCluster: Int` (Core/Comments/CommentWire.swift:169)

### CommentMarkerRow.CodingKeys (enum)

Declared: `Core/Comments/CommentWire.swift:171`

Used by: not traced (another type has the same name).

Uses: CommentAge, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: body, startMs, commentID, likeCount, inCluster

### CommentMatch (enum)

Declared: `Core/Comments/CommentMatch.swift:21`

Used by 1 files: `Backend/Comments/CommentsService.swift` 2

Uses: CommentMatchChoice, CommentMatchMemory, CommentMatchOption, CommentMatchStrength, ResolvedSong

Cases: sure, unclear, none

- `static let closeMs` (Core/Comments/CommentMatch.swift:26)
- `static func of(_ rows: [ResolvedSong], lengthMs: Int?) -> CommentMatch` (Core/Comments/CommentMatch.swift:28)
- `var sharedSong: String?` (Core/Comments/CommentMatch.swift:47)

### CommentMatchChoice (enum)

Declared: `Core/Comments/CommentMatch.swift:54`

Used by: no other file.

Uses: CommentMatch, CommentMatchMemory, CommentMatchOption, CommentMatchStrength, ResolvedSong

Cases: linked, noMatch

### CommentMatchMemory (struct)

Declared: `Core/Comments/CommentMatch.swift:59`

Used by 1 files: `Backend/Comments/CommentsService.swift` 4

Uses: CommentMatch, CommentMatchChoice, CommentMatchOption, CommentMatchStrength, ResolvedSong

- `static let limit` (Core/Comments/CommentMatch.swift:60)
- `private(set) var choices: [String: CommentMatchChoice]` (Core/Comments/CommentMatch.swift:61)
- `private(set) var order: [String]` (Core/Comments/CommentMatch.swift:62)
- `func choice(for key: String) -> CommentMatchChoice?` (Core/Comments/CommentMatch.swift:64)
- `mutating func remember(_ choice: CommentMatchChoice, for key: String)` (Core/Comments/CommentMatch.swift:66)

### CommentMatchOption (struct)

Declared: `Core/Comments/CommentMatch.swift:14`

Used by 2 files: `Views/NowPlaying/SongComments.swift` 2, `Views/NowPlaying/SongCommentsViews.swift` 1

Uses: CommentMatch, CommentMatchChoice, CommentMatchMemory, CommentMatchStrength, ResolvedSong

- `let song: ResolvedSong` (Core/Comments/CommentMatch.swift:15)
- `let strength: CommentMatchStrength` (Core/Comments/CommentMatch.swift:16)
- `var id: String` (Core/Comments/CommentMatch.swift:18)

### CommentMatchStrength (enum)

Declared: `Core/Comments/CommentMatch.swift:3`

Used by: no other file.

Uses: CommentMatch, CommentMatchChoice, CommentMatchMemory, CommentMatchOption, ResolvedSong

Cases: strong, possible

- `var title: String` (Core/Comments/CommentMatch.swift:6)

### CommentNames (enum)

Declared: `Core/Comments/CommentWire.swift:180`

Used by 1 files: `Core/Comments/CommentNotice.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static func shown(handle: String?, displayName: String?) -> String` (Core/Comments/CommentWire.swift:181)

### CommentNotice (struct)

Declared: `Core/Comments/CommentNotice.swift:9`

Used by 2 files: `Backend/Comments/CommentsService.swift` 1, `Views/Social/CommentNoticeRows.swift` 6

Uses: CommentNames, CommentNoticeKind, CommentNoticeText, InboxGroups

- `let id: Int` (Core/Comments/CommentNotice.swift:10)
- `let kind: CommentNoticeKind` (Core/Comments/CommentNotice.swift:11)
- `let commentID: String` (Core/Comments/CommentNotice.swift:12)
- `let songID: String` (Core/Comments/CommentNotice.swift:13)
- `let songTitle: String` (Core/Comments/CommentNotice.swift:14)
- `let songArtist: String` (Core/Comments/CommentNotice.swift:15)
- `let body: String?` (Core/Comments/CommentNotice.swift:16)
- `let actorHandle: String?` (Core/Comments/CommentNotice.swift:17)
- `let actorName: String?` (Core/Comments/CommentNotice.swift:18)
- `let others: Int` (Core/Comments/CommentNotice.swift:19)
- `let createdAt: String` (Core/Comments/CommentNotice.swift:20)
- `let seen: Bool` (Core/Comments/CommentNotice.swift:21)
- `var actor: String` (Core/Comments/CommentNotice.swift:34)
- `var line: String` (Core/Comments/CommentNotice.swift:36)

### CommentNotice.CodingKeys (enum)

Declared: `Core/Comments/CommentNotice.swift:23`

Used by: not traced (another type has the same name).

Uses: CommentNames, CommentNoticeKind, CommentNoticeText, InboxGroups

Cases: id, kind, body, others, seen, commentID, songID, songTitle, songArtist, actorHandle, actorName, createdAt

### CommentNoticeKind (enum)

Declared: `Core/Comments/CommentNotice.swift:3`

Used by: no other file.

Uses: CommentNames, CommentNotice, CommentNoticeText, InboxGroups

Cases: reply, mention, like

### CommentNoticeText (enum)

Declared: `Core/Comments/CommentNotice.swift:39`

Used by 1 files: `Views/Social/CommentNoticeRows.swift` 1

Uses: CommentNames, CommentNotice, CommentNoticeKind, InboxGroups

- `static func verb(_ kind: CommentNoticeKind) -> String` (Core/Comments/CommentNotice.swift:40)
- `static func line(kind: CommentNoticeKind, actor: String, others: Int) -> String` (Core/Comments/CommentNotice.swift:48)

### CommentOutbox (struct)

Declared: `Core/Comments/CommentWire.swift:249`

Used by 1 files: `Backend/Comments/CommentsService.swift` 3

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static let maxTries` (Core/Comments/CommentWire.swift:250)
- `private(set) var pending: [PendingComment]` (Core/Comments/CommentWire.swift:251)
- `mutating func add(_ comment: PendingComment)` (Core/Comments/CommentWire.swift:253)
- `mutating func finish(_ clientKey: String, status: Int?) -> CommentSendOutcome` (Core/Comments/CommentWire.swift:258)
- `static func outcome(status: Int?) -> CommentSendOutcome` (Core/Comments/CommentWire.swift:274)

### CommentRecording (struct)

Declared: `Core/Comments/CommentVersions.swift:3`

Used by 1 files: `Backend/Comments/CommentsService.swift` 1

Uses: CommentTimeTap, CommentVersion, CommentVersionShelf, CommentWave

- `let recordingID: String` (Core/Comments/CommentVersions.swift:4)
- `let label: String` (Core/Comments/CommentVersions.swift:5)
- `let lengthMs: Int?` (Core/Comments/CommentVersions.swift:6)
- `let timedCount: Int` (Core/Comments/CommentVersions.swift:7)

### CommentRecording.CodingKeys (enum)

Declared: `Core/Comments/CommentVersions.swift:9`

Used by: not traced (another type has the same name).

Uses: CommentTimeTap, CommentVersion, CommentVersionShelf, CommentWave

Cases: label, recordingID, lengthMs, timedCount

### CommentReplyRow (struct)

Declared: `Core/Comments/CommentWire.swift:113`

Used by 1 files: `Backend/Comments/CommentsService.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `let id: String` (Core/Comments/CommentWire.swift:114)
- `let authorID: String?` (Core/Comments/CommentWire.swift:115)
- `let handle: String?` (Core/Comments/CommentWire.swift:116)
- `let displayName: String?` (Core/Comments/CommentWire.swift:117)
- `let replyToHandle: String?` (Core/Comments/CommentWire.swift:118)
- `let body: String` (Core/Comments/CommentWire.swift:119)
- `let likeCount: Int` (Core/Comments/CommentWire.swift:120)
- `let liked: Bool` (Core/Comments/CommentWire.swift:121)
- `let isMine: Bool` (Core/Comments/CommentWire.swift:122)
- `let edited: Bool` (Core/Comments/CommentWire.swift:123)
- `let createdAt: String` (Core/Comments/CommentWire.swift:124)
- `var shownName: String` (Core/Comments/CommentWire.swift:136)
- `var shownText: String` (Core/Comments/CommentWire.swift:137)

### CommentReplyRow.CodingKeys (enum)

Declared: `Core/Comments/CommentWire.swift:126`

Used by: not traced (another type has the same name).

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: id, handle, body, liked, edited, authorID, displayName, replyToHandle, likeCount, isMine, createdAt

### CommentRow (struct)

Declared: `Core/Comments/CommentWire.swift:75`

Used by 2 files: `Backend/Comments/CommentsService.swift` 1, `Views/NowPlaying/SongComments.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `let id: String` (Core/Comments/CommentWire.swift:76)
- `let authorID: String?` (Core/Comments/CommentWire.swift:77)
- `let handle: String?` (Core/Comments/CommentWire.swift:78)
- `let displayName: String?` (Core/Comments/CommentWire.swift:79)
- `let body: String` (Core/Comments/CommentWire.swift:80)
- `let recordingID: String?` (Core/Comments/CommentWire.swift:81)
- `let startMs: Int?` (Core/Comments/CommentWire.swift:82)
- `let endMs: Int?` (Core/Comments/CommentWire.swift:83)
- `let status: String` (Core/Comments/CommentWire.swift:84)
- `let likeCount: Int` (Core/Comments/CommentWire.swift:85)
- `let replyCount: Int` (Core/Comments/CommentWire.swift:86)
- `let liked: Bool` (Core/Comments/CommentWire.swift:87)
- `let isFriend: Bool` (Core/Comments/CommentWire.swift:88)
- `let isMine: Bool` (Core/Comments/CommentWire.swift:89)
- `let edited: Bool` (Core/Comments/CommentWire.swift:90)
- `let createdAt: String` (Core/Comments/CommentWire.swift:91)
- `let nextCursor: String?` (Core/Comments/CommentWire.swift:92)
- `var isDeleted: Bool` (Core/Comments/CommentWire.swift:109)
- `var shownName: String` (Core/Comments/CommentWire.swift:110)

### CommentRow.CodingKeys (enum)

Declared: `Core/Comments/CommentWire.swift:94`

Used by: not traced (another type has the same name).

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: id, handle, body, status, liked, edited, authorID, displayName, recordingID, startMs, endMs, likeCount, replyCount, isFriend, isMine, createdAt, nextCursor

### CommentSendOutcome (enum)

Declared: `Core/Comments/CommentWire.swift:243`

Used by: no other file.

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: sent, keep, drop

### CommentSort (enum)

Declared: `Core/Comments/CommentWire.swift:71`

Used by 2 files: `Backend/Comments/CommentsService.swift` 1, `Views/NowPlaying/SongComments.swift` 2

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: top, newest, friends, timeline

### CommentSource (struct)

Declared: `Core/Comments/CommentWire.swift:3`

Used by 2 files: `Backend/Comments/CommentsService.swift` 2, `Views/NowPlaying/SongComments.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `let namespace: String` (Core/Comments/CommentWire.swift:4)
- `let id: String` (Core/Comments/CommentWire.swift:5)
- `var json: [String: String]` (Core/Comments/CommentWire.swift:7)
- `var isValid: Bool` (Core/Comments/CommentWire.swift:9)
- `static func of(_ item: MediaItem) -> [CommentSource]` (Core/Comments/CommentWire.swift:14)

### CommentTimeProblem (enum)

Declared: `Core/Comments/CommentWire.swift:49`

Used by: no other file.

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: needsRecording, endBeforeStart, pastEnd

### CommentTimeRule (enum)

Declared: `Core/Comments/CommentWire.swift:55`

Used by 1 files: `Views/NowPlaying/SongComments.swift` 6

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static func problem(startMs: Int?, endMs: Int?, recordingKnown: Bool, lengthMs: Int?) -> CommentTimeProblem?` (Core/Comments/CommentWire.swift:56)
- `static func milliseconds(_ seconds: TimeInterval?) -> Int?` (Core/Comments/CommentWire.swift:65)

### CommentTimeTap (enum)

Declared: `Core/Comments/CommentVersions.swift:23`

Used by 1 files: `Views/NowPlaying/SongComments.swift` 1

Uses: CommentRecording, CommentVersion, CommentVersionShelf, CommentWave

Cases: seek, otherVersion, unknown

### CommentVersion (struct)

Declared: `Core/Comments/CommentVersions.swift:17`

Used by: no other file.

Uses: CommentRecording, CommentTimeTap, CommentVersionShelf, CommentWave

- `let recordingID: String?` (Core/Comments/CommentVersions.swift:18)
- `let name: String` (Core/Comments/CommentVersions.swift:19)
- `let lengthMs: Int?` (Core/Comments/CommentVersions.swift:20)

### CommentVersionShelf (struct)

Declared: `Core/Comments/CommentVersions.swift:29`

Used by 1 files: `Views/NowPlaying/SongComments.swift` 4

Uses: CommentRecording, CommentTimeTap, CommentVersion, CommentWave

- `static let single` (Core/Comments/CommentVersions.swift:30)
- `private(set) var versions: [CommentVersion]` (Core/Comments/CommentVersions.swift:32)
- `private(set) var playing: Int?` (Core/Comments/CommentVersions.swift:33)
- `private(set) var viewed` (Core/Comments/CommentVersions.swift:34)
- `private(set) var filter: Int?` (Core/Comments/CommentVersions.swift:35)
- `init()` (Core/Comments/CommentVersions.swift:37)
- `init(recordings: [CommentRecording], playingRecording: String?)` (Core/Comments/CommentVersions.swift:39)
- `init(names: [String], playing: Int?, lengthMs: Int?)` (Core/Comments/CommentVersions.swift:51)
- `var names: [String]` (Core/Comments/CommentVersions.swift:57)
- `var playingName: String` (Core/Comments/CommentVersions.swift:58)
- `var viewedVersion: CommentVersion?` (Core/Comments/CommentVersions.swift:59)
- `var filterName: String?` (Core/Comments/CommentVersions.swift:60)
- `var viewsPlaying: Bool` (Core/Comments/CommentVersions.swift:61)
- `func name(of recordingID: String?) -> String?` (Core/Comments/CommentVersions.swift:63)
- `func index(of name: String) -> Int?` (Core/Comments/CommentVersions.swift:68)
- `mutating func view(_ index: Int)` (Core/Comments/CommentVersions.swift:72)
- `mutating func choose(_ index: Int?)` (Core/Comments/CommentVersions.swift:78)
- `func shows(version: String?) -> Bool` (Core/Comments/CommentVersions.swift:88)
- `func tap(version: String?, time: TimeInterval) -> CommentTimeTap` (Core/Comments/CommentVersions.swift:93)

### CommentWave (enum)

Declared: `Core/Comments/CommentVersions.swift:99`

Used by 1 files: `Views/NowPlaying/SongComments.swift` 1

Uses: CommentRecording, CommentTimeTap, CommentVersion, CommentVersionShelf

- `static let floor: Float` (Core/Comments/CommentVersions.swift:100)
- `static let bump: Float` (Core/Comments/CommentVersions.swift:101)
- `static func bars(markersMs: [Int], lengthMs: Int?, count: Int) -> [Float]` (Core/Comments/CommentVersions.swift:103)

### PendingComment (struct)

Declared: `Core/Comments/CommentWire.swift:204`

Used by 2 files: `Backend/Comments/CommentsService.swift` 2, `Views/NowPlaying/SongComments.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, ResolvedSong

- `let clientKey: String` (Core/Comments/CommentWire.swift:205)
- `let songID: String?` (Core/Comments/CommentWire.swift:206)
- `let recordingID: String?` (Core/Comments/CommentWire.swift:207)
- `let parentID: String?` (Core/Comments/CommentWire.swift:208)
- `let body: String` (Core/Comments/CommentWire.swift:209)
- `let startMs: Int?` (Core/Comments/CommentWire.swift:210)
- `let endMs: Int?` (Core/Comments/CommentWire.swift:211)
- `let newSong: NewSong?` (Core/Comments/CommentWire.swift:212)
- `var tries: Int` (Core/Comments/CommentWire.swift:213)
- `var rpcBody: [String: Any]` (Core/Comments/CommentWire.swift:222)

### PendingComment.NewSong (struct)

Declared: `Core/Comments/CommentWire.swift:215`

Used by: no other file.

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, ResolvedSong

- `let title: String` (Core/Comments/CommentWire.swift:216)
- `let artist: String` (Core/Comments/CommentWire.swift:217)
- `let lengthMs: Int?` (Core/Comments/CommentWire.swift:218)
- `let sources: [CommentSource]` (Core/Comments/CommentWire.swift:219)

### ResolvedSong (struct)

Declared: `Core/Comments/CommentWire.swift:140`

Used by 4 files: `Backend/Comments/CommentsService.swift` 5, `Core/Comments/CommentMatch.swift` 5, `Views/NowPlaying/SongComments.swift` 2, `Views/NowPlaying/SongCommentsViews.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong

- `let songID: String` (Core/Comments/CommentWire.swift:141)
- `let recordingID: String?` (Core/Comments/CommentWire.swift:142)
- `let title: String` (Core/Comments/CommentWire.swift:143)
- `let artist: String` (Core/Comments/CommentWire.swift:144)
- `let label: String?` (Core/Comments/CommentWire.swift:145)
- `let lengthMs: Int?` (Core/Comments/CommentWire.swift:146)
- `let commentCount: Int` (Core/Comments/CommentWire.swift:147)
- `let sure: Bool` (Core/Comments/CommentWire.swift:148)
- `var linked: ResolvedSong` (Core/Comments/CommentWire.swift:158)

### ResolvedSong.CodingKeys (enum)

Declared: `Core/Comments/CommentWire.swift:150`

Used by: not traced (another type has the same name).

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong

Cases: title, artist, label, sure, songID, recordingID, lengthMs, commentCount

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (9 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:38`
- CacheBook: `Backend/Support/WorkActivity.swift:180`
- CommentOutbox: `Core/Comments/CommentWire.swift:253`
- PlayArt.Cover: `Core/History/PlayArt.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`
- TrailStore: `Backend/History/TrailStore.swift:27`

### authorID (2 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:115`
- CommentRow: `Core/Comments/CommentWire.swift:77`

### bars (3 types)

- CommentWave: `Core/Comments/CommentVersions.swift:103`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:19`
- SongLoudness: `Backend/Playback/SongLoudness.swift:80`

### choice (2 types)

- CommentMatchMemory: `Core/Comments/CommentMatch.swift:64`
- LibraryAlbumsTools: `Views/Library/LibraryAlbumOrdering.swift:4`

### choose (4 types)

- AlbumHeaderLayout: `Core/Album/AlbumHeaderLayout.swift:7`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:78`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:28`
- SongComments: `Views/NowPlaying/SongComments.swift:402`

### commentID (2 types)

- CommentMarkerRow: `Core/Comments/CommentWire.swift:166`
- CommentNotice: `Core/Comments/CommentNotice.swift:12`

### createdAt (7 types)

- ChatRow: `Core/Models/ChatThreads.swift:12`
- CommentNotice: `Core/Comments/CommentNotice.swift:20`
- CommentReplyRow: `Core/Comments/CommentWire.swift:124`
- CommentRow: `Core/Comments/CommentWire.swift:91`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:51`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:19`
- UserPlaylist: `Core/Library/UserPlaylist.swift:7`

### date (4 types)

- CommentAge: `Core/Comments/CommentWire.swift:194`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:7`
- PlanState: `Core/Support/PlanState.swift:38`
- SocialFriends: `Backend/Create/SocialFriends.swift:98`

### displayName (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:117`
- CommentRow: `Core/Comments/CommentWire.swift:79`
- SearchProviderID: `Backend/Search/SearchProvider.swift:13`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:12`

### edited (2 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:123`
- CommentRow: `Core/Comments/CommentWire.swift:90`

### endMs (3 types)

- CommentRow: `Core/Comments/CommentWire.swift:83`
- PendingComment: `Core/Comments/CommentWire.swift:211`
- VitrineLyricLine: `Vitrine/VitrineFullscreenPlayer.swift:27`

### filter (3 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:35`
- PlaySessions: `Core/History/PlaySessions.swift:91`
- SongComments: `Views/NowPlaying/SongComments.swift:114`

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:54`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- CommentOutbox: `Core/Comments/CommentWire.swift:258`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:145`

### handle (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:116`
- CommentRow: `Core/Comments/CommentWire.swift:78`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:191`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:11`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:103`

### isDeleted (4 types)

- CommentRow: `Core/Comments/CommentWire.swift:109`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:26`
- RevisionHeader: `Core/History/HistoryModels.swift:74`
- SongComment: `Views/NowPlaying/SongComments.swift:15`

### isFriend (3 types)

- CommentRow: `Core/Comments/CommentWire.swift:88`
- SocialProfile: `Views/Social/SocialSample.swift:139`
- SongComment: `Views/NowPlaying/SongComments.swift:6`

### isMine (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:122`
- CommentRow: `Core/Comments/CommentWire.swift:89`
- SongComment: `Views/NowPlaying/SongComments.swift:7`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:68`

### json (2 types)

- CommentSource: `Core/Comments/CommentWire.swift:7`
- SavedFileFormat: `Backend/SavedData/SavedFile.swift:10`, `Backend/SavedData/SavedFile.swift:17`

### kind (24 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:28`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:28`
- CommentNotice: `Core/Comments/CommentNotice.swift:11`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- InboxEvent: `Core/Models/InboxGroups.swift:9`
- InboxGroup: `Core/Models/InboxGroups.swift:16`
- InboxNotice: `Core/Models/InboxNotices.swift:40`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:18`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:5`
- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:20`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:68`
- PlayedSource: `Core/Playback/PlayedSource.swift:13`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:84`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### lengthMs (5 types)

- CleanMapRow: `Backend/Create/CreateService.swift:955`
- CommentRecording: `Core/Comments/CommentVersions.swift:6`
- CommentVersion: `Core/Comments/CommentVersions.swift:20`
- PendingComment.NewSong: `Core/Comments/CommentWire.swift:218`
- ResolvedSong: `Core/Comments/CommentWire.swift:146`

### likeCount (3 types)

- CommentMarkerRow: `Core/Comments/CommentWire.swift:168`
- CommentReplyRow: `Core/Comments/CommentWire.swift:120`
- CommentRow: `Core/Comments/CommentWire.swift:85`

### liked (3 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:121`
- CommentRow: `Core/Comments/CommentWire.swift:87`
- SongComments: `Views/NowPlaying/SongComments.swift:90`

### limit (13 types)

- Activity: `Backend/Support/WorkActivity.swift:17`
- ArtworkLimits.MotionReads: `Core/Artwork/ArtworkLimits.swift:88`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:4`
- CacheMisses: `Core/Shared/StoreLookup.swift:30`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:60`
- FreezeLog: `Debug/FreezeLog.swift:8`
- LibraryPinList: `Core/Library/LibraryPinList.swift:36`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:23`, `Core/Library/PlayHistoryList.swift:30`
- RecentSearches: `Backend/Search/RecentSearches.swift:7`
- RoadLimits: `Core/History/RoadLimits.swift:117`
- RoadSegment: `Core/History/RoadLimits.swift:28`
- ScreenSettle: `Core/Support/NamedScreen.swift:133`
- SpeedingMark: `Core/History/Speeding.swift:8`

### line (7 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:36`
- CommentNoticeText: `Core/Comments/CommentNotice.swift:48`
- ImportPace: `Core/Import/ImportPace.swift:88`
- NetworkLedger: `Core/History/NetworkLedger.swift:51`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:6`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:8`
- VersionRow: `Views/History/PlaylistHistoryView.swift:140`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### namespace (2 types)

- CommentSource: `Core/Comments/CommentWire.swift:4`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:25`

### newSong (2 types)

- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:25`
- PendingComment: `Core/Comments/CommentWire.swift:212`

### of (20 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- AuthReason: `Core/Create/AuthReason.swift:39`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:38`
- PlayedSources: `Backend/Playback/PlayedSources.swift:17`
- ProfileColor: `Core/Models/ProfileColor.swift:8`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:13`
- TallCoverKey: `Core/NowPlaying/TallCoverKey.swift:4`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:29`, `Core/Downloads/AlbumDownloadSummary.swift:34`
- TrailColor: `Core/History/TrailColor.swift:14`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:13`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:34`

### order (9 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:48`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:62`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:6`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:4`
- PlaySessions: `Core/History/PlaySessions.swift:100`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

### others (4 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:19`
- InboxGroup: `Core/Models/InboxGroups.swift:23`
- SocialFriends: `Backend/Create/SocialFriends.swift:219`
- SocialReactionRow: `Views/Social/SocialInbox.swift:261`

### outcome (6 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:8`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:5`
- CommentOutbox: `Core/Comments/CommentWire.swift:274`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`
- SignUpReply: `Core/Create/AccountForm.swift:52`

### parentID (3 types)

- PendingComment: `Core/Comments/CommentWire.swift:208`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:65`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:509`

### pending (5 types)

- CommentOutbox: `Core/Comments/CommentWire.swift:251`
- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:190`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### playing (2 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:33`
- EqualizerBars: `Views/Album/AlbumSongRow.swift:279`

### problem (3 types)

- CommentTimeRule: `Core/Comments/CommentWire.swift:56`
- OverpassRoads: `Core/History/RoadLimits.swift:47`
- RoadPacks: `Backend/History/RoadPacks.swift:44`

### recordingID (6 types)

- CommentRecording: `Core/Comments/CommentVersions.swift:4`
- CommentRow: `Core/Comments/CommentWire.swift:81`
- CommentVersion: `Core/Comments/CommentVersions.swift:18`
- PendingComment: `Core/Comments/CommentWire.swift:207`
- ResolvedSong: `Core/Comments/CommentWire.swift:142`
- SongComment: `Views/NowPlaying/SongComments.swift:19`

### remember (7 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:66`
- CreateService: `Backend/Create/CreateService.swift:291`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:210`
- LibraryWriter: `Backend/State/LibraryState.swift:40`
- WeeklyRecapNotifier: `Backend/Support/WeeklyRecapNotifier.swift:12`

### replyCount (2 types)

- CommentRow: `Core/Comments/CommentWire.swift:86`
- SongComment: `Views/NowPlaying/SongComments.swift:17`

### seen (3 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:21`
- CommentsService: `Backend/Comments/CommentsService.swift:66`
- InboxNotice: `Core/Models/InboxNotices.swift:43`

### shownName (3 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:136`
- CommentRow: `Core/Comments/CommentWire.swift:110`
- ModuleReview: `Core/Modules/ModuleReview.swift:13`

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:31`
- LoadingSong: `Core/Playback/PlaybackRules.swift:122`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:105`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### songArtist (5 types)

- ChatLine: `Core/Models/ChatThreads.swift:34`
- ChatRow: `Core/Models/ChatThreads.swift:10`
- CommentNotice: `Core/Comments/CommentNotice.swift:15`
- InboxNotice: `Core/Models/InboxNotices.swift:46`
- InboxNoticeRow.Message: `Core/Models/InboxNotices.swift:8`

### songID (7 types)

- BackroomLink: `Core/Create/BackroomLink.swift:31`
- ChatLine: `Core/Models/ChatThreads.swift:35`
- ChatRow: `Core/Models/ChatThreads.swift:11`
- CommentNotice: `Core/Comments/CommentNotice.swift:13`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:40`
- PendingComment: `Core/Comments/CommentWire.swift:206`
- ResolvedSong: `Core/Comments/CommentWire.swift:141`

### songTitle (6 types)

- ArchiveTitle: `Core/Library/ArchiveTitle.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:33`
- ChatRow: `Core/Models/ChatThreads.swift:9`
- CommentNotice: `Core/Comments/CommentNotice.swift:14`
- InboxNotice: `Core/Models/InboxNotices.swift:45`
- InboxNoticeRow.Message: `Core/Models/InboxNotices.swift:7`

### sources (2 types)

- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:14`
- PendingComment.NewSong: `Core/Comments/CommentWire.swift:219`

### startMs (4 types)

- CommentMarkerRow: `Core/Comments/CommentWire.swift:165`
- CommentRow: `Core/Comments/CommentWire.swift:82`
- PendingComment: `Core/Comments/CommentWire.swift:210`
- VitrineLyricLine: `Vitrine/VitrineFullscreenPlayer.swift:26`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:257`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### tap (4 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:48`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:93`
- Design.Control: `Core/Shared/Design.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:417`

### tries (2 types)

- PendingComment: `Core/Comments/CommentWire.swift:213`
- StallWatch: `Core/Playback/StallWatch.swift:16`

### verb (2 types)

- CommentNoticeText: `Core/Comments/CommentNotice.swift:40`
- InboxNotices: `Core/Models/InboxNotices.swift:111`

### versions (12 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:32`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryFiles.swift:39`
- LibraryFiles: `Backend/State/LibraryFiles.swift:32`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:236`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:112`

### view (5 types)

- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:116`
- BackroomAnchor: `Views/MCUIHost/BackroomAccessories.swift:156`
- BackroomLookup: `Views/MCUIHost/BackroomAccessories.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:72`
- WebViewHandle: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:5`

### viewedVersion (2 types)

- CommentVersionShelf: `Core/Comments/CommentVersions.swift:59`
- SongComments: `Views/NowPlaying/SongComments.swift:115`
