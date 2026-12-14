# Core-Downloads

Folder `Backroom/Core/Downloads`: 6 files, 16 types, 48 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (2), Core-Shared (1).

Its types are used from: Backend-Library (8), Backend-Downloads (7), Views-Album (6), Views-QueueTab (2), Backend-Playback (1), Backend-State (1), Backend-Tracker (1), Core-SongState (1), Core-Tracker (1).

## Files

- `Core/Downloads/AlbumDownloadSummary.swift`: AlbumDownloadAnswer, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadedVideos, TrackDownloadStatus
- `Core/Downloads/DownloadBatchSnapshot.swift`: DownloadBatchSnapshot
- `Core/Downloads/DownloadJobSnapshot.swift`: DownloadFailure, DownloadJobRows, DownloadJobRows.Row, DownloadJobSnapshot, DownloadJobSnapshot.Failure
- `Core/Downloads/DownloadNames.swift`: DownloadNames
- `Core/Downloads/DownloadPlan.swift`: DownloadPlan, DownloadResume
- `Core/Downloads/DownloadReuse.swift`: DownloadReuse

## Types

### AlbumDownloadAnswer (struct)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:99`

Used by 2 files: `Backend/Downloads/Downloads.swift` 2, `Views/Album/AlbumRowDownloads.swift` 2

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

- `let started: AlbumDownloadPhase?` (Core/Downloads/AlbumDownloadSummary.swift:100)
- `let phase: AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:101)
- `let shown: AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:102)
- `let fraction: Double` (Core/Downloads/AlbumDownloadSummary.swift:103)
- `init(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus])` (Core/Downloads/AlbumDownloadSummary.swift:105)
- `var tap: AlbumDownloadTap` (Core/Downloads/AlbumDownloadSummary.swift:112)
- `static func settles(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> Bool` (Core/Downloads/AlbumDownloadSummary.swift:114)

### AlbumDownloadPhase (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:3`

Used by 4 files: `Backend/Downloads/Downloads.swift` 2, `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumRowDownloads.swift` 6

Uses: AlbumDownloadAnswer, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

Cases: idle, estimating, downloading, downloaded

### AlbumDownloadSummary (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:47`

Used by 1 files: `Backend/Downloads/Downloads.swift` 3

Uses: AlbumDownloadAnswer, AlbumDownloadPhase, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

- `static func tap(_ phase: AlbumDownloadPhase) -> AlbumDownloadTap` (Core/Downloads/AlbumDownloadSummary.swift:48)
- `static func phase(_ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:60)
- `static func shown(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:67)
- `static func started(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> AlbumDownloadPhase?` (Core/Downloads/AlbumDownloadSummary.swift:74)
- `static func failure(_ statuses: [TrackDownloadStatus]) -> String?` (Core/Downloads/AlbumDownloadSummary.swift:78)
- `static func fraction(_ statuses: [TrackDownloadStatus]) -> Double` (Core/Downloads/AlbumDownloadSummary.swift:83)

### AlbumDownloadTap (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:41`

Used by 1 files: `Views/Album/AlbumRowDownloads.swift` 2

Uses: AlbumDownloadAnswer, AlbumDownloadPhase, AlbumDownloadSummary, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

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

Used by 1 files: `Backend/Downloads/Downloads.swift` 2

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

Used by 4 files: `Backend/Downloads/Downloads.swift` 5, `Backend/State/LibraryState.swift` 3, `Core/Downloads/AlbumDownloadSummary.swift` 3, `Views/QueueTab/QueueTabView.swift` 1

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

### DownloadNames (enum)

Declared: `Core/Downloads/DownloadNames.swift:3`

Used by 6 files: `Backend/Library/LibraryScanner.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 7, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/Tracker/TrackerRules.swift` 1, `Core/Tracker/TrackerTakes.swift` 1

- `static func sanitizedDownloadTitle(_ raw: String) -> String` (Core/Downloads/DownloadNames.swift:9)
- `static func artistFolderName(_ raw: String, appFolders: [String]) -> String` (Core/Downloads/DownloadNames.swift:30)
- `static func sanitizePathComponent(_ raw: String) -> String` (Core/Downloads/DownloadNames.swift:36)

### DownloadPlan (enum)

Declared: `Core/Downloads/DownloadPlan.swift:9`

Used by 2 files: `Backend/Library/OfflineDownloadManager.swift` 11, `Core/Downloads/AlbumDownloadSummary.swift` 1

Uses: DownloadResume, MediaItem, Notice

- `static let previewText: Notice` (Core/Downloads/DownloadPlan.swift:10)
- `static func isPreviewOnly(_ item: MediaItem) -> Bool` (Core/Downloads/DownloadPlan.swift:12)
- `static func songs(_ items: [MediaItem]) -> [MediaItem]` (Core/Downloads/DownloadPlan.swift:16)
- `static func starting(_ ids: [String], running: Set<String>) -> [String]` (Core/Downloads/DownloadPlan.swift:20)
- `static func refusal(_ item: MediaItem) -> Notice?` (Core/Downloads/DownloadPlan.swift:25)
- `static func loneRefusal(_ asked: [MediaItem], automatic: Bool) -> Notice?` (Core/Downloads/DownloadPlan.swift:29)
- `static func resumeRoute(automatic: Bool?, favorites: Bool?) -> DownloadResume` (Core/Downloads/DownloadPlan.swift:34)
- `static func offersModules(outOfSpace: Int) -> Bool` (Core/Downloads/DownloadPlan.swift:39)
- `static func notice(failed: Int, outOfSpace: Int = 0, hasStreamingSource: Bool, automatic: Bool) -> Notice?` (Core/Downloads/DownloadPlan.swift:43)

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

Declared: `Core/Downloads/AlbumDownloadSummary.swift:119`

Used by 2 files: `Backend/Library/MediaLibrary.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1

Uses: AlbumDownloadAnswer, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, MediaItem, TrackDownloadStatus

- `static func localIDs(remap: [String: String], isVideo: (String) -> Bool, localID: (String) -> String) -> Set<String>` (Core/Downloads/AlbumDownloadSummary.swift:120)
- `static func countsAsDuplicate(isVideo: Bool) -> Bool` (Core/Downloads/AlbumDownloadSummary.swift:124)

### TrackDownloadStatus (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:10`

Used by 3 files: `Backend/Downloads/Downloads.swift` 4, `Core/SongState/SongState.swift` 3, `Views/Album/AlbumRowDownloads.swift` 2

Uses: AlbumDownloadAnswer, AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem

Cases: offline, downloading, notDownloaded, failed, skipped

- `var isDownloading: Bool` (Core/Downloads/AlbumDownloadSummary.swift:17)
- `var isFailed: Bool` (Core/Downloads/AlbumDownloadSummary.swift:18)
- `static func make(isOffline: Bool, job: DownloadJobSnapshot?, skipped: Bool = false) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:20)
- `static func of(id: String?, isLocal: Bool, skipped: Bool = false, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:29)
- `static func of(item: MediaItem, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:34)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### allowed (2 types)

- CleanAccess: `Backend/Clean/CleanLibrary.swift:98`
- DownloadReuse: `Core/Downloads/DownloadReuse.swift:4`

### automatic (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:7`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:527`

### failure (5 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:78`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:41`
- CleanRun: `Core/Clean/CleanRun.swift:106`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:25`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:32`

### fraction (5 types)

- AlbumDownloadAnswer: `Core/Downloads/AlbumDownloadSummary.swift:103`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:83`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:45`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### isCompleted (2 types)

- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:24`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:29`

### isDownloading (2 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:670`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:17`

### kind (14 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:23`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:41`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### label (25 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:662`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:5`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Artwork/ImageStore.swift:14`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:525`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:175`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:154`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:20`

### notice (2 types)

- DownloadPlan: `Core/Downloads/DownloadPlan.swift:43`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`

### of (9 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadJobSnapshot.swift:7`
- InitialLetter: `Core/Shared/InitialLetter.swift:4`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:29`, `Core/Downloads/AlbumDownloadSummary.swift:34`

### phase (10 types)

- AlbumDownloadAnswer: `Core/Downloads/AlbumDownloadSummary.swift:101`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:17`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:60`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:37`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:39`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:62`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### progress (11 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:88`
- DownloadJobSnapshot: `Core/Downloads/DownloadJobSnapshot.swift:23`
- DownloadRing: `Views/Album/AlbumActionMenu.swift:147`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:96`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:28`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:404`
- PageTitleSwipe.Slide: `Views/Shared/SwipePager.swift:391`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:76`
- PopupTransitionProgress: `Views/NowPlaying/PopupTransition.swift:59`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:12`
- RowDownloadRing: `Views/Album/AlbumActionMenu.swift:135`

### rank (6 types)

- CoverShade: `Core/Library/AlbumOrder.swift:71`
- DownloadJobRows: `Core/Downloads/DownloadJobSnapshot.swift:36`
- SearchService: `Backend/Search/SearchService.swift:775`
- SocialChartRow: `Views/Social/SocialProfile.swift:689`
- SocialRank: `Views/Social/SocialProfile.swift:679`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:741`

### shown (25 types)

- AlbumDownloadAnswer: `Core/Downloads/AlbumDownloadSummary.swift:102`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:67`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:361`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:22`
- DownloadJobRows: `Core/Downloads/DownloadJobSnapshot.swift:41`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Artwork/ImageStore.swift:71`
- LibrarySongRow: `Views/Library/LibraryHome.swift:486`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:205`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- SongRow: `Views/Album/AlbumSongRow.swift:10`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:19`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### songCount (2 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:6`
- OperationText: `Core/History/OperationText.swift:8`

### songs (23 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:16`
- AlbumSection: `Backend/Models/Models.swift:133`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:38`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:61`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:16`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:267`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:399`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### started (5 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:58`
- AlbumDownloadAnswer: `Core/Downloads/AlbumDownloadSummary.swift:100`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:74`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:155`

### tap (3 types)

- AlbumDownloadAnswer: `Core/Downloads/AlbumDownloadSummary.swift:112`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:48`
- Design.Control: `Core/Shared/Design.swift:19`

### words (5 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:20`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`
