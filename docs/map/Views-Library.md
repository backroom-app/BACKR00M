# Views-Library

Folder `Backroom/Views/Library`: 11 files, 60 types, 196 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (52), Core-Shared (43), Core-Library (22), Views-Album (22), Backend-Library (21), Views-Artist (14), Backend-Playback (12), Backend-Search (10), Backend-State (10), Backend-Create (8), Core-Models (7), Views-NowPlaying (6), Debug (5), Views-Social (5), Backend-Settings (4), Core-Artist (4), Core-Artwork (3), Views-Onboarding (3), Views-Search (3), Views-Settings (3), Backend-Albums (1), Backend-Artwork (1), Backend-Downloads (1), Backend-Store (1), Views-History (1), Views-MCUIHost (1), Views-Trackers (1).

Its types are used from: Views-Artist (9), Views-Album (8), Views-NowPlaying (4), Debug (3), Views-Search (3), Views-Social (3), Views-Stats (3), App (2), Views-MCUIHost (2), Views-Trackers (2), Views-History (1), Views-Shared (1).

## Files

- `Views/Library/FavoritesView.swift`: FavoritesView
- `Views/Library/LibraryAlbumOrdering.swift`: AlbumOrder (extension), DragEdgeScroller, DragEdgeScroller.Probe, DragEdgeScroller.ProbeView, LibraryAlbumsTools, PendingAlbumMerge, ReorderDrag, ReorderGrid, ReorderLock, View (extension)
- `Views/Library/LibraryHome.swift`: LibraryAlbumTile, LibraryArtistTile, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryPinnedEntry, LibraryPinnedEntry.Item, LibraryPlaylistTile, LibrarySectionHeader, LibrarySectionHeader (extension), LibrarySongRow, PinnedTile, View (extension)
- `Views/Library/LibraryJump.swift`: LibraryJump, LibraryJumpDestination, NowPlayingClose
- `Views/Library/LibraryListsView.swift`: FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsView, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongsView, MediaGrid
- `Views/Library/LibraryPins.swift`: ArtistMenu, ArtistMenu.From, LibraryPins, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu
- `Views/Library/LibraryView.swift`: HomeUnread, LibraryAlbumsFeed, LibraryChromeState, LibraryView
- `Views/Library/LocalArtistCatalogView.swift`: ArtistAlbumGroup, ArtistAppleReleases, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistTabBar, ArtistYearIndex, LocalArtistCatalogView
- `Views/Library/OnlinePlaylistView.swift`: OnlinePlaylistView
- `Views/Library/PinHistoryView.swift`: PinHistoryView
- `Views/Library/PlaylistsView.swift`: AddToPlaylist, AddToPlaylistSheet, MosaicArtworkView, PlaylistDetailView, PlaylistsView

## Types

### AddToPlaylist (enum)

Declared: `Views/Library/PlaylistsView.swift:212`

Used by 19 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Album/OnlineAlbumView.swift` 2, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/FavoritesView.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 2, `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/Search/SearchView.swift` 1, `Views/Shared/SongMenu.swift` 1, `Views/Social/SocialView.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: AddToPlaylistSheet, AlbumDetailView, AlbumMenuAction, AlbumPresentation, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, MosaicArtworkView, Palette, PlayingMark, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SocialFriends.State, SongCover, StartPlayback, TopBarButton, TopController, TrailingSwipeMarker.View

- `static func present(_ items: [MediaItem], moveFrom: UUID? = nil)` (Views/Library/PlaylistsView.swift:213)
- `static func presentNew()` (Views/Library/PlaylistsView.swift:217)
- `static func askName(_ items: [MediaItem], moveFrom: UUID? = nil, then done: () -> Void = {})` (Views/Library/PlaylistsView.swift:221)

### AddToPlaylistSheet (struct)

Declared: `Views/Library/PlaylistsView.swift:321`

Used by: no other file.

Uses: AddToPlaylist, AlbumDetailView, AlbumMenuAction, AlbumPresentation, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, MosaicArtworkView, Palette, PlayingMark, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SocialFriends.State, SongCover, StartPlayback, TopBarButton, TopController, TrailingSwipeMarker.View

- `let items: [MediaItem]` (Views/Library/PlaylistsView.swift:322)
- `let moveFrom: UUID?` (Views/Library/PlaylistsView.swift:323)
- `init(items: [MediaItem], moveFrom: UUID? = nil)` (Views/Library/PlaylistsView.swift:328)
- `var body: some View` (Views/Library/PlaylistsView.swift:339)

### ArtistAlbumGroup (enum)

Declared: `Views/Library/LocalArtistCatalogView.swift:9`; extended: `Views/Artist/LocalArtistSections.swift:3`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 2

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistSongIndex, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongCover, SongLength, StartPlayback, Store, StorePolicy, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View, Work

Cases: albums, singles, compilations, featured

- `var id: String` (Views/Library/LocalArtistCatalogView.swift:15)
- `static let epTrackLimit` (Views/Library/LocalArtistCatalogView.swift:17)
- `static func of(_ album: LocalAlbum, artist: String) -> ArtistAlbumGroup` (Views/Library/LocalArtistCatalogView.swift:19)

### ArtistAppleReleases (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:34`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 2

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `var albums: [OnlineAlbum]` (Views/Library/LocalArtistCatalogView.swift:35)
- `var singles: [OnlineAlbum]` (Views/Library/LocalArtistCatalogView.swift:36)
- `var featured: [OnlineAlbum]` (Views/Library/LocalArtistCatalogView.swift:37)
- `var groups: Set<ArtistAlbumGroup>` (Views/Library/LocalArtistCatalogView.swift:39)
- `func releases(in group: ArtistAlbumGroup?) -> [(album: OnlineAlbum, group: ArtistAlbumGroup)]` (Views/Library/LocalArtistCatalogView.swift:47)

### ArtistCustomGroup (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:28`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LocalArtistCatalogView.swift:29)
- `var name: String` (Views/Library/LocalArtistCatalogView.swift:30)
- `var albumIDs: [String]` (Views/Library/LocalArtistCatalogView.swift:31)

### ArtistCustomGroups (class)

Declared: `Views/Library/LocalArtistCatalogView.swift:67`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 1

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LocalArtistCatalogView.swift:68)
- `init()` (Views/Library/LocalArtistCatalogView.swift:72)
- `func groups(for artist: String) -> [ArtistCustomGroup]` (Views/Library/LocalArtistCatalogView.swift:77)
- `func add(name: String, albumIDs: [String], for artist: String) -> String` (Views/Library/LocalArtistCatalogView.swift:82)
- `func remove(id: String, for artist: String)` (Views/Library/LocalArtistCatalogView.swift:89)

### ArtistGroupAlbumChoice (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:105`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LocalArtistCatalogView.swift:106)
- `let title: String` (Views/Library/LocalArtistCatalogView.swift:107)
- `let subtitle: String` (Views/Library/LocalArtistCatalogView.swift:108)

### ArtistMenu (struct)

Declared: `Views/Library/LibraryPins.swift:158`

Used by 4 files: `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Search/SearchView.swift` 1, `Views/Trackers/HomeExploreView.swift` 1

Uses: ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let name: String` (Views/Library/LibraryPins.swift:173)
- `var from: From` (Views/Library/LibraryPins.swift:174)
- `var managesPins` (Views/Library/LibraryPins.swift:175)
- `var body: some View` (Views/Library/LibraryPins.swift:178)

### ArtistMenu.From (enum)

Declared: `Views/Library/LibraryPins.swift:159`

Used by: no other file.

Uses: ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

Cases: library, search, tracker

- `var place: ArtistMenuPlace` (Views/Library/LibraryPins.swift:164)

### ArtistPage (enum)

Declared: `Views/Library/LocalArtistCatalogView.swift:55`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 5

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

Cases: all, group, custom

- `var customID: String?` (Views/Library/LocalArtistCatalogView.swift:60)

### ArtistTabBar (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:165`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let titles: [String]` (Views/Library/LocalArtistCatalogView.swift:166)
- `let index: Int` (Views/Library/LocalArtistCatalogView.swift:167)
- `var deletable: Set<Int>` (Views/Library/LocalArtistCatalogView.swift:168)
- `var onDelete: (Int) -> Void` (Views/Library/LocalArtistCatalogView.swift:169)
- `let onSelect: (Int) -> Void` (Views/Library/LocalArtistCatalogView.swift:170)
- `var body: some View` (Views/Library/LocalArtistCatalogView.swift:173)

### ArtistYearIndex (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:217`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let years: [Int]` (Views/Library/LocalArtistCatalogView.swift:218)
- `let onJump: (Int) -> Void` (Views/Library/LocalArtistCatalogView.swift:219)
- `var body: some View` (Views/Library/LocalArtistCatalogView.swift:224)

### DragEdgeScroller (class)

Declared: `Views/Library/LibraryAlbumOrdering.swift:262`

Used by: no other file.

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderDrag, ReorderGrid, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var frames: [String: CGRect]` (Views/Library/LibraryAlbumOrdering.swift:263)
- `func begin(onScroll: (CGFloat) -> Void)` (Views/Library/LibraryAlbumOrdering.swift:270)
- `func end()` (Views/Library/LibraryAlbumOrdering.swift:275)
- `func finger(at local: CGPoint, in key: String)` (Views/Library/LibraryAlbumOrdering.swift:281)
- `func stop()` (Views/Library/LibraryAlbumOrdering.swift:290)

### DragEdgeScroller.Probe (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:317`

Used by: not traced (another type has the same name).

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderDrag, ReorderGrid, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let scroller: DragEdgeScroller` (Views/Library/LibraryAlbumOrdering.swift:318)
- `func makeUIView(context: Context) -> ProbeView` (Views/Library/LibraryAlbumOrdering.swift:320)
- `func updateUIView(_ view: ProbeView, context: Context)` (Views/Library/LibraryAlbumOrdering.swift:326)

### DragEdgeScroller.ProbeView (class)

Declared: `Views/Library/LibraryAlbumOrdering.swift:329`

Used by: not traced (another type has the same name).

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderDrag, ReorderGrid, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `weak var scroller: DragEdgeScroller?` (Views/Library/LibraryAlbumOrdering.swift:330)
- `override func didMoveToWindow()` (Views/Library/LibraryAlbumOrdering.swift:332)

### FavoritesView (struct)

Declared: `Views/Library/FavoritesView.swift:10`

Used by 3 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: AddToPlaylist, AlbumDetailView, Design, Design.Library, Design.Space, Design.TextSize, LibraryState, MediaItem, PlayingMark, SongCover, SongLength, StartPlayback, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/FavoritesView.swift:33)

### FittedMarquee (struct)

Declared: `Views/Library/LibraryListsView.swift:428`

Used by 1 files: `Views/Library/LibraryHome.swift` 2

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `let text: String` (Views/Library/LibraryListsView.swift:429)
- `let size: CGFloat` (Views/Library/LibraryListsView.swift:430)
- `let weight: Font.Weight` (Views/Library/LibraryListsView.swift:431)
- `let color: Color` (Views/Library/LibraryListsView.swift:432)
- `var hugs` (Views/Library/LibraryListsView.swift:433)
- `var body: some View` (Views/Library/LibraryListsView.swift:437)

### HomeUnread (class)

Declared: `Views/Library/LibraryView.swift:193`

Used by 1 files: `App/ContentView.swift` 1

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Page, Design.Space, FavoritesView, HomePage, HomePage.TopButton, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryAlbumsFeed, LibraryChromeState, LibraryHome, LibraryJumpDestination, LibraryState, LibraryView, LocalAlbum, MediaLibrary, MusicFolderWatch, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialFriends.State, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryView.swift:194)
- `private(set) var count` (Views/Library/LibraryView.swift:195)

### LibraryAlbumCell (struct)

Declared: `Views/Library/LibraryListsView.swift:379`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `let album: LocalAlbum` (Views/Library/LibraryListsView.swift:380)
- `var width: CGFloat` (Views/Library/LibraryListsView.swift:382)
- `var showLabels: Bool` (Views/Library/LibraryListsView.swift:383)
- `var zoom: AlbumZoomGrid?` (Views/Library/LibraryListsView.swift:384)
- `var body: some View` (Views/Library/LibraryListsView.swift:386)

### LibraryAlbumLabels (struct)

Declared: `Views/Library/LibraryListsView.swift:411`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `let album: LocalAlbum` (Views/Library/LibraryListsView.swift:412)
- `let labelScale: CGFloat` (Views/Library/LibraryListsView.swift:413)
- `var body: some View` (Views/Library/LibraryListsView.swift:416)

### LibraryAlbumTile (struct)

Declared: `Views/Library/LibraryHome.swift:406`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let album: LocalAlbum` (Views/Library/LibraryHome.swift:407)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:408)
- `let zoom: AlbumZoomGrid?` (Views/Library/LibraryHome.swift:409)
- `var titleOnly` (Views/Library/LibraryHome.swift:410)
- `var nowPlaying: Bool?` (Views/Library/LibraryHome.swift:411)
- `var opensOnTap` (Views/Library/LibraryHome.swift:412)
- `var body: some View` (Views/Library/LibraryHome.swift:414)

### LibraryAlbumsFeed (class)

Declared: `Views/Library/LibraryView.swift:114`

Used by: no other file.

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Page, Design.Space, FavoritesView, HomePage, HomePage.TopButton, HomeUnread, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryChromeState, LibraryHome, LibraryJumpDestination, LibraryState, LibraryView, LocalAlbum, MediaLibrary, MusicFolderWatch, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialFriends.State, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `init(library: MediaLibrary = .shared)` (Views/Library/LibraryView.swift:117)

### LibraryAlbumsTools (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:24`

Used by 1 files: `Views/Library/LibraryListsView.swift` 1

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, DragEdgeScroller, FrameDriver, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderDrag, ReorderGrid, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var choice: AlbumSortChoice` (Views/Library/LibraryAlbumOrdering.swift:25)
- `var editing: Bool` (Views/Library/LibraryAlbumOrdering.swift:26)
- `let onBeginEditing: () -> Void` (Views/Library/LibraryAlbumOrdering.swift:27)
- `var body: some View` (Views/Library/LibraryAlbumOrdering.swift:29)

### LibraryAlbumsView (struct)

Declared: `Views/Library/LibraryListsView.swift:261`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryArtistLookup, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `var body: some View` (Views/Library/LibraryListsView.swift:312)

### LibraryArtistTile (struct)

Declared: `Views/Library/LibraryHome.swift:468`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let name: String` (Views/Library/LibraryHome.swift:469)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:470)
- `var nowPlaying: Bool?` (Views/Library/LibraryHome.swift:471)
- `var body: some View` (Views/Library/LibraryHome.swift:473)

### LibraryArtistsView (struct)

Declared: `Views/Library/LibraryListsView.swift:212`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `var body: some View` (Views/Library/LibraryListsView.swift:219)

### LibraryChromeState (class)

Declared: `Views/Library/LibraryView.swift:37`

Used by: no other file.

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Page, Design.Space, FavoritesView, HomePage, HomePage.TopButton, HomeUnread, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryAlbumsFeed, LibraryHome, LibraryJumpDestination, LibraryState, LibraryView, LocalAlbum, MediaLibrary, MusicFolderWatch, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialFriends.State, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryView.swift:50)
- `private(set) var scrolledAway` (Views/Library/LibraryView.swift:52)
- `private(set) var searchCovering` (Views/Library/LibraryView.swift:53)
- `var hidden: Bool` (Views/Library/LibraryView.swift:55)
- `func setSearchCovering(_ newValue: Bool)` (Views/Library/LibraryView.swift:57)
- `func setHidden(_ newValue: Bool, duration: Double)` (Views/Library/LibraryView.swift:62)

### LibraryFavoritesTile (struct)

Declared: `Views/Library/LibraryHome.swift:452`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let side: CGFloat` (Views/Library/LibraryHome.swift:453)
- `var titleOnly` (Views/Library/LibraryHome.swift:454)
- `var body: some View` (Views/Library/LibraryHome.swift:457)

### LibraryHome (struct)

Declared: `Views/Library/LibraryHome.swift:87`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let editing: Bool` (Views/Library/LibraryHome.swift:88)
- `let zoomGrid: AlbumZoomGrid` (Views/Library/LibraryHome.swift:89)
- `let onAddToPlaylist: ([MediaItem]) -> Void` (Views/Library/LibraryHome.swift:90)
- `let onDelete: (LocalAlbum) -> Void` (Views/Library/LibraryHome.swift:91)
- `var body: some View` (Views/Library/LibraryHome.swift:147)

### LibraryHomeShelf (enum)

Declared: `Views/Library/LibraryHome.swift:69`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `static let gridItems` (Views/Library/LibraryHome.swift:70)
- `static let songItems` (Views/Library/LibraryHome.swift:71)
- `static let pinColumns` (Views/Library/LibraryHome.swift:72)

### LibraryJump (class)

Declared: `Views/Library/LibraryJump.swift:4`

Used by 1 files: `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: AppRouter, LibraryJumpDestination, MCUISession, NativeNowPlayingPresenter, NowPlayingClose, NowPlayingHost, TouchLog, TrackDestination, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryJump.swift:5)
- `var page: TrackDestination?` (Views/Library/LibraryJump.swift:6)
- `func open(_ destination: TrackDestination?) -> Bool` (Views/Library/LibraryJump.swift:9)

### LibraryJumpDestination (struct)

Declared: `Views/Library/LibraryJump.swift:34`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AppRouter, LibraryJump, MCUISession, NativeNowPlayingPresenter, NowPlayingClose, NowPlayingHost, TouchLog, TrackDestination, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Library/LibraryJump.swift:37)

### LibraryListsMemo (class)

Declared: `Views/Library/LibraryListsView.swift:9`

Used by 5 files: `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/ArtistPhotoView.swift` 1, `Views/Artist/LocalArtistSections.swift` 3, `Views/Library/LibraryHome.swift` 5, `Views/Library/LibraryPins.swift` 2

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `static let shared` (Views/Library/LibraryListsView.swift:10)
- `func recentAlbums(_ state: LibraryState) -> [LocalAlbum]` (Views/Library/LibraryListsView.swift:28)
- `func recentSongs(_ state: LibraryState) -> [MediaItem]` (Views/Library/LibraryListsView.swift:34)
- `func libraryTracks(_ state: LibraryState) -> [MediaItem]` (Views/Library/LibraryListsView.swift:40)
- `func songIDs(_ state: LibraryState, sort: String, build: ([MediaItem]) -> [MediaItem]) -> [String]` (Views/Library/LibraryListsView.swift:47)
- `func artistLookup(_ state: LibraryState) -> LibraryArtistLookup` (Views/Library/LibraryListsView.swift:54)
- `func artistIndex(_ state: LibraryState) -> ArtistSongIndex` (Views/Library/LibraryListsView.swift:58)
- `func artists(_ state: LibraryState) -> [ArtistRow]` (Views/Library/LibraryListsView.swift:62)

### LibraryListsMemo.ArtistRow (struct)

Declared: `Views/Library/LibraryListsView.swift:12`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `let name: String` (Views/Library/LibraryListsView.swift:13)
- `let count: Int` (Views/Library/LibraryListsView.swift:14)
- `var id: String` (Views/Library/LibraryListsView.swift:15)

### LibraryPinnedEntry (struct)

Declared: `Views/Library/LibraryHome.swift:75`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let pin: LibraryPin` (Views/Library/LibraryHome.swift:82)
- `let item: Item` (Views/Library/LibraryHome.swift:83)
- `var id: String` (Views/Library/LibraryHome.swift:84)

### LibraryPinnedEntry.Item (enum)

Declared: `Views/Library/LibraryHome.swift:76`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

Cases: album, playlist, artist

### LibraryPins (class)

Declared: `Views/Library/LibraryPins.swift:5`

Used by 3 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryPins.swift:6)
- `private(set) var pins: [LibraryPin]` (Views/Library/LibraryPins.swift:11)
- `private(set) var history: [LibraryPin]` (Views/Library/LibraryPins.swift:12)
- `var canPin: Bool` (Views/Library/LibraryPins.swift:19)
- `var current: [LibraryPin]` (Views/Library/LibraryPins.swift:21)
- `var earlier: [LibraryPin]` (Views/Library/LibraryPins.swift:23)
- `func isPinned(_ pin: LibraryPin) -> Bool` (Views/Library/LibraryPins.swift:48)
- `func pin(_ pin: LibraryPin, at index: Int? = nil)` (Views/Library/LibraryPins.swift:50)
- `func unpin(_ pin: LibraryPin)` (Views/Library/LibraryPins.swift:54)
- `func reorder(_ ids: [String])` (Views/Library/LibraryPins.swift:59)
- `func drop(_ payloads: [String]) -> Bool` (Views/Library/LibraryPins.swift:63)

### LibraryPlaylistTile (struct)

Declared: `Views/Library/LibraryHome.swift:434`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LibraryHome.swift:435)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:436)
- `var titleOnly` (Views/Library/LibraryHome.swift:437)
- `var nowPlaying: Bool?` (Views/Library/LibraryHome.swift:438)
- `var body: some View` (Views/Library/LibraryHome.swift:441)

### LibrarySectionHeader (struct)

Declared: `Views/Library/LibraryHome.swift:3`; extended: `Views/Library/LibraryHome.swift:59`

Used by 2 files: `Views/Library/PinHistoryView.swift` 2, `Views/Social/SocialProfile.swift` 3

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let title: String` (Views/Library/LibraryHome.swift:4)
- `init(title: String, destination: () -> Destination)` (Views/Library/LibraryHome.swift:8)
- `var body: some View` (Views/Library/LibraryHome.swift:20)
- `init(title: String)` (Views/Library/LibraryHome.swift:60)
- `init(title: String, onAdd: () -> Void)` (Views/Library/LibraryHome.swift:64)

### LibrarySongRow (struct)

Declared: `Views/Library/LibraryHome.swift:479`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let song: MediaItem` (Views/Library/LibraryHome.swift:480)
- `var body: some View` (Views/Library/LibraryHome.swift:485)

### LibrarySongsView (struct)

Declared: `Views/Library/LibraryListsView.swift:85`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `var body: some View` (Views/Library/LibraryListsView.swift:157)

### LibraryView (struct)

Declared: `Views/Library/LibraryView.swift:204`

Used by 1 files: `App/ContentView.swift` 1

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Page, Design.Space, FavoritesView, HomePage, HomePage.TopButton, HomeUnread, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryAlbumsFeed, LibraryChromeState, LibraryHome, LibraryJumpDestination, LibraryState, LocalAlbum, MediaLibrary, MusicFolderWatch, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialFriends.State, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/LibraryView.swift:238)

### LocalArtistCatalogView (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:253`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 2

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Page, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, FavoritesStore, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OfflineDownloadManager, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SocialFriends.State, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let artistName: String` (Views/Library/LocalArtistCatalogView.swift:254)
- `init(artistName: String, start: ArtistPage = .all, apple: ArtistAppleReleases = ArtistAppleReleases())` (Views/Library/LocalArtistCatalogView.swift:274)
- `var body: some View` (Views/Library/LocalArtistCatalogView.swift:421)

### MediaGrid (enum)

Declared: `Views/Library/LibraryListsView.swift:4`

Used by 1 files: `Views/Trackers/HomeExploreView.swift` 3

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumPresentation, AlbumSort, AlbumSortChoice, AlbumVersions, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtistSongIndex, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Page, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistsView, LibraryListsMemo, LibraryListsMemo.ArtistRow, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaItem, MediaLibrary, MusicBackend, OfflineDownloadManager, Palette, PendingAlbumMerge, PlayHistoryStore, PlaybackCoordinator, ReorderGrid, SocialFriends.State, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View, VersionedMemo

- `static let gap: CGFloat` (Views/Library/LibraryListsView.swift:5)

### MosaicArtworkView (struct)

Declared: `Views/Library/PlaylistsView.swift:260`

Used by 3 files: `Views/History/LibraryChangesView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/PinHistoryView.swift` 1

Uses: AddToPlaylist, AddToPlaylistSheet, AlbumDetailView, AlbumMenuAction, AlbumPresentation, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, Palette, PlayingMark, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SocialFriends.State, SongCover, StartPlayback, TopBarButton, TopController, TrailingSwipeMarker.View

- `let items: [MediaItem]` (Views/Library/PlaylistsView.swift:261)
- `let size: CGFloat` (Views/Library/PlaylistsView.swift:262)
- `var body: some View` (Views/Library/PlaylistsView.swift:276)

### NowPlayingClose (enum)

Declared: `Views/Library/LibraryJump.swift:20`

Used by 2 files: `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Social/SocialProfileCode.swift` 1

Uses: AppRouter, LibraryJump, LibraryJumpDestination, MCUISession, NativeNowPlayingPresenter, NowPlayingHost, TouchLog, TrackDestination, TrailingSwipeMarker.View

- `static func now()` (Views/Library/LibraryJump.swift:21)

### OnlinePlaylistView (struct)

Declared: `Views/Library/OnlinePlaylistView.swift:17`

Used by 2 files: `Views/Album/OnlineAlbumView.swift` 1, `Views/Search/SearchView.swift` 1

Uses: AddToPlaylist, AlbumDetailView, AlbumMenuAction, AlbumPresentation, ApplePlaylist, ApplePlaylistStore, DatabaseStore, DownloadMenuSymbol, LibraryState, MediaItem, OfflineDownloadManager, OnlinePlaylist, PlayingMark, ShareKit, ShareText, SocialFriends.State, SongCover, StartPlayback, TrailingSwipeMarker.View

- `let playlist: OnlinePlaylist` (Views/Library/OnlinePlaylistView.swift:18)
- `var body: some View` (Views/Library/OnlinePlaylistView.swift:25)

### PendingAlbumMerge (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:339`

Used by 1 files: `Views/Library/LibraryListsView.swift` 2

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PlayHistoryStore, ReorderDrag, ReorderGrid, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let dragged: String` (Views/Library/LibraryAlbumOrdering.swift:340)
- `let into: String` (Views/Library/LibraryAlbumOrdering.swift:341)
- `var id: String` (Views/Library/LibraryAlbumOrdering.swift:342)

### PinEditMode (class)

Declared: `Views/Library/LibraryPins.swift:85`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryPins.swift:86)
- `var editing` (Views/Library/LibraryPins.swift:87)
- `var showingHistory` (Views/Library/LibraryPins.swift:88)

### PinHistoryView (struct)

Declared: `Views/Library/PinHistoryView.swift:3`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Control, Design.Page, Design.Space, LibraryPin, LibraryPinList, LibraryPins, LibrarySectionHeader, LibraryState, LocalAlbum, MediaLibrary, MosaicArtworkView, Palette, SocialFriends.State, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/PinHistoryView.swift:9)

### PinManageMenuItems (struct)

Declared: `Views/Library/LibraryPins.swift:91`

Used by 1 files: `Views/Album/AlbumActionMenu.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let pin: LibraryPin` (Views/Library/LibraryPins.swift:92)
- `var body: some View` (Views/Library/LibraryPins.swift:95)

### PinMenuItem (struct)

Declared: `Views/Library/LibraryPins.swift:109`

Used by 2 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumDetailView.swift` 2

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinManageMenuItems, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let pin: LibraryPin` (Views/Library/LibraryPins.swift:112)
- `let spot: Spot` (Views/Library/LibraryPins.swift:113)
- `var body: some View` (Views/Library/LibraryPins.swift:116)

### PinMenuItem.Spot (enum)

Declared: `Views/Library/LibraryPins.swift:110`

Used by: no other file.

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinManageMenuItems, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

Cases: pin, unpin

### PinnedTile (struct)

Declared: `Views/Library/LibraryHome.swift:325`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, AppleEffectOverlay.V, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Page, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistLookup, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, MediaLibrary, ModSettings, MosaicArtworkView, MusicBackend, Palette, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SocialFriends.State, SongLength, SongPages, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let entry: LibraryPinnedEntry` (Views/Library/LibraryHome.swift:326)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:327)
- `let zoomGrid: AlbumZoomGrid` (Views/Library/LibraryHome.swift:328)
- `let onAddToPlaylist: ([MediaItem]) -> Void` (Views/Library/LibraryHome.swift:329)
- `let onDelete: (LocalAlbum) -> Void` (Views/Library/LibraryHome.swift:330)
- `var body: some View` (Views/Library/LibraryHome.swift:365)

### PlaylistDetailView (struct)

Declared: `Views/Library/PlaylistsView.swift:111`

Used by 1 files: `Views/Library/LibraryHome.swift` 2

Uses: AddToPlaylist, AddToPlaylistSheet, AlbumDetailView, AlbumMenuAction, AlbumPresentation, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, MosaicArtworkView, Palette, PlayingMark, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SocialFriends.State, SongCover, StartPlayback, TopBarButton, TopController, TrailingSwipeMarker.View

- `let playlistID: UUID` (Views/Library/PlaylistsView.swift:112)
- `var body: some View` (Views/Library/PlaylistsView.swift:124)

### PlaylistMenu (struct)

Declared: `Views/Library/LibraryPins.swift:137`

Used by 2 files: `Views/Library/LibraryHome.swift` 2, `Views/Library/PlaylistsView.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, Design.Artist, FileDefaults, LibraryListsMemo, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, MediaLibrary, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LibraryPins.swift:138)
- `var managesPins` (Views/Library/LibraryPins.swift:139)
- `var body: some View` (Views/Library/LibraryPins.swift:142)

### PlaylistsView (struct)

Declared: `Views/Library/PlaylistsView.swift:12`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AddToPlaylistSheet, AlbumDetailView, AlbumMenuAction, AlbumPresentation, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, MosaicArtworkView, Palette, PlayingMark, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, SearchService.Section, SocialFriends.State, SongCover, StartPlayback, TopBarButton, TopController, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/PlaylistsView.swift:20)

### ReorderDrag (class)

Declared: `Views/Library/LibraryAlbumOrdering.swift:74`

Used by: no other file.

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderGrid, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var lifted: String?` (Views/Library/LibraryAlbumOrdering.swift:75)
- `var mergeTarget: String?` (Views/Library/LibraryAlbumOrdering.swift:76)
- `var raised` (Views/Library/LibraryAlbumOrdering.swift:77)
- `var finger: CGPoint` (Views/Library/LibraryAlbumOrdering.swift:78)
- `var grab: CGPoint` (Views/Library/LibraryAlbumOrdering.swift:79)
- `var size: CGSize` (Views/Library/LibraryAlbumOrdering.swift:80)
- `var slots` (Views/Library/LibraryAlbumOrdering.swift:81)
- `var hovering: String?` (Views/Library/LibraryAlbumOrdering.swift:82)

### ReorderGrid (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:99`

Used by 2 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderDrag, ReorderLock, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let items: [Item]` (Views/Library/LibraryAlbumOrdering.swift:100)
- `let columns: [GridItem]` (Views/Library/LibraryAlbumOrdering.swift:101)
- `let spacing: CGFloat` (Views/Library/LibraryAlbumOrdering.swift:102)
- `let onReorder: ([String]) -> Void` (Views/Library/LibraryAlbumOrdering.swift:103)
- `var onMerge: ((_ dragged: String, _ into: String) -> Void)?` (Views/Library/LibraryAlbumOrdering.swift:104)
- `let cell: (Item) -> Cell` (Views/Library/LibraryAlbumOrdering.swift:105)
- `var body: some View` (Views/Library/LibraryAlbumOrdering.swift:117)

### ReorderLock (enum)

Declared: `Views/Library/LibraryAlbumOrdering.swift:69`

Used by 2 files: `Views/Stats/HorizontalPageSwipe.swift` 1, `Views/Stats/StatsGraph.swift` 2

Uses: AlbumEdits, AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, AlbumSortKeys, ArtistCredits, ArtworkStore, CoverColors, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, LocalAlbum, PageSwipeHaptic, PendingAlbumMerge, PlayHistoryStore, ReorderDrag, ReorderGrid, SocialFriends.State, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static var held` (Views/Library/LibraryAlbumOrdering.swift:70)

## Extensions here of types from elsewhere

### AlbumOrder (from Core-Library)

Extended in: `Views/Library/LibraryAlbumOrdering.swift:3`

- `static func arrange(_ recent: [LocalAlbum], sort: AlbumSort, saved: [String]) -> [LocalAlbum]` (Views/Library/LibraryAlbumOrdering.swift:5)
- `static func arrange(_ recent: [LocalAlbum], choice: AlbumSortChoice, saved: [String]) -> [LocalAlbum]` (Views/Library/LibraryAlbumOrdering.swift:10)

### View (a system type)

Extended in: `Views/Library/LibraryAlbumOrdering.swift:345`, `Views/Library/LibraryHome.swift:428`

- `func albumMergeAlert(_ pending: Binding<PendingAlbumMerge?>) -> some View` (Views/Library/LibraryAlbumOrdering.swift:346)
- `func albumCoverBeforeOpen(_ album: LocalAlbum) -> some View` (Views/Library/LibraryHome.swift:429)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (6 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:200`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- CacheBook: `Backend/Support/WorkActivity.swift:228`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`

### album (24 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:704`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:380`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:412`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:270`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:218`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:243`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:761`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:276`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:282`
- ShareText: `Core/Shared/ShareText.swift:6`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumIDs (2 types)

- ArtistCustomGroup: `Views/Library/LocalArtistCatalogView.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:228`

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

### arrange (2 types)

- AlbumOrder: `Core/Library/AlbumOrder.swift:127`, `Views/Library/LibraryAlbumOrdering.swift:5`, `Views/Library/LibraryAlbumOrdering.swift:10`
- UserPlaylist: `Core/Library/UserPlaylist.swift:30`

### artistName (12 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:89`
- DatabaseStore.OwnTags: `Backend/Library/DatabaseStore.swift:56`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:768`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:74`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:200`
- PlayHistoryStore.ArtistStats: `Backend/Library/PlayHistoryStore.swift:184`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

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

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:113`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:270`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:147`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### canPin (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:45`
- LibraryPins: `Views/Library/LibraryPins.swift:19`

### color (7 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:432`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- SocialPerson: `Views/Social/SocialSample.swift:11`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:141`
- TileLabel: `Views/Shared/StatsLook.swift:203`

### columns (3 types)

- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:101`
- TileGrid: `Views/Shared/StatsLook.swift:136`
- TileGridView: `Views/Shared/StatsLook.swift:143`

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

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Store/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Store.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:147`

### deletable (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:168`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:33`

### drop (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:19`
- LibraryPins: `Views/Library/LibraryPins.swift:63`

### earlier (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:91`
- LibraryPins: `Views/Library/LibraryPins.swift:23`

### editing (3 types)

- LibraryAlbumsTools: `Views/Library/LibraryAlbumOrdering.swift:26`
- LibraryHome: `Views/Library/LibraryHome.swift:88`
- PinEditMode: `Views/Library/LibraryPins.swift:87`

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

### entry (2 types)

- FavoritesFile: `Core/Library/FavoritesFile.swift:9`
- PinnedTile: `Views/Library/LibraryHome.swift:326`

### finger (2 types)

- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:281`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:78`

### frames (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:220`
- DemucsLayout: `Core/Clean/DemucsLayout.swift:7`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:263`
- MCUIArtworkSwipeArea: `Views/MCUIHost/MCUIMount.swift:385`
- WaveformBars: `Core/NowPlaying/WaveformBars.swift:6`

### from (3 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:129`
- ArtistMenu: `Views/Library/LibraryPins.swift:174`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:4`

### gap (7 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:352`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:65`

### grab (2 types)

- PageSwipeState: `Views/Shared/SwipePager.swift:200`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:79`

### groups (6 types)

- AlbumSection: `Backend/Models/Models.swift:145`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`

### held (2 types)

- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:93`
- ReorderLock: `Views/Library/LibraryAlbumOrdering.swift:70`

### hidden (4 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- LibraryChromeState: `Views/Library/LibraryView.swift:55`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

### history (3 types)

- LibraryPins: `Views/Library/LibraryPins.swift:12`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:74`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:56`

### index (5 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:281`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:84`

### item (19 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:91`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:118`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:670`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:270`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:18`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### items (15 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:322`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:261`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:683`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:100`
- ShareKit: `Views/Shared/ShareKit.swift:55`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:305`
- SongPages: `Views/Shared/SongPages.swift:4`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`

### managesPins (3 types)

- ArtistMenu: `Views/Library/LibraryPins.swift:175`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:351`
- PlaylistMenu: `Views/Library/LibraryPins.swift:139`

### now (2 types)

- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:183`
- NowPlayingClose: `Views/Library/LibraryJump.swift:21`

### nowPlaying (9 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:242`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:46`, `Views/Shared/ExplicitBadge.swift:50`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:208`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:306`
- GridTile: `Views/Shared/StatsLook.swift:158`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:411`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:471`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:438`
- LibraryState: `Backend/State/LibraryState.swift:304`

### of (8 types)

- ArtistAlbumGroup: `Views/Library/LocalArtistCatalogView.swift:19`
- BoxRowPlace: `Views/Shared/ArtworkView.swift:6`
- CoverShade: `Core/Library/AlbumOrder.swift:73`
- InitialLetter: `Core/Shared/InitialLetter.swift:4`
- SessionPlaceSteps.Failure: `Core/History/SessionPlaceSteps.swift:18`
- SheetFit.Footer: `Core/Shared/SheetFit.swift:37`
- SongCopies: `Backend/Duplicates/SongCopies.swift:9`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:32`, `Core/Downloads/AlbumDownloadSummary.swift:37`

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:349`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:329`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:211`

### onDelete (4 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:169`
- LibraryHome: `Views/Library/LibraryHome.swift:91`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:350`
- PinnedTile: `Views/Library/LibraryHome.swift:330`

### onMerge (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:104`

### onReorder (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:14`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:103`

### onSelect (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:170`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:233`

### open (9 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:131`, `Views/Album/AlbumZoomPush.swift:161`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1606`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:219`
- SocialPush: `Views/Social/SocialView.swift:99`
- SocialRoute: `Views/Social/SocialView.swift:119`

### page (11 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:347`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:479`
- SocialPage: `Views/Social/SocialView.swift:66`
- SocialPageHost: `Views/Social/SocialView.swift:133`
- SocialRoute: `Views/Social/SocialView.swift:117`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:23`

### pin (4 types)

- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:82`
- LibraryPins: `Views/Library/LibraryPins.swift:50`
- PinManageMenuItems: `Views/Library/LibraryPins.swift:92`
- PinMenuItem: `Views/Library/LibraryPins.swift:112`

### place (8 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:164`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:93`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- Toast: `Views/Shared/Toast.swift:63`

### playlist (6 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:109`

### playlistID (6 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:231`
- NamedSnapshot: `Core/History/HistoryModels.swift:106`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:139`
- PlaylistDetailView: `Views/Library/PlaylistsView.swift:112`
- PlaylistHistoryView: `Views/History/PlaylistHistoryView.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:62`

### present (7 types)

- AddToPlaylist: `Views/Library/PlaylistsView.swift:213`
- FilePicker: `Views/Shared/FilePicker.swift:8`
- FittedSheet: `Views/Shared/SheetHeights.swift:95`
- HostedSheet: `Views/Shared/SheetHeights.swift:113`
- ShareKit: `Views/Shared/ShareKit.swift:11`, `Views/Shared/ShareKit.swift:27`
- SheetSpike: `Debug/LaunchHooks.swift:409`
- TrackInfoPresenter: `Views/NowPlaying/PlaybackMenuContent.swift:259`

### raised (2 types)

- Lantern.Mark: `Backend/Support/Lantern.swift:64`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:77`

### recentAlbums (2 types)

- LibraryListsMemo: `Views/Library/LibraryListsView.swift:28`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:107`

### releases (3 types)

- AlbumShelfOrder: `Core/Album/AlbumShelf.swift:34`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:47`
- OnlineAlbum: `Views/Album/OnlineAlbumView.swift:354`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Store/ImageStore.swift:226`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/Store/SavedFile.swift:123`
- SavedFolder: `Backend/Store/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### reorder (4 types)

- LibraryPins: `Views/Library/LibraryPins.swift:59`
- PlaylistBook: `Core/Library/PlaylistBook.swift:58`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:78`
- SearchService: `Backend/Search/SearchService.swift:468`

### scroller (2 types)

- DragEdgeScroller.Probe: `Views/Library/LibraryAlbumOrdering.swift:318`
- DragEdgeScroller.ProbeView: `Views/Library/LibraryAlbumOrdering.swift:330`

### setHidden (2 types)

- LibraryChromeState: `Views/Library/LibraryView.swift:62`
- StatsChromeState: `Views/Stats/RadioView.swift:12`

### size (22 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1147`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:154`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:36`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:430`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:9`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:262`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:80`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### slots (3 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:183`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:81`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:480`

### song (21 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:480`
- LibraryState: `Backend/State/LibraryState.swift:274`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:247`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:142`
- SocialCover: `Views/Social/SocialSample.swift:283`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:27`
- SocialReaction: `Views/Social/SocialSample.swift:45`
- SocialRecap: `Views/Social/SocialSample.swift:75`
- SocialRecapTrack: `Views/Social/SocialSample.swift:58`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:186`
- SongLoading: `Backend/Playback/StartPlayback.swift:68`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- StartPlayback: `Backend/Playback/StartPlayback.swift:14`, `Backend/Playback/StartPlayback.swift:19`

### songIDs (2 types)

- FavoritesStore: `Backend/Library/FavoritesStore.swift:26`
- LibraryListsMemo: `Views/Library/LibraryListsView.swift:47`

### spacing (3 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:102`
- SocialFlow: `Views/Social/SocialProfile.swift:881`

### stop (8 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:365`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:290`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:157`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:516`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:85`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:239`
- ContentView: `App/ContentView.swift:541`
- GridTile: `Views/Shared/StatsLook.swift:155`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:87`
- OnlineArtist: `Backend/Search/SearchProvider.swift:116`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:654`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`

### titleOnly (3 types)

- LibraryAlbumTile: `Views/Library/LibraryHome.swift:410`
- LibraryFavoritesTile: `Views/Library/LibraryHome.swift:454`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:437`

### titles (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:166`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:34`

### weight (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:28`
- FittedMarquee: `Views/Library/LibraryListsView.swift:431`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:15`

### width (7 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:382`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`

### zoom (2 types)

- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:384`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:409`

### zoomGrid (2 types)

- LibraryHome: `Views/Library/LibraryHome.swift:89`
- PinnedTile: `Views/Library/LibraryHome.swift:328`
