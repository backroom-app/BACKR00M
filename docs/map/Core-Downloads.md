# Core-Downloads

Folder `Backroom/Core/Downloads`: 5 files, 14 types, 37 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (2), Core-Shared (1).

Its types are used from: Backend-Downloads (9), Views-Album (5), Backend-Library (4), Backend-State (3), Views-QueueTab (2), Core-SongState (1).

## Files

- `Core/Downloads/AlbumDownloadSummary.swift`: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadJobSnapshot, DownloadedVideos, TrackDownloadStatus
- `Core/Downloads/DownloadBatchSnapshot.swift`: DownloadBatchSnapshot
- `Core/Downloads/DownloadJobRows.swift`: DownloadJobRows, DownloadJobRows.Row
- `Core/Downloads/DownloadPlan.swift`: DownloadFailure, DownloadFailure.Kind, DownloadPlan, DownloadResume
- `Core/Downloads/DownloadReuse.swift`: DownloadReuse

## Types

### AlbumDownloadPhase (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:3`

Used by 4 files: `Backend/Downloads/Downloads.swift` 9, `Views/Album/AlbumActionMenu.swift` 1, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumRowDownloads.swift` 8

Uses: AlbumDownloadSummary, AlbumDownloadTap, DownloadFailure, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

Cases: idle, estimating, downloading, downloaded

### AlbumDownloadSummary (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:53`

Used by 1 files: `Backend/Downloads/Downloads.swift` 8

Uses: AlbumDownloadPhase, AlbumDownloadTap, DownloadFailure, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

- `static func tap(_ phase: AlbumDownloadPhase) -> AlbumDownloadTap` (Core/Downloads/AlbumDownloadSummary.swift:54)
- `static func phase(_ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:66)
- `static func shown(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase` (Core/Downloads/AlbumDownloadSummary.swift:73)
- `static func started(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> AlbumDownloadPhase?` (Core/Downloads/AlbumDownloadSummary.swift:80)
- `static func failure(_ statuses: [TrackDownloadStatus]) -> String?` (Core/Downloads/AlbumDownloadSummary.swift:84)
- `static func fraction(_ statuses: [TrackDownloadStatus]) -> Double` (Core/Downloads/AlbumDownloadSummary.swift:89)

### AlbumDownloadTap (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:47`

Used by 1 files: `Backend/Downloads/Downloads.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, DownloadFailure, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

Cases: start, cancel, confirmRemove

### DownloadBatchSnapshot (struct)

Declared: `Core/Downloads/DownloadBatchSnapshot.swift:3`

Used by 2 files: `Backend/Downloads/Downloads.swift` 2, `Views/QueueTab/QueueTabView.swift` 1

- `let id: UUID` (Core/Downloads/DownloadBatchSnapshot.swift:4)
- `let label: String` (Core/Downloads/DownloadBatchSnapshot.swift:5)
- `let songCount: Int` (Core/Downloads/DownloadBatchSnapshot.swift:6)
- `let automatic: Bool` (Core/Downloads/DownloadBatchSnapshot.swift:7)

### DownloadFailure (struct)

Declared: `Core/Downloads/DownloadPlan.swift:4`

Used by 2 files: `Backend/Library/OfflineDownloadManager.swift` 9, `Core/Downloads/AlbumDownloadSummary.swift` 1

Uses: DownloadPlan, DownloadResume, MediaItem, Notice

- `var kind: Kind` (Core/Downloads/DownloadPlan.swift:10)
- `var words: String` (Core/Downloads/DownloadPlan.swift:11)
- `static func of(domain: String, code: Int) -> Kind` (Core/Downloads/DownloadPlan.swift:13)

### DownloadFailure.Kind (enum)

Declared: `Core/Downloads/DownloadPlan.swift:5`

Used by: not traced (another type has the same name).

Uses: DownloadPlan, DownloadResume, MediaItem, Notice

Cases: notFound, outOfSpace

### DownloadJobRows (enum)

Declared: `Core/Downloads/DownloadJobRows.swift:5`

Used by 1 files: `Backend/Downloads/DownloadsForOthers.swift` 2

Uses: DownloadJobSnapshot

- `static let finishedShown` (Core/Downloads/DownloadJobRows.swift:11)
- `static func rank(_ job: DownloadJobSnapshot) -> Int` (Core/Downloads/DownloadJobRows.swift:13)
- `static func shown(_ jobs: [String: DownloadJobSnapshot], title: (String) -> String) -> [Row]` (Core/Downloads/DownloadJobRows.swift:18)

### DownloadJobRows.Row (struct)

Declared: `Core/Downloads/DownloadJobRows.swift:6`

Used by: not traced (another type has the same name).

Uses: DownloadJobSnapshot

- `let id: String` (Core/Downloads/DownloadJobRows.swift:7)
- `let job: DownloadJobSnapshot` (Core/Downloads/DownloadJobRows.swift:8)

### DownloadJobSnapshot (struct)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:10`

Used by 6 files: `Backend/Downloads/Downloads.swift` 4, `Backend/State/LibraryMirrors.swift` 1, `Backend/State/LibraryState.swift` 3, `Backend/State/LibraryStateFiles.swift` 1, `Core/Downloads/DownloadJobRows.swift` 3, `Views/QueueTab/QueueTabView.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadFailure, DownloadPlan, DownloadedVideos, MediaItem, TrackDownloadStatus

- `var progress: Double` (Core/Downloads/AlbumDownloadSummary.swift:11)
- `var isCompleted: Bool` (Core/Downloads/AlbumDownloadSummary.swift:12)
- `var failure: DownloadFailure?` (Core/Downloads/AlbumDownloadSummary.swift:13)

### DownloadPlan (enum)

Declared: `Core/Downloads/DownloadPlan.swift:29`

Used by 3 files: `Backend/Downloads/Downloads.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 10, `Core/Downloads/AlbumDownloadSummary.swift` 1

Uses: DownloadFailure, DownloadResume, MediaItem, Notice

- `static let previewText: Notice` (Core/Downloads/DownloadPlan.swift:30)
- `static func isPreviewOnly(_ item: MediaItem) -> Bool` (Core/Downloads/DownloadPlan.swift:32)
- `static func songs(_ items: [MediaItem]) -> [MediaItem]` (Core/Downloads/DownloadPlan.swift:36)
- `static func starting(_ ids: [String], running: Set<String>) -> [String]` (Core/Downloads/DownloadPlan.swift:40)
- `static func refusal(_ item: MediaItem) -> Notice?` (Core/Downloads/DownloadPlan.swift:45)
- `static func resumeRoute(automatic: Bool?, favorites: Bool?) -> DownloadResume` (Core/Downloads/DownloadPlan.swift:49)
- `static func offersModules(outOfSpace: Int) -> Bool` (Core/Downloads/DownloadPlan.swift:54)
- `static func notice(failed: Int, outOfSpace: Int = 0, hasStreamingSource: Bool, automatic: Bool) -> Notice?` (Core/Downloads/DownloadPlan.swift:58)

### DownloadResume (enum)

Declared: `Core/Downloads/DownloadPlan.swift:23`

Used by: no other file.

Uses: DownloadFailure, DownloadPlan, MediaItem, Notice

Cases: drop, batch, favoritesSong

### DownloadReuse (enum)

Declared: `Core/Downloads/DownloadReuse.swift:3`

Used by 1 files: `Backend/Library/OfflineDownloadManager.swift` 1

- `static func allowed(source: URL, into folder: URL, soundSame: Bool?) -> Bool` (Core/Downloads/DownloadReuse.swift:4)

### DownloadedVideos (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:105`

Used by 2 files: `Backend/Downloads/DownloadsForOthers.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadFailure, DownloadJobSnapshot, DownloadPlan, MediaItem, TrackDownloadStatus

- `static func localIDs(remap: [String: String], isVideo: (String) -> Bool, localID: (String) -> String) -> Set<String>` (Core/Downloads/AlbumDownloadSummary.swift:106)
- `static func countsAsDuplicate(isVideo: Bool) -> Bool` (Core/Downloads/AlbumDownloadSummary.swift:110)

### TrackDownloadStatus (enum)

Declared: `Core/Downloads/AlbumDownloadSummary.swift:16`

Used by 4 files: `Backend/Downloads/Downloads.swift` 7, `Core/SongState/SongState.swift` 3, `Views/Album/AlbumDetailView.swift` 1, `Views/Album/AlbumRowDownloads.swift` 4

Uses: AlbumDownloadPhase, AlbumDownloadSummary, AlbumDownloadTap, DownloadFailure, DownloadJobSnapshot, DownloadPlan, DownloadedVideos, MediaItem

Cases: offline, downloading, notDownloaded, failed, skipped

- `var isDownloading: Bool` (Core/Downloads/AlbumDownloadSummary.swift:23)
- `var isFailed: Bool` (Core/Downloads/AlbumDownloadSummary.swift:24)
- `static func make(isOffline: Bool, job: DownloadJobSnapshot?, skipped: Bool = false) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:26)
- `static func of(id: String?, isLocal: Bool, skipped: Bool = false, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:35)
- `static func of(item: MediaItem, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus` (Core/Downloads/AlbumDownloadSummary.swift:40)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### allowed (2 types)

- CleanAccess: `Backend/Clean/CleanLibrary.swift:98`
- DownloadReuse: `Core/Downloads/DownloadReuse.swift:4`

### automatic (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:7`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:524`

### countsAsDuplicate (2 types)

- AlbumDownloads: `Backend/Downloads/DownloadsForOthers.swift:13`
- DownloadedVideos: `Core/Downloads/AlbumDownloadSummary.swift:110`

### failure (5 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:84`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:40`
- CleanRun: `Core/Clean/CleanRun.swift:106`
- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:13`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`

### fraction (4 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:16`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:89`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:44`, `Backend/Downloads/Downloads.swift:54`
- PagerProgress: `Views/Shared/SwipePager.swift:6`

### isCompleted (2 types)

- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:12`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:29`

### isDownloading (2 types)

- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:667`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:23`

### isPreviewOnly (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:71`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:32`

### kind (14 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:23`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- DownloadFailure: `Core/Downloads/DownloadPlan.swift:10`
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

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:661`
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
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:522`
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
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:26`

### notice (2 types)

- DownloadPlan: `Core/Downloads/DownloadPlan.swift:58`
- PlayFailureReport: `Core/Playback/PlainReason.swift:6`

### of (9 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- DownloadFailure: `Core/Downloads/DownloadPlan.swift:13`
- InitialLetter: `Core/Shared/InitialLetter.swift:4`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:35`, `Core/Downloads/AlbumDownloadSummary.swift:40`

### phase (9 types)

- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:14`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:41`
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:66`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:36`, `Backend/Downloads/Downloads.swift:50`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:64`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:88`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:22`
- NativeMorphState: `Views/NowPlaying/NativeNowPlaying.swift:15`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:36`

### progress (12 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:115`
- AlbumDownloads: `Backend/Downloads/DownloadsForOthers.swift:31`
- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:11`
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
- DownloadJobRows: `Core/Downloads/DownloadJobRows.swift:13`
- SearchService: `Backend/Search/SearchService.swift:775`
- SocialChartRow: `Views/Social/SocialProfile.swift:689`
- SocialRank: `Views/Social/SocialProfile.swift:679`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:741`

### shown (25 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:73`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:58`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:361`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:29`
- DownloadJobRows: `Core/Downloads/DownloadJobRows.swift:18`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Artwork/ImageStore.swift:71`
- LibrarySongRow: `Views/Library/LibraryHome.swift:486`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:232`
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

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:40`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:63`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:87`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:36`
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
- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:80`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:62`
- CleanRun: `Core/Clean/CleanRun.swift:112`
- SessionRecorder.Restored: `Backend/History/SessionRecorder.swift:155`

### tap (3 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:54`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:66`
- Design.Control: `Core/Shared/Design.swift:19`

### words (5 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- DownloadFailure: `Core/Downloads/DownloadPlan.swift:11`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`
