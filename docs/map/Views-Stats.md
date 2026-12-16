# Views-Stats

Folder `Backroom/Views/Stats`: 4 files, 8 types, 37 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (26), Core-Shared (13), Core-Stats (10), Views-History (4), Views-Artist (3), Views-Library (3), Views-Onboarding (3), Backend-History (2), Core-Library (2), Debug (2), Backend-LastFM (1), Backend-Library (1), Backend-Playback (1), Backend-Settings (1), Backend-State (1), Core-History (1), Core-Models (1), Core-Support (1), Views-Album (1), Views-NowPlaying (1), Views-Settings (1).

Its types are used from: Views-Album (2), App (1), Views-Shared (1).

## Files

- `Views/Stats/HorizontalPageSwipe.swift`: HorizontalPageSwipe, HorizontalPageSwipe.Coordinator, HorizontalPageSwipe.LostSwipeLoggingPan, View (extension)
- `Views/Stats/RadioView.swift`: RadioView, StatsChromeState
- `Views/Stats/StatsGraph.swift`: StatsGraphKind, StatsGraphView
- `Views/Stats/StatsPageDots.swift`: StatsPageDots

## Types

### HorizontalPageSwipe (struct)

Declared: `Views/Stats/HorizontalPageSwipe.swift:18`

Used by 1 files: `Views/Album/AlbumPageHost.swift` 1

Uses: PageSwipeStart, ReorderLock, TouchLog, TrailingSwipeMarker, TrailingSwipeMarker.View

- `let pageCount: Int` (Views/Stats/HorizontalPageSwipe.swift:19)
- `var axis: Axis` (Views/Stats/HorizontalPageSwipe.swift:20)
- `var rowsSwipe` (Views/Stats/HorizontalPageSwipe.swift:21)
- `var catching: (() -> Bool)?` (Views/Stats/HorizontalPageSwipe.swift:22)
- `var hasPage: ((CGFloat) -> Bool)?` (Views/Stats/HorizontalPageSwipe.swift:23)
- `var onVertical: ((CGFloat, CGFloat) -> Void)?` (Views/Stats/HorizontalPageSwipe.swift:24)
- `let onChanged: (CGFloat) -> Void` (Views/Stats/HorizontalPageSwipe.swift:25)
- `let onEnded: (CGFloat) -> Void` (Views/Stats/HorizontalPageSwipe.swift:26)
- `func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator` (Views/Stats/HorizontalPageSwipe.swift:28)
- `func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer` (Views/Stats/HorizontalPageSwipe.swift:30)
- `func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context)` (Views/Stats/HorizontalPageSwipe.swift:39)
- `func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context)` (Views/Stats/HorizontalPageSwipe.swift:52)

### HorizontalPageSwipe.Coordinator (class)

Declared: `Views/Stats/HorizontalPageSwipe.swift:73`

Used by: not traced (another type has the same name).

Uses: HorizontalPageSwipe.LostSwipeLoggingPan, PageSwipeStart, ReorderLock, TouchLog, TrailingSwipeMarker, TrailingSwipeMarker.View

- `var pageCount` (Views/Stats/HorizontalPageSwipe.swift:74)
- `var axis: Axis` (Views/Stats/HorizontalPageSwipe.swift:75)
- `var rowsSwipe` (Views/Stats/HorizontalPageSwipe.swift:76)
- `var catching: (() -> Bool)?` (Views/Stats/HorizontalPageSwipe.swift:77)
- `var hasPage: ((CGFloat) -> Bool)?` (Views/Stats/HorizontalPageSwipe.swift:78)
- `var anyDirection` (Views/Stats/HorizontalPageSwipe.swift:79)
- `func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool` (Views/Stats/HorizontalPageSwipe.swift:81)
- `func gestureRecognizer(_ gesture: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool` (Views/Stats/HorizontalPageSwipe.swift:126)

### HorizontalPageSwipe.LostSwipeLoggingPan (class)

Declared: `Views/Stats/HorizontalPageSwipe.swift:132`

Used by 1 files: `Views/Album/AlbumPageHost.swift` 1

Uses: PageSwipeStart, ReorderLock, TouchLog, TrailingSwipeMarker, TrailingSwipeMarker.View

- `var axis: Axis` (Views/Stats/HorizontalPageSwipe.swift:133)
- `override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent)` (Views/Stats/HorizontalPageSwipe.swift:138)
- `override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent)` (Views/Stats/HorizontalPageSwipe.swift:143)
- `override func reset()` (Views/Stats/HorizontalPageSwipe.swift:149)

### RadioView (struct)

Declared: `Views/Stats/RadioView.swift:59`

Used by 1 files: `App/ContentView.swift` 1

Uses: AddToPlaylist, AlbumStats, AppRouter, ArtistPageView, ArtistPhotoView, ArtistStats, ArtworkGridTile, ArtworkView, BackendSettingsView, Design, Design.Control, Design.Space, Design.Stats, Design.TextSize, HistoryJump, HistoryMapView, HistorySessionPlays, HistoryStore, LastFMClient, LibraryChangesView, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, ModSettings, NativeDotsMenu, NotCountedMark, Notice, PageSwipeHaptic, PageSwipeState, PageTitleSwipe, PlayArt, PlayHistory, PlayHistoryEntry, SafeLog, SettingsTopBarButton, ShareKit, ShareText, SlidingPageTitle, SongStats, StartPlayback, StatNumberRow, StatsChromeState, StatsDay, StatsGraphKind, StatsGraphView, StatsPageDots, StatsSummary, StatsSwipeTip, StatsWindow, TileGrid, TileGridView, TopBarButton, TouchLog, TrailingSwipeMarker.View

- `var body: some View` (Views/Stats/RadioView.swift:179)

### StatsChromeState (class)

Declared: `Views/Stats/RadioView.swift:9`

Used by: no other file.

Uses: AddToPlaylist, AlbumStats, AppRouter, ArtistPageView, ArtistPhotoView, ArtistStats, ArtworkGridTile, ArtworkView, BackendSettingsView, Design, Design.Control, Design.Space, Design.Stats, Design.TextSize, HistoryJump, HistoryMapView, HistorySessionPlays, HistoryStore, LastFMClient, LibraryChangesView, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, ModSettings, NativeDotsMenu, NotCountedMark, Notice, PageSwipeHaptic, PageSwipeState, PageTitleSwipe, PlayArt, PlayHistory, PlayHistoryEntry, RadioView, SafeLog, SettingsTopBarButton, ShareKit, ShareText, SlidingPageTitle, SongStats, StartPlayback, StatNumberRow, StatsDay, StatsGraphKind, StatsGraphView, StatsPageDots, StatsSummary, StatsSwipeTip, StatsWindow, TileGrid, TileGridView, TopBarButton, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Stats/RadioView.swift:10)
- `private(set) var hidden` (Views/Stats/RadioView.swift:11)
- `func setHidden(_ newValue: Bool)` (Views/Stats/RadioView.swift:12)

### StatsGraphKind (enum)

Declared: `Views/Stats/StatsGraph.swift:3`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, ReorderLock, StatsDay, StatsGraphHold, StatsGraphView, StatsLook, StatsRanked, StatsWindow, TopBarSize, TrailingSwipeMarker.View

Cases: overview, artists, albums, songs

### StatsGraphView (struct)

Declared: `Views/Stats/StatsGraph.swift:7`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, ReorderLock, StatsDay, StatsGraphHold, StatsGraphKind, StatsLook, StatsRanked, StatsWindow, TopBarSize, TrailingSwipeMarker.View

- `let days: [StatsDay]` (Views/Stats/StatsGraph.swift:8)
- `let kind: StatsGraphKind` (Views/Stats/StatsGraph.swift:9)
- `let window: StatsWindow` (Views/Stats/StatsGraph.swift:10)
- `var onHold: ((StatsDay) -> Void)?` (Views/Stats/StatsGraph.swift:11)
- `var body: some View` (Views/Stats/StatsGraph.swift:48)

### StatsPageDots (struct)

Declared: `Views/Stats/StatsPageDots.swift:5`

Used by 2 files: `Views/Shared/SwipePager.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: AppRouter, Design, Design.Stats, PageDotsPlacement, PageSwipeState, PopupTransitionProgress, TrailingSwipeMarker.View

- `let count: Int` (Views/Stats/StatsPageDots.swift:6)
- `let index: Int` (Views/Stats/StatsPageDots.swift:7)
- `let swipe: PageSwipeState` (Views/Stats/StatsPageDots.swift:8)
- `var body: some View` (Views/Stats/StatsPageDots.swift:16)

## Extensions here of types from elsewhere

### View (a system type)

Extended in: `Views/Stats/HorizontalPageSwipe.swift:9`

- `func pageSwipe(pageCount: Int, axis: Axis = .horizontal, rowsSwipe: Bool = false, catching: (() -> Bool)? = nil, hasPage: ((CGFloat) -> Bool)? = nil, onVertical: ((CGFloat, CGFloat) -> Void)? = nil, onChanged: (CGFloat) -> Void, onEnded: (CGFloat) -> Void) -> some View` (Views/Stats/HorizontalPageSwipe.swift:10)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### axis (5 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:20`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:75`
- HorizontalPageSwipe.LostSwipeLoggingPan: `Views/Stats/HorizontalPageSwipe.swift:133`
- PageSwipeShift: `Views/Shared/SwipePager.swift:255`
- SwipePager: `Views/Shared/SwipePager.swift:21`

### catching (2 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:22`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:77`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- NoteMorph: `Core/Shared/NoteMorph.swift:11`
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

### days (7 types)

- HistoryMapBubbles: `Views/History/HistoryMapPieces.swift:5`
- InboxNotices: `Core/Models/InboxNotices.swift:84`
- MapDays: `Core/History/MapDays.swift:34`
- PlayStats: `Core/Stats/PlayStats.swift:115`
- SocialRecap: `Views/Social/SocialSample.swift:93`
- StatsDaily: `Backend/History/StatsDaily.swift:22`
- StatsGraphView: `Views/Stats/StatsGraph.swift:8`

### gestureRecognizer (2 types)

- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:126`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:173`

### gestureRecognizerShouldBegin (2 types)

- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:81`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:151`

### hasPage (3 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:23`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:78`
- PageSwipeStart: `Views/Shared/PageSwipeLanding.swift:60`

### hidden (5 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- HomeChrome: `Core/Library/HomePage.swift:91`
- LibraryChromeState: `Views/Library/LibraryView.swift:56`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:103`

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
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:85`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### pageCount (2 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:19`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:74`

### rowsSwipe (3 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:268`
- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:21`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:76`

### setHidden (2 types)

- LibraryChromeState: `Views/Library/LibraryView.swift:63`
- StatsChromeState: `Views/Stats/RadioView.swift:12`

### swipe (3 types)

- SlidingPageTitle: `Views/Shared/SwipePager.swift:427`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:480`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:8`

### window (5 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- ImportPace: `Core/Import/ImportPace.swift:4`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:72`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:10`
