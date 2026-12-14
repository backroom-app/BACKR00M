# Views-Search

Folder `Backroom/Views/Search`: 4 files, 9 types, 38 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (14), Core-Shared (11), Backend-Search (10), Debug (4), Views-Album (4), Backend-Work (3), Core-Search (3), Views-Library (3), Backend-Modules (2), Core-Library (2), Core-Models (2), Views-Artist (2), Backend-Downloads (1), Backend-Import (1), Backend-Library (1), Backend-Lyrics (1), Backend-Playback (1), Backend-Settings (1), Backend-State (1), Core-Lyrics (1), Core-SongState (1), Core-Support (1), Views-NowPlaying (1).

Its types are used from: Views-Library (3).

## Files

- `Views/Search/PullDownToOpen.swift`: KeyboardPeek, UIView (extension), View (extension)
- `Views/Search/SearchGenres.swift`: SearchGenres, SearchGenres.Card
- `Views/Search/SearchGlassModel.swift`: SearchGlassInput, SearchGlassModel, SearchGlassPhase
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

Used by 1 files: `Views/Search/SearchView.swift` 3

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

Used by 1 files: `Views/Search/SearchView.swift` 5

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

Used by 1 files: `Views/Search/SearchView.swift` 3

Uses: SearchGlassInput, SearchGlassModel

Cases: hidden, bar, loadingCircle, results

- `var isResults: Bool` (Views/Search/SearchGlassModel.swift:10)

### SearchSession (enum)

Declared: `Views/Search/SearchView.swift:8`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, AddressCheck, AlbumDownloads, AlbumPageDismiss, AlbumPresentation, AlbumZoomGrid, AppleSearchRanking, AppleSearchRanking.CatalogItem, ArtistMenu, ArtistPhotoView, ArtworkView, ClipRelease.Link, Design, Design.Control, Design.Corner, Design.List, Design.Page, Design.Search, Design.Space, Design.TextSize, ExplicitBadge, FileStorage, FrameHitchMeter, GlassField, GlassFieldBox, GlassSwitcher, KeyboardPeek, LastTouch, LibraryHit, LibraryState, ListFadeMask, LocalAlbum, LyricSearchIndex, LyricsService, MediaItem, ModuleRegistry, ModuleSearchSection, NativeDotsMenu, Notice, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlineArtistView, OnlinePlaylist, OnlinePlaylistView, PageSwipeDrag, Palette, RecentSearches, SearchGenres, SearchGlassInput, SearchGlassModel, SearchGlassPhase, SearchQuery, SearchRepeat, SearchService, SearchService.SearchRow, SearchService.Section, SearchSwipeModel, SearchTapGuardBox, SearchView, SearchView.SearchScope, ShareKit, ShareText, SongShown, StartPlayback, TopBarButton, TouchLog, TrailingSwipeMarker.View, Work

- `static var query` (Views/Search/SearchView.swift:9)
- `static var closedByTap` (Views/Search/SearchView.swift:10)
- `static var moduleRepeat` (Views/Search/SearchView.swift:11)
- `static var moduleSections: [ModuleSearchSection]` (Views/Search/SearchView.swift:12)
- `static func takeCloseReason() -> String` (Views/Search/SearchView.swift:14)

### SearchView (struct)

Declared: `Views/Search/SearchView.swift:20`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, AddressCheck, AlbumDownloads, AlbumPageDismiss, AlbumPresentation, AlbumZoomGrid, AppleSearchRanking, AppleSearchRanking.CatalogItem, ArtistMenu, ArtistPhotoView, ArtworkView, ClipRelease.Link, Design, Design.Control, Design.Corner, Design.List, Design.Page, Design.Search, Design.Space, Design.TextSize, ExplicitBadge, FileStorage, FrameHitchMeter, GlassField, GlassFieldBox, GlassSwitcher, KeyboardPeek, LastTouch, LibraryHit, LibraryState, ListFadeMask, LocalAlbum, LyricSearchIndex, LyricsService, MediaItem, ModuleRegistry, ModuleSearchSection, NativeDotsMenu, Notice, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlineArtistView, OnlinePlaylist, OnlinePlaylistView, PageSwipeDrag, Palette, RecentSearches, SearchGenres, SearchGlassInput, SearchGlassModel, SearchGlassPhase, SearchQuery, SearchRepeat, SearchService, SearchService.SearchRow, SearchService.Section, SearchSession, SearchSwipeModel, SearchTapGuardBox, ShareKit, ShareText, SongShown, StartPlayback, TopBarButton, TouchLog, TrailingSwipeMarker.View, Work

- `var body: some View` (Views/Search/SearchView.swift:96)

### SearchView.SearchScope (enum)

Declared: `Views/Search/SearchView.swift:25`

Used by: no other file.

Uses: AddToPlaylist, AddressCheck, AlbumDownloads, AlbumPageDismiss, AlbumPresentation, AlbumZoomGrid, AppleSearchRanking, AppleSearchRanking.CatalogItem, ArtistMenu, ArtistPhotoView, ArtworkView, ClipRelease.Link, Design, Design.Control, Design.Corner, Design.List, Design.Page, Design.Search, Design.Space, Design.TextSize, ExplicitBadge, FileStorage, FrameHitchMeter, GlassField, GlassFieldBox, GlassSwitcher, KeyboardPeek, LastTouch, LibraryHit, LibraryState, ListFadeMask, LocalAlbum, LyricSearchIndex, LyricsService, MediaItem, ModuleRegistry, ModuleSearchSection, NativeDotsMenu, Notice, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlineArtistView, OnlinePlaylist, OnlinePlaylistView, PageSwipeDrag, Palette, RecentSearches, SearchGenres, SearchGlassInput, SearchGlassModel, SearchGlassPhase, SearchQuery, SearchRepeat, SearchService, SearchService.SearchRow, SearchService.Section, SearchSession, SearchSwipeModel, SearchTapGuardBox, ShareKit, ShareText, SongShown, StartPlayback, TopBarButton, TouchLog, TrailingSwipeMarker.View, Work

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

### barHeight (2 types)

- GlassField: `Views/Shared/ToolbarChrome.swift:195`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:23`

### cancel (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:467`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:619`

### count (19 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:184`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:330`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### counts (3 types)

- OperationText: `Core/History/OperationText.swift:84`
- PlayCount: `Core/Library/PlayHistoryList.swift:17`
- SearchGenres: `Views/Search/SearchGenres.swift:22`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:42`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:50`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:247`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:196`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:299`
- Store: `Backend/Store/Cache.swift:101`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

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

### query (2 types)

- SearchSession: `Views/Search/SearchView.swift:9`
- SocialSongFind: `Core/Create/SocialSongFind.swift:26`

### release (7 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:6`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:37`
- ClipRelease: `Core/Shared/ClipRelease.swift:12`, `Core/Shared/ClipRelease.swift:29`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:219`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:676`
- PageSwipeState: `Views/Shared/SwipePager.swift:216`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:50`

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

### suggestionRowHeight (2 types)

- Design.Search: `Core/Shared/Design.swift:456`
- SearchGlassModel: `Views/Search/SearchGlassModel.swift:30`
