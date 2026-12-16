# Core-Models

Folder `Backroom/Core/Models`: 9 files, 39 types, 209 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Comments (2), Core-Shared (2).

Its types are used from: Views-Social (31), Backend-Playback (12), Views-NowPlaying (11), Core-Library (10), Backend-Create (9), Views-Album (9), Backend-Library (8), Backend-Search (8), Backend-State (8), Backend-Artwork (7), Views-Library (7), Views-Search (7), Backend-Lyrics (6), Views-History (5), Views-Artist (4), Views-MCUIHost (4), Backend-Clean (3), Backend-History (3), Backend-LastFM (3), Core-History (3), Debug (3), Views-Lyrics (3), Views-Settings (3), Views-Shared (3), App (2), Backend-Albums (2), Backend-AudioFiles (2), Backend-Downloads (2), Backend-Modules (2), Core-Comments (2), Core-Downloads (2), Core-Stats (2), Views-Trackers (2), Vitrine (2), Backend-Comments (1), Backend-Duplicates (1), Backend-Import (1), Backend-Models (1), Backend-Settings (1), Core-Artwork (1), Core-Create (1), Core-Import (1), Core-Lyrics (1), Core-Playback (1), Core-SongState (1), Core-Tracker (1), Views-Create (1), Views-QueueTab (1), Views-Stats (1).

## Files

- `Core/Models/ChatThreads.swift`: ChatLine, ChatLine.Kind, ChatOutgoing, ChatRow, ChatRow.CodingKeys, ChatSend, ChatSong, ChatSummary, ChatThreads
- `Core/Models/InboxGroups.swift`: InboxEvent, InboxEvent.Kind, InboxGroup, InboxGroups
- `Core/Models/InboxNotices.swift`: InboxNotice, InboxNotice.Kind, InboxNoticeDay, InboxNoticeRow, InboxNoticeRow.CodingKeys, InboxNoticeRow.Message, InboxNoticeRow.Message.CodingKeys, InboxNotices
- `Core/Models/ListeningShare.swift`: ListeningShare
- `Core/Models/MusicModels.swift`: DefaultFalse, KeyedDecodingContainer (extension), LyricLine, LyricWord, Lyrics, MediaItem, MediaItem (extension), ScrobbleItem, TrackSource
- `Core/Models/PlayShare.swift`: PlayShare, PlayShare.Row
- `Core/Models/ProfileColor.swift`: ProfileColor
- `Core/Models/SchoolSearch.swift`: SchoolPlace, SchoolSearch
- `Core/Models/SocialReport.swift`: SentKeys, SocialReport, SocialReport.Reason, SocialReportCall, SocialReports

## Types

### ChatLine (struct)

Declared: `Core/Models/ChatThreads.swift:23`

Used by 1 files: `Views/Social/SocialChats.swift` 1

Uses: ChatOutgoing, ChatRow, ChatSend, ChatSong, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

- `let id: Int` (Core/Models/ChatThreads.swift:26)
- `let fromMe: Bool` (Core/Models/ChatThreads.swift:27)
- `let kind: Kind` (Core/Models/ChatThreads.swift:28)
- `let text: String` (Core/Models/ChatThreads.swift:29)
- `let at: Date` (Core/Models/ChatThreads.swift:30)
- `let time: String` (Core/Models/ChatThreads.swift:31)
- `var day: String?` (Core/Models/ChatThreads.swift:32)
- `var songTitle: String?` (Core/Models/ChatThreads.swift:33)
- `var songArtist: String?` (Core/Models/ChatThreads.swift:34)
- `var songID: String?` (Core/Models/ChatThreads.swift:35)

### ChatLine.Kind (enum)

Declared: `Core/Models/ChatThreads.swift:24`

Used by: not traced (another type has the same name).

Uses: ChatOutgoing, ChatRow, ChatSend, ChatSong, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

Cases: text, song, reply, reaction

### ChatOutgoing (struct)

Declared: `Core/Models/ChatThreads.swift:51`

Used by 2 files: `Backend/Create/CreateService.swift` 1, `Views/Social/SocialChats.swift` 1

Uses: ChatLine, ChatRow, ChatSend, ChatSong, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

- `let fields: [String: String]` (Core/Models/ChatThreads.swift:52)

### ChatRow (struct)

Declared: `Core/Models/ChatThreads.swift:3`

Used by 1 files: `Backend/Create/CreateService.swift` 1

Uses: ChatLine, ChatOutgoing, ChatSend, ChatSong, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

- `let id: Int` (Core/Models/ChatThreads.swift:4)
- `let sender: String` (Core/Models/ChatThreads.swift:5)
- `let recipient: String` (Core/Models/ChatThreads.swift:6)
- `let body: String?` (Core/Models/ChatThreads.swift:7)
- `let reaction: String?` (Core/Models/ChatThreads.swift:8)
- `let songTitle: String?` (Core/Models/ChatThreads.swift:9)
- `let songArtist: String?` (Core/Models/ChatThreads.swift:10)
- `let songID: String?` (Core/Models/ChatThreads.swift:11)
- `let createdAt: String` (Core/Models/ChatThreads.swift:12)

### ChatRow.CodingKeys (enum)

Declared: `Core/Models/ChatThreads.swift:14`

Used by: not traced (another type has the same name).

Uses: ChatLine, ChatOutgoing, ChatSend, ChatSong, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

Cases: id, sender, recipient, body, reaction, songTitle, songArtist, songID, createdAt

### ChatSend (enum)

Declared: `Core/Models/ChatThreads.swift:150`

Used by 3 files: `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialInbox.swift` 2, `Views/Social/SongShareSheet.swift` 1

Uses: ChatLine, ChatOutgoing, ChatRow, ChatSong, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

- `static let bodyLimit` (Core/Models/ChatThreads.swift:151)
- `static let songLimit` (Core/Models/ChatThreads.swift:152)
- `static let keyLimit` (Core/Models/ChatThreads.swift:153)
- `static func message(to person: String, text: String, song: ChatSong? = nil, key: String) -> ChatOutgoing?` (Core/Models/ChatThreads.swift:155)
- `static func reaction(to person: String, stamp: String, song: ChatSong) -> ChatOutgoing?` (Core/Models/ChatThreads.swift:171)

### ChatSong (struct)

Declared: `Core/Models/ChatThreads.swift:45`

Used by 2 files: `Views/Social/SocialChats.swift` 2, `Views/Social/SocialInbox.swift` 2

Uses: ChatLine, ChatOutgoing, ChatRow, ChatSend, ChatSummary, ChatThreads, CommentAge, Hashing, InboxNotices

- `let title: String` (Core/Models/ChatThreads.swift:46)
- `let artist: String` (Core/Models/ChatThreads.swift:47)
- `let id: String?` (Core/Models/ChatThreads.swift:48)

### ChatSummary (struct)

Declared: `Core/Models/ChatThreads.swift:38`

Used by: no other file.

Uses: ChatLine, ChatOutgoing, ChatRow, ChatSend, ChatSong, ChatThreads, CommentAge, Hashing, InboxNotices

- `let person: String` (Core/Models/ChatThreads.swift:39)
- `let preview: String` (Core/Models/ChatThreads.swift:40)
- `let time: String` (Core/Models/ChatThreads.swift:41)
- `var id: String` (Core/Models/ChatThreads.swift:42)

### ChatThreads (enum)

Declared: `Core/Models/ChatThreads.swift:55`

Used by 1 files: `Views/Social/SocialChats.swift` 3

Uses: ChatLine, ChatOutgoing, ChatRow, ChatSend, ChatSong, ChatSummary, CommentAge, Hashing, InboxNotices

- `static let headerGap: TimeInterval` (Core/Models/ChatThreads.swift:56)
- `static func other(_ row: ChatRow, me: String) -> String` (Core/Models/ChatThreads.swift:58)
- `static func lines(_ rows: [ChatRow], me: String, with person: String, now: Date, calendar: Calendar) -> [ChatLine]` (Core/Models/ChatThreads.swift:62)
- `static func summaries(_ rows: [ChatRow], me: String, now: Date, calendar: Calendar) -> [ChatSummary]` (Core/Models/ChatThreads.swift:86)
- `static func people(_ rows: [ChatRow], me: String) -> [String]` (Core/Models/ChatThreads.swift:102)
- `static func clock(_ at: Date, calendar: Calendar) -> String` (Core/Models/ChatThreads.swift:135)
- `static func header(_ at: Date, now: Date, calendar: Calendar) -> String` (Core/Models/ChatThreads.swift:139)

### DefaultFalse (struct)

Declared: `Core/Models/MusicModels.swift:4`

Used by: no other file.

Uses: LyricLine, LyricWord, MediaItem, ScrobbleItem, TrackSource

- `var wrappedValue: Bool` (Core/Models/MusicModels.swift:5)
- `init(wrappedValue: Bool = false)` (Core/Models/MusicModels.swift:6)
- `init(from decoder: Decoder) throws` (Core/Models/MusicModels.swift:7)
- `func encode(to encoder: Encoder) throws` (Core/Models/MusicModels.swift:10)

### InboxEvent (struct)

Declared: `Core/Models/InboxGroups.swift:3`

Used by 1 files: `Views/Social/SocialInbox.swift` 1

Uses: InboxGroup, InboxGroups

- `let id: String` (Core/Models/InboxGroups.swift:8)
- `let kind: Kind` (Core/Models/InboxGroups.swift:9)
- `let subject: String` (Core/Models/InboxGroups.swift:10)
- `let person: String` (Core/Models/InboxGroups.swift:11)
- `let at: Date` (Core/Models/InboxGroups.swift:12)

### InboxEvent.Kind (enum)

Declared: `Core/Models/InboxGroups.swift:4`

Used by: not traced (another type has the same name).

Uses: InboxGroup, InboxGroups

Cases: reaction, reply, mention

### InboxGroup (struct)

Declared: `Core/Models/InboxGroups.swift:15`

Used by: no other file.

Uses: InboxEvent, InboxGroups

- `let kind: InboxEvent.Kind` (Core/Models/InboxGroups.swift:16)
- `let subject: String` (Core/Models/InboxGroups.swift:17)
- `let people: [String]` (Core/Models/InboxGroups.swift:18)
- `let events: [String]` (Core/Models/InboxGroups.swift:19)
- `let latest: Date` (Core/Models/InboxGroups.swift:20)
- `var id: String` (Core/Models/InboxGroups.swift:22)
- `var others: Int` (Core/Models/InboxGroups.swift:23)

### InboxGroups (enum)

Declared: `Core/Models/InboxGroups.swift:26`

Used by 3 files: `Core/Comments/CommentNotice.swift` 1, `Views/Social/CommentNoticeRows.swift` 1, `Views/Social/SocialInbox.swift` 2

Uses: InboxEvent, InboxGroup

- `static let alertAt` (Core/Models/InboxGroups.swift:27)
- `static func grouped(_ events: [InboxEvent]) -> [InboxGroup]` (Core/Models/InboxGroups.swift:29)
- `static func names(_ first: String, others: Int) -> String` (Core/Models/InboxGroups.swift:45)
- `static func alerts(before: Int, after: Int) -> Bool` (Core/Models/InboxGroups.swift:53)

### InboxNotice (struct)

Declared: `Core/Models/InboxNotices.swift:32`

Used by 2 files: `Backend/Create/CreateService.swift` 1, `Views/Social/InboxNoticeRows.swift` 2

Uses: CommentAge, InboxNoticeDay, InboxNoticeRow, InboxNoticeRow.Message, InboxNotices

- `let id: Int` (Core/Models/InboxNotices.swift:39)
- `let kind: Kind` (Core/Models/InboxNotices.swift:40)
- `let person: String` (Core/Models/InboxNotices.swift:41)
- `let at: Date` (Core/Models/InboxNotices.swift:42)
- `let seen: Bool` (Core/Models/InboxNotices.swift:43)
- `var stamp: String?` (Core/Models/InboxNotices.swift:44)
- `var songTitle: String?` (Core/Models/InboxNotices.swift:45)
- `var songArtist: String?` (Core/Models/InboxNotices.swift:46)

### InboxNotice.Kind (enum)

Declared: `Core/Models/InboxNotices.swift:33`

Used by: not traced (another type has the same name).

Uses: CommentAge, InboxNoticeDay, InboxNoticeRow, InboxNoticeRow.Message, InboxNotices

Cases: reaction, friendRequest, friendAccept

### InboxNoticeDay (struct)

Declared: `Core/Models/InboxNotices.swift:49`

Used by: no other file.

Uses: CommentAge, InboxNotice, InboxNoticeRow, InboxNoticeRow.Message, InboxNotices

- `let title: String` (Core/Models/InboxNotices.swift:50)
- `let notices: [InboxNotice]` (Core/Models/InboxNotices.swift:51)
- `var id: String` (Core/Models/InboxNotices.swift:52)

### InboxNoticeRow (struct)

Declared: `Core/Models/InboxNotices.swift:3`

Used by 1 files: `Backend/Create/CreateService.swift` 2

Uses: CommentAge, InboxNotice, InboxNoticeDay, InboxNotices

- `let id: Int` (Core/Models/InboxNotices.swift:17)
- `let kind: String` (Core/Models/InboxNotices.swift:18)
- `let createdAt: String` (Core/Models/InboxNotices.swift:19)
- `let seenAt: String?` (Core/Models/InboxNotices.swift:20)
- `let actorID: String?` (Core/Models/InboxNotices.swift:21)
- `let message: Message?` (Core/Models/InboxNotices.swift:22)

### InboxNoticeRow.CodingKeys (enum)

Declared: `Core/Models/InboxNotices.swift:24`

Used by: not traced (another type has the same name).

Uses: CommentAge, InboxNotice, InboxNoticeDay, InboxNoticeRow.Message, InboxNotices

Cases: id, kind, message, createdAt, seenAt, actorID

### InboxNoticeRow.Message (struct)

Declared: `Core/Models/InboxNotices.swift:4`

Used by: no other file.

Uses: CommentAge, InboxNotice, InboxNoticeDay, InboxNotices

- `let sender: String` (Core/Models/InboxNotices.swift:5)
- `let reaction: String?` (Core/Models/InboxNotices.swift:6)
- `let songTitle: String?` (Core/Models/InboxNotices.swift:7)
- `let songArtist: String?` (Core/Models/InboxNotices.swift:8)

### InboxNoticeRow.Message.CodingKeys (enum)

Declared: `Core/Models/InboxNotices.swift:10`

Used by: not traced (another type has the same name).

Uses: CommentAge, InboxNotice, InboxNoticeDay, InboxNotices

Cases: sender, reaction, songTitle, songArtist

### InboxNotices (enum)

Declared: `Core/Models/InboxNotices.swift:55`

Used by 3 files: `Backend/Create/CreateService.swift` 2, `Core/Models/ChatThreads.swift` 1, `Views/Social/InboxNoticeRows.swift` 6

Uses: CommentAge, InboxNotice, InboxNoticeDay, InboxNoticeRow, InboxNoticeRow.Message

- `static func notices(from rows: [InboxNoticeRow]) -> [InboxNotice]` (Core/Models/InboxNotices.swift:56)
- `static func unseen(_ notices: [InboxNotice]) -> [Int]` (Core/Models/InboxNotices.swift:75)
- `static func people(_ notices: [InboxNotice]) -> [String]` (Core/Models/InboxNotices.swift:79)
- `static func days(_ notices: [InboxNotice], now: Date, calendar: Calendar) -> [InboxNoticeDay]` (Core/Models/InboxNotices.swift:84)
- `static func age(_ at: Date, now: Date, calendar: Calendar) -> String` (Core/Models/InboxNotices.swift:99)
- `static func verb(_ kind: InboxNotice.Kind) -> String` (Core/Models/InboxNotices.swift:111)

### ListeningShare (enum)

Declared: `Core/Models/ListeningShare.swift:3`

Used by 2 files: `Views/Social/SocialProfile.swift` 3, `Views/Social/SocialSettings.swift` 2

- `static let key` (Core/Models/ListeningShare.swift:4)
- `static let onByDefault` (Core/Models/ListeningShare.swift:5)
- `static func sends(sharing: Bool, ghost: Bool, signedIn: Bool, title: String, artist: String) -> Bool` (Core/Models/ListeningShare.swift:7)

### LyricLine (struct)

Declared: `Core/Models/MusicModels.swift:161`

Used by 8 files: `Backend/Artwork/BakeSelfTest.swift` 1, `Backend/Artwork/LyricClipRenderer.swift` 4, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Lyrics/TTMLParser.swift` 2, `Core/Lyrics/LRCParser.swift` 3, `Views/Lyrics/LyricsPane.swift` 4, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: DefaultFalse, LyricWord, MediaItem, ScrobbleItem, TrackSource

- `let id` (Core/Models/MusicModels.swift:163)
- `let time: TimeInterval?` (Core/Models/MusicModels.swift:164)
- `let text: String` (Core/Models/MusicModels.swift:165)
- `var words: [LyricWord]` (Core/Models/MusicModels.swift:166)
- `var meaning: String?` (Core/Models/MusicModels.swift:167)
- `var translation: String?` (Core/Models/MusicModels.swift:168)

### LyricWord (struct)

Declared: `Core/Models/MusicModels.swift:153`

Used by 1 files: `Backend/Lyrics/TTMLParser.swift` 1

Uses: DefaultFalse, LyricLine, MediaItem, ScrobbleItem, TrackSource

- `let id` (Core/Models/MusicModels.swift:155)
- `let start: TimeInterval` (Core/Models/MusicModels.swift:156)
- `let end: TimeInterval` (Core/Models/MusicModels.swift:157)
- `let text: String` (Core/Models/MusicModels.swift:158)

### Lyrics (struct)

Declared: `Core/Models/MusicModels.swift:171`

Used by: not traced (another type has the same name).

Uses: DefaultFalse, LyricLine, LyricWord, MediaItem, ScrobbleItem, TrackSource

- `var lines: [LyricLine]` (Core/Models/MusicModels.swift:172)
- `var isSynced: Bool` (Core/Models/MusicModels.swift:173)
- `var isWordSynced: Bool` (Core/Models/MusicModels.swift:174)
- `var source: String` (Core/Models/MusicModels.swift:175)
- `var altSources: [String]` (Core/Models/MusicModels.swift:176)
- `var offered: Bool?` (Core/Models/MusicModels.swift:177)

### MediaItem (struct)

Declared: `Core/Models/MusicModels.swift:22`; extended: `Backend/Library/DatabaseStore.swift:600`, `Backend/Library/MediaLibrary.swift:63`, `Backend/Models/SourceState.swift:16`, `Backend/Search/SearchProvider.swift:256`, `Core/Models/MusicModels.swift:84`, `Core/Models/MusicModels.swift:113`, `Core/Models/MusicModels.swift:189`, `Core/Support/TagText.swift:19`

Used by 159 files: `App/BackroomApp.swift` 2, `App/ContentView.swift` 2, `Backend/Albums/AlbumQuality.swift` 8, `Backend/Albums/AlbumVersions.swift` 8, `Backend/Artwork/AnimatedArtworkService.swift` 11, `Backend/Artwork/ArtworkStore.swift` 3, `Backend/Artwork/Covers.swift` 11, `Backend/Artwork/LyricVideoStore.swift` 9, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Backend/AudioFiles/AudioSpecs.swift` 4, `Backend/AudioFiles/SilenceTrimmer.swift` 1, `Backend/Clean/CleanJobs.swift` 5, `Backend/Clean/CleanPipeline.swift` 5, `Backend/Comments/CommentsService.swift` 4, `Backend/Create/CreateService.swift` 5, `Backend/Create/SocialSongFinder.swift` 5, `Backend/Downloads/AutoLibraryDownloader.swift` 6, `Backend/Downloads/Downloads.swift` 15, `Backend/Duplicates/DuplicateLibrary.swift` 3, `Backend/History/HistoryStore.swift` 6, `Backend/History/SessionRecorder.swift` 5, `Backend/History/StatsDaily.swift` 1, `Backend/Import/LibraryImporter.swift` 2, `Backend/LastFM/ScrobbleService.swift` 1, `Backend/Library/FavoritesStore.swift` 16, `Backend/Library/LibraryAlbumIndex.swift` 1, `Backend/Library/LibraryScanner.swift` 41, `Backend/Library/LocalSearchIndex.swift` 7, `Backend/Library/OfflineDownloadManager.swift` 30, `Backend/Library/PlayHistoryStore.swift` 7, `Backend/Library/PlaylistStore.swift` 3, `Backend/Library/TrackOrder.swift` 4, `Backend/Lyrics/LyricFileRead.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 4, `Backend/Lyrics/LyricsService.swift` 21, `Backend/Models/Models.swift` 1, `Backend/Modules/ModuleRegistry.swift` 4, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Playback/MusicBackend.swift` 3, `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 1, `Backend/Playback/PlaybackCoordinator+Engine.swift` 3, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 9, `Backend/Playback/PlaybackCoordinator+Preload.swift` 7, `Backend/Playback/PlaybackCoordinator+QueueEdits.swift` 6, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift` 8, `Backend/Playback/PlaybackCoordinator+Session.swift` 2, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 7, `Backend/Playback/PlaybackCoordinator.swift` 15, `Backend/Playback/PlaybackSessionStore.swift` 9, `Backend/Playback/StartPlayback.swift` 10, `Backend/Search/AlbumFactsStore.swift` 10, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleStoreLookup.swift` 5, `Backend/Search/ArtistAlbumIndex.swift` 1, `Backend/Search/CatalogMerge.swift` 12, `Backend/Search/CatalogProviders.swift` 8, `Backend/Search/PlaybackResolver.swift` 25, `Backend/Search/SearchService.swift` 44, `Backend/Settings/ModSettings.swift` 2, `Backend/State/LibraryArtistIndex.swift` 6, `Backend/State/LibraryChange.swift` 8, `Backend/State/LibraryFiles.swift` 5, `Backend/State/LibraryState.swift` 49, `Backend/State/LibraryStateAlbums.swift` 1, `Backend/State/LibraryStateFiles.swift` 1, `Backend/State/LibraryStateLists.swift` 4, `Backend/State/LibraryStateShown.swift` 3, `Core/Artwork/SongCover.swift` 7, `Core/Comments/CommentWire.swift` 1, `Core/Create/SocialSongFind.swift` 20, `Core/Downloads/AlbumDownloadSummary.swift` 1, `Core/Downloads/DownloadPlan.swift` 4, `Core/History/MapDays.swift` 3, `Core/History/PlayArt.swift` 5, `Core/History/PlaylistHistoryModel.swift` 2, `Core/Import/ImportPlaylist.swift` 3, `Core/Library/ArchivePick.swift` 2, `Core/Library/FavoriteMove.swift` 2, `Core/Library/FileTags.swift` 6, `Core/Library/LibraryArchive.swift` 1, `Core/Library/LibraryHit.swift` 1, `Core/Library/LibraryLists.swift` 5, `Core/Library/PlayHistoryList.swift` 1, `Core/Library/PlaylistBook.swift` 6, `Core/Library/ScanProgressList.swift` 6, `Core/Library/UserPlaylist.swift` 6, `Core/Playback/PlaybackRules.swift` 13, `Core/SongState/SongState.swift` 6, `Core/Stats/PlayStats.swift` 1, `Core/Stats/WeeklyRecapData.swift` 1, `Core/Tracker/TrackerTakes.swift` 9, `Debug/CornersView.swift` 2, `Debug/LaunchHooks.swift` 2, `Debug/LibraryWriteProbes.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumActionRow.swift` 2, `Views/Album/AlbumDetailView.swift` 2, `Views/Album/AlbumPresentation.swift` 9, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/LocalAlbumView.swift` 12, `Views/Album/OnlineAlbumView.swift` 7, `Views/Album/SongVideoSwitch.swift` 2, `Views/Album/TagEditorPopoverView.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 4, `Views/Artist/LocalArtistSections.swift` 4, `Views/Artist/OnlineArtistView+TopSongs.swift` 2, `Views/Artist/OnlineArtistView.swift` 3, `Views/Create/CreateView.swift` 2, `Views/History/HistoryPieces.swift` 1, `Views/History/HistorySongSection.swift` 1, `Views/History/LibraryChangesView.swift` 4, `Views/History/PlaylistHistoryView.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryHome.swift` 6, `Views/Library/LibraryListsView.swift` 2, `Views/Library/LibraryPins.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 3, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 11, `Views/Library/SongListPage.swift` 5, `Views/Lyrics/AttachLyricsSheet.swift` 2, `Views/Lyrics/LyricsPane.swift` 5, `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/MCUIHost/BackroomController.swift` 1, `Views/MCUIHost/MCUIFeed.swift` 1, `Views/MCUIHost/MCUIFrame.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NowPlayingView+Panes.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 4, `Views/NowPlaying/PlaybackMenuContent.swift` 6, `Views/NowPlaying/PopupBar.swift` 2, `Views/NowPlaying/QueueListView.swift` 6, `Views/NowPlaying/SongComments.swift` 3, `Views/NowPlaying/SongCommentsViews.swift` 1, `Views/NowPlaying/TrackDestination.swift` 7, `Views/NowPlaying/TrackInfoPopoverView.swift` 5, `Views/NowPlaying/UpNextList.swift` 6, `Views/QueueTab/QueueFileRows.swift` 2, `Views/Search/SearchGenres.swift` 2, `Views/Search/SearchView+FeatureRow.swift` 1, `Views/Search/SearchView+Library.swift` 1, `Views/Search/SearchView+Lyrics.swift` 2, `Views/Search/SearchView+Playback.swift` 8, `Views/Search/SearchView+ResultsList.swift` 1, `Views/Search/SearchView+Rows.swift` 2, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/DirectoryListingView.swift` 2, `Views/Settings/TrimManagerView.swift` 12, `Views/Shared/NativeDotsMenu.swift` 1, `Views/Shared/ShareKit.swift` 4, `Views/Shared/SongMenu.swift` 5, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialChats.swift` 5, `Views/Social/SocialSample.swift` 2, `Views/Social/SongShareSheet.swift` 4, `Views/Stats/RadioView.swift` 5, `Views/Trackers/ArtistCatalogView.swift` 5, `Views/Trackers/TrackerSongs.swift` 4, `Vitrine/VitrineNowPlayingAdapter.swift` 3

Uses: Activity, AddressCheck, AlbumDownloads, AlbumEditionKey, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumTrackList, AlbumVersions, AppDataFile, AppDataRegistry, ArtistCredits, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, DatabaseStore, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DefaultFalse, DownloadNames, DownloadedVideos, FileTags, FirstScan, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryLists, LibraryScanner, LibraryState, LocalAlbum, Locked, LyricLine, LyricWord, MediaLibrary, MediaLibrary.DuplicateCandidates, ModuleRank, ModuleRegistry, Notice, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SameRecording, SameRecordings, SavedFile, SavedFileFormat, ScanDiff, ScanProgressList, ScanQueue, ScrobbleItem, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SongKey, SourceState, TagOverrideMatch, TagText, TouchLog, TrackNumberPrefix, TrackOrder, TrackSource, VersionDuplicates, Work

- `var listsAsMusicVideo: Bool` (Backend/Library/DatabaseStore.swift:601)
- `var libraryArtist: String` (Backend/Library/MediaLibrary.swift:64)
- `func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState` (Backend/Models/SourceState.swift:17)
- `static func catalog( provider: SearchProviderID, trackID: String, title: String, artist: String, album: String?, albumArtist: String? = nil, duration: TimeInterval?, artworkURL: URL?, streamURL: URL, genre: String? = nil, year: Int? = nil ) -> MediaItem` (Backend/Search/SearchProvider.swift:257)
- `var appleStoreID: String?` (Backend/Search/SearchProvider.swift:292)
- `var audioQuality: AudioQuality` (Backend/Search/SearchProvider.swift:298)
- `var sourceIdentity: String` (Backend/Search/SearchProvider.swift:309)
- `static func moduleLabel(_ moduleID: String, names: [String: String]) -> String` (Backend/Search/SearchProvider.swift:318)
- `var sourceLabel: String` (Backend/Search/SearchProvider.swift:326)
- `var metadataPriority: Int` (Backend/Search/SearchProvider.swift:340)
- `var primaryArtistName: String` (Backend/Search/SearchProvider.swift:351)
- `var id: String` (Core/Models/MusicModels.swift:23)
- `var title: String` (Core/Models/MusicModels.swift:24)
- `var artistName: String` (Core/Models/MusicModels.swift:25)
- `var albumTitle: String?` (Core/Models/MusicModels.swift:26)
- `var albumArtistName: String?` (Core/Models/MusicModels.swift:27)
- `var duration: TimeInterval?` (Core/Models/MusicModels.swift:28)
- `var artworkURL: URL?` (Core/Models/MusicModels.swift:29)
- `var source: TrackSource` (Core/Models/MusicModels.swift:30)
- `var discNumber: Int?` (Core/Models/MusicModels.swift:31)
- `var trackNumber: Int?` (Core/Models/MusicModels.swift:32)
- `var genre: String?` (Core/Models/MusicModels.swift:33)
- `var year: Int?` (Core/Models/MusicModels.swift:34)
- `var dateAdded: Date?` (Core/Models/MusicModels.swift:35)
- `var isExplicit: Bool` (Core/Models/MusicModels.swift:36)
- `var isrc: String?` (Core/Models/MusicModels.swift:37)
- `var isMusicVideo: Bool` (Core/Models/MusicModels.swift:39)
- `static func isTrackerProvider(_ provider: String) -> Bool` (Core/Models/MusicModels.swift:85)
- `var isTrackerStream: Bool` (Core/Models/MusicModels.swift:92)
- `static func trackerID(sheet: String, trackID: String) -> String` (Core/Models/MusicModels.swift:97)
- `var trackerSheetID: String?` (Core/Models/MusicModels.swift:99)
- `var trackerEraName: String?` (Core/Models/MusicModels.swift:107)
- `static let unknownArtist` (Core/Models/MusicModels.swift:114)
- `static let unknownAlbum` (Core/Models/MusicModels.swift:115)
- `static let unknownTitle` (Core/Models/MusicModels.swift:117)
- `static func nonBlank(_ raw: String?) -> String?` (Core/Models/MusicModels.swift:119)
- `static func artistOrUnknown(_ raw: String?) -> String` (Core/Models/MusicModels.swift:124)
- `static func coalesce(_ values: String?...) -> String?` (Core/Models/MusicModels.swift:126)
- `var displayTitle: String` (Core/Models/MusicModels.swift:133)
- `var displayArtist: String` (Core/Models/MusicModels.swift:134)
- `var localFileURL: URL?` (Core/Models/MusicModels.swift:136)
- `var displayAlbum: String` (Core/Models/MusicModels.swift:137)
- `var displayAlbumArtist: String` (Core/Models/MusicModels.swift:138)
- `var coverArtist: String` (Core/Models/MusicModels.swift:139)
- `var coverDisc: Int` (Core/Models/MusicModels.swift:141)
- `static func discNumber(_ raw: Int?) -> Int?` (Core/Models/MusicModels.swift:143)
- `var remoteIDs: [String]` (Core/Models/MusicModels.swift:147)
- `func withArtwork(_ url: URL?) -> MediaItem` (Core/Models/MusicModels.swift:190)
- `func withCappedTags() -> MediaItem` (Core/Support/TagText.swift:20)

### PlayShare (enum)

Declared: `Core/Models/PlayShare.swift:3`

Used by 2 files: `Backend/Create/CreateService.swift` 1, `Views/Social/SocialProfile.swift` 1

- `static let longestText` (Core/Models/PlayShare.swift:12)
- `static let longestSeconds` (Core/Models/PlayShare.swift:13)
- `static func row(sharing: Bool, ghost: Bool, signedIn: Bool, title: String, artist: String, secondsListened: TimeInterval?, counted: Bool?, playedAt: Date, calendar: Calendar) -> Row?` (Core/Models/PlayShare.swift:15)

### PlayShare.Row (struct)

Declared: `Core/Models/PlayShare.swift:4`

Used by: not traced (another type has the same name).

- `let title: String` (Core/Models/PlayShare.swift:5)
- `let artist: String` (Core/Models/PlayShare.swift:6)
- `let seconds: Int` (Core/Models/PlayShare.swift:7)
- `let playedAt: Date` (Core/Models/PlayShare.swift:8)
- `let localHour: Int` (Core/Models/PlayShare.swift:9)

### ProfileColor (enum)

Declared: `Core/Models/ProfileColor.swift:3`; extended: `Views/Social/SocialSample.swift:9`

Used by 5 files: `Views/Social/InboxNoticeRows.swift` 1, `Views/Social/SocialChats.swift` 1, `Views/Social/SocialProfile.swift` 1, `Views/Social/SocialView.swift` 1, `Views/Social/SongShareSheet.swift` 1

Uses: AvatarImage, ImportedSong, InitialPicture, MediaItem, PictureFit, SocialAvatar, SocialChartSong, SocialChatSummary, SocialCover, SocialFriends, SocialFriends.Person, SocialListener, SocialNote, SocialPerson, SocialPlay, SocialProfile, SocialReaction, SocialReactionDay, SocialRecap, SocialRecapArtist, SocialRecapTrack, SocialReference, SocialSample, SocialSchoolArtist, SocialSign, SocialSong, SocialSongFinder, SocialStamp, SocialStampView, StartPlayback, TrailingSwipeMarker.View, WeeklyRecapCard

Cases: red, orange, yellow, green, mint, teal, cyan, blue, indigo, purple, pink, gray

- `static let picks: [ProfileColor]` (Core/Models/ProfileColor.swift:6)
- `static func of(_ key: String) -> ProfileColor` (Core/Models/ProfileColor.swift:8)
- `var color: Color` (Views/Social/SocialSample.swift:10)

### SchoolPlace (struct)

Declared: `Core/Models/SchoolSearch.swift:3`

Used by 1 files: `Views/Social/SocialSchoolSearch.swift` 2

Uses: SchoolSearch

- `let name: String` (Core/Models/SchoolSearch.swift:4)
- `let place: String` (Core/Models/SchoolSearch.swift:5)
- `var shown: String` (Core/Models/SchoolSearch.swift:7)

### SchoolSearch (enum)

Declared: `Core/Models/SchoolSearch.swift:10`

Used by 1 files: `Views/Social/SocialSchoolSearch.swift` 2

Uses: SchoolPlace

- `static let fewestLetters` (Core/Models/SchoolSearch.swift:11)
- `static let most` (Core/Models/SchoolSearch.swift:12)
- `static func query(_ text: String) -> String?` (Core/Models/SchoolSearch.swift:14)
- `static func place(city: String?, region: String?) -> String` (Core/Models/SchoolSearch.swift:19)
- `static func rows(_ found: [SchoolPlace], for text: String) -> [SchoolPlace]` (Core/Models/SchoolSearch.swift:23)

### ScrobbleItem (struct)

Declared: `Core/Models/MusicModels.swift:180`

Used by 2 files: `Backend/LastFM/LastFMClient.swift` 3, `Backend/LastFM/ScrobbleService.swift` 4

Uses: DefaultFalse, LyricLine, LyricWord, MediaItem, TrackSource

- `let artist: String` (Core/Models/MusicModels.swift:181)
- `let track: String` (Core/Models/MusicModels.swift:182)
- `let album: String?` (Core/Models/MusicModels.swift:183)
- `let albumArtist: String?` (Core/Models/MusicModels.swift:184)
- `let timestamp: Date` (Core/Models/MusicModels.swift:185)
- `let duration: TimeInterval?` (Core/Models/MusicModels.swift:186)

### SentKeys (struct)

Declared: `Core/Models/SocialReport.swift:88`

Used by 1 files: `Views/Social/SongShareSheet.swift` 1

Uses: Hashing, SocialReport, SocialReport.Reason, SocialReportCall, SocialReports

- `private(set) var keys: Set<String>` (Core/Models/SocialReport.swift:89)
- `mutating func first(_ key: String) -> Bool` (Core/Models/SocialReport.swift:91)

### SocialReport (struct)

Declared: `Core/Models/SocialReport.swift:3`

Used by 1 files: `Views/Social/SocialReportStore.swift` 7

Uses: Hashing, SentKeys, SocialReportCall, SocialReports

- `let id: String` (Core/Models/SocialReport.swift:17)
- `let person: String` (Core/Models/SocialReport.swift:18)
- `let subject: String` (Core/Models/SocialReport.swift:19)
- `let reason: Reason` (Core/Models/SocialReport.swift:20)
- `let at: Date` (Core/Models/SocialReport.swift:21)
- `var sent` (Core/Models/SocialReport.swift:22)
- `var title: String?` (Core/Models/SocialReport.swift:23)
- `var artist: String?` (Core/Models/SocialReport.swift:24)
- `init(person: String, subject: String, reason: Reason, at: Date, title: String? = nil, artist: String? = nil)` (Core/Models/SocialReport.swift:26)

### SocialReport.Reason (enum)

Declared: `Core/Models/SocialReport.swift:4`

Used by 1 files: `Views/Social/SocialReportStore.swift` 4

Uses: Hashing, SentKeys, SocialReportCall, SocialReports

Cases: spam, harassment, inappropriate, other

- `var title: String` (Core/Models/SocialReport.swift:7)

### SocialReportCall (struct)

Declared: `Core/Models/SocialReport.swift:37`

Used by 1 files: `Backend/Create/CreateService.swift` 1

Uses: Hashing, SentKeys, SocialReport, SocialReport.Reason, SocialReports

- `let key: String` (Core/Models/SocialReport.swift:38)
- `let person: String` (Core/Models/SocialReport.swift:39)
- `let reason: String` (Core/Models/SocialReport.swift:40)
- `let title: String?` (Core/Models/SocialReport.swift:41)
- `let artist: String?` (Core/Models/SocialReport.swift:42)

### SocialReports (enum)

Declared: `Core/Models/SocialReport.swift:45`

Used by 1 files: `Views/Social/SocialReportStore.swift` 5

Uses: Hashing, SentKeys, SocialReport, SocialReport.Reason, SocialReportCall

- `static func key(person: String, subject: String) -> String` (Core/Models/SocialReport.swift:46)
- `static func adding(_ report: SocialReport, to list: [SocialReport]) -> [SocialReport]` (Core/Models/SocialReport.swift:50)
- `static func hides(person: String, in list: [SocialReport]) -> Bool` (Core/Models/SocialReport.swift:54)
- `static let songTextLimit` (Core/Models/SocialReport.swift:58)
- `static func call(for report: SocialReport) -> SocialReportCall?` (Core/Models/SocialReport.swift:60)
- `static func unsent(_ list: [SocialReport]) -> [SocialReport]` (Core/Models/SocialReport.swift:75)
- `static func marking(sent ids: Set<String>, in list: [SocialReport]) -> [SocialReport]` (Core/Models/SocialReport.swift:79)

### TrackSource (enum)

Declared: `Core/Models/MusicModels.swift:45`

Used by: no other file.

Uses: DefaultFalse, LyricLine, LyricWord, MediaItem, ScrobbleItem

Cases: localFile, moduleTrack, catalogTrack, createTrack

- `var isLocalFile: Bool` (Core/Models/MusicModels.swift:51)
- `var localFileURL: URL?` (Core/Models/MusicModels.swift:56)
- `var isModuleTrack: Bool` (Core/Models/MusicModels.swift:61)
- `var isCatalogTrack: Bool` (Core/Models/MusicModels.swift:66)
- `var isStream: Bool` (Core/Models/MusicModels.swift:71)
- `var isCreateTrack: Bool` (Core/Models/MusicModels.swift:78)

## Extensions here of types from elsewhere

### KeyedDecodingContainer (a system type)

Extended in: `Core/Models/MusicModels.swift:16`

- `func decode(_ type: DefaultFalse.Type, forKey key: Key) throws -> DefaultFalse` (Core/Models/MusicModels.swift:17)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### adding (3 types)

- NetworkLedger: `Core/History/NetworkLedger.swift:31`
- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:33`
- SocialReports: `Core/Models/SocialReport.swift:50`

### albumArtist (3 types)

- ScrobbleItem: `Core/Models/MusicModels.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:52`
- SongShown: `Core/SongState/SongState.swift:35`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### artistName (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:70`
- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:6`
- ArtistStats: `Core/Stats/PlayStats.swift:54`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:753`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:59`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### at (21 types)

- ChatLine: `Core/Models/ChatThreads.swift:30`
- HistoryStore.UndoOffer: `Backend/History/HistoryStore.swift:16`
- InboxEvent: `Core/Models/InboxGroups.swift:12`
- InboxNotice: `Core/Models/InboxNotices.swift:42`
- ItemDelta.Insert: `Core/History/HistoryModels.swift:14`
- Lantern.Mark: `Backend/Support/Lantern.swift:53`
- LibraryOperation: `Core/History/HistoryModels.swift:94`
- LoadingRing.Light: `Core/Shared/LoadingRing.swift:16`
- NamedSnapshot: `Core/History/HistoryModels.swift:109`
- NetworkVisit: `Core/History/NetworkLedger.swift:8`
- PagerArrows: `Core/Album/AlbumShelf.swift:26`
- PlaybackCoordinator.Preloaded: `Backend/Playback/PlaybackCoordinator.swift:80`
- RevisionHeader: `Core/History/HistoryModels.swift:65`
- SessionPlace: `Core/History/ListeningSession.swift:25`
- SessionPlay: `Core/History/ListeningSession.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:21`
- SpeedTick: `Views/History/HistoryMapPieces.swift:288`
- SpeedingMark: `Core/History/Speeding.swift:4`
- TrailFix: `Core/History/TrailFilter.swift:15`
- TrailPoint: `Core/History/TrailFilter.swift:6`
- UndoLink: `Core/History/HistoryModels.swift:122`

### call (2 types)

- Debounce: `Core/Work/Debounce.swift:17`
- SocialReports: `Core/Models/SocialReport.swift:60`

### clock (11 types)

- ChatThreads: `Core/Models/ChatThreads.swift:135`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:33`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:29`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:144`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:477`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:241`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### createdAt (7 types)

- ChatRow: `Core/Models/ChatThreads.swift:12`
- CommentNotice: `Core/Comments/CommentNotice.swift:20`
- CommentReplyRow: `Core/Comments/CommentWire.swift:124`
- CommentRow: `Core/Comments/CommentWire.swift:91`
- DatabaseStore.MergeRecord: `Backend/Library/DatabaseStore.swift:51`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:19`
- UserPlaylist: `Core/Library/UserPlaylist.swift:7`

### day (5 types)

- ChatLine: `Core/Models/ChatThreads.swift:32`
- HistoryText: `Core/History/HistoryText.swift:4`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:27`
- SessionCalendar: `Core/History/ListeningSession.swift:248`
- SocialMessage: `Views/Social/SocialChatPage.swift:9`

### days (7 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:5`
- InboxNotices: `Core/Models/InboxNotices.swift:84`
- MapDays: `Core/History/MapDays.swift:34`
- PlayStats: `Core/Stats/PlayStats.swift:115`
- SocialRecap: `Views/Social/SocialSample.swift:93`
- StatsDaily: `Backend/History/StatsDaily.swift:22`
- StatsGraphView: `Views/Stats/StatsGraph.swift:8`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### displayArtist (2 types)

- MediaItem: `Core/Models/MusicModels.swift:134`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:31`

### displayTitle (2 types)

- MediaItem: `Core/Models/MusicModels.swift:133`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:28`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:145`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### fields (5 types)

- AccountFlow: `Core/Create/AccountForm.swift:31`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:59`
- ChatOutgoing: `Core/Models/ChatThreads.swift:52`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### first (2 types)

- SentKeys: `Core/Models/SocialReport.swift:91`
- SizePick: `Core/Artwork/SizePick.swift:11`

### fromMe (2 types)

- ChatLine: `Core/Models/ChatThreads.swift:27`
- SocialMessage: `Views/Social/SocialChatPage.swift:6`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:46`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- FileTags: `Core/Library/FileTags.swift:10`
- MediaItem: `Core/Models/MusicModels.swift:33`

### grouped (3 types)

- InboxGroups: `Core/Models/InboxGroups.swift:29`
- LibraryChangesView.ChangeDay: `Views/History/LibraryChangesView.swift:30`
- SocialInbox: `Views/Social/SocialInbox.swift:33`

### header (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Header.swift:81`
- AlbumSection: `Backend/Models/Models.swift:133`
- ChatThreads: `Core/Models/ChatThreads.swift:139`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:18`
- PlaySession: `Core/History/PlaySessions.swift:5`

### headerGap (2 types)

- ChatThreads: `Core/Models/ChatThreads.swift:56`
- Design.Unlock: `Core/Shared/Design.swift:460`

### hides (2 types)

- SocialReportStore: `Views/Social/SocialReportStore.swift:15`
- SocialReports: `Core/Models/SocialReport.swift:54`

### isExplicit (8 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:95`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:63`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:9`
- Song: `Backend/Models/Models.swift:46`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

### isMusicVideo (2 types)

- MediaItem: `Core/Models/MusicModels.swift:39`
- Song: `Backend/Models/Models.swift:54`

### isStream (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:8`
- TrackSource: `Core/Models/MusicModels.swift:71`

### keys (7 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:11`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:23`
- ArtistCredit: `Core/Search/ArtistCredit.swift:5`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:5`
- FileDefaults: `Backend/Settings/FileDefaults.swift:61`
- LRUCache: `Core/Shared/LRUCache.swift:25`
- SentKeys: `Core/Models/SocialReport.swift:89`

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

### latest (5 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:376`
- InboxGroup: `Core/Models/InboxGroups.swift:20`
- NewestAnswer: `Core/Work/Newest.swift:12`
- NewestAnswerByKey: `Core/Work/Newest.swift:37`
- SongCover: `Core/Artwork/SongCover.swift:82`

### lines (9 types)

- ChatThreads: `Core/Models/ChatThreads.swift:62`
- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- ModuleReview: `Core/Modules/ModuleReview.swift:35`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### localFileURL (2 types)

- MediaItem: `Core/Models/MusicModels.swift:136`
- TrackSource: `Core/Models/MusicModels.swift:56`

### longestSeconds (2 types)

- PlayShare: `Core/Models/PlayShare.swift:13`
- SoundMatchLimits: `Core/Albums/SoundMatchLimits.swift:4`

### meaning (3 types)

- LyricLine: `Core/Models/MusicModels.swift:167`
- LyricsService.GeniusMeanings.Referent: `Backend/Lyrics/LyricsService.swift:525`
- MeaningContent: `Views/Lyrics/LyricsPopovers.swift:79`

### message (24 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:28`
- ChatSend: `Core/Models/ChatThreads.swift:155`
- CleanFailure: `Backend/Clean/CleanPipeline.swift:13`
- CreateService.APIError: `Backend/Create/CreateService.swift:38`
- EmptiedFolder: `Core/Library/LibraryArchive.swift:20`
- HistoryStore.Outcome: `Backend/History/HistoryStore.swift:24`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:22`
- LongPressTip: `Views/Onboarding/Tips.swift:79`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:42`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:72`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:65`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:51`
- LyricsStarTip: `Views/Onboarding/Tips.swift:58`
- MiniBarTip: `Views/Onboarding/Tips.swift:14`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:21`
- QualityTip: `Views/Onboarding/Tips.swift:93`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:35`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:155`
- SocialChats: `Views/Social/SocialChats.swift:47`
- SocialMessageRow: `Views/Social/SocialChatPage.swift:151`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:100`
- TipCard: `Views/Onboarding/Tips.swift:183`
- TourStep: `Views/Onboarding/Tour.swift:47`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:86`

### names (8 types)

- AlbumArtistsPopover: `Views/Album/AlbumArtistsPopover.swift:4`
- ArtistCredit: `Core/Search/ArtistCredit.swift:4`
- ArtistCredits: `Backend/Library/MediaLibrary.swift:58`, `Core/Library/ArtistCredits.swift:17`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:104`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:57`
- InboxGroups: `Core/Models/InboxGroups.swift:45`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:119`
- SessionArtists: `Core/History/SessionArtists.swift:32`

### notices (3 types)

- CommentsService: `Backend/Comments/CommentsService.swift:62`
- InboxNoticeDay: `Core/Models/InboxNotices.swift:51`
- InboxNotices: `Core/Models/InboxNotices.swift:56`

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

### offered (2 types)

- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:11`
- Lyrics: `Core/Models/MusicModels.swift:177`

### others (4 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:19`
- InboxGroup: `Core/Models/InboxGroups.swift:23`
- SocialFriends: `Backend/Create/SocialFriends.swift:219`
- SocialReactionRow: `Views/Social/SocialInbox.swift:261`

### people (5 types)

- ChatThreads: `Core/Models/ChatThreads.swift:102`
- CreateService: `Backend/Create/CreateService.swift:765`
- InboxGroup: `Core/Models/InboxGroups.swift:18`
- InboxNotices: `Core/Models/InboxNotices.swift:79`
- SocialFaces: `Views/Social/SocialProfile.swift:646`

### picks (2 types)

- ProfileColor: `Core/Models/ProfileColor.swift:6`
- SocialStamp: `Views/Social/SocialSample.swift:59`

### place (13 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- HomeScrollFade: `Views/Library/LibraryView.swift:113`
- MapBubble: `Core/History/MapBubble.swift:33`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SchoolPlace: `Core/Models/SchoolSearch.swift:5`
- SchoolSearch: `Core/Models/SchoolSearch.swift:19`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:106`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`

### playedAt (3 types)

- ListenedPlay: `Core/History/SessionArtists.swift:5`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:6`
- PlayShare.Row: `Core/Models/PlayShare.swift:8`

### preview (3 types)

- ChatSummary: `Core/Models/ChatThreads.swift:40`
- HistorySongSection: `Views/History/HistorySongSection.swift:33`
- SocialChatSummary: `Views/Social/SocialSample.swift:53`

### query (5 types)

- RoadTile: `Core/History/RoadLimits.swift:171`
- SchoolSearch: `Core/Models/SchoolSearch.swift:14`
- SearchSession: `Views/Search/SearchView.swift:9`
- SearchView: `Views/Search/SearchView.swift:45`
- SocialSongFind: `Core/Create/SocialSongFind.swift:26`

### reaction (4 types)

- ChatRow: `Core/Models/ChatThreads.swift:8`
- ChatSend: `Core/Models/ChatThreads.swift:171`
- InboxNoticeRow.Message: `Core/Models/InboxNotices.swift:6`
- SocialReactionRow: `Views/Social/SocialInbox.swift:260`

### reason (5 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:37`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- SocialReport: `Core/Models/SocialReport.swift:20`
- SocialReportCall: `Core/Models/SocialReport.swift:40`

### remoteIDs (2 types)

- MediaItem: `Core/Models/MusicModels.swift:147`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:176`

### row (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Row.swift:9`
- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- PlayShare: `Core/Models/PlayShare.swift:15`
- SocialChartRow: `Views/Social/SocialProfile.swift:734`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### rows (22 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:399`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:473`
- CacheBook: `Backend/Support/WorkActivity.swift:185`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- CommentNoticeSamples: `Views/Social/CommentNoticeRows.swift:71`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:182`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:50`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### seconds (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- HomeScrollFade: `Views/Library/LibraryView.swift:115`
- MapTop: `Core/History/MapDays.swift:10`
- PlayShare.Row: `Core/Models/PlayShare.swift:7`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:9`

### seen (3 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:21`
- CommentsService: `Backend/Comments/CommentsService.swift:66`
- InboxNotice: `Core/Models/InboxNotices.swift:43`

### sender (2 types)

- ChatRow: `Core/Models/ChatThreads.swift:5`
- InboxNoticeRow.Message: `Core/Models/InboxNotices.swift:5`

### sent (3 types)

- Lantern.Ask: `Backend/Support/Lantern+Device.swift:27`
- SocialReport: `Core/Models/SocialReport.swift:22`
- SongOutbox: `Views/Social/SongShareSheet.swift:244`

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

### source (8 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:14`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:15`
- ImageKey: `Backend/Artwork/ImageStore.swift:41`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- PlanState: `Core/Support/PlanState.swift:15`
- RoadManifest: `Core/History/RoadPack.swift:70`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

### stamp (7 types)

- FreezeEntry: `Debug/FreezeEntry.swift:34`
- HistoryText: `Core/History/HistoryText.swift:20`
- InboxNotice: `Core/Models/InboxNotices.swift:44`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:45`
- SocialFriends: `Backend/Create/SocialFriends.swift:111`
- SocialReaction: `Views/Social/SocialSample.swift:65`
- SocialStampView: `Views/Social/SocialSample.swift:320`

### subject (6 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:30`
- ImageSource: `Backend/Artwork/ImageStore.swift:22`
- InboxEvent: `Core/Models/InboxGroups.swift:10`
- InboxGroup: `Core/Models/InboxGroups.swift:17`
- SocialReport: `Core/Models/SocialReport.swift:19`
- SocialReportMenu: `Views/Social/SocialReportStore.swift:56`

### time (23 types)

- ActivityItem: `Core/Support/ActivityItem.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:160`
- BackdropUniforms: `Views/NowPlaying/BackdropEngine.swift:14`
- ChatLine: `Core/Models/ChatThreads.swift:31`
- ChatSummary: `Core/Models/ChatThreads.swift:41`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:29`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:994`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:54`
- SocialListener: `Views/Social/SocialSample.swift:175`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:47`
- SocialReaction: `Views/Social/SocialSample.swift:66`
- SocialRecap: `Views/Social/SocialSample.swift:96`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:88`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:60`

### track (18 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:69`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:7`
- SongStats: `Core/Stats/PlayStats.swift:62`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:83`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:28`
- FileTags: `Core/Library/FileTags.swift:9`
- MediaItem: `Core/Models/MusicModels.swift:32`
- Palette: `Views/Shared/Theme.swift:20`

### translation (2 types)

- LyricLine: `Core/Models/MusicModels.swift:168`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:99`

### unsent (2 types)

- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:47`
- SocialReports: `Core/Models/SocialReport.swift:75`

### verb (2 types)

- CommentNoticeText: `Core/Comments/CommentNotice.swift:40`
- InboxNotices: `Core/Models/InboxNotices.swift:111`

### words (5 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:20`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`

### wrappedValue (3 types)

- AlbumPageDismiss: `Views/Album/AlbumPageLink.swift:22`
- DefaultFalse: `Core/Models/MusicModels.swift:5`
- FileStorage: `Backend/Settings/FileDefaults.swift:91`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:47`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:62`
- OnlineVideo: `Backend/Search/SearchProvider.swift:111`
