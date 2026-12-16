# Core-Stats

Folder `Backroom/Core/Stats`: 5 files, 20 types, 93 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-History (2), Core-Library (2), Core-Models (2).

Its types are used from: Views-Stats (10), Backend-Library (7), Backend-History (6), Views-Social (6), Backend-Support (3), Backend-Create (1).

## Files

- `Core/Stats/PlayStats.swift`: AlbumStats, ArtistStats, PlayStats, PlayedStats, PlayedStats (extension), SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow
- `Core/Stats/StatsGraphHold.swift`: StatsGraphHold
- `Core/Stats/WeeklyRecapCard.swift`: WeeklyRecapCard
- `Core/Stats/WeeklyRecapData.swift`: WeeklyRecapData, WeeklyRecapData.Album, WeeklyRecapData.Artist, WeeklyRecapData.Sign, WeeklyRecapData.Track
- `Core/Stats/WeeklyRecapNotice.swift`: PastRecap, PastRecaps, WeeklyRecapNotice

## Types

### AlbumStats (struct)

Declared: `Core/Stats/PlayStats.swift:67`

Used by 2 files: `Backend/Library/PlayHistoryStore.swift` 1, `Views/Stats/RadioView.swift` 4

Uses: ArtistStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow

- `let id: String` (Core/Stats/PlayStats.swift:68)
- `let albumTitle: String` (Core/Stats/PlayStats.swift:69)
- `let artistName: String` (Core/Stats/PlayStats.swift:70)
- `let artworkURL: URL?` (Core/Stats/PlayStats.swift:71)
- `let playCount: Int` (Core/Stats/PlayStats.swift:72)
- `let seconds: TimeInterval` (Core/Stats/PlayStats.swift:73)

### ArtistStats (struct)

Declared: `Core/Stats/PlayStats.swift:52`

Used by 2 files: `Backend/Library/PlayHistoryStore.swift` 1, `Views/Stats/RadioView.swift` 2

Uses: AlbumStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow

- `var id: String` (Core/Stats/PlayStats.swift:53)
- `let artistName: String` (Core/Stats/PlayStats.swift:54)
- `let artworkURL: URL?` (Core/Stats/PlayStats.swift:55)
- `let playCount: Int` (Core/Stats/PlayStats.swift:56)
- `let seconds: TimeInterval` (Core/Stats/PlayStats.swift:57)

### PastRecap (struct)

Declared: `Core/Stats/WeeklyRecapNotice.swift:23`

Used by 3 files: `Backend/Create/CreateService.swift` 5, `Backend/Support/WeeklyRecapNotifier.swift` 3, `Views/Social/SocialInbox.swift` 1

Uses: PastRecaps, WeeklyRecapCard, WeeklyRecapNotice

- `let id: String` (Core/Stats/WeeklyRecapNotice.swift:24)
- `let readyAt: Date` (Core/Stats/WeeklyRecapNotice.swift:25)
- `let album: String` (Core/Stats/WeeklyRecapNotice.swift:26)
- `let artist: String` (Core/Stats/WeeklyRecapNotice.swift:27)
- `let plays: Int` (Core/Stats/WeeklyRecapNotice.swift:28)
- `let time: String` (Core/Stats/WeeklyRecapNotice.swift:29)

### PastRecaps (enum)

Declared: `Core/Stats/WeeklyRecapNotice.swift:32`

Used by 1 files: `Backend/Support/WeeklyRecapNotifier.swift` 3

Uses: PastRecap, WeeklyRecapCard, WeeklyRecapNotice

- `static func adding(_ recap: PastRecap, to list: [PastRecap]) -> [PastRecap]` (Core/Stats/WeeklyRecapNotice.swift:33)
- `static func merged(_ local: [PastRecap], _ remote: [PastRecap]) -> [PastRecap]` (Core/Stats/WeeklyRecapNotice.swift:38)
- `static func unsent(_ local: [PastRecap], remote: [PastRecap]) -> [PastRecap]` (Core/Stats/WeeklyRecapNotice.swift:47)

### PlayStats (struct)

Declared: `Core/Stats/PlayStats.swift:113`

Used by 1 files: `Backend/History/PlayHistory.swift` 2

Uses: AlbumStats, ArtistStats, MediaItem, PlayedStats, SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow

- `let summary: StatsSummary` (Core/Stats/PlayStats.swift:114)
- `let days: [StatsDay]` (Core/Stats/PlayStats.swift:115)
- `static let empty` (Core/Stats/PlayStats.swift:117)

### PlayedStats (protocol)

Declared: `Core/Stats/PlayStats.swift:3`; extended: `Core/Stats/PlayStats.swift:8`

Used by 1 files: `Backend/Library/PlayHistoryStore.swift` 1

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow

- `var playCount: Int` (Core/Stats/PlayStats.swift:4)
- `var seconds: TimeInterval` (Core/Stats/PlayStats.swift:5)
- `var minutes: Int` (Core/Stats/PlayStats.swift:9)

### SongStats (struct)

Declared: `Core/Stats/PlayStats.swift:60`

Used by 2 files: `Backend/Library/PlayHistoryStore.swift` 1, `Views/Stats/RadioView.swift` 2

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, PlayedStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow

- `var id: String` (Core/Stats/PlayStats.swift:61)
- `let track: MediaItem` (Core/Stats/PlayStats.swift:62)
- `let playCount: Int` (Core/Stats/PlayStats.swift:63)
- `let seconds: TimeInterval` (Core/Stats/PlayStats.swift:64)

### StatsDay (struct)

Declared: `Core/Stats/PlayStats.swift:99`

Used by 3 files: `Backend/History/StatsDaily.swift` 2, `Views/Stats/RadioView.swift` 2, `Views/Stats/StatsGraph.swift` 6

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsRanked, StatsSortMetric, StatsSummary, StatsWindow

- `let id: Int` (Core/Stats/PlayStats.swift:100)
- `let start: Date` (Core/Stats/PlayStats.swift:101)
- `let end: Date` (Core/Stats/PlayStats.swift:102)
- `let seconds: Double` (Core/Stats/PlayStats.swift:103)
- `let artists: [StatsRanked]` (Core/Stats/PlayStats.swift:104)
- `let albums: [StatsRanked]` (Core/Stats/PlayStats.swift:105)
- `let songs: [StatsRanked]` (Core/Stats/PlayStats.swift:106)
- `var range: DateInterval` (Core/Stats/PlayStats.swift:108)

### StatsGraphHold (enum)

Declared: `Core/Stats/StatsGraphHold.swift:3`

Used by 1 files: `Views/Stats/StatsGraph.swift` 5

- `static let pressSeconds: TimeInterval` (Core/Stats/StatsGraphHold.swift:4)
- `static let stillSlop: CGFloat` (Core/Stats/StatsGraphHold.swift:5)
- `static func bar(at x: CGFloat, width: CGFloat, count: Int) -> Int?` (Core/Stats/StatsGraphHold.swift:7)
- `static func center(of bar: Int, width: CGFloat, count: Int) -> CGFloat` (Core/Stats/StatsGraphHold.swift:12)
- `static func cardLeft(center: CGFloat, width: CGFloat, card: CGFloat, overhang: CGFloat) -> CGFloat` (Core/Stats/StatsGraphHold.swift:16)

### StatsRanked (struct)

Declared: `Core/Stats/PlayStats.swift:93`

Used by 2 files: `Backend/History/StatsDaily.swift` 2, `Views/Stats/StatsGraph.swift` 1

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsDay, StatsSortMetric, StatsSummary, StatsWindow

- `let name: String` (Core/Stats/PlayStats.swift:94)
- `let plays: Int` (Core/Stats/PlayStats.swift:95)
- `let artworkURL: URL?` (Core/Stats/PlayStats.swift:96)

### StatsSortMetric (enum)

Declared: `Core/Stats/PlayStats.swift:45`

Used by 1 files: `Backend/Library/PlayHistoryStore.swift` 1

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsDay, StatsRanked, StatsSummary, StatsWindow

Cases: minutes, streams

- `var id: String` (Core/Stats/PlayStats.swift:49)

### StatsSummary (struct)

Declared: `Core/Stats/PlayStats.swift:76`

Used by 2 files: `Backend/Library/PlayHistoryStore.swift` 2, `Views/Stats/RadioView.swift` 8

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsWindow

- `let totalMinutes: Int` (Core/Stats/PlayStats.swift:77)
- `let totalSeconds: TimeInterval` (Core/Stats/PlayStats.swift:78)
- `let totalStreams: Int` (Core/Stats/PlayStats.swift:79)
- `let uniqueSongs: Int` (Core/Stats/PlayStats.swift:80)
- `let uniqueArtists: Int` (Core/Stats/PlayStats.swift:81)
- `let uniqueAlbums: Int` (Core/Stats/PlayStats.swift:82)
- `let streakDays: Int` (Core/Stats/PlayStats.swift:83)
- `let topArtists: [ArtistStats]` (Core/Stats/PlayStats.swift:84)
- `let topSongs: [SongStats]` (Core/Stats/PlayStats.swift:85)
- `let topAlbums: [AlbumStats]` (Core/Stats/PlayStats.swift:86)
- `static let empty` (Core/Stats/PlayStats.swift:88)

### StatsWindow (enum)

Declared: `Core/Stats/PlayStats.swift:12`

Used by 5 files: `Backend/History/PlayHistory.swift` 1, `Backend/History/StatsDaily.swift` 1, `Backend/Library/PlayHistoryStore.swift` 1, `Views/Stats/RadioView.swift` 4, `Views/Stats/StatsGraph.swift` 1

Uses: AlbumStats, ArtistStats, MediaItem, PlayStats, PlayedStats, SongStats, StatsDay, StatsRanked, StatsSortMetric, StatsSummary

Cases: days7, months1, months3, months6, months12, lifetime

- `var id: String` (Core/Stats/PlayStats.swift:20)
- `var shortLabel: String` (Core/Stats/PlayStats.swift:22)
- `func cutoff(from now: Date) -> Date?` (Core/Stats/PlayStats.swift:33)

### WeeklyRecapCard (enum)

Declared: `Core/Stats/WeeklyRecapCard.swift:3`

Used by 3 files: `Core/Stats/WeeklyRecapNotice.swift` 3, `Views/Social/SocialRecapReveal.swift` 1, `Views/Social/SocialSample.swift` 2

Cases: waiting, ready

- `static let notice` (Core/Stats/WeeklyRecapCard.swift:7)
- `static func readyAt(started: Date, calendar: Calendar = .current) -> Date?` (Core/Stats/WeeklyRecapCard.swift:9)
- `static func of(started: Date, now: Date, calendar: Calendar = .current) -> WeeklyRecapCard` (Core/Stats/WeeklyRecapCard.swift:13)
- `var title: String` (Core/Stats/WeeklyRecapCard.swift:19)
- `var isReady: Bool` (Core/Stats/WeeklyRecapCard.swift:26)

### WeeklyRecapData (struct)

Declared: `Core/Stats/WeeklyRecapData.swift:3`

Used by 2 files: `Backend/History/PlayHistory.swift` 2, `Views/Social/SocialRecapReveal.swift` 6

Uses: MediaItem, PlayArt, PlayArt.Cover, PlayCount, PlayHistoryEntry

- `let album: Album` (Core/Stats/WeeklyRecapData.swift:29)
- `let tracks: [Track]` (Core/Stats/WeeklyRecapData.swift:30)
- `let artists: [Artist]` (Core/Stats/WeeklyRecapData.swift:31)
- `let sign: Sign?` (Core/Stats/WeeklyRecapData.swift:32)
- `static func of(_ entries: [PlayHistoryEntry], week: DateInterval, calendar: Calendar = .current) -> WeeklyRecapData?` (Core/Stats/WeeklyRecapData.swift:34)
- `static let trackCount` (Core/Stats/WeeklyRecapData.swift:40)
- `static let artistCount` (Core/Stats/WeeklyRecapData.swift:41)

### WeeklyRecapData.Album (struct)

Declared: `Core/Stats/WeeklyRecapData.swift:4`

Used by: not traced (another type has the same name).

Uses: MediaItem, PlayArt, PlayArt.Cover, PlayCount, PlayHistoryEntry, WeeklyRecapData.Sign

- `let title: String` (Core/Stats/WeeklyRecapData.swift:5)
- `let artist: String` (Core/Stats/WeeklyRecapData.swift:6)
- `let artworkURL: URL?` (Core/Stats/WeeklyRecapData.swift:7)
- `let plays: Int` (Core/Stats/WeeklyRecapData.swift:8)
- `let seconds: TimeInterval` (Core/Stats/WeeklyRecapData.swift:9)
- `var ownArt` (Core/Stats/WeeklyRecapData.swift:10)

### WeeklyRecapData.Artist (struct)

Declared: `Core/Stats/WeeklyRecapData.swift:18`

Used by: not traced (another type has the same name).

Uses: MediaItem, PlayArt, PlayArt.Cover, PlayCount, PlayHistoryEntry, WeeklyRecapData.Sign

- `let name: String` (Core/Stats/WeeklyRecapData.swift:19)
- `let plays: Int` (Core/Stats/WeeklyRecapData.swift:20)

### WeeklyRecapData.Sign (struct)

Declared: `Core/Stats/WeeklyRecapData.swift:23`

Used by 1 files: `Views/Social/SocialRecapReveal.swift` 3

Uses: MediaItem, PlayArt, PlayArt.Cover, PlayCount, PlayHistoryEntry

- `let emoji: String` (Core/Stats/WeeklyRecapData.swift:24)
- `let title: String` (Core/Stats/WeeklyRecapData.swift:25)
- `let detail: String` (Core/Stats/WeeklyRecapData.swift:26)

### WeeklyRecapData.Track (struct)

Declared: `Core/Stats/WeeklyRecapData.swift:13`

Used by: not traced (another type has the same name).

Uses: MediaItem, PlayArt, PlayArt.Cover, PlayCount, PlayHistoryEntry, WeeklyRecapData.Sign

- `let item: MediaItem` (Core/Stats/WeeklyRecapData.swift:14)
- `let plays: Int` (Core/Stats/WeeklyRecapData.swift:15)

### WeeklyRecapNotice (struct)

Declared: `Core/Stats/WeeklyRecapNotice.swift:3`

Used by 2 files: `Backend/Support/WeeklyRecapNotifier.swift` 2, `Views/Social/SocialInbox.swift` 1

Uses: PastRecap, PastRecaps, WeeklyRecapCard

- `static let prefix` (Core/Stats/WeeklyRecapNotice.swift:4)
- `let id: String` (Core/Stats/WeeklyRecapNotice.swift:6)
- `let fireAt: Date` (Core/Stats/WeeklyRecapNotice.swift:7)
- `let title: String` (Core/Stats/WeeklyRecapNotice.swift:8)
- `let body: String` (Core/Stats/WeeklyRecapNotice.swift:9)
- `static func weekID(started: Date, calendar: Calendar = .current) -> String` (Core/Stats/WeeklyRecapNotice.swift:11)
- `static func plan(started: Date, now: Date, calendar: Calendar = .current) -> WeeklyRecapNotice?` (Core/Stats/WeeklyRecapNotice.swift:16)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### adding (3 types)

- NetworkLedger: `Core/History/NetworkLedger.swift:31`
- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:33`
- SocialReports: `Core/Models/SocialReport.swift:50`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### albums (13 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:47`
- LibraryState: `Backend/State/LibraryState.swift:233`, `Backend/State/LibraryStateLists.swift:26`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:20`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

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

### artists (16 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView+Footer.swift:28`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:93`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:98`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:162`
- SocialSample: `Views/Social/SocialSample.swift:221`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:239`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:31`

### bar (2 types)

- MiniBarFrame: `Views/Onboarding/Tips.swift:242`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:7`

### center (3 types)

- MapBubblePlace: `Core/History/MapBubble.swift:14`
- StatsGraphHold: `Core/Stats/StatsGraphHold.swift:12`
- WheelCart: `Views/Album/AlbumActionRow.swift:205`

### days (7 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:5`
- InboxNotices: `Core/Models/InboxNotices.swift:84`
- MapDays: `Core/History/MapDays.swift:34`
- PlayStats: `Core/Stats/PlayStats.swift:115`
- SocialRecap: `Views/Social/SocialSample.swift:93`
- StatsDaily: `Backend/History/StatsDaily.swift:22`
- StatsGraphView: `Views/Stats/StatsGraph.swift:8`

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:9`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### emoji (2 types)

- SocialSign: `Views/Social/SocialSample.swift:87`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:24`

### empty (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:11`
- PlayStats: `Core/Stats/PlayStats.swift:117`
- StatsSummary: `Core/Stats/PlayStats.swift:88`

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

### isReady (2 types)

- PasswordRule: `Core/Create/AuthReason.swift:80`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:26`

### item (23 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- MapTop: `Core/History/MapDays.swift:9`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:535`
- PlayArt.Cover: `Core/History/PlayArt.swift:19`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:263`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:65`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:238`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### merged (3 types)

- ArtistReleaseList: `Core/Artist/ArtistReleaseList.swift:10`
- CleanPlanner: `Core/Clean/CleanPlan.swift:91`
- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:38`

### minutes (2 types)

- HistoryText: `Core/History/HistoryText.swift:30`
- PlayedStats: `Core/Stats/PlayStats.swift:9`

### notice (9 types)

- CommentNoticeRow: `Views/Social/CommentNoticeRows.swift:40`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:38`
- InboxFriendRow: `Views/Social/InboxNoticeRows.swift:76`
- LanternAsk: `Core/Support/LanternOffer.swift:63`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:7`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:29`
- WebSignIn: `Core/Import/WebSignIn.swift:45`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:7`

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

### plan (9 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- DeluxeFold: `Core/Albums/DeluxeFold.swift:10`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:7`
- LanternHeld: `Core/Support/LanternOffer.swift:16`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### playCount (4 types)

- AlbumStats: `Core/Stats/PlayStats.swift:72`
- ArtistStats: `Core/Stats/PlayStats.swift:56`
- PlayedStats: `Core/Stats/PlayStats.swift:4`
- SongStats: `Core/Stats/PlayStats.swift:63`

### plays (16 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:28`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:993`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:14`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:60`
- SocialChartSong: `Views/Social/SocialSample.swift:168`
- SocialListener: `Views/Social/SocialSample.swift:174`
- SocialRecap: `Views/Social/SocialSample.swift:95`
- SocialRecapTrack: `Views/Social/SocialSample.swift:78`
- StatsRanked: `Core/Stats/PlayStats.swift:95`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:8`
- WeeklyRecapData.Artist: `Core/Stats/WeeklyRecapData.swift:20`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:15`

### prefix (2 types)

- ModuleHostConsent: `Core/Modules/ModuleHosts.swift:98`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:4`

### range (3 types)

- HistoryJump: `Views/History/HistorySessionPlays.swift:5`
- HistoryMapBar: `Views/History/HistoryMapPieces.swift:111`
- StatsDay: `Core/Stats/PlayStats.swift:108`

### readyAt (2 types)

- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:25`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:9`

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

### sign (4 types)

- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:94`
- SocialRecap: `Views/Social/SocialSample.swift:99`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:163`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:32`

### summary (4 types)

- LibraryLedger: `Backend/History/LibraryLedger.swift:307`
- LibraryOperation: `Core/History/HistoryModels.swift:97`
- PlayStats: `Core/Stats/PlayStats.swift:114`
- ScreenFacts: `Debug/ScreenFacts.swift:13`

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

### trackCount (4 types)

- CreateService.Drop: `Backend/Create/CreateService.swift:24`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:61`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:11`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:40`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:560`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:433`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

### unsent (2 types)

- PastRecaps: `Core/Stats/WeeklyRecapNotice.swift:47`
- SocialReports: `Core/Models/SocialReport.swift:75`
