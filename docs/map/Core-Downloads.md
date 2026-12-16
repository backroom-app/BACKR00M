# Core-Downloads

Folder `Backroom/Core/Downloads`: 8 files, 18 types, 54 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (2), Core-Shared (1).

Its types are used from: Backend-Library (10), Views-Album (10), Backend-Downloads (6), Views-QueueTab (3), Backend-State (2), Backend-Playback (1), Backend-Tracker (1), Core-SongState (1), Core-Tracker (1).

## Files

- `Core/Downloads/AlbumDownloadSummary.swift`: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadedVideos, TrackDownloadStatus
- `Core/Downloads/DownloadBatchSnapshot.swift`: DownloadBatchSnapshot
- `Core/Downloads/DownloadJobSnapshot.swift`: DownloadFailure, DownloadJobRows, DownloadJobRows.Row, DownloadJobSnapshot, DownloadJobSnapshot.Failure
- `Core/Downloads/DownloadLanes.swift`: DownloadLanes, DownloadLanes.Link
- `Core/Downloads/DownloadLive.swift`: DownloadLive
- `Core/Downloads/DownloadNames.swift`: DownloadNames
- `Core/Downloads/DownloadPlan.swift`: DownloadPlan, DownloadResume
- `Core/Downloads/DownloadReuse.swift`: DownloadReuse

## Types

### AlbumDownloadPhase (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:3`

Used by 4 files: `Backend/Downloads/Downloads.swift` 1, `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumRowDownloads.swift` 8

Uses: AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

Cases: idle, estimating, downloading, downloaded

### AlbumDownloadSummary (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:47`

Used by 5 files: `Backend/Downloads/Downloads.swift` 3, `Views/Album/AlbumDetailView+AlbumMenu.swift` 1, `Views/Album/AlbumDetailView+DockFlight.swift` 1, `Views/Album/AlbumDetailView+Wheel.swift` 1, `Views/Album/AlbumRowDownloads.swift` 8

Uses: AlbumDownloadPhase, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

- `static func tap(_ phase: AlbumDownloadPhase) -> AlbumDownloadTap` (Core/Downloads/AlbumDownloadSummary.swift:48)
- `static func phase(_ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:60)
- `static func shown(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:67)
- `static func started(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> AlbumDownloadPhase?` (Core/Downloads/AlbumDownloadSummary.swift:74)
- `static func failure(_ statuses: [TrackDownloadStatus]) -> String?` (Core/Downloads/AlbumDownloadSummary.swift:78)
- `static func fraction(_ statuses: [TrackDownloadStatus]) -> Double` (Core/Downloads/AlbumDownloadSummary.swift:83)

### AlbumDownloadTap (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:41`

Used by: no other file.

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

Cases: start, cancel, confirmRemove

### DownloadBatchSnapshot (struct)

Declared: `Core/Downloads/DownloadBatchSnapshot.swift:3`

Used by 2 files: `Backend/Downloads/Downloads.swift` 2, `Views/QueueTab/QueueTabView.swift` 1

- `let id: UUID` (Core/Downloads/DownloadBatchSnapshot.swift:4)
- `let label: String` (Core/Downloads/DownloadBatchSnapshot.swift:5)
- `let songCount: Int` (Core/Downloads/DownloadBatchSnapshot.swift:6)
- `let automatic: Bool` (Core/Downloads/DownloadBatchSnapshot.swift:7)

### DownloadFailure (enum)

Declared: `Core/Downloads/DownloadJobSnapshot.swift:3`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 8

Uses: DownloadJobRows, DownloadJobSnapshot

Cases: notFound, outOfSpace

- `static func of(domain: String, code: Int) -> DownloadFailure` (Core/Downloads/DownloadJobSnapshot.swift:7)

### DownloadJobRows (enum)

Declared: `Core/Downloads/DownloadJobSnapshot.swift:28`

Used by 1 files: `Views/QueueTab/QueueTabView.swift` 2

Uses: DownloadFailure, DownloadJobSnapshot

- `static let finishedShown` (Core/Downloads/DownloadJobSnapshot.swift:34)
- `static func rank(_ job: DownloadJobSnapshot) -> Int` (Core/Downloads/DownloadJobSnapshot.swift:36)
- `static func shown(_ jobs: [String: DownloadJobSnapshot], title: (String) -> String) -> [Row]` (Core/Downloads/DownloadJobSnapshot.swift:41)

### DownloadJobRows.Row (struct)

Declared: `Core/Downloads/DownloadJobSnapshot.swift:29`

Used by: not traced (another type has the same name).

Uses: DownloadFailure, DownloadJobSnapshot

- `let id: String` (Core/Downloads/DownloadJobSnapshot.swift:30)
- `let job: DownloadJobSnapshot` (Core/Downloads/DownloadJobSnapshot.swift:31)

### DownloadJobSnapshot (struct)

Declared: `Core/Downloads/DownloadJobSnapshot.swift:17`

Used by 5 files: `Backend/Downloads/Downloads.swift` 5, `Backend/State/LibraryChange.swift` 1, `Backend/State/LibraryState.swift` 2, `Core/Downloads/AlbumDownloadSummary.swift` 3, `Views/QueueTab/QueueTabView.swift` 1

Uses: DownloadFailure, DownloadJobRows

- `var progress: Double` (Core/Downloads/DownloadJobSnapshot.swift:23)
- `var isCompleted: Bool` (Core/Downloads/DownloadJobSnapshot.swift:24)
- `var failure: Failure?` (Core/Downloads/DownloadJobSnapshot.swift:25)

### DownloadJobSnapshot.Failure (struct)

Declared: `Core/Downloads/DownloadJobSnapshot.swift:18`

Used by: not traced (another type has the same name).

Uses: DownloadFailure, DownloadJobRows

- `var kind: DownloadFailure` (Core/Downloads/DownloadJobSnapshot.swift:19)
- `var words: String` (Core/Downloads/DownloadJobSnapshot.swift:20)

### DownloadLanes (enum)

Declared: `Core/Downloads/DownloadLanes.swift:3`

Used by 2 files: `Backend/Library/DownloadHostGate.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 5

- `static func link(metered: Bool?, lowData: Bool?) -> Link` (Core/Downloads/DownloadLanes.swift:6)
- `static func slots(_ link: Link) -> Int` (Core/Downloads/DownloadLanes.swift:15)
- `static func ahead(slots: Int) -> Int` (Core/Downloads/DownloadLanes.swift:23)
- `static func perHost(_ link: Link) -> Int` (Core/Downloads/DownloadLanes.swift:27)
- `static func hostKey(_ url: URL?) -> String?` (Core/Downloads/DownloadLanes.swift:31)
- `static func mayEnter(_ host: String?, busy: [String: Int], limit: Int) -> Bool` (Core/Downloads/DownloadLanes.swift:38)

### DownloadLanes.Link (enum)

Declared: `Core/Downloads/DownloadLanes.swift:4`

Used by: not traced (another type has the same name).

Cases: wifi, cellular, lowData, unknown

### DownloadLive (enum)

Declared: `Core/Downloads/DownloadLive.swift:3`

Used by 1 files: `Backend/Downloads/DownloadLiveActivity.swift` 4

- `static let artSide` (Core/Downloads/DownloadLive.swift:4)
- `static let artLimit` (Core/Downloads/DownloadLive.swift:5)
- `static func shows(total: Int, automatic: Bool) -> Bool` (Core/Downloads/DownloadLive.swift:7)
- `static func count(done: Int, failed: Int, of total: Int) -> String` (Core/Downloads/DownloadLive.swift:11)
- `static func progress(done: Int, failed: Int, of total: Int) -> Double` (Core/Downloads/DownloadLive.swift:15)
- `static func isOver(done: Int, failed: Int, of total: Int) -> Bool` (Core/Downloads/DownloadLive.swift:20)
- `static func ending(done: Int, failed: Int, of total: Int) -> String` (Core/Downloads/DownloadLive.swift:24)
- `static func keepsArt(bytes: Int) -> Bool` (Core/Downloads/DownloadLive.swift:30)

### DownloadNames (enum)

Declared: `Core/Downloads/DownloadNames.swift:3`

Used by 6 files: `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 7, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/Tracker/TrackerRules.swift` 1, `Core/Tracker/TrackerTakes.swift` 1

- `static func sanitizedDownloadTitle(_ raw: String) -> String` (Core/Downloads/DownloadNames.swift:9)
- `static func artistFolderName(_ raw: String, appFolders: [String]) -> String` (Core/Downloads/DownloadNames.swift:30)
- `static func sanitizePathComponent(_ raw: String) -> String` (Core/Downloads/DownloadNames.swift:36)

### DownloadPlan (enum)

Declared: `Core/Downloads/DownloadPlan.swift:9`

Used by 3 files: `Backend/Library/OfflineDownloadManager.swift` 10, `Core/Downloads/AlbumDownloadSummary.swift` 1, `Views/Album/AlbumPresentation.swift` 2

Uses: DownloadResume, MediaItem, Notice

- `static let previewText: Notice` (Core/Downloads/DownloadPlan.swift:10)
- `static func isPreviewOnly(_ item: MediaItem) -> Bool` (Core/Downloads/DownloadPlan.swift:12)
- `static func songs(_ items: [MediaItem]) -> [MediaItem]` (Core/Downloads/DownloadPlan.swift:16)
- `static func starting(_ ids: [String], running: Set<String>) -> [String]` (Core/Downloads/DownloadPlan.swift:20)
- `static func refusal(_ item: MediaItem) -> Notice?` (Core/Downloads/DownloadPlan.swift:25)
- `static func resumeRoute(automatic: Bool?, favorites: Bool?) -> DownloadResume` (Core/Downloads/DownloadPlan.swift:29)
- `static func offersModules(outOfSpace: Int) -> Bool` (Core/Downloads/DownloadPlan.swift:34)
- `static func notice(failed: Int, outOfSpace: Int = 0, hasStreamingSource: Bool, automatic: Bool) -> Notice?` (Core/Downloads/DownloadPlan.swift:38)

### DownloadResume (enum)

Declared: `Core/Downloads/DownloadPlan.swift:3`

Used by: no other file.

Uses: DownloadPlan, MediaItem, Notice

Cases: drop, batch, favoritesSong

### DownloadReuse (enum)

Declared: `Core/Downloads/DownloadReuse.swift:3`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 1

- `static func allowed(source: URL, into folder: URL, soundSame: Bool?) -> Bool` (Core/Downloads/DownloadReuse.swift:4)

### DownloadedVideos (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:99`

Used by 2 files: `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, MediaItem, TrackDownloadStatus

- `static func localIDs(remap: [String: String], isVideo: (String) -> Bool, localID: (String) -> String) -> Set<String>` (Core/Downloads/AlbumDownloadSummary.swift:100)
- `static func countsAsDuplicate(isVideo: Bool) -> Bool` (Core/Downloads/AlbumDownloadSummary.swift:104)

### TrackDownloadStatus (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:10`

Used by 4 files: `Backend/Downloads/Downloads.swift` 4, `Core/SongState/SongState.swift` 3, `Views/Album/AlbumDetailView+Downloads.swift` 1, `Views/Album/AlbumRowDownloads.swift` 4

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem

Cases: offline, downloading, notDownloaded, failed, skipped

- `var isDownloading: Bool` (Core/Downloads/AlbumDownloadSummary.swift:17)
- `var isFailed: Bool` (Core/Downloads/AlbumDownloadSummary.swift:18)
- `static func make(isOffline: Bool, job: DownloadJobSnapshot?, skipped: Bool = false) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:20)
- `static func of(id: String?, isLocal: Bool, skipped: Bool = false, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:29)
- `static func of(item: MediaItem, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:34)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### allowed (2 types)

- CleanAccess: `Backend/Clean/CleanLibrary.swift:108`
- DownloadReuse: `Core/Downloads/DownloadReuse.swift:4`

### artSide (3 types)

- DownloadLive: `Core/Downloads/DownloadLive.swift:4`
- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:45`
- SettingsArtRow: `Views/Settings/SettingRow.swift:52`

### automatic (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:7`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:550`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- DownloadLive: `Core/Downloads/DownloadLive.swift:11`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:80`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### ending (2 types)

- DownloadActivityAttributes.ContentState: `Backend/Downloads/DownloadActivityAttributes.swift:12`
- DownloadLive: `Core/Downloads/DownloadLive.swift:24`

### failure (5 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:78`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:41`
- CleanRun: `Core/Clean/CleanRun.swift:106`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:25`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:32`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:83`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:45`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### isCompleted (2 types)

- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:24`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:29`

### isDownloading (2 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:693`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:17`

### kind (23 types)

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
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### link (12 types)

- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:31`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:98`
- CommentsService: `Backend/Comments/CommentsService.swift:34`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:6`
- LegalDoc: `Views/Settings/LegalView.swift:18`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:151`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:182`
- SocialProfileCodeCard: `Views/Social/SocialProfileCode.swift:71`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongComments: `Views/NowPlaying/SongComments.swift:378`
- WikipediaText: `Core/Search/DescriptionSource.swift:7`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:71`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:20`

### notice (7 types)

- CommentNoticeRow: `Views/Social/CommentNoticeRows.swift:40`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:38`
- InboxFriendRow: `Views/Social/InboxNoticeRows.swift:76`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`
- SpotifyImportProblem: `Core/Import/SpotifyImportProblem.swift:29`
- WebSignIn: `Core/Import/WebSignIn.swift:28`
- WeeklyRecapCard: `Core/Stats/WeeklyRecapCard.swift:7`

### of (19 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
- CommentSource: `Core/Comments/CommentWire.swift:14`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:6`
- ModuleReview: `Core/Modules/ModuleReview.swift:15`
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

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:23`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:46`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:70`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:23`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### progress (13 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:98`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:23`
- DownloadLive: `Core/Downloads/DownloadLive.swift:15`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RoadPacks: `Backend/History/RoadPacks.swift:41`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### rank (6 types)

- CoverShade: `Core/Library/AlbumOrder.swift:71`
- DownloadJobRows: `Core/Downloads/DownloadJobSnapshot.swift:36`
- SearchService: `Backend/Search/SearchService.swift:775`
- SocialChartRow: `Views/Social/SocialProfile.swift:733`
- SocialRank: `Views/Social/SocialProfile.swift:723`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:785`

### refusal (2 types)

- DownloadPlan: `Core/Downloads/DownloadPlan.swift:25`
- ModuleHosts: `Core/Modules/ModuleHosts.swift:88`

### shows (7 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- DownloadLive: `Core/Downloads/DownloadLive.swift:7`
- LoadingSong: `Core/Playback/PlaybackRules.swift:111`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- SongLoading: `Backend/Playback/StartPlayback.swift:83`

### slots (4 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:150`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:15`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:60`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:482`

### songCount (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:6`
- ImportBatch: `Core/Import/ImportBatch.swift:21`
- OperationText: `Core/History/OperationText.swift:8`

### started (5 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:10`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- ImportWindow: `Core/Import/ImportWindow.swift:8`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:156`

### tap (4 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:48`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:93`
- Design.Control: `Core/Shared/Design.swift:19`
- SongComments: `Views/NowPlaying/SongComments.swift:417`

### words (5 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:20`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`
