# Views-Search

Folder `Backroom/Views/Search`: 17 files, 12 types, 135 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (29), Core-Shared (28), Backend-Search (21), Debug (12), Backend-State (7), Core-Models (7), Core-Search (4), Views-Album (4), Backend-Modules (3), Backend-Work (3), Views-Library (3), Backend-Library (2), Core-Library (2), Core-Lyrics (2), Core-SongState (2), Views-Artist (2), Backend-Downloads (1), Backend-Import (1), Backend-Lyrics (1), Backend-Playback (1), Backend-Settings (1), Core-Support (1), Views-NowPlaying (1).

Its types are used from: Views-Library (3).

## Files

- `Views/Search/PullDownToOpen.swift`: KeyboardPeek, UIView (extension), View (extension)
- `Views/Search/SearchGenres.swift`: SearchGenres, SearchGenres.Card
- `Views/Search/SearchGlassModel.swift`: SearchGlassInput, SearchGlassModel, SearchGlassPhase
- `Views/Search/SearchView+DebugRows.swift`: SearchView (extension)
- `Views/Search/SearchView+FeatureRow.swift`: SearchView (extension)
- `Views/Search/SearchView+Genres.swift`: SearchView (extension)
- `Views/Search/SearchView+Glass.swift`: SearchView (extension)
- `Views/Search/SearchView+Library.swift`: SearchView (extension)
- `Views/Search/SearchView+Lyrics.swift`: SearchView (extension), SearchView.LyricHit, SearchView.LyricIndex
- `Views/Search/SearchView+Open.swift`: SearchView (extension)
- `Views/Search/SearchView+Playback.swift`: SearchView (extension)
- `Views/Search/SearchView+PullToClose.swift`: SearchView (extension), SearchView.SearchPullKind
- `Views/Search/SearchView+Recents.swift`: SearchView (extension)
- `Views/Search/SearchView+ResultsList.swift`: SearchView (extension)
- `Views/Search/SearchView+Rows.swift`: SearchView (extension)
- `Views/Search/SearchView+ScopeSwipe.swift`: SearchView (extension)
- `Views/Search/SearchView.swift`: SearchSession, SearchView, SearchView.SearchScope

## Types

### KeyboardPeek (class)

Declared: `Views/Search/PullDownToOpen.swift:115`

Used by 2 files: `Views/Library/LibraryView.swift` 1, `Views/Search/SearchView.swift` 1

Uses: LibraryImporter.Phase, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View, Work

- `static let shared` (Views/Search/PullDownToOpen.swift:116)
- `var visibleHeight: CGFloat` (Views/Search/PullDownToOpen.swift:118)
- `private(set) var keyboardTop: CGFloat?` (Views/Search/PullDownToOpen.swift:119)
- `func peek(in view: UIView, onNoHost: () -> Void)` (Views/Search/PullDownToOpen.swift:183)
- `func release()` (Views/Search/PullDownToOpen.swift:219)
- `func checkHandOff()` (Views/Search/PullDownToOpen.swift:231)
- `func cancel()` (Views/Search/PullDownToOpen.swift:241)

### SearchGenres (enum)

Declared: `Views/Search/SearchGenres.swift:4`

Used by 1 files: `Views/Search/SearchView.swift` 3

Uses: MediaItem, VersionedMemo, Work

- `static func peek(version: Int) -> [Card]` (Views/Search/SearchGenres.swift:12)
- `static func load(_ songs: [MediaItem], version: Int) async -> [Card]` (Views/Search/SearchGenres.swift:16)
- `nonisolated static func counts(in songs: [MediaItem]) -> [Card]` (Views/Search/SearchGenres.swift:22)

### SearchGenres.Card (struct)

Declared: `Views/Search/SearchGenres.swift:5`

Used by: not traced (another type has the same name).

Uses: MediaItem, VersionedMemo, Work

- `let name: String` (Views/Search/SearchGenres.swift:6)
- `let count: Int` (Views/Search/SearchGenres.swift:7)

### SearchGlassInput (struct)

Declared: `Views/Search/SearchGlassModel.swift:16`

Used by 2 files: `Views/Search/SearchView+Glass.swift` 2, `Views/Search/SearchView.swift` 1

Uses: SearchGlassModel, SearchGlassPhase

- `var shown` (Views/Search/SearchGlassModel.swift:17)
- `var typing` (Views/Search/SearchGlassModel.swift:18)
- `var loading` (Views/Search/SearchGlassModel.swift:19)
- `var keyboardUp` (Views/Search/SearchGlassModel.swift:20)
- `var suggestionRows` (Views/Search/SearchGlassModel.swift:21)
- `var resultRows` (Views/Search/SearchGlassModel.swift:22)
- `var barHeight` (Views/Search/SearchGlassModel.swift:23)
- `var resultRowHeight` (Views/Search/SearchGlassModel.swift:24)
- `var keyboardOverlap: Double` (Views/Search/SearchGlassModel.swift:25)
- `var availableHeight: Double` (Views/Search/SearchGlassModel.swift:26)

### SearchGlassModel (enum)

Declared: `Views/Search/SearchGlassModel.swift:29`

Used by 2 files: `Views/Search/SearchView+Glass.swift` 2, `Views/Search/SearchView+ScopeSwipe.swift` 3

Uses: SearchGlassInput, SearchGlassPhase

- `static let suggestionRowHeight` (Views/Search/SearchGlassModel.swift:30)
- `static let topMargin` (Views/Search/SearchGlassModel.swift:31)
- `static let smallResultRows` (Views/Search/SearchGlassModel.swift:32)
- `static let scopeShrink` (Views/Search/SearchGlassModel.swift:33)
- `static let scopeGrow` (Views/Search/SearchGlassModel.swift:34)
- `static func phase(for input: SearchGlassInput) -> SearchGlassPhase` (Views/Search/SearchGlassModel.swift:36)
- `static func nextStep(from shown: SearchGlassPhase, toward target: SearchGlassPhase, newQuery: Bool) -> SearchGlassPhase` (Views/Search/SearchGlassModel.swift:51)

### SearchGlassPhase (enum)

Declared: `Views/Search/SearchGlassModel.swift:4`

Used by 2 files: `Views/Search/SearchView+Glass.swift` 2, `Views/Search/SearchView.swift` 1

Uses: SearchGlassInput, SearchGlassModel

Cases: hidden, bar, loadingCircle, results

- `var isResults: Bool` (Views/Search/SearchGlassModel.swift:10)

### SearchSession (enum)

Declared: `Views/Search/SearchView.swift:8`

Used by 2 files: `Views/Library/LibraryView.swift` 1, `Views/Search/SearchView+PullToClose.swift` 2

Uses: AlbumPageDismiss, AlbumZoomGrid, Design, Design.Search, FileStorage, FrameHitchMeter, GlassField, GlassSwitcher, KeyboardPeek, LibraryHit, LibraryState, LocalAlbum, LyricSearchIndex, LyricsService, ModuleRegistry, ModuleSearchSection, Notice, PageSwipeDrag, RecentSearches, SearchGenres, SearchGlassInput, SearchGlassPhase, SearchQuery, SearchRepeat, SearchService, SearchSwipeModel, SearchTapGuardBox, SearchView, SearchView.LyricHit, SearchView.LyricIndex, SearchView.SearchPullKind, SearchView.SearchScope, TouchLog, TrailingSwipeMarker.View, Work

- `static var query` (Views/Search/SearchView.swift:9)
- `static var closedByTap` (Views/Search/SearchView.swift:10)
- `static var moduleRepeat` (Views/Search/SearchView.swift:11)
- `static var moduleSections: [ModuleSearchSection]` (Views/Search/SearchView.swift:12)
- `static func takeCloseReason() -> String` (Views/Search/SearchView.swift:14)

### SearchView (struct)

Declared: `Views/Search/SearchView.swift:20`; extended: `Views/Search/SearchView+DebugRows.swift:5`, `Views/Search/SearchView+FeatureRow.swift:5`, `Views/Search/SearchView+Genres.swift:5`, `Views/Search/SearchView+Glass.swift:5`, `Views/Search/SearchView+Library.swift:5`, `Views/Search/SearchView+Lyrics.swift:5`, `Views/Search/SearchView+Open.swift:5`, `Views/Search/SearchView+Playback.swift:5`, `Views/Search/SearchView+PullToClose.swift:5`, `Views/Search/SearchView+Recents.swift:5`, `Views/Search/SearchView+ResultsList.swift:5`, `Views/Search/SearchView+Rows.swift:5`, `Views/Search/SearchView+ScopeSwipe.swift:5`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, AddressCheck, AlbumDownloads, AlbumPageDismiss, AlbumPresentation, AlbumZoomGrid, AppleSearchRanking, AppleSearchRanking.CatalogItem, ArtistMenu, ArtistPhotoView, ArtworkView, Design, Design.Control, Design.Corner, Design.List, Design.Search, Design.Space, Design.TextSize, ExplicitBadge, FileStorage, FrameHitchMeter, GlassField, GlassFieldBox, GlassRim, GlassSwitcher, KeyboardPeek, LastTouch, LibraryHit, LibraryState, ListFadeMask, LocalAlbum, LyricSearchIndex, LyricsService, MediaItem, ModuleRegistry, ModuleSearchSection, NativeDotsMenu, Notice, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlineArtistView, OnlinePlaylist, OnlinePlaylistView, PageSwipeDrag, Palette, RecentSearches, SearchGenres, SearchGlassInput, SearchGlassModel, SearchGlassPhase, SearchQuery, SearchRepeat, SearchService, SearchService.SearchRow, SearchService.Section, SearchSession, SearchSwipeModel, SearchTapGuardBox, ShareKit, ShareText, SongShown, StartPlayback, TopBarButton, TopBarSize, TouchLog, TrailingSwipeMarker.View, Work

- `func dumpRowsIfAsked()` (Views/Search/SearchView+DebugRows.swift:8)
- `func reposeSnapshotRowsIfPosed()` (Views/Search/SearchView+DebugRows.swift:28)
- `func albumRowSubtitle(_ album: OnlineAlbum) -> String` (Views/Search/SearchView+FeatureRow.swift:29)
- `static func shownByID(_ songs: [MediaItem]) -> [String: SongShown]` (Views/Search/SearchView+FeatureRow.swift:33)
- `func chevron() -> some View` (Views/Search/SearchView+FeatureRow.swift:37)
- `func featureTexts(title: String, subtitle: String, isExplicit: Bool = false, shown: SongShown? = nil) -> some View` (Views/Search/SearchView+FeatureRow.swift:49)
- `func featureRow<Trailing: View>(artworkURL: URL?, title: String, subtitle: String, isExplicit: Bool = false, songID: String? = nil, shown: SongShown? = nil, isArtist: Bool = false, zoomID: String? = nil, trailing: () -> Trailing) -> some View` (Views/Search/SearchView+FeatureRow.swift:68)
- `var genreSection: some View` (Views/Search/SearchView+Genres.swift:7)
- `var glassInput: SearchGlassInput` (Views/Search/SearchView+Glass.swift:32)
- `var noResultsHeight: Double` (Views/Search/SearchView+Glass.swift:54)
- `var keyboardShown: Bool` (Views/Search/SearchView+Glass.swift:59)
- `var switcherBottom: Double` (Views/Search/SearchView+Glass.swift:61)
- `func readMiniBarTop()` (Views/Search/SearchView+Glass.swift:75)
- `var glassPhase: SearchGlassPhase` (Views/Search/SearchView+Glass.swift:88)
- `func morph(toward target: SearchGlassPhase, using spring: Animation = .spring(duration: 0.5, bounce: 0.18))` (Views/Search/SearchView+Glass.swift:90)
- `var searchGlass: some View` (Views/Search/SearchView+Glass.swift:110)
- `var keyboardOverlap: Double` (Views/Search/SearchView+Glass.swift:148)
- `var librarySections: some View` (Views/Search/SearchView+Library.swift:9)
- `var lyricSection: some View` (Views/Search/SearchView+Lyrics.swift:18)
- `func openOnline(_ album: OnlineAlbum, zoomID: String)` (Views/Search/SearchView+Open.swift:18)
- `func openOnlineArtist(_ item: AppleSearchRanking.CatalogItem)` (Views/Search/SearchView+Open.swift:22)
- `func openOnlinePlaylist(_ item: AppleSearchRanking.CatalogItem)` (Views/Search/SearchView+Open.swift:31)
- `func playLocal(_ song: MediaItem)` (Views/Search/SearchView+Playback.swift:6)
- `func playModule(_ song: MediaItem, in section: ModuleSearchSection)` (Views/Search/SearchView+Playback.swift:12)
- `func playCatalog(_ song: MediaItem, queue: [MediaItem])` (Views/Search/SearchView+Playback.swift:19)
- `var playableSongs: [MediaItem]` (Views/Search/SearchView+Playback.swift:39)
- `func pullChanged(_ value: DragGesture.Value)` (Views/Search/SearchView+PullToClose.swift:8)
- `func pullEnded(_ value: DragGesture.Value)` (Views/Search/SearchView+PullToClose.swift:46)
- `func closeByTap()` (Views/Search/SearchView+PullToClose.swift:100)
- `var recentSearches: [String]` (Views/Search/SearchView+Recents.swift:22)
- `func rememberSearch(_ text: String)` (Views/Search/SearchView+Recents.swift:25)
- `var recentSection: some View` (Views/Search/SearchView+Recents.swift:32)
- `func resultsList(height: Double, scrolls: Bool) -> some View` (Views/Search/SearchView+ResultsList.swift:6)
- `var nothingFound: Bool` (Views/Search/SearchView+ResultsList.swift:82)
- `var isLanding: Bool` (Views/Search/SearchView+ResultsList.swift:86)
- `var resultRowCount: Int` (Views/Search/SearchView+ResultsList.swift:97)
- `func addToPlaylistButton(_ items: [MediaItem]) -> some View` (Views/Search/SearchView+Rows.swift:6)
- `func suggestionRow(_ term: String) -> some View` (Views/Search/SearchView+Rows.swift:16)
- `func rowView(_ row: SearchService.SearchRow, shown: [String: SongShown]) -> some View` (Views/Search/SearchView+Rows.swift:89)
- `func kindSubtitle(_ kind: String, artist: String) -> String` (Views/Search/SearchView+Rows.swift:229)
- `func highlighted(_ text: String, base: Color = .white) -> Text` (Views/Search/SearchView+Rows.swift:236)
- `func press(_ action: () -> Void)` (Views/Search/SearchView+ScopeSwipe.swift:6)
- `func swipeScope(_ dx: CGFloat)` (Views/Search/SearchView+ScopeSwipe.swift:26)
- `func endScopeSwipe(_ velocity: CGFloat)` (Views/Search/SearchView+ScopeSwipe.swift:47)
- `func switchScope(to next: SearchScope)` (Views/Search/SearchView+ScopeSwipe.swift:63)
- `var scope: SearchScope` (Views/Search/SearchView.swift:41)
- `var pickedScope: SearchScope` (Views/Search/SearchView.swift:42)
- `var switchingScope` (Views/Search/SearchView.swift:43)
- `var scopeSwitches` (Views/Search/SearchView.swift:44)
- `var query` (Views/Search/SearchView.swift:45)
- `var close` (Views/Search/SearchView.swift:46)
- `var searchFocused: Bool` (Views/Search/SearchView.swift:50)
- `var modules` (Views/Search/SearchView.swift:51)
- `var catalog` (Views/Search/SearchView.swift:52)
- `var libraryHits: [LibraryHit<LocalAlbum>]` (Views/Search/SearchView.swift:53)
- `var moduleSections: [ModuleSearchSection]` (Views/Search/SearchView.swift:54)
- `var moduleSearching` (Views/Search/SearchView.swift:55)
- `var playbackError: Notice?` (Views/Search/SearchView.swift:57)
- `var zoomGrid` (Views/Search/SearchView.swift:59)
- `var glassBottom: Double` (Views/Search/SearchView.swift:60)
- `var resultsAtTop` (Views/Search/SearchView.swift:61)
- `var fieldShown` (Views/Search/SearchView.swift:62)
- `var swipeModel` (Views/Search/SearchView.swift:63)
- `var pullOffset: CGFloat` (Views/Search/SearchView.swift:64)
- `var pullStart: CGPoint?` (Views/Search/SearchView.swift:65)
- `var pulling: SearchPullKind?` (Views/Search/SearchView.swift:66)
- `var edgeOffset: CGFloat` (Views/Search/SearchView.swift:67)
- `var tapGuardBox` (Views/Search/SearchView.swift:68)
- `var dissolving` (Views/Search/SearchView.swift:69)
- `var keyboardUpBeforeEdge` (Views/Search/SearchView.swift:71)
- `var edgeHeldGlass: SearchGlassInput?` (Views/Search/SearchView.swift:72)
- `var resultsAtBottom` (Views/Search/SearchView.swift:73)
- `var miniBarTop: Double` (Views/Search/SearchView.swift:74)
- `var contentTop: Double` (Views/Search/SearchView.swift:75)
- `var scopeDrag` (Views/Search/SearchView.swift:76)
- `let fieldHeight` (Views/Search/SearchView.swift:77)
- `static let rowInsets` (Views/Search/SearchView.swift:78)
- `var keyboardTop: Double` (Views/Search/SearchView.swift:79)
- `var lyricIndex: LyricIndex?` (Views/Search/SearchView.swift:80)
- `var lyricHits: [LyricHit]` (Views/Search/SearchView.swift:82)
- `var typingPaused` (Views/Search/SearchView.swift:83)
- `var availableWidth: CGFloat` (Views/Search/SearchView.swift:84)
- `var shownPhase: SearchGlassPhase` (Views/Search/SearchView.swift:85)
- `var switcherHeight: Double` (Views/Search/SearchView.swift:86)
- `var morphing` (Views/Search/SearchView.swift:87)
- `var queryIsNew` (Views/Search/SearchView.swift:88)
- `var availableHeight: CGFloat` (Views/Search/SearchView.swift:89)
- `var body: some View` (Views/Search/SearchView.swift:97)
- `var recentOnlineRaw` (Views/Search/SearchView.swift:310)
- `var recentLibraryRaw` (Views/Search/SearchView.swift:311)
- `var recentLyricsRaw` (Views/Search/SearchView.swift:312)
- `var editingRecents` (Views/Search/SearchView.swift:313)
- `var genreCards: [SearchGenres.Card]` (Views/Search/SearchView.swift:314)

### SearchView.LyricHit (struct)

Declared: `Views/Search/SearchView+Lyrics.swift:6`

Used by 1 files: `Views/Search/SearchView.swift` 2

Uses: ArtworkView, Design, Design.Space, LyricSearchIndex, MediaItem, SearchService.Section, SearchView.LyricIndex, TrailingSwipeMarker.View

- `let track: MediaItem` (Views/Search/SearchView+Lyrics.swift:7)
- `let line: String` (Views/Search/SearchView+Lyrics.swift:8)
- `var id: String` (Views/Search/SearchView+Lyrics.swift:9)

### SearchView.LyricIndex (struct)

Declared: `Views/Search/SearchView+Lyrics.swift:12`

Used by 1 files: `Views/Search/SearchView.swift` 2

Uses: ArtworkView, Design, Design.Space, LyricSearchIndex, MediaItem, SearchService.Section, SearchView.LyricHit, TrailingSwipeMarker.View

- `let tracks: [MediaItem]` (Views/Search/SearchView+Lyrics.swift:13)
- `let search: LyricSearchIndex` (Views/Search/SearchView+Lyrics.swift:14)

### SearchView.SearchPullKind (enum)

Declared: `Views/Search/SearchView+PullToClose.swift:6`

Used by 1 files: `Views/Search/SearchView.swift` 1

Uses: FrameHitchMeter, LastTouch, SearchSession, SearchSwipeModel, TouchLog

Cases: down, edge, other

### SearchView.SearchScope (enum)

Declared: `Views/Search/SearchView.swift:25`

Used by 3 files: `Views/Search/SearchView+Glass.swift` 1, `Views/Search/SearchView+ResultsList.swift` 1, `Views/Search/SearchView+ScopeSwipe.swift` 3

Uses: AlbumPageDismiss, AlbumZoomGrid, Design, Design.Search, FileStorage, FrameHitchMeter, GlassField, GlassSwitcher, KeyboardPeek, LibraryHit, LibraryState, LocalAlbum, LyricSearchIndex, LyricsService, ModuleRegistry, ModuleSearchSection, Notice, PageSwipeDrag, RecentSearches, SearchGenres, SearchGlassInput, SearchGlassPhase, SearchQuery, SearchRepeat, SearchService, SearchSession, SearchSwipeModel, SearchTapGuardBox, SearchView.LyricHit, SearchView.LyricIndex, SearchView.SearchPullKind, TouchLog, TrailingSwipeMarker.View, Work

Cases: appleMusic, library, lyrics

- `var id: String` (Views/Search/SearchView.swift:30)
- `var title: String` (Views/Search/SearchView.swift:32)

## Extensions here of types from elsewhere

### UIView (a system type)

Extended in: `Views/Search/PullDownToOpen.swift:369`

- `var enclosingScrollView: UIScrollView?` (Views/Search/PullDownToOpen.swift:370)

### View (a system type)

Extended in: `Views/Search/PullDownToOpen.swift:4`

- `func pullDownToOpen(distance: CGFloat, _ onPull: () -> Void) -> some View` (Views/Search/PullDownToOpen.swift:5)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### availableHeight (2 types)

- SearchGlassInput: `Views/Search/SearchGlassModel.swift:26`
- SearchView: `Views/Search/SearchView.swift:89`

### barHeight (3 types)

- GlassField: `Views/Shared/ToolbarChrome.swift:226`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:23`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:63`

### cancel (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:77`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:227`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:639`

### catalog (3 types)

- MediaItem: `Backend/Search/SearchProvider.swift:257`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:75`, `Backend/Modules/ModuleRegistry.swift:86`
- SearchView: `Views/Search/SearchView.swift:52`

### close (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- PresentedSheets: `Views/Shared/PresentedSheets.swift:5`
- SearchView: `Views/Search/SearchView.swift:46`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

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

### counts (3 types)

- OperationText: `Core/History/OperationText.swift:84`
- PlayCount: `Core/Library/PlayHistoryList.swift:17`
- SearchGenres: `Views/Search/SearchGenres.swift:22`

### genreCards (2 types)

- Palette: `Views/Shared/Theme.swift:39`
- SearchView: `Views/Search/SearchView.swift:314`

### keyboardOverlap (2 types)

- SearchGlassInput: `Views/Search/SearchGlassModel.swift:25`
- SearchView: `Views/Search/SearchView+Glass.swift:148`

### keyboardTop (2 types)

- KeyboardPeek: `Views/Search/PullDownToOpen.swift:119`
- SearchView: `Views/Search/SearchView.swift:79`

### line (7 types)

- CommentNotice: `Core/Comments/CommentNotice.swift:36`
- CommentNoticeText: `Core/Comments/CommentNotice.swift:48`
- ImportPace: `Core/Import/ImportPace.swift:88`
- NetworkLedger: `Core/History/NetworkLedger.swift:51`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:6`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:8`
- VersionRow: `Views/History/PlaylistHistoryView.swift:140`

### load (18 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LanternShop: `Backend/Support/Lantern+Shop.swift:40`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### moduleSections (2 types)

- SearchSession: `Views/Search/SearchView.swift:12`
- SearchView: `Views/Search/SearchView.swift:54`

### morph (4 types)

- NativeMiniPlayer: `Views/NowPlaying/NativeNowPlaying.swift:39`
- NativeNowPlayingPresenter: `Views/NowPlaying/NativeNowPlaying.swift:298`
- NowPlayingAnimationController: `Views/NowPlaying/NativeNowPlaying.swift:245`
- SearchView: `Views/Search/SearchView+Glass.swift:90`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:108`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:341`
- Store: `Backend/Store/Cache.swift:102`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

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

### pullOffset (2 types)

- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:31`
- SearchView: `Views/Search/SearchView.swift:64`

### query (5 types)

- RoadTile: `Core/History/RoadLimits.swift:171`
- SchoolSearch: `Core/Models/SchoolSearch.swift:14`
- SearchSession: `Views/Search/SearchView.swift:9`
- SearchView: `Views/Search/SearchView.swift:45`
- SocialSongFind: `Core/Create/SocialSongFind.swift:26`

### release (8 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ArtToy: `Core/Album/ArtToy.swift:53`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:676`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

### scope (2 types)

- SearchView: `Views/Search/SearchView.swift:41`
- TrimManagerView: `Views/Settings/TrimManagerView.swift:10`

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:437`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

### shownByID (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Sections.swift:117`
- SearchView: `Views/Search/SearchView+FeatureRow.swift:33`

### suggestionRowHeight (2 types)

- Design.Search: `Core/Shared/Design.swift:493`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:30`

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

### zoomGrid (3 types)

- LibraryHome: `Views/Library/LibraryHome.swift:89`
- PinnedTile: `Views/Library/LibraryHome.swift:326`
- SearchView: `Views/Search/SearchView.swift:59`
