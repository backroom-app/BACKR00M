# Views-Stats

Folder `Backroom/Views/Stats`: 4 files, 11 types, 50 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (25), Core-Shared (15), Backend-Library (10), Backend-Create (3), Core-Library (3), Debug (3), Views-Artist (3), Views-History (3), Views-Library (3), Views-Onboarding (3), Backend-History (1), Backend-LastFM (1), Backend-Playback (1), Backend-State (1), Backend-Support (1), Core-Models (1), Core-Stats (1), Core-Support (1), Views-Album (1), Views-NowPlaying (1), Views-Settings (1).

Its types are used from: Views-Album (2), App (1), Views-Shared (1).

## Files

- `Views/Stats/HorizontalPageSwipe.swift`: HorizontalPageSwipe, HorizontalPageSwipe.Coordinator, HorizontalPageSwipe.LostSwipeLoggingPan, View (extension)
- `Views/Stats/RadioView.swift`: RadioView, StatsChromeState
- `Views/Stats/StatsGraph.swift`: StatsDaily, StatsDay, StatsGraphKind, StatsGraphView, StatsRanked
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

Declared: `Views/Stats/RadioView.swift:56`

Used by 1 files: `App/ContentView.swift` 1

Uses: AddToPlaylist, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, BackendSettingsView, Design, Design.Control, Design.Page, Design.Space, Design.Stats, Design.TextSize, HistoryJump, HistorySessionPlays, HistoryStore, LastFMClient, LibraryChangesView, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, NativeDotsMenu, NotCountedMark, Notice, PageSwipeHaptic, PageSwipeState, PageTitleSwipe, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, SafeLog, ShareKit, ShareText, SlidingPageTitle, SocialFriends.State, StartPlayback, StatNumberRow, StatsChromeState, StatsDaily, StatsDay, StatsGraphKind, StatsGraphView, StatsPageDots, StatsSwipeTip, TileGrid, TileGridView, TopBarButton, TouchLog, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/Stats/RadioView.swift:172)

### StatsChromeState (class)

Declared: `Views/Stats/RadioView.swift:9`

Used by: no other file.

Uses: AddToPlaylist, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, BackendSettingsView, Design, Design.Control, Design.Page, Design.Space, Design.Stats, Design.TextSize, HistoryJump, HistorySessionPlays, HistoryStore, LastFMClient, LibraryChangesView, LibraryState, LocalAlbum, LocalAlbumView, MediaItem, MediaLibrary, NativeDotsMenu, NotCountedMark, Notice, PageSwipeHaptic, PageSwipeState, PageTitleSwipe, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.AlbumStats, PlayHistoryStore.ArtistStats, PlayHistoryStore.SongStats, PlayHistoryStore.StatsSummary, PlayHistoryStore.StatsWindow, RadioView, SafeLog, ShareKit, ShareText, SlidingPageTitle, SocialFriends.State, StartPlayback, StatNumberRow, StatsDaily, StatsDay, StatsGraphKind, StatsGraphView, StatsPageDots, StatsSwipeTip, TileGrid, TileGridView, TopBarButton, TouchLog, TrailingSwipeMarker.View, Work

- `static let shared` (Views/Stats/RadioView.swift:10)
- `private(set) var hidden` (Views/Stats/RadioView.swift:11)
- `func setHidden(_ newValue: Bool)` (Views/Stats/RadioView.swift:12)

### StatsDaily (enum)

Declared: `Views/Stats/StatsGraph.swift:23`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow, ReorderLock, SocialFriends.State, StatsDay, StatsGraphHold, StatsGraphKind, StatsGraphView, StatsLook, StatsRanked, TopBarSize, TrailingSwipeMarker.View

- `static let maxBars` (Views/Stats/StatsGraph.swift:24)
- `static func days(entries: [PlayHistoryEntry], window: PlayHistoryStore.StatsWindow, now: Date = Date()) -> [StatsDay]` (Views/Stats/StatsGraph.swift:40)

### StatsDay (struct)

Declared: `Views/Stats/StatsGraph.swift:9`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow, ReorderLock, SocialFriends.State, StatsDaily, StatsGraphHold, StatsGraphKind, StatsGraphView, StatsLook, StatsRanked, TopBarSize, TrailingSwipeMarker.View

- `let id: Int` (Views/Stats/StatsGraph.swift:10)
- `let start: Date` (Views/Stats/StatsGraph.swift:11)
- `let end: Date` (Views/Stats/StatsGraph.swift:12)
- `let seconds: Double` (Views/Stats/StatsGraph.swift:13)
- `let artists: [StatsRanked]` (Views/Stats/StatsGraph.swift:14)
- `let albums: [StatsRanked]` (Views/Stats/StatsGraph.swift:15)
- `let songs: [StatsRanked]` (Views/Stats/StatsGraph.swift:16)
- `var range: DateInterval` (Views/Stats/StatsGraph.swift:18)

### StatsGraphKind (enum)

Declared: `Views/Stats/StatsGraph.swift:84`

Used by 1 files: `Views/Stats/RadioView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow, ReorderLock, SocialFriends.State, StatsDaily, StatsDay, StatsGraphHold, StatsGraphView, StatsLook, StatsRanked, TopBarSize, TrailingSwipeMarker.View

Cases: overview, artists, albums, songs

### StatsGraphView (struct)

Declared: `Views/Stats/StatsGraph.swift:88`

Used by 1 files: `Views/Stats/RadioView.swift` 2

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow, ReorderLock, SocialFriends.State, StatsDaily, StatsDay, StatsGraphHold, StatsGraphKind, StatsLook, StatsRanked, TopBarSize, TrailingSwipeMarker.View

- `let days: [StatsDay]` (Views/Stats/StatsGraph.swift:89)
- `let kind: StatsGraphKind` (Views/Stats/StatsGraph.swift:90)
- `let window: PlayHistoryStore.StatsWindow` (Views/Stats/StatsGraph.swift:91)
- `var onHold: ((StatsDay) -> Void)?` (Views/Stats/StatsGraph.swift:92)
- `var body: some View` (Views/Stats/StatsGraph.swift:129)

### StatsPageDots (struct)

Declared: `Views/Stats/StatsPageDots.swift:5`

Used by 2 files: `Views/Shared/SwipePager.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: AppRouter, BottomStack, Design, Design.Stats, MiniBarFrame, PageDotsPlacement, PageSwipeState, PopupTransitionProgress, SocialFriends.State, TouchLog, TrailingSwipeMarker.View

- `let count: Int` (Views/Stats/StatsPageDots.swift:6)
- `let index: Int` (Views/Stats/StatsPageDots.swift:7)
- `let swipe: PageSwipeState` (Views/Stats/StatsPageDots.swift:8)
- `var body: some View` (Views/Stats/StatsPageDots.swift:18)

### StatsRanked (struct)

Declared: `Views/Stats/StatsGraph.swift:3`

Used by: no other file.

Uses: ArtistPhotoView, ArtworkView, Design, Design.Space, Design.Stats, Design.TextSize, PictureCardLook, PictureCardShape, PlayHistoryEntry, PlayHistoryStore, PlayHistoryStore.StatsWindow, ReorderLock, SocialFriends.State, StatsDaily, StatsDay, StatsGraphHold, StatsGraphKind, StatsGraphView, StatsLook, TopBarSize, TrailingSwipeMarker.View

- `let name: String` (Views/Stats/StatsGraph.swift:4)
- `let plays: Int` (Views/Stats/StatsGraph.swift:5)
- `let artworkURL: URL?` (Views/Stats/StatsGraph.swift:6)

## Extensions here of types from elsewhere

### View (a system type)

Extended in: `Views/Stats/HorizontalPageSwipe.swift:9`

- `func pageSwipe(pageCount: Int, axis: Axis = .horizontal, rowsSwipe: Bool = false, catching: (() -> Bool)? = nil, hasPage: ((CGFloat) -> Bool)? = nil, onVertical: ((CGFloat, CGFloat) -> Void)? = nil, onChanged: (CGFloat) -> Void, onEnded: (CGFloat) -> Void) -> some View` (Views/Stats/HorizontalPageSwipe.swift:10)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albums (12 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:130`
- LibraryState: `Backend/State/LibraryState.swift:229`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- SearchService: `Backend/Search/SearchService.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:345`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:84`
- StatsDay: `Views/Stats/StatsGraph.swift:15`

### artists (13 types)

- Album: `Backend/Models/Models.swift:78`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1723`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:62`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:198`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Views/Stats/StatsGraph.swift:14`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### axis (5 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:20`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:75`
- HorizontalPageSwipe.LostSwipeLoggingPan: `Views/Stats/HorizontalPageSwipe.swift:133`
- PageSwipeShift: `Views/Shared/SwipePager.swift:255`
- SwipePager: `Views/Shared/SwipePager.swift:21`

### catching (2 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:22`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:77`

### count (17 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:195`
- LRUCache: `Backend/Store/LRUCache.swift:15`
- LibraryListsMemo.ArtistRow: `Views/Library/LibraryListsView.swift:14`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### days (3 types)

- SocialRecap: `Views/Social/SocialSample.swift:74`
- StatsDaily: `Views/Stats/StatsGraph.swift:40`
- StatsGraphView: `Views/Stats/StatsGraph.swift:89`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:275`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1040`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Views/Stats/StatsGraph.swift:12`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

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

### hidden (4 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- LibraryChromeState: `Views/Library/LibraryView.swift:55`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

### index (5 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:281`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:84`

### kind (12 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:29`
- AppDataRegistry.Change: `Backend/Store/AppDataRegistry.swift:23`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:82`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:41`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:90`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### pageCount (2 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:19`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:74`

### plays (10 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:118`
- ListeningSession: `Core/History/ListeningSession.swift:41`
- PlayHistoryStore: `Backend/Library/PlayHistoryStore.swift:23`
- PlaySession: `Core/History/PlaySessions.swift:6`
- PlaySessions.Key: `Core/History/PlaySessions.swift:23`
- SocialChartSong: `Views/Social/SocialSample.swift:145`
- SocialListener: `Views/Social/SocialSample.swift:151`
- SocialRecap: `Views/Social/SocialSample.swift:76`
- SocialRecapTrack: `Views/Social/SocialSample.swift:59`
- StatsRanked: `Views/Stats/StatsGraph.swift:5`

### range (2 types)

- HistoryJump: `Views/History/HistorySessionPlays.swift:5`
- StatsDay: `Views/Stats/StatsGraph.swift:18`

### rowsSwipe (2 types)

- HorizontalPageSwipe: `Views/Stats/HorizontalPageSwipe.swift:21`
- HorizontalPageSwipe.Coordinator: `Views/Stats/HorizontalPageSwipe.swift:76`

### seconds (10 types)

- BarWatch.Move: `Core/Shared/BarMotion.swift:44`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:203`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:187`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:194`
- PlayedStats: `Backend/Library/PlayHistoryStore.swift:10`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Views/Stats/StatsGraph.swift:13`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`

### setHidden (2 types)

- LibraryChromeState: `Views/Library/LibraryView.swift:62`
- StatsChromeState: `Views/Stats/RadioView.swift:12`

### songs (22 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:54`
- AlbumSection: `Backend/Models/Models.swift:133`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:78`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:103`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:10`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:230`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:344`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:153`
- StatsDay: `Views/Stats/StatsGraph.swift:16`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:188`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Store/ImageStore.swift:249`
- Lantern: `Backend/Support/Lantern+Device.swift:59`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:308`
- StatsDay: `Views/Stats/StatsGraph.swift:11`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### swipe (3 types)

- SlidingPageTitle: `Views/Shared/SwipePager.swift:427`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:478`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:8`

### window (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:41`
- SessionArtists: `Core/History/SessionArtists.swift:12`
- StatsGraphView: `Views/Stats/StatsGraph.swift:91`
