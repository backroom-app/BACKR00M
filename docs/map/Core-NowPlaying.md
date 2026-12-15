# Core-NowPlaying

Folder `Backroom/Core/NowPlaying`: 4 files, 5 types, 14 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (3), Core-Search (1).

Its types are used from: Views-NowPlaying (5).

## Files

- `Core/NowPlaying/NowPlayingPlacement.swift`: NowPlayingPlacement
- `Core/NowPlaying/ScrubSnap.swift`: ScrubSnap, ScrubSnap.Step
- `Core/NowPlaying/TallCoverKey.swift`: TallCoverKey
- `Core/NowPlaying/WaveformBars.swift`: WaveformBars

## Types

### NowPlayingPlacement (enum)

Declared: `Core/NowPlaying/NowPlayingPlacement.swift:3`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Art.swift` 1, `Views/NowPlaying/NowPlayingView+Layout.swift` 1

Uses: Design, Design.Space

- `static let paneGap: CGFloat` (Core/NowPlaying/NowPlayingPlacement.swift:4)
- `static func paneBottom(barRowTop: CGFloat) -> CGFloat` (Core/NowPlaying/NowPlayingPlacement.swift:6)
- `static let queueArtCenter` (Core/NowPlaying/NowPlayingPlacement.swift:10)
- `static func queueArtShift(artRest: CGRect) -> CGSize` (Core/NowPlaying/NowPlayingPlacement.swift:13)

### ScrubSnap (struct)

Declared: `Core/NowPlaying/ScrubSnap.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 2

- `let start: Double` (Core/NowPlaying/ScrubSnap.swift:9)
- `let reach: Double` (Core/NowPlaying/ScrubSnap.swift:10)
- `init(start: Double, reach: Double)` (Core/NowPlaying/ScrubSnap.swift:14)
- `var zone: Double` (Core/NowPlaying/ScrubSnap.swift:19)
- `mutating func follow(_ raw: Double) -> Step` (Core/NowPlaying/ScrubSnap.swift:23)

### ScrubSnap.Step (struct)

Declared: `Core/NowPlaying/ScrubSnap.swift:4`

Used by: not traced (another type has the same name).

- `let value: Double` (Core/NowPlaying/ScrubSnap.swift:5)
- `let buzz: Bool` (Core/NowPlaying/ScrubSnap.swift:6)

### TallCoverKey (enum)

Declared: `Core/NowPlaying/TallCoverKey.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: CatalogMerge

- `static func of(album: String?, artist: String, disc: Int, animated: Bool) -> String` (Core/NowPlaying/TallCoverKey.swift:4)

### WaveformBars (enum)

Declared: `Core/NowPlaying/WaveformBars.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: Design

- `static let quietest: Float` (Core/NowPlaying/WaveformBars.swift:4)
- `static func frames(_ bars: [Float], in rect: CGRect, restWidth: CGFloat) -> [CGRect]` (Core/NowPlaying/WaveformBars.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### follow (15 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- BottomStack: `Core/Shared/BottomStack.swift:94`
- CleanRun: `Core/Clean/CleanRun.swift:115`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:84`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:22`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### frames (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:220`
- DemucsLayout: `Core/Clean/DemucsLayout.swift:7`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:242`
- MCUIArtworkSwipeArea: `Views/MCUIHost/MCUIMount.swift:385`
- WaveformBars: `Core/NowPlaying/WaveformBars.swift:6`

### of (16 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CommentMatch: `Core/Comments/CommentMatch.swift:28`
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

### paneBottom (2 types)

- NowPlayingPlacement: `Core/NowPlaying/NowPlayingPlacement.swift:6`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:127`

### queueArtShift (2 types)

- NowPlayingPlacement: `Core/NowPlaying/NowPlayingPlacement.swift:13`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Art.swift:8`

### reach (2 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:6`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:10`

### start (25 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:25`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:122`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:221`
- Lantern: `Backend/Support/Lantern+Device.swift:68`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- PushDevices: `Backend/Support/PushDevices.swift:18`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:311`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:119`

### value (17 types)

- CoverColorsVersion: `Backend/Library/CoverColors.swift:7`
- LRUCache: `Core/Shared/LRUCache.swift:27`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:90`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- Shelf: `Backend/Store/Cache.swift:333`, `Backend/Store/Cache.swift:353`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:116`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:114`
