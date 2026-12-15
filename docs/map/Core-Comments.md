# Core-Comments

Folder `Backroom/Core/Comments`: 1 files, 18 types, 75 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1).

Its types are used from: Backend-Comments (8), Views-NowPlaying (7).

## Files

- `Core/Comments/CommentWire.swift`: CommentAge, CommentMarkerRow, CommentMarkerRow.CodingKeys, CommentNames, CommentOutbox, CommentReplyRow, CommentReplyRow.CodingKeys, CommentRow, CommentRow.CodingKeys, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, PendingComment, PendingComment.NewSong, ResolvedSong, ResolvedSong.CodingKeys

## Types

### CommentAge (enum)

Declared: `Core/Comments/CommentWire.swift:191`

Used by 1 files: `Views/NowPlaying/SongComments.swift` 2

Uses: CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static func hours(since stamp: String, now: Date) -> Double` (Core/Comments/CommentWire.swift:192)
- `static func date(_ stamp: String) -> Date?` (Core/Comments/CommentWire.swift:197)

### CommentMarkerRow (struct)

Declared: `Core/Comments/CommentWire.swift:167`

Used by 1 files: `Backend/Comments/CommentsService.swift` 1

Uses: CommentAge, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `let startMs: Int` (Core/Comments/CommentWire.swift:168)
- `let commentID: String` (Core/Comments/CommentWire.swift:169)
- `let body: String` (Core/Comments/CommentWire.swift:170)
- `let likeCount: Int` (Core/Comments/CommentWire.swift:171)
- `let inCluster: Int` (Core/Comments/CommentWire.swift:172)

### CommentMarkerRow.CodingKeys (enum)

Declared: `Core/Comments/CommentWire.swift:174`

Used by: not traced (another type has the same name).

Uses: CommentAge, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

Cases: body, startMs, commentID, likeCount, inCluster

### CommentNames (enum)

Declared: `Core/Comments/CommentWire.swift:183`

Used by: no other file.

Uses: CommentAge, CommentMarkerRow, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static func shown(handle: String?, displayName: String?) -> String` (Core/Comments/CommentWire.swift:184)

### CommentOutbox (struct)

Declared: `Core/Comments/CommentWire.swift:252`

Used by 1 files: `Backend/Comments/CommentsService.swift` 3

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static let maxTries` (Core/Comments/CommentWire.swift:253)
- `private(set) var pending: [PendingComment]` (Core/Comments/CommentWire.swift:254)
- `mutating func add(_ comment: PendingComment)` (Core/Comments/CommentWire.swift:256)
- `mutating func finish(_ clientKey: String, status: Int?) -> CommentSendOutcome` (Core/Comments/CommentWire.swift:261)
- `static func outcome(status: Int?) -> CommentSendOutcome` (Core/Comments/CommentWire.swift:277)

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

Declared: `Core/Comments/CommentWire.swift:246`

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

Used by 2 files: `Backend/Comments/CommentsService.swift` 1, `Views/NowPlaying/SongComments.swift` 1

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

Used by 1 files: `Views/NowPlaying/SongComments.swift` 4

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, MediaItem, PendingComment, PendingComment.NewSong, ResolvedSong

- `static func problem(startMs: Int?, endMs: Int?, recordingKnown: Bool, lengthMs: Int?) -> CommentTimeProblem?` (Core/Comments/CommentWire.swift:56)
- `static func milliseconds(_ seconds: TimeInterval?) -> Int?` (Core/Comments/CommentWire.swift:65)

### PendingComment (struct)

Declared: `Core/Comments/CommentWire.swift:207`

Used by 2 files: `Backend/Comments/CommentsService.swift` 2, `Views/NowPlaying/SongComments.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, ResolvedSong

- `let clientKey: String` (Core/Comments/CommentWire.swift:208)
- `let songID: String?` (Core/Comments/CommentWire.swift:209)
- `let recordingID: String?` (Core/Comments/CommentWire.swift:210)
- `let parentID: String?` (Core/Comments/CommentWire.swift:211)
- `let body: String` (Core/Comments/CommentWire.swift:212)
- `let startMs: Int?` (Core/Comments/CommentWire.swift:213)
- `let endMs: Int?` (Core/Comments/CommentWire.swift:214)
- `let newSong: NewSong?` (Core/Comments/CommentWire.swift:215)
- `var tries: Int` (Core/Comments/CommentWire.swift:216)
- `var rpcBody: [String: Any]` (Core/Comments/CommentWire.swift:225)

### PendingComment.NewSong (struct)

Declared: `Core/Comments/CommentWire.swift:218`

Used by: no other file.

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, ResolvedSong

- `let title: String` (Core/Comments/CommentWire.swift:219)
- `let artist: String` (Core/Comments/CommentWire.swift:220)
- `let lengthMs: Int?` (Core/Comments/CommentWire.swift:221)
- `let sources: [CommentSource]` (Core/Comments/CommentWire.swift:222)

### ResolvedSong (struct)

Declared: `Core/Comments/CommentWire.swift:140`

Used by 2 files: `Backend/Comments/CommentsService.swift` 4, `Views/NowPlaying/SongComments.swift` 1

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong

- `let songID: String` (Core/Comments/CommentWire.swift:141)
- `let recordingID: String?` (Core/Comments/CommentWire.swift:142)
- `let title: String` (Core/Comments/CommentWire.swift:143)
- `let artist: String` (Core/Comments/CommentWire.swift:144)
- `let label: String?` (Core/Comments/CommentWire.swift:145)
- `let lengthMs: Int?` (Core/Comments/CommentWire.swift:146)
- `let commentCount: Int` (Core/Comments/CommentWire.swift:147)
- `let sure: Bool` (Core/Comments/CommentWire.swift:148)
- `static func best(_ rows: [ResolvedSong], lengthMs: Int?) -> ResolvedSong?` (Core/Comments/CommentWire.swift:158)

### ResolvedSong.CodingKeys (enum)

Declared: `Core/Comments/CommentWire.swift:150`

Used by: not traced (another type has the same name).

Uses: CommentAge, CommentMarkerRow, CommentNames, CommentOutbox, CommentReplyRow, CommentRow, CommentSendOutcome, CommentSort, CommentSource, CommentTimeProblem, CommentTimeRule, MediaItem, PendingComment, PendingComment.NewSong

Cases: title, artist, label, sure, songID, recordingID, lengthMs, commentCount

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (7 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:61`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:28`
- CacheBook: `Backend/Support/WorkActivity.swift:228`
- CommentOutbox: `Core/Comments/CommentWire.swift:256`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`

### authorID (2 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:115`
- CommentRow: `Core/Comments/CommentWire.swift:77`

### best (2 types)

- ImportMatch: `Core/Import/LibraryImportFile.swift:311`
- ResolvedSong: `Core/Comments/CommentWire.swift:158`

### createdAt (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:124`
- CommentRow: `Core/Comments/CommentWire.swift:91`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:51`
- UserPlaylist: `Core/Library/UserPlaylist.swift:7`

### date (3 types)

- CommentAge: `Core/Comments/CommentWire.swift:197`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:7`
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
- PendingComment: `Core/Comments/CommentWire.swift:214`
- VitrineLyricLine: `Vitrine/VitrineFullscreenPlayer.swift:27`

### finish (10 types)

- BoundedIntake: `Core/Shared/BoundedIntake.swift:39`
- CleanRun: `Core/Clean/CleanRun.swift:135`
- CommentOutbox: `Core/Comments/CommentWire.swift:261`
- FrameDriver: `Views/Shared/SwipePager.swift:373`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:94`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:587`
- PageSlideDriver: `Views/Shared/SwipePager.swift:171`
- ScanQueue: `Backend/Library/ScanQueue.swift:14`
- SearchRepeat: `Core/Search/SearchRepeat.swift:22`
- TourController: `Views/Onboarding/Tour.swift:139`

### handle (4 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:116`
- CommentRow: `Core/Comments/CommentWire.swift:78`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:123`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:11`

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
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:67`

### json (2 types)

- CommentSource: `Core/Comments/CommentWire.swift:7`
- SavedFileFormat: `Backend/SavedData/SavedFile.swift:10`, `Backend/SavedData/SavedFile.swift:17`

### lengthMs (3 types)

- CleanMapRow: `Backend/Create/CreateService.swift:828`
- PendingComment.NewSong: `Core/Comments/CommentWire.swift:221`
- ResolvedSong: `Core/Comments/CommentWire.swift:146`

### likeCount (3 types)

- CommentMarkerRow: `Core/Comments/CommentWire.swift:171`
- CommentReplyRow: `Core/Comments/CommentWire.swift:120`
- CommentRow: `Core/Comments/CommentWire.swift:85`

### liked (3 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:121`
- CommentRow: `Core/Comments/CommentWire.swift:87`
- SongComments: `Views/NowPlaying/SongComments.swift:90`

### namespace (2 types)

- CommentSource: `Core/Comments/CommentWire.swift:4`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:25`

### of (15 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- PlayedSources: `Backend/Playback/PlayedSources.swift:17`
- ProfileColor: `Core/Models/ProfileColor.swift:8`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- TallCoverKey: `Core/NowPlaying/TallCoverKey.swift:4`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:29`, `Core/Downloads/AlbumDownloadSummary.swift:34`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:13`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:33`

### outcome (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:8`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:5`
- CommentOutbox: `Core/Comments/CommentWire.swift:277`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`

### parentID (3 types)

- PendingComment: `Core/Comments/CommentWire.swift:211`
- SongCommentReplyTarget: `Views/NowPlaying/SongComments.swift:64`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:389`

### pending (5 types)

- CommentOutbox: `Core/Comments/CommentWire.swift:254`
- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:190`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### recordingID (3 types)

- CommentRow: `Core/Comments/CommentWire.swift:81`
- PendingComment: `Core/Comments/CommentWire.swift:210`
- ResolvedSong: `Core/Comments/CommentWire.swift:142`

### replyCount (2 types)

- CommentRow: `Core/Comments/CommentWire.swift:86`
- SongComment: `Views/NowPlaying/SongComments.swift:17`

### shownName (2 types)

- CommentReplyRow: `Core/Comments/CommentWire.swift:136`
- CommentRow: `Core/Comments/CommentWire.swift:110`

### songID (4 types)

- BackroomLink: `Core/Create/BackroomLink.swift:31`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:40`
- PendingComment: `Core/Comments/CommentWire.swift:209`
- ResolvedSong: `Core/Comments/CommentWire.swift:141`

### sources (2 types)

- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:14`
- PendingComment.NewSong: `Core/Comments/CommentWire.swift:222`

### startMs (4 types)

- CommentMarkerRow: `Core/Comments/CommentWire.swift:168`
- CommentRow: `Core/Comments/CommentWire.swift:82`
- PendingComment: `Core/Comments/CommentWire.swift:213`
- VitrineLyricLine: `Vitrine/VitrineFullscreenPlayer.swift:26`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:254`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### tries (2 types)

- PendingComment: `Core/Comments/CommentWire.swift:216`
- StallWatch: `Core/Playback/StallWatch.swift:16`
