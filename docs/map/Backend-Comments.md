# Backend-Comments

Folder `Backroom/Backend/Comments`: 1 files, 1 types, 18 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Comments (12), Backend-Create (2), Backend-SavedData (1), Core-Models (1).

Its types are used from: Views-NowPlaying (1), Views-Social (1).

## Files

- `Backend/Comments/CommentsService.swift`: CommentsService

## Types

### CommentsService (class)

Declared: `Backend/Comments/CommentsService.swift:4`

Used by 2 files: `Views/NowPlaying/SongComments.swift` 1, `Views/Social/CommentNoticeRows.swift` 1

Uses: CommentMarkerRow, CommentMatch, CommentMatchMemory, CommentNotice, CommentOutbox, CommentRecording, CommentReplyRow, CommentRow, CommentSort, CommentSource, CreateService, CreateService.APIError, MediaItem, PendingComment, ResolvedSong, SavedFile

- `static let shared` (Backend/Comments/CommentsService.swift:5)
- `var isSignedIn: Bool` (Backend/Comments/CommentsService.swift:12)
- `func match(for item: MediaItem, lengthMs: Int?) async throws -> CommentMatch` (Backend/Comments/CommentsService.swift:14)
- `func link(_ item: MediaItem, to song: ResolvedSong) async` (Backend/Comments/CommentsService.swift:34)
- `func refuseMatches(for item: MediaItem)` (Backend/Comments/CommentsService.swift:45)
- `func song(madeBy comment: String, for item: MediaItem) async -> ResolvedSong?` (Backend/Comments/CommentsService.swift:50)
- `func recordings(song: String) async throws -> [CommentRecording]` (Backend/Comments/CommentsService.swift:58)
- `func notices() async throws -> [CommentNotice]` (Backend/Comments/CommentsService.swift:62)
- `func seen(_ notices: [Int]) async` (Backend/Comments/CommentsService.swift:66)
- `func page(song: String, sort: CommentSort, recording: String?, cursor: String?) async throws -> [CommentRow]` (Backend/Comments/CommentsService.swift:71)
- `func replies(of comment: String) async throws -> [CommentReplyRow]` (Backend/Comments/CommentsService.swift:78)
- `func markers(recording: String, fromMs: Int?, toMs: Int?) async throws -> [CommentMarkerRow]` (Backend/Comments/CommentsService.swift:82)
- `func post(_ comment: PendingComment) async -> String?` (Backend/Comments/CommentsService.swift:88)
- `func sendWaiting() async` (Backend/Comments/CommentsService.swift:93)
- `func like(_ comment: String, on: Bool) async throws` (Backend/Comments/CommentsService.swift:102)
- `func report(_ comment: String, reason: String) async throws` (Backend/Comments/CommentsService.swift:106)
- `func edit(_ comment: String, text: String, startMs: Int?, endMs: Int?) async throws` (Backend/Comments/CommentsService.swift:110)
- `func delete(_ comment: String) async throws` (Backend/Comments/CommentsService.swift:116)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### delete (5 types)

- CommentsService: `Backend/Comments/CommentsService.swift:116`
- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:299`

### isSignedIn (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:12`
- CreateService: `Backend/Create/CreateService.swift:176`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:29`

### link (13 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:6`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:151`
- Palette: `Views/Shared/Theme.swift:5`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongComments: `Views/NowPlaying/SongComments.swift:378`
- WikipediaText: `Core/Search/DescriptionSource.swift:7`

### markers (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:82`
- SongComments: `Views/NowPlaying/SongComments.swift:92`

### notices (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:62`
- InboxNoticeDay: `Core/Models/InboxNotices.swift:51`
- InboxNotices: `Core/Models/InboxNotices.swift:56`

### page (14 types)

- AlbumLookup: `Core/Library/AlbumLookup.swift:25`
- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- CommentsService: `Backend/Comments/CommentsService.swift:71`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:402`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:481`
- SocialPage: `Views/Social/SocialView.swift:84`
- SocialPageHost: `Views/Social/SocialView.swift:151`
- SocialRoute: `Views/Social/SocialView.swift:135`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:27`

### post (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:88`
- SongComments: `Views/NowPlaying/SongComments.swift:244`

### recordings (4 types)

- CommentsService: `Backend/Comments/CommentsService.swift:58`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongCopies: `Backend/Duplicates/SongCopies.swift:5`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:43`

### refuseMatches (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:45`
- SongComments: `Views/NowPlaying/SongComments.swift:393`

### replies (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:78`
- SongComment: `Views/NowPlaying/SongComments.swift:14`

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:106`
- CreateService: `Backend/Create/CreateService.swift:518`, `Backend/Create/CreateService.swift:522`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:316`

### seen (3 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:21`
- CommentsService: `Backend/Comments/CommentsService.swift:66`
- InboxNotice: `Core/Models/InboxNotices.swift:43`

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
