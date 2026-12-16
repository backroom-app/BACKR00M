# Core-NowPlaying

Folder `Backroom/Core/NowPlaying`: 7 files, 9 types, 21 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (3), Core-Search (1).

Its types are used from: Views-NowPlaying (8).

## Files

- `Core/NowPlaying/NowPlayingPlacement.swift`: NowPlayingPlacement
- `Core/NowPlaying/ScrubSnap.swift`: ScrubSnap, ScrubSnap.Step
- `Core/NowPlaying/SkipSwipeZone.swift`: SkipSwipeZone
- `Core/NowPlaying/SongSwipeBar.swift`: SongSwipeBar
- `Core/NowPlaying/TallCoverKey.swift`: TallCoverKey
- `Core/NowPlaying/TrackJump.swift`: TrackJump, TrackJump.Step
- `Core/NowPlaying/WaveformBars.swift`: WaveformBars

## Types

### NowPlayingPlacement (enum)

Declared: `Core/NowPlaying/NowPlayingPlacement.swift:3`

Used by 2 files: `Views/NowPlaying/NowPlayingView+Art.swift` 1, `Views/NowPlaying/NowPlayingView+Layout.swift` 1

Uses: Design, Design.Space

- `static let paneGap: CGFloat` (Core/NowPlaying/NowPlayingPlacement.swift:4)
- `static func paneBottom(barRowTop: CGFloat) -> CGFloat` (Core/NowPlaying/NowPlayingPlacement.swift:6)
- `static let queueArtCenter` (Core/NowPlaying/NowPlayingPlacement.swift:10)
- `static func queueArtShift(artRest: CGRect, headerSlot: CGRect? = nil) -> CGSize` (Core/NowPlaying/NowPlayingPlacement.swift:13)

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

### SkipSwipeZone (enum)

Declared: `Core/NowPlaying/SkipSwipeZone.swift:3`

Used by 1 files: `Views/NowPlaying/LNPopupSkipInstaller.swift` 1

- `static func leavesToScrubber(windowY: CGFloat, scrubberTop: CGFloat?) -> Bool` (Core/NowPlaying/SkipSwipeZone.swift:4)

### SongSwipeBar (enum)

Declared: `Core/NowPlaying/SongSwipeBar.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingView+SongSwap.swift` 4

- `static func slide(textSlide: CGFloat, textSpan: CGFloat, barWidth: CGFloat) -> CGFloat` (Core/NowPlaying/SongSwipeBar.swift:4)
- `static func incomingOffset(toNext: Bool, textSpan: CGFloat, barWidth: CGFloat) -> CGFloat` (Core/NowPlaying/SongSwipeBar.swift:8)
- `static func outgoingOpacity(textSlide: CGFloat, textSpan: CGFloat) -> Double` (Core/NowPlaying/SongSwipeBar.swift:12)
- `static func incomingOpacity(textSlide: CGFloat, textSpan: CGFloat) -> Double` (Core/NowPlaying/SongSwipeBar.swift:16)

### TallCoverKey (enum)

Declared: `Core/NowPlaying/TallCoverKey.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: CatalogMerge

- `static func of(album: String?, artist: String, disc: Int, animated: Bool) -> String` (Core/NowPlaying/TallCoverKey.swift:4)

### TrackJump (enum)

Declared: `Core/NowPlaying/TrackJump.swift:3`

Used by 1 files: `Views/NowPlaying/TrackDestination.swift` 2

- `static func album(inLibrary: Bool, storeID: String?) -> Step` (Core/NowPlaying/TrackJump.swift:11)
- `static func artist(inLibrary: Bool, storeID: String?, name: String) -> Step` (Core/NowPlaying/TrackJump.swift:16)

### TrackJump.Step (enum)

Declared: `Core/NowPlaying/TrackJump.swift:4`

Used by: not traced (another type has the same name).

Cases: library, openThenLookUp, byName, nothing

### WaveformBars (enum)

Declared: `Core/NowPlaying/WaveformBars.swift:3`

Used by 1 files: `Views/NowPlaying/NowPlayingProgressBars.swift` 1

Uses: Design

- `static let quietest: Float` (Core/NowPlaying/WaveformBars.swift:4)
- `static func frames(_ bars: [Float], in rect: CGRect, restWidth: CGFloat) -> [CGRect]` (Core/NowPlaying/WaveformBars.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### follow (14 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:87`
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

### paneBottom (2 types)

- NowPlayingPlacement: `Core/NowPlaying/NowPlayingPlacement.swift:6`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:127`

### queueArtShift (2 types)

- NowPlayingPlacement: `Core/NowPlaying/NowPlayingPlacement.swift:13`
- NowPlayingView: `Views/NowPlaying/NowPlayingView+Art.swift:8`

### reach (2 types)

- LoudnessBars: `Backend/Playback/SongLoudness.swift:6`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:10`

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
