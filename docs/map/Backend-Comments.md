# Backend-Comments

Folder `Backroom/Backend/Comments`: 1 files, 1 types, 13 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Comments (8), Backend-Create (2), Backend-SavedData (1), Core-Models (1).

Its types are used from: Views-NowPlaying (1).

## Files

- `Backend/Comments/CommentsService.swift`: CommentsService

## Types

### CommentsService (class)

Declared: `Backend/Comments/CommentsService.swift:4`

Used by 1 files: `Views/NowPlaying/SongComments.swift` 1

Uses: CommentMarkerRow, CommentOutbox, CommentReplyRow, CommentRow, CommentSort, CommentSource, CreateService, CreateService.APIError, MediaItem, PendingComment, ResolvedSong, SavedFile

- `static let shared` (Backend/Comments/CommentsService.swift:5)
- `var isSignedIn: Bool` (Backend/Comments/CommentsService.swift:11)
- `func song(for item: MediaItem, lengthMs: Int?) async throws -> ResolvedSong?` (Backend/Comments/CommentsService.swift:13)
- `func page(song: String, sort: CommentSort, recording: String?, cursor: String?) async throws -> [CommentRow]` (Backend/Comments/CommentsService.swift:30)
- `func replies(of comment: String) async throws -> [CommentReplyRow]` (Backend/Comments/CommentsService.swift:37)
- `func markers(recording: String, fromMs: Int?, toMs: Int?) async throws -> [CommentMarkerRow]` (Backend/Comments/CommentsService.swift:41)
- `func post(_ comment: PendingComment) async -> String?` (Backend/Comments/CommentsService.swift:47)
- `func sendWaiting() async` (Backend/Comments/CommentsService.swift:52)
- `func like(_ comment: String, on: Bool) async throws` (Backend/Comments/CommentsService.swift:61)
- `func report(_ comment: String, reason: String) async throws` (Backend/Comments/CommentsService.swift:65)
- `func edit(_ comment: String, text: String, startMs: Int?, endMs: Int?) async throws` (Backend/Comments/CommentsService.swift:69)
- `func delete(_ comment: String) async throws` (Backend/Comments/CommentsService.swift:75)
- `func forget(_ item: MediaItem)` (Backend/Comments/CommentsService.swift:79)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### delete (5 types)

- CommentsService: `Backend/Comments/CommentsService.swift:75`
- KeychainStore: `Backend/Support/KeychainStore.swift:142`
- PlaylistBook: `Core/Library/PlaylistBook.swift:38`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:58`
- SongComments: `Views/NowPlaying/SongComments.swift:291`

### forget (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- CommentsService: `Backend/Comments/CommentsService.swift:79`
- Lantern: `Backend/Support/Lantern+Device.swift:157`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:176`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### isSignedIn (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:11`
- CreateService: `Backend/Create/CreateService.swift:165`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:23`

### page (14 types)

- AlbumLookup: `Core/Library/AlbumLookup.swift:25`
- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- CommentsService: `Backend/Comments/CommentsService.swift:30`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:402`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:481`
- SocialPage: `Views/Social/SocialView.swift:68`
- SocialPageHost: `Views/Social/SocialView.swift:135`
- SocialRoute: `Views/Social/SocialView.swift:119`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:23`

### post (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:47`
- SongComments: `Views/NowPlaying/SongComments.swift:237`

### replies (2 types)

- CommentsService: `Backend/Comments/CommentsService.swift:37`
- SongComment: `Views/NowPlaying/SongComments.swift:14`

### report (6 types)

- CommentsService: `Backend/Comments/CommentsService.swift:65`
- CreateService: `Backend/Create/CreateService.swift:484`
- PlainReason: `Core/Playback/PlainReason.swift:12`
- SavedFiles: `Backend/SavedData/SavedFile.swift:45`
- SocialReportStore: `Views/Social/SocialReportStore.swift:18`
- SongComments: `Views/NowPlaying/SongComments.swift:308`

### song (22 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentsService: `Backend/Comments/CommentsService.swift:13`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:312`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:189`
- SongLoading: `Backend/Playback/StartPlayback.swift:68`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- StartPlayback: `Backend/Playback/StartPlayback.swift:14`, `Backend/Playback/StartPlayback.swift:19`
