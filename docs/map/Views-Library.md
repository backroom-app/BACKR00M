# Views-Library

Folder `Backroom/Views/Library`: 12 files, 59 types, 201 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (55), Core-Shared (38), Core-Library (24), Views-Album (19), Backend-Playback (12), Backend-State (11), Views-Artist (11), Backend-Search (10), Backend-Library (7), Core-Models (7), Views-NowPlaying (6), Backend-Settings (5), Debug (5), Views-Social (5), Core-Artist (4), Backend-Downloads (3), Views-Onboarding (3), Views-Search (3), Views-Settings (3), Backend-Artwork (2), Backend-SavedData (1), Core-Artwork (1), Core-Playback (1), Core-SongState (1), Views-History (1), Views-MCUIHost (1), Views-Trackers (1).

Its types are used from: Views-Album (9), Views-Artist (9), Views-Social (5), Views-NowPlaying (4), Debug (3), Views-Search (3), Views-Stats (3), App (2), Views-MCUIHost (2), Views-Shared (2), Views-History (1), Views-Trackers (1).

## Files

- `Views/Library/FavoritesView.swift`: FavoritesView
- `Views/Library/LibraryAlbumOrdering.swift`: DragEdgeScroller, DragEdgeScroller.Probe, DragEdgeScroller.ProbeView, LibraryAlbumsTools, PendingAlbumMerge, ReorderDrag, ReorderGrid, ReorderLock, View (extension)
- `Views/Library/LibraryHome.swift`: LibraryAlbumTile, LibraryArtistTile, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryPinnedEntry, LibraryPinnedEntry.Item, LibraryPlaylistTile, LibrarySectionHeader, LibrarySectionHeader (extension), LibrarySongRow, PinnedTile, View (extension)
- `Views/Library/LibraryJump.swift`: LibraryJump, LibraryJumpDestination, NowPlayingClose
- `Views/Library/LibraryListsView.swift`: FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsView, LibraryArtistsView, LibrarySongsView, MediaGrid
- `Views/Library/LibraryPins.swift`: ArtistMenu, ArtistMenu.From, LibraryPins, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu
- `Views/Library/LibraryView.swift`: HomeScrollFade, HomeUnread, LibraryChromeState, LibraryView
- `Views/Library/LocalArtistCatalogView.swift`: ArtistAlbumGroup, ArtistAppleReleases, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistTabBar, ArtistYearIndex, LocalArtistCatalogView
- `Views/Library/OnlinePlaylistView.swift`: OnlinePlaylistView
- `Views/Library/PinHistoryView.swift`: PinHistoryView
- `Views/Library/PlaylistsView.swift`: AddToPlaylist, AddToPlaylistSheet, MosaicArtworkView, PlaylistDetailView, PlaylistsView
- `Views/Library/SongListPage.swift`: SongListPage

## Types

### AddToPlaylist (enum)

Declared: `Views/Library/PlaylistsView.swift:170`

Used by 19 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/LocalAlbumView.swift` 2, `Views/Album/OnlineAlbumView.swift` 2, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/LibraryView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 2, `Views/Library/SongListPage.swift` 2, `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/NowPlayingView+TitleActions.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/NowPlaying/QueueListView.swift` 1, `Views/Search/SearchView+Rows.swift` 1, `Views/Shared/SongMenu.swift` 1, `Views/Social/SocialView.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: AddToPlaylistSheet, AlbumMenuAction, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, ModSettings, MosaicArtworkView, Palette, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SongCover, SongListPage, TopBarButton, TopController, TrailingSwipeMarker.View

- `static func present(_ items: [MediaItem], moveFrom: UUID? = nil)` (Views/Library/PlaylistsView.swift:171)
- `static func presentNew()` (Views/Library/PlaylistsView.swift:175)
- `static func askName(_ items: [MediaItem], moveFrom: UUID? = nil, then done: () -> Void = {})` (Views/Library/PlaylistsView.swift:179)

### AddToPlaylistSheet (struct)

Declared: `Views/Library/PlaylistsView.swift:280`

Used by: no other file.

Uses: AddToPlaylist, AlbumMenuAction, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, ModSettings, MosaicArtworkView, Palette, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SongCover, SongListPage, TopBarButton, TopController, TrailingSwipeMarker.View

- `let items: [MediaItem]` (Views/Library/PlaylistsView.swift:281)
- `let moveFrom: UUID?` (Views/Library/PlaylistsView.swift:282)
- `init(items: [MediaItem], moveFrom: UUID? = nil)` (Views/Library/PlaylistsView.swift:287)
- `var body: some View` (Views/Library/PlaylistsView.swift:298)

### ArtistAlbumGroup (enum)

Declared: `Views/Library/LocalArtistCatalogView.swift:9`; extended: `Views/Artist/LocalArtistSections.swift:3`

Used by 1 files: `Views/Artist/OnlineArtistView+Albums.swift` 2

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Covers, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, Store, StorePolicy, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View, Work

Cases: albums, singles, compilations, featured

- `var id: String` (Views/Library/LocalArtistCatalogView.swift:15)
- `static let epTrackLimit` (Views/Library/LocalArtistCatalogView.swift:17)
- `static func of(_ album: LocalAlbum, artist: String) -> ArtistAlbumGroup` (Views/Library/LocalArtistCatalogView.swift:19)

### ArtistAppleReleases (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:34`

Used by 1 files: `Views/Artist/OnlineArtistView+Albums.swift` 2

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `var albums: [OnlineAlbum]` (Views/Library/LocalArtistCatalogView.swift:35)
- `var singles: [OnlineAlbum]` (Views/Library/LocalArtistCatalogView.swift:36)
- `var featured: [OnlineAlbum]` (Views/Library/LocalArtistCatalogView.swift:37)
- `var groups: Set<ArtistAlbumGroup>` (Views/Library/LocalArtistCatalogView.swift:39)
- `func releases(in group: ArtistAlbumGroup?) -> [(album: OnlineAlbum, group: ArtistAlbumGroup)]` (Views/Library/LocalArtistCatalogView.swift:47)

### ArtistCustomGroup (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:28`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LocalArtistCatalogView.swift:29)
- `var name: String` (Views/Library/LocalArtistCatalogView.swift:30)
- `var albumIDs: [String]` (Views/Library/LocalArtistCatalogView.swift:31)

### ArtistCustomGroups (class)

Declared: `Views/Library/LocalArtistCatalogView.swift:67`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 1

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LocalArtistCatalogView.swift:68)
- `init()` (Views/Library/LocalArtistCatalogView.swift:72)
- `func groups(for artist: String) -> [ArtistCustomGroup]` (Views/Library/LocalArtistCatalogView.swift:77)
- `func add(name: String, albumIDs: [String], for artist: String) -> String` (Views/Library/LocalArtistCatalogView.swift:82)
- `func remove(id: String, for artist: String)` (Views/Library/LocalArtistCatalogView.swift:89)

### ArtistGroupAlbumChoice (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:105`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LocalArtistCatalogView.swift:106)
- `let title: String` (Views/Library/LocalArtistCatalogView.swift:107)
- `let subtitle: String` (Views/Library/LocalArtistCatalogView.swift:108)

### ArtistMenu (struct)

Declared: `Views/Library/LibraryPins.swift:157`

Used by 4 files: `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Search/SearchView+Rows.swift` 1, `Views/Trackers/HomeExploreView.swift` 1

Uses: ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let name: String` (Views/Library/LibraryPins.swift:172)
- `var from: From` (Views/Library/LibraryPins.swift:173)
- `var managesPins` (Views/Library/LibraryPins.swift:174)
- `var body: some View` (Views/Library/LibraryPins.swift:177)

### ArtistMenu.From (enum)

Declared: `Views/Library/LibraryPins.swift:158`

Used by: no other file.

Uses: ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

Cases: library, search, tracker

- `var place: ArtistMenuPlace` (Views/Library/LibraryPins.swift:163)

### ArtistPage (enum)

Declared: `Views/Library/LocalArtistCatalogView.swift:55`

Used by 2 files: `Views/Artist/OnlineArtistView+Albums.swift` 4, `Views/Artist/OnlineArtistView+Header.swift` 1

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

Cases: all, group, custom

- `var customID: String?` (Views/Library/LocalArtistCatalogView.swift:60)

### ArtistTabBar (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:165`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let titles: [String]` (Views/Library/LocalArtistCatalogView.swift:166)
- `let index: Int` (Views/Library/LocalArtistCatalogView.swift:167)
- `var deletable: Set<Int>` (Views/Library/LocalArtistCatalogView.swift:168)
- `var onDelete: (Int) -> Void` (Views/Library/LocalArtistCatalogView.swift:169)
- `let onSelect: (Int) -> Void` (Views/Library/LocalArtistCatalogView.swift:170)
- `var body: some View` (Views/Library/LocalArtistCatalogView.swift:173)

### ArtistYearIndex (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:217`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let years: [Int]` (Views/Library/LocalArtistCatalogView.swift:218)
- `let onJump: (Int) -> Void` (Views/Library/LocalArtistCatalogView.swift:219)
- `var body: some View` (Views/Library/LocalArtistCatalogView.swift:224)

### DragEdgeScroller (class)

Declared: `Views/Library/LibraryAlbumOrdering.swift:241`

Used by: no other file.

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderDrag, ReorderGrid, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var frames: [String: CGRect]` (Views/Library/LibraryAlbumOrdering.swift:242)
- `func begin(onScroll: (CGFloat) -> Void)` (Views/Library/LibraryAlbumOrdering.swift:249)
- `func end()` (Views/Library/LibraryAlbumOrdering.swift:254)
- `func finger(at local: CGPoint, in key: String)` (Views/Library/LibraryAlbumOrdering.swift:260)
- `func stop()` (Views/Library/LibraryAlbumOrdering.swift:269)

### DragEdgeScroller.Probe (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:296`

Used by: not traced (another type has the same name).

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderDrag, ReorderGrid, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let scroller: DragEdgeScroller` (Views/Library/LibraryAlbumOrdering.swift:297)
- `func makeUIView(context: Context) -> ProbeView` (Views/Library/LibraryAlbumOrdering.swift:299)
- `func updateUIView(_ view: ProbeView, context: Context)` (Views/Library/LibraryAlbumOrdering.swift:305)

### DragEdgeScroller.ProbeView (class)

Declared: `Views/Library/LibraryAlbumOrdering.swift:308`

Used by: not traced (another type has the same name).

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderDrag, ReorderGrid, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `weak var scroller: DragEdgeScroller?` (Views/Library/LibraryAlbumOrdering.swift:309)
- `override func didMoveToWindow()` (Views/Library/LibraryAlbumOrdering.swift:311)

### FavoritesView (struct)

Declared: `Views/Library/FavoritesView.swift:3`

Used by 3 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: Design, Design.Library, Design.Space, Design.TextSize, LibraryState, SongListPage, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/FavoritesView.swift:6)

### FittedMarquee (struct)

Declared: `Views/Library/LibraryListsView.swift:295`

Used by 1 files: `Views/Library/LibraryHome.swift` 2

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistsView, LibrarySongRow, LibrarySongSort, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `let text: String` (Views/Library/LibraryListsView.swift:296)
- `let size: CGFloat` (Views/Library/LibraryListsView.swift:297)
- `let weight: Font.Weight` (Views/Library/LibraryListsView.swift:298)
- `let color: Color` (Views/Library/LibraryListsView.swift:299)
- `var hugs` (Views/Library/LibraryListsView.swift:300)
- `var body: some View` (Views/Library/LibraryListsView.swift:304)

### HomeScrollFade (struct)

Declared: `Views/Library/LibraryView.swift:112`

Used by 2 files: `Views/Shared/FadingTitleBar.swift` 2, `Views/Social/SocialView.swift` 3

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Space, FavoritesView, HomeChrome, HomePage, HomePage.TopButton, HomeScroll, HomeUnread, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryChromeState, LibraryHome, LibraryJumpDestination, LibraryState, LibraryView, LocalAlbum, MusicFolderWatch, Notice, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SettingsTopBarButton, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `let place: HomeScroll` (Views/Library/LibraryView.swift:113)
- `static let trigger` (Views/Library/LibraryView.swift:114)
- `static let seconds` (Views/Library/LibraryView.swift:115)
- `func body(content: Content) -> some View` (Views/Library/LibraryView.swift:117)

### HomeUnread (class)

Declared: `Views/Library/LibraryView.swift:197`

Used by 1 files: `App/ContentView.swift` 1

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Space, FavoritesView, HomeChrome, HomePage, HomePage.TopButton, HomeScroll, HomeScrollFade, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryChromeState, LibraryHome, LibraryJumpDestination, LibraryState, LibraryView, LocalAlbum, MusicFolderWatch, Notice, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SettingsTopBarButton, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryView.swift:198)
- `private(set) var count` (Views/Library/LibraryView.swift:199)

### LibraryAlbumCell (struct)

Declared: `Views/Library/LibraryListsView.swift:247`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistsView, LibrarySongRow, LibrarySongSort, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `let album: LocalAlbum` (Views/Library/LibraryListsView.swift:248)
- `var width: CGFloat` (Views/Library/LibraryListsView.swift:250)
- `var showLabels: Bool` (Views/Library/LibraryListsView.swift:251)
- `var zoom: AlbumZoomGrid?` (Views/Library/LibraryListsView.swift:252)
- `var body: some View` (Views/Library/LibraryListsView.swift:254)

### LibraryAlbumLabels (struct)

Declared: `Views/Library/LibraryListsView.swift:279`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistsView, LibrarySongRow, LibrarySongSort, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `let album: LocalAlbum` (Views/Library/LibraryListsView.swift:280)
- `let labelScale: CGFloat` (Views/Library/LibraryListsView.swift:281)
- `var body: some View` (Views/Library/LibraryListsView.swift:283)

### LibraryAlbumTile (struct)

Declared: `Views/Library/LibraryHome.swift:409`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let album: LocalAlbum` (Views/Library/LibraryHome.swift:410)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:411)
- `let zoom: AlbumZoomGrid?` (Views/Library/LibraryHome.swift:412)
- `var titleOnly` (Views/Library/LibraryHome.swift:413)
- `var nowPlaying: Bool?` (Views/Library/LibraryHome.swift:414)
- `var opensOnTap` (Views/Library/LibraryHome.swift:415)
- `var body: some View` (Views/Library/LibraryHome.swift:417)

### LibraryAlbumsTools (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:3`

Used by 1 files: `Views/Library/LibraryListsView.swift` 1

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, DragEdgeScroller, FrameDriver, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderDrag, ReorderGrid, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var choice: AlbumSortChoice` (Views/Library/LibraryAlbumOrdering.swift:4)
- `var editing: Bool` (Views/Library/LibraryAlbumOrdering.swift:5)
- `let onBeginEditing: () -> Void` (Views/Library/LibraryAlbumOrdering.swift:6)
- `var body: some View` (Views/Library/LibraryAlbumOrdering.swift:8)

### LibraryAlbumsView (struct)

Declared: `Views/Library/LibraryListsView.swift:136`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryArtistsView, LibrarySongRow, LibrarySongSort, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/LibraryListsView.swift:181)

### LibraryArtistTile (struct)

Declared: `Views/Library/LibraryHome.swift:471`

Used by 1 files: `Debug/CornersView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let name: String` (Views/Library/LibraryHome.swift:472)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:473)
- `var nowPlaying: Bool?` (Views/Library/LibraryHome.swift:474)
- `var body: some View` (Views/Library/LibraryHome.swift:476)

### LibraryArtistsView (struct)

Declared: `Views/Library/LibraryListsView.swift:91`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibrarySongRow, LibrarySongSort, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/LibraryListsView.swift:94)

### LibraryChromeState (class)

Declared: `Views/Library/LibraryView.swift:37`

Used by 1 files: `Views/Social/SocialView.swift` 1

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Space, FavoritesView, HomeChrome, HomePage, HomePage.TopButton, HomeScroll, HomeScrollFade, HomeUnread, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryHome, LibraryJumpDestination, LibraryState, LibraryView, LocalAlbum, MusicFolderWatch, Notice, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SettingsTopBarButton, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryView.swift:50)
- `private(set) var scrolledAway` (Views/Library/LibraryView.swift:52)
- `private(set) var searchCovering` (Views/Library/LibraryView.swift:53)
- `var hidden: Bool` (Views/Library/LibraryView.swift:56)
- `func setSearchCovering(_ newValue: Bool)` (Views/Library/LibraryView.swift:58)
- `func setHidden(_ newValue: Bool, on place: HomeScroll, duration: Double)` (Views/Library/LibraryView.swift:63)
- `func show(_ place: HomeScroll, duration: Double)` (Views/Library/LibraryView.swift:68)

### LibraryFavoritesTile (struct)

Declared: `Views/Library/LibraryHome.swift:455`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let side: CGFloat` (Views/Library/LibraryHome.swift:456)
- `var titleOnly` (Views/Library/LibraryHome.swift:457)
- `var body: some View` (Views/Library/LibraryHome.swift:460)

### LibraryHome (struct)

Declared: `Views/Library/LibraryHome.swift:87`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let editing: Bool` (Views/Library/LibraryHome.swift:88)
- `let zoomGrid: AlbumZoomGrid` (Views/Library/LibraryHome.swift:89)
- `let onAddToPlaylist: ([MediaItem]) -> Void` (Views/Library/LibraryHome.swift:90)
- `let onDelete: (LocalAlbum) -> Void` (Views/Library/LibraryHome.swift:91)
- `var body: some View` (Views/Library/LibraryHome.swift:144)

### LibraryHomeShelf (enum)

Declared: `Views/Library/LibraryHome.swift:69`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `static let gridItems` (Views/Library/LibraryHome.swift:70)
- `static let songItems` (Views/Library/LibraryHome.swift:71)
- `static let pinColumns` (Views/Library/LibraryHome.swift:72)

### LibraryJump (class)

Declared: `Views/Library/LibraryJump.swift:4`

Used by 2 files: `Views/Album/AlbumEditOpen.swift` 1, `Views/MCUIHost/BackroomAccessories.swift` 2

Uses: AppRouter, LibraryJumpDestination, MCUISession, NativeNowPlayingPresenter, NowPlayingClose, NowPlayingHost, TouchLog, TrackDestination, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryJump.swift:5)
- `var page: TrackDestination?` (Views/Library/LibraryJump.swift:6)
- `func open(_ destination: TrackDestination?) -> Bool` (Views/Library/LibraryJump.swift:9)

### LibraryJumpDestination (struct)

Declared: `Views/Library/LibraryJump.swift:34`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: AppRouter, LibraryJump, MCUISession, NativeNowPlayingPresenter, NowPlayingClose, NowPlayingHost, TouchLog, TrackDestination, TrailingSwipeMarker.View

- `func body(content: Content) -> some View` (Views/Library/LibraryJump.swift:37)

### LibraryPinnedEntry (struct)

Declared: `Views/Library/LibraryHome.swift:75`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let pin: LibraryPin` (Views/Library/LibraryHome.swift:82)
- `let item: Item` (Views/Library/LibraryHome.swift:83)
- `var id: String` (Views/Library/LibraryHome.swift:84)

### LibraryPinnedEntry.Item (enum)

Declared: `Views/Library/LibraryHome.swift:76`

Used by: not traced (another type has the same name).

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

Cases: album, playlist, artist

### LibraryPins (class)

Declared: `Views/Library/LibraryPins.swift:5`

Used by 3 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/PinHistoryView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryState, MediaItem, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryPins.swift:6)
- `private(set) var pins: [LibraryPin]` (Views/Library/LibraryPins.swift:11)
- `private(set) var history: [LibraryPin]` (Views/Library/LibraryPins.swift:12)
- `var canPin: Bool` (Views/Library/LibraryPins.swift:19)
- `var current: [LibraryPin]` (Views/Library/LibraryPins.swift:21)
- `var earlier: [LibraryPin]` (Views/Library/LibraryPins.swift:23)
- `func isPinned(_ pin: LibraryPin) -> Bool` (Views/Library/LibraryPins.swift:47)
- `func pin(_ pin: LibraryPin, at index: Int? = nil)` (Views/Library/LibraryPins.swift:49)
- `func unpin(_ pin: LibraryPin)` (Views/Library/LibraryPins.swift:53)
- `func reorder(_ ids: [String])` (Views/Library/LibraryPins.swift:58)
- `func drop(_ payloads: [String]) -> Bool` (Views/Library/LibraryPins.swift:62)

### LibraryPlaylistTile (struct)

Declared: `Views/Library/LibraryHome.swift:437`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LibraryHome.swift:438)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:439)
- `var titleOnly` (Views/Library/LibraryHome.swift:440)
- `var nowPlaying: Bool?` (Views/Library/LibraryHome.swift:441)
- `var body: some View` (Views/Library/LibraryHome.swift:444)

### LibrarySectionHeader (struct)

Declared: `Views/Library/LibraryHome.swift:3`; extended: `Views/Library/LibraryHome.swift:59`

Used by 2 files: `Views/Library/PinHistoryView.swift` 2, `Views/Social/SocialProfile.swift` 3

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let title: String` (Views/Library/LibraryHome.swift:4)
- `init(title: String, destination: () -> Destination)` (Views/Library/LibraryHome.swift:8)
- `var body: some View` (Views/Library/LibraryHome.swift:20)
- `init(title: String)` (Views/Library/LibraryHome.swift:60)
- `init(title: String, onAdd: () -> Void)` (Views/Library/LibraryHome.swift:64)

### LibrarySongRow (struct)

Declared: `Views/Library/LibraryHome.swift:482`

Used by 2 files: `Debug/CornersView.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PinnedTile, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let song: MediaItem` (Views/Library/LibraryHome.swift:483)
- `let shown: SongShown` (Views/Library/LibraryHome.swift:484)
- `var body: some View` (Views/Library/LibraryHome.swift:489)

### LibrarySongsView (struct)

Declared: `Views/Library/LibraryListsView.swift:19`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistsView, LibrarySongRow, LibrarySongSort, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaGrid, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/LibraryListsView.swift:36)

### LibraryView (struct)

Declared: `Views/Library/LibraryView.swift:208`

Used by 1 files: `App/ContentView.swift` 1

Uses: AddToPlaylist, AlbumZoomGrid, AppRouter, AudioImportPicker, BackendSettingsView, Design, Design.Library, Design.Space, FavoritesView, HomeChrome, HomePage, HomePage.TopButton, HomeScroll, HomeScrollFade, HomeUnread, ImportLibrarySheet, KeyboardPeek, LaunchHooks, LibraryChromeState, LibraryHome, LibraryJumpDestination, LibraryState, LocalAlbum, MusicFolderWatch, Notice, PageTitleSwipe, Palette, PinEditMode, PinHistoryView, SearchSession, SearchView, SettingsTopBarButton, SlidingPageTitle, SlidingTopBarButtons, SocialFindButton, SocialInboxState, SocialMeButton, SocialRouteDestination, SocialView, SwipePager, TopBarButton, TopBarCheckmark, TouchLog, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/LibraryView.swift:240)

### LocalArtistCatalogView (struct)

Declared: `Views/Library/LocalArtistCatalogView.swift:253`

Used by 2 files: `Views/Artist/OnlineArtistView+Header.swift` 1, `Views/Artist/OnlineArtistView.swift` 1

Uses: AddToPlaylist, AlbumDownloads, AlbumPresentation, ArtistAlbumGroup, ArtistAppleReleases, ArtistCredits, ArtistCustomGroup, ArtistCustomGroups, ArtistGroupAlbumChoice, ArtistPage, ArtistReleaseList, ArtistSectionHeader, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistTabBar, ArtistYearIndex, ArtworkView, Design, Design.Control, Design.Library, Design.Line, Design.List, Design.Space, Design.TextSize, EraActionRow, FavoriteSymbol, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, MusicBackend, OnlineAlbum, PageSwipeHaptic, PageSwipeState, Palette, PlaybackCoordinator, SearchService, SearchService.Section, ShareKit, SongLength, StartPlayback, TopBarButton, TopBarCheckmark, TrailingSwipeMarker.View

- `let artistName: String` (Views/Library/LocalArtistCatalogView.swift:254)
- `init(artistName: String, start: ArtistPage = .all, apple: ArtistAppleReleases = ArtistAppleReleases())` (Views/Library/LocalArtistCatalogView.swift:273)
- `var body: some View` (Views/Library/LocalArtistCatalogView.swift:424)

### MediaGrid (enum)

Declared: `Views/Library/LibraryListsView.swift:4`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumOrder, AlbumSort, AlbumSortChoice, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkView, CoverColors, Design, Design.Library, Design.List, Design.Space, Design.TextSize, FileDefaults, FileStorage, FittedMarquee, LibraryAlbumCell, LibraryAlbumLabels, LibraryAlbumsTools, LibraryAlbumsView, LibraryArtistsView, LibrarySongRow, LibrarySongSort, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, LongPressTip, MarqueeText, MarqueeWidthKey, MediaItem, MusicBackend, Palette, PendingAlbumMerge, PlaybackCoordinator, ReorderGrid, StartPlayback, TileLabel, TopBarMenu, TrailingSwipeMarker.View

- `static let gap: CGFloat` (Views/Library/LibraryListsView.swift:5)

### MosaicArtworkView (struct)

Declared: `Views/Library/PlaylistsView.swift:218`

Used by 4 files: `Views/Album/AlbumDetailView+Header.swift` 1, `Views/History/LibraryChangesView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/PinHistoryView.swift` 1

Uses: AddToPlaylist, AddToPlaylistSheet, AlbumMenuAction, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, ModSettings, Palette, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SongCover, SongListPage, TopBarButton, TopController, TrailingSwipeMarker.View

- `let items: [MediaItem]` (Views/Library/PlaylistsView.swift:219)
- `let size: CGFloat` (Views/Library/PlaylistsView.swift:220)
- `var body: some View` (Views/Library/PlaylistsView.swift:229)

### NowPlayingClose (enum)

Declared: `Views/Library/LibraryJump.swift:20`

Used by 2 files: `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Social/SocialProfileCode.swift` 1

Uses: AppRouter, LibraryJump, LibraryJumpDestination, MCUISession, NativeNowPlayingPresenter, NowPlayingHost, TouchLog, TrackDestination, TrailingSwipeMarker.View

- `static func now()` (Views/Library/LibraryJump.swift:21)

### OnlinePlaylistView (struct)

Declared: `Views/Library/OnlinePlaylistView.swift:17`

Used by 2 files: `Views/Album/OnlineAlbumView.swift` 1, `Views/Search/SearchView+Open.swift` 1

Uses: AddToPlaylist, AlbumDetailView, AlbumDownloads, AlbumMenuAction, AlbumPresentation, ApplePlaylist, ApplePlaylistStore, Covers, DownloadMenuSymbol, LibraryState, MediaItem, OnlinePlaylist, PlayingMark, ShareKit, ShareText, StartPlayback, TrailingSwipeMarker.View

- `let playlist: OnlinePlaylist` (Views/Library/OnlinePlaylistView.swift:18)
- `var body: some View` (Views/Library/OnlinePlaylistView.swift:25)

### PendingAlbumMerge (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:318`

Used by 1 files: `Views/Library/LibraryListsView.swift` 2

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, ReorderDrag, ReorderGrid, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let dragged: String` (Views/Library/LibraryAlbumOrdering.swift:319)
- `let into: String` (Views/Library/LibraryAlbumOrdering.swift:320)
- `var id: String` (Views/Library/LibraryAlbumOrdering.swift:321)

### PinEditMode (class)

Declared: `Views/Library/LibraryPins.swift:84`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `static let shared` (Views/Library/LibraryPins.swift:85)
- `var editing` (Views/Library/LibraryPins.swift:86)
- `var showingHistory` (Views/Library/LibraryPins.swift:87)

### PinHistoryView (struct)

Declared: `Views/Library/PinHistoryView.swift:3`

Used by 1 files: `Views/Library/LibraryView.swift` 1

Uses: ArtistPhotoView, ArtworkView, Design, Design.Control, Design.Space, LibraryPin, LibraryPinList, LibraryPins, LibrarySectionHeader, LibraryState, LocalAlbum, MosaicArtworkView, Palette, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/PinHistoryView.swift:8)

### PinManageMenuItems (struct)

Declared: `Views/Library/LibraryPins.swift:90`

Used by 1 files: `Views/Album/AlbumActionMenu.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinEditMode, PinMenuItem, PinMenuItem.Spot, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let pin: LibraryPin` (Views/Library/LibraryPins.swift:91)
- `var body: some View` (Views/Library/LibraryPins.swift:94)

### PinMenuItem (struct)

Declared: `Views/Library/LibraryPins.swift:108`

Used by 2 files: `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumDetailView+AlbumMenu.swift` 2

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinEditMode, PinManageMenuItems, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let pin: LibraryPin` (Views/Library/LibraryPins.swift:111)
- `let spot: Spot` (Views/Library/LibraryPins.swift:112)
- `var body: some View` (Views/Library/LibraryPins.swift:115)

### PinMenuItem.Spot (enum)

Declared: `Views/Library/LibraryPins.swift:109`

Used by: no other file.

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinEditMode, PinManageMenuItems, PlaylistMenu, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

Cases: pin, unpin

### PinnedTile (struct)

Declared: `Views/Library/LibraryHome.swift:323`

Used by: no other file.

Uses: AddToPlaylist, AlbumDownloadIcon, AlbumFactsStore, AlbumZoomGrid, ArtistMenu, ArtistPageView, ArtistPhotoView, ArtworkGridTile, ArtworkView, Design, Design.Control, Design.Space, ExplicitBadge, FavoritesView, FittedMarquee, GridTile, LibraryAlbumTile, LibraryAlbumsView, LibraryArtistTile, LibraryArtistsView, LibraryFavoritesTile, LibraryHome, LibraryHomeShelf, LibraryHomeShelves, LibraryHomeShelves.PlaylistsHeader, LibraryPin, LibraryPinList, LibraryPinnedEntry, LibraryPins, LibraryPlaylistTile, LibrarySectionHeader, LibrarySongRow, LibrarySongsView, LibraryState, LocalAlbum, LocalAlbumMenu, MediaItem, ModSettings, MosaicArtworkView, MusicBackend, Palette, PlaylistDetailView, PlaylistMenu, PlaylistsView, ReorderGrid, SongLength, SongPages, SongShown, StartPlayback, TileGrid, TileGridView, TouchLog, TrailingSwipeMarker.View

- `let entry: LibraryPinnedEntry` (Views/Library/LibraryHome.swift:324)
- `let side: CGFloat` (Views/Library/LibraryHome.swift:325)
- `let zoomGrid: AlbumZoomGrid` (Views/Library/LibraryHome.swift:326)
- `let onAddToPlaylist: ([MediaItem]) -> Void` (Views/Library/LibraryHome.swift:327)
- `let onDelete: (LocalAlbum) -> Void` (Views/Library/LibraryHome.swift:328)
- `var body: some View` (Views/Library/LibraryHome.swift:368)

### PlaylistDetailView (struct)

Declared: `Views/Library/PlaylistsView.swift:111`

Used by 1 files: `Views/Library/LibraryHome.swift` 2

Uses: AddToPlaylist, AddToPlaylistSheet, AlbumMenuAction, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, ModSettings, MosaicArtworkView, Palette, PlaylistHistoryView, PlaylistMenu, PlaylistsView, SearchService.Section, SongCover, SongListPage, TopBarButton, TopController, TrailingSwipeMarker.View

- `let playlistID: UUID` (Views/Library/PlaylistsView.swift:112)
- `var body: some View` (Views/Library/PlaylistsView.swift:123)

### PlaylistMenu (struct)

Declared: `Views/Library/LibraryPins.swift:136`

Used by 2 files: `Views/Library/LibraryHome.swift` 2, `Views/Library/PlaylistsView.swift` 1

Uses: ArtistMenu, ArtistMenu.From, ArtistMenuPlace, ArtistPageLink, ArtistSongSource, FileDefaults, LibraryPin, LibraryPinList, LibraryPins, LibraryState, MediaItem, PinEditMode, PinManageMenuItems, PinMenuItem, PinMenuItem.Spot, SavedFile, SearchService, StartPlayback, TrackerSongs, TrailingSwipeMarker.View

- `let id: String` (Views/Library/LibraryPins.swift:137)
- `var managesPins` (Views/Library/LibraryPins.swift:138)
- `var body: some View` (Views/Library/LibraryPins.swift:141)

### PlaylistsView (struct)

Declared: `Views/Library/PlaylistsView.swift:12`

Used by 1 files: `Views/Library/LibraryHome.swift` 1

Uses: AddToPlaylist, AddToPlaylistSheet, AlbumMenuAction, ArtworkView, Design, Design.Corner, Design.Library, Design.List, Design.Space, Design.TextSize, FavoriteSymbol, FavoritesView, HostedSheet, LibraryPin, LibraryPins, LibraryState, MediaItem, ModSettings, MosaicArtworkView, Palette, PlaylistDetailView, PlaylistHistoryView, PlaylistMenu, SearchService.Section, SongCover, SongListPage, TopBarButton, TopController, TrailingSwipeMarker.View

- `var body: some View` (Views/Library/PlaylistsView.swift:20)

### ReorderDrag (class)

Declared: `Views/Library/LibraryAlbumOrdering.swift:53`

Used by: no other file.

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderGrid, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `var lifted: String?` (Views/Library/LibraryAlbumOrdering.swift:54)
- `var mergeTarget: String?` (Views/Library/LibraryAlbumOrdering.swift:55)
- `var raised` (Views/Library/LibraryAlbumOrdering.swift:56)
- `var finger: CGPoint` (Views/Library/LibraryAlbumOrdering.swift:57)
- `var grab: CGPoint` (Views/Library/LibraryAlbumOrdering.swift:58)
- `var size: CGSize` (Views/Library/LibraryAlbumOrdering.swift:59)
- `var slots` (Views/Library/LibraryAlbumOrdering.swift:60)
- `var hovering: String?` (Views/Library/LibraryAlbumOrdering.swift:61)

### ReorderGrid (struct)

Declared: `Views/Library/LibraryAlbumOrdering.swift:78`

Used by 2 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderDrag, ReorderLock, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `let items: [Item]` (Views/Library/LibraryAlbumOrdering.swift:79)
- `let columns: [GridItem]` (Views/Library/LibraryAlbumOrdering.swift:80)
- `let spacing: CGFloat` (Views/Library/LibraryAlbumOrdering.swift:81)
- `let onReorder: ([String]) -> Void` (Views/Library/LibraryAlbumOrdering.swift:82)
- `var onMerge: ((_ dragged: String, _ into: String) -> Void)?` (Views/Library/LibraryAlbumOrdering.swift:83)
- `let cell: (Item) -> Cell` (Views/Library/LibraryAlbumOrdering.swift:84)
- `var body: some View` (Views/Library/LibraryAlbumOrdering.swift:96)

### ReorderLock (enum)

Declared: `Views/Library/LibraryAlbumOrdering.swift:48`

Used by 2 files: `Views/Stats/HorizontalPageSwipe.swift` 1, `Views/Stats/StatsGraph.swift` 2

Uses: AlbumOrder, AlbumOrder.DropZone, AlbumOrder.Slots, AlbumSort, AlbumSortChoice, DragEdgeScroller, FrameDriver, LibraryAlbumsTools, LibraryState, PageSwipeHaptic, PendingAlbumMerge, ReorderDrag, ReorderGrid, TopBarButton, TopBarCheckmark, TopBarMenu, TouchLog, TouchlessRepresentable, TouchlessView, TrailingSwipeMarker.View

- `static var held` (Views/Library/LibraryAlbumOrdering.swift:49)

### SongListPage (struct)

Declared: `Views/Library/SongListPage.swift:3`

Used by 2 files: `Views/Library/FavoritesView.swift` 1, `Views/Library/PlaylistsView.swift` 1

Uses: AddToPlaylist, AlbumDetailView, AlbumDownloads, AlbumMenuAction, AlbumPresentation, Covers, LibraryPin, LibraryState, ListBackdrop, MediaItem, PlayOrigin, PlayingMark, ShareKit, ShareText, StartPlayback, TrackInfoPopoverView, TrailingSwipeMarker.View

- `let name: String` (Views/Library/SongListPage.swift:4)
- `let listKey: String` (Views/Library/SongListPage.swift:5)
- `var curator: String` (Views/Library/SongListPage.swift:6)
- `let items: [MediaItem]` (Views/Library/SongListPage.swift:7)
- `var menuActions: [AlbumMenuAction]` (Views/Library/SongListPage.swift:8)
- `var marksFavorites` (Views/Library/SongListPage.swift:9)
- `var onMoveSong: ((MediaItem) -> Void)?` (Views/Library/SongListPage.swift:10)
- `let onRemoveSong: (MediaItem) -> Void` (Views/Library/SongListPage.swift:11)
- `var onReorder: (([String]) -> Void)?` (Views/Library/SongListPage.swift:12)
- `var libraryPin: LibraryPin?` (Views/Library/SongListPage.swift:13)
- `var body: some View` (Views/Library/SongListPage.swift:17)

## Extensions here of types from elsewhere

### View (a system type)

Extended in: `Views/Library/LibraryAlbumOrdering.swift:324`, `Views/Library/LibraryHome.swift:431`

- `func albumMergeAlert(_ pending: Binding<PendingAlbumMerge?>) -> some View` (Views/Library/LibraryAlbumOrdering.swift:325)
- `func albumCoverBeforeOpen(_ album: LocalAlbum) -> some View` (Views/Library/LibraryHome.swift:432)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### add (9 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:82`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:62`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:38`
- CacheBook: `Backend/Support/WorkActivity.swift:180`
- CommentOutbox: `Core/Comments/CommentWire.swift:253`
- PlayArt.Cover: `Core/History/PlayArt.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:50`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:64`
- TrailStore: `Backend/History/TrailStore.swift:50`

### albumIDs (2 types)

- ArtistCustomGroup: `Views/Library/LocalArtistCatalogView.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:232`

### albums (13 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:107`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:47`
- LibraryState: `Backend/State/LibraryState.swift:233`, `Backend/State/LibraryStateLists.swift:26`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:20`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

### artistName (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:70`
- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:6`
- ArtistStats: `Core/Stats/PlayStats.swift:54`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:753`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:59`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### begin (9 types)

- Activity: `Backend/Support/WorkActivity.swift:65`
- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:53`
- CleanBook: `Core/Clean/CleanRun.swift:46`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:249`
- NativeMorphDriver: `Views/NowPlaying/NativeMorphDriver.swift:329`
- SearchRepeat: `Core/Search/SearchRepeat.swift:16`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:141`
- TouchLog: `Debug/TouchLog.swift:35`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:59`

### canPin (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:45`
- LibraryPins: `Views/Library/LibraryPins.swift:19`

### choice (2 types)

- CommentMatchMemory: `Core/Comments/CommentMatch.swift:64`
- LibraryAlbumsTools: `Views/Library/LibraryAlbumOrdering.swift:4`

### color (10 types)

- AlbumRowRule: `Views/Album/AlbumLight.swift:90`
- FittedMarquee: `Views/Library/LibraryListsView.swift:299`
- HistoryMapView.Stroke: `Views/History/HistoryMapView.swift:37`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:16`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:30`
- ProfileColor: `Views/Social/SocialSample.swift:10`
- SocialPerson: `Views/Social/SocialSample.swift:30`
- SongCommentAvatar: `Views/NowPlaying/SongCommentsViews.swift:142`
- TileLabel: `Views/Shared/StatsLook.swift:205`
- TrailPaint: `Views/History/HistoryMapView.swift:213`

### columns (3 types)

- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:80`
- TileGrid: `Views/Shared/StatsLook.swift:138`
- TileGridView: `Views/Shared/StatsLook.swift:145`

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

### curator (3 types)

- ApplePlaylist: `Backend/Search/ApplePlaylist.swift:18`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:7`
- SongListPage: `Views/Library/SongListPage.swift:6`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:42`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:72`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### deletable (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:168`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:34`

### drop (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:18`
- LibraryPins: `Views/Library/LibraryPins.swift:62`

### earlier (2 types)

- LibraryPinList: `Core/Library/LibraryPinList.swift:91`
- LibraryPins: `Views/Library/LibraryPins.swift:23`

### editing (3 types)

- LibraryAlbumsTools: `Views/Library/LibraryAlbumOrdering.swift:5`
- LibraryHome: `Views/Library/LibraryHome.swift:88`
- PinEditMode: `Views/Library/LibraryPins.swift:86`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:76`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:316`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### entry (2 types)

- FavoritesFile: `Core/Library/FavoritesFile.swift:9`
- PinnedTile: `Views/Library/LibraryHome.swift:324`

### finger (2 types)

- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:260`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:57`

### frames (5 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:220`
- DemucsLayout: `Core/Clean/DemucsLayout.swift:7`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:242`
- MCUIArtworkSwipeArea: `Views/MCUIHost/MCUIMount.swift:385`
- WaveformBars: `Core/NowPlaying/WaveformBars.swift:6`

### from (3 types)

- AlbumDockFlyer: `Views/Album/AlbumRowDownloads.swift:96`
- ArtistMenu: `Views/Library/LibraryPins.swift:173`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:4`

### gap (8 types)

- AlbumLightLayout: `Views/Album/AlbumLight.swift:16`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:324`
- BottomStack.Rest: `Core/Shared/BottomStack.swift:19`
- Lantern: `Backend/Support/Lantern+Device.swift:44`
- MediaGrid: `Views/Library/LibraryListsView.swift:5`
- PageCard: `Views/Shared/SwipePager.swift:286`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:4`
- TopBarSize: `Views/Shared/ToolbarChrome.swift:87`

### grab (2 types)

- PageSwipeState: `Views/Shared/SwipePager.swift:200`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:58`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### held (4 types)

- ArtToy: `Core/Album/ArtToy.swift:10`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:477`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:93`
- ReorderLock: `Views/Library/LibraryAlbumOrdering.swift:49`

### hidden (5 types)

- BottomStack.Layer: `Core/Shared/BottomStack.swift:47`
- HomeChrome: `Core/Library/HomePage.swift:91`
- LibraryChromeState: `Views/Library/LibraryView.swift:56`
- StatsChromeState: `Views/Stats/RadioView.swift:11`
- ToastTopBarHiding: `Views/Shared/Toast.swift:224`

### history (3 types)

- LibraryPins: `Views/Library/LibraryPins.swift:12`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:74`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:56`

### index (7 types)

- AlbumShelf: `Core/Album/AlbumShelf.swift:5`
- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:167`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:68`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:70`
- RecordingPick.Result: `Core/Search/CatalogIdentity.swift:279`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:7`
- TourController: `Views/Onboarding/Tour.swift:103`

### item (23 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- MapTop: `Core/History/MapDays.swift:9`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:536`
- PlayArt.Cover: `Core/History/PlayArt.swift:19`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:263`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:65`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:238`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### items (21 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:281`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:32`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:219`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:547`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:79`
- ShareKit: `Views/Shared/ShareKit.swift:59`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:316`
- SongListPage: `Views/Library/SongListPage.swift:7`
- SongPages: `Views/Shared/SongPages.swift:4`
- SoundCloudLibrary.Page: `Core/Import/WebSession/SoundCloudLibrary.swift:10`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:10`
- TidalLibrary.Page: `Core/Import/WebSession/TidalLibrary.swift:10`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:10`

### libraryPin (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:114`
- SongListPage: `Views/Library/SongListPage.swift:13`

### managesPins (3 types)

- ArtistMenu: `Views/Library/LibraryPins.swift:174`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:256`
- PlaylistMenu: `Views/Library/LibraryPins.swift:138`

### marksFavorites (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:181`
- SongListPage: `Views/Library/SongListPage.swift:9`

### menuActions (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView.swift:36`
- SongListPage: `Views/Library/SongListPage.swift:8`

### now (2 types)

- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:97`
- NowPlayingClose: `Views/Library/LibraryJump.swift:21`

### nowPlaying (10 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:244`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:58`, `Views/Shared/ExplicitBadge.swift:62`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:206`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:304`
- GridTile: `Views/Shared/StatsLook.swift:160`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:414`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:474`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:441`
- LibraryState: `Backend/State/LibraryState.swift:323`
- SongShown.State: `Core/SongState/SongState.swift:26`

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

### onAddToPlaylist (7 types)

- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:60`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:113`
- LibraryHome: `Views/Library/LibraryHome.swift:90`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:254`
- NativeDotsMenu: `Views/Shared/NativeDotsMenu.swift:11`
- PinnedTile: `Views/Library/LibraryHome.swift:327`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`

### onDelete (4 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:169`
- LibraryHome: `Views/Library/LibraryHome.swift:91`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:255`
- PinnedTile: `Views/Library/LibraryHome.swift:328`

### onMoveSong (2 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:15`
- SongListPage: `Views/Library/SongListPage.swift:10`

### onReorder (3 types)

- AlbumEditCart: `Views/Album/AlbumEditPieces.swift:13`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:82`
- SongListPage: `Views/Library/SongListPage.swift:12`

### onSelect (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:170`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:264`

### open (10 types)

- AlbumEditOpen: `Views/Album/AlbumEditOpen.swift:7`
- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:134`, `Views/Album/AlbumZoomPush.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:11`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:218`
- SocialPush: `Views/Social/SocialView.swift:117`
- SocialRoute: `Views/Social/SocialView.swift:137`

### page (14 types)

- AlbumLookup: `Core/Library/AlbumLookup.swift:25`
- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- CommentsService: `Backend/Comments/CommentsService.swift:71`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:402`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:481`
- SocialPage: `Views/Social/SocialView.swift:84`
- SocialPageHost: `Views/Social/SocialView.swift:151`
- SocialRoute: `Views/Social/SocialView.swift:135`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:27`

### pin (5 types)

- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:82`
- LibraryPins: `Views/Library/LibraryPins.swift:49`
- ModulePins: `Core/Modules/ModulePins.swift:26`
- PinManageMenuItems: `Views/Library/LibraryPins.swift:91`
- PinMenuItem: `Views/Library/LibraryPins.swift:111`

### place (14 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- HomeScrollFade: `Views/Library/LibraryView.swift:113`
- MapBubble: `Core/History/MapBubble.swift:33`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SchoolPlace: `Core/Models/SchoolSearch.swift:5`
- SchoolSearch: `Core/Models/SchoolSearch.swift:19`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:106`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`
- TrailStore: `Backend/History/TrailStore.swift:7`

### playlist (7 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:39`
- OnlinePlaylistView: `Views/Library/OnlinePlaylistView.swift:18`
- OperationSummary: `Core/History/HistoryModels.swift:78`
- PlaylistBook: `Core/Library/PlaylistBook.swift:16`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:27`
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:93`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:110`

### playlistID (6 types)

- LibraryChangeDetailView.Side: `Views/History/LibraryChangesView.swift:231`
- NamedSnapshot: `Core/History/HistoryModels.swift:106`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:139`
- PlaylistDetailView: `Views/Library/PlaylistsView.swift:112`
- PlaylistHistoryView: `Views/History/PlaylistHistoryView.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:62`

### present (7 types)

- AddToPlaylist: `Views/Library/PlaylistsView.swift:171`
- FilePicker: `Views/Shared/FilePicker.swift:8`
- FittedSheet: `Views/Shared/SheetHeights.swift:95`
- HostedSheet: `Views/Shared/SheetHeights.swift:113`
- ShareKit: `Views/Shared/ShareKit.swift:11`, `Views/Shared/ShareKit.swift:27`
- SheetSpike: `Debug/LaunchHooks.swift:406`
- TrackInfoPresenter: `Views/NowPlaying/PlaybackMenuContent.swift:254`

### raised (2 types)

- Lantern.Mark: `Backend/Support/Lantern.swift:64`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:56`

### releases (3 types)

- AlbumShelfOrder: `Core/Album/AlbumShelf.swift:34`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:47`
- OnlineAlbum: `Views/Album/OnlineAlbumView.swift:365`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:489`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- Shelf: `Backend/Store/Cache.swift:360`
- StoreDisk: `Backend/Store/StoreDisk.swift:56`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### reorder (4 types)

- LibraryPins: `Views/Library/LibraryPins.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:58`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:78`
- SearchService: `Backend/Search/SearchService.swift:523`

### scroller (2 types)

- DragEdgeScroller.Probe: `Views/Library/LibraryAlbumOrdering.swift:297`
- DragEdgeScroller.ProbeView: `Views/Library/LibraryAlbumOrdering.swift:309`

### seconds (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- HomeScrollFade: `Views/Library/LibraryView.swift:115`
- MapTop: `Core/History/MapDays.swift:10`
- PlayShare.Row: `Core/Models/PlayShare.swift:7`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:9`

### setHidden (2 types)

- LibraryChromeState: `Views/Library/LibraryView.swift:63`
- StatsChromeState: `Views/Stats/RadioView.swift:12`

### show (5 types)

- HomeChrome: `Core/Library/HomePage.swift:97`
- LibraryChromeState: `Views/Library/LibraryView.swift:68`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:143`
- SongComments: `Views/NowPlaying/SongComments.swift:231`
- Toast: `Views/Shared/Toast.swift:31`, `Views/Shared/Toast.swift:35`

### size (24 types)

- ArtistMotionHeader: `Views/Artist/ArtistMotionHeader.swift:9`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:181`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:37`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:297`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:11`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:220`
- NetworkLedger: `Core/History/NetworkLedger.swift:79`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### slots (4 types)

- AlbumDockFlight: `Views/Album/AlbumRowDownloads.swift:150`
- DownloadLanes: `Core/Downloads/DownloadLanes.swift:15`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:60`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:482`

### song (25 types)

- BackroomLink: `Core/Create/BackroomLink.swift:23`
- CommentMatchOption: `Core/Comments/CommentMatch.swift:15`
- CommentsService: `Backend/Comments/CommentsService.swift:50`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:35`, `Views/Shared/ExplicitBadge.swift:39`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:143`
- LibrarySongRow: `Views/Library/LibraryHome.swift:483`
- LibraryState: `Backend/State/LibraryState.swift:281`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:13`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:44`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:214`
- ShareKit: `Views/Shared/ShareKit.swift:39`
- SocialChartSong: `Views/Social/SocialSample.swift:165`
- SocialChats: `Views/Social/SocialChats.swift:43`
- SocialCover: `Views/Social/SocialSample.swift:307`
- SocialMessage: `Views/Social/SocialChatPage.swift:11`
- SocialNote: `Views/Social/SocialSample.swift:46`
- SocialReaction: `Views/Social/SocialSample.swift:64`
- SocialRecap: `Views/Social/SocialSample.swift:94`
- SocialRecapTrack: `Views/Social/SocialSample.swift:77`
- SocialRepliedCard: `Views/Social/SocialChatPage.swift:210`
- SongLoading: `Backend/Playback/StartPlayback.swift:90`
- SongRow: `Views/Album/AlbumSongRow.swift:9`
- SongVideoSwitchButton: `Views/Album/SongVideoSwitch.swift:33`
- SpeedingMark: `Core/History/Speeding.swift:9`
- StartPlayback: `Backend/Playback/StartPlayback.swift:17`, `Backend/Playback/StartPlayback.swift:29`

### spacing (4 types)

- PictureCardLook: `Views/Shared/PictureCardLooks.swift:6`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:81`
- SocialFlow: `Views/Social/SocialProfile.swift:925`
- TrailFilter: `Core/History/TrailFilter.swift:34`

### stop (9 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:82`
- BottomChromeTop: `Views/Album/AlbumEditPanel.swift:337`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:29`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:269`
- FlightFramePump: `Views/NowPlaying/FlightVideo.swift:162`
- FrameDriver: `Views/Shared/SwipePager.swift:367`
- MusicFolderWatch: `Backend/Library/MusicFolderWatch.swift:21`
- PageSlideDriver: `Views/Shared/SwipePager.swift:164`
- WebSignIn: `Core/Import/WebSignIn.swift:13`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:515`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:86`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ContentView: `App/ContentView.swift:556`
- GridTile: `Views/Shared/StatsLook.swift:157`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- OnlineArtist: `Backend/Search/SearchProvider.swift:101`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:691`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`

### titleOnly (3 types)

- LibraryAlbumTile: `Views/Library/LibraryHome.swift:413`
- LibraryFavoritesTile: `Views/Library/LibraryHome.swift:457`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:440`

### titles (2 types)

- ArtistTabBar: `Views/Library/LocalArtistCatalogView.swift:166`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:34`

### weight (3 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:28`
- FittedMarquee: `Views/Library/LibraryListsView.swift:298`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:15`

### width (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:35`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:37`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:6`
- GlassRimRing: `Views/Shared/ArtworkView.swift:157`
- ImportWindow: `Core/Import/ImportWindow.swift:7`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:250`
- ProgressBarView: `Views/NowPlaying/NowPlayingProgressBars.swift:15`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:10`
- TrailingFade: `Views/Shared/TrailingFade.swift:4`

### zoom (2 types)

- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:252`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:412`

### zoomGrid (3 types)

- LibraryHome: `Views/Library/LibraryHome.swift:89`
- PinnedTile: `Views/Library/LibraryHome.swift:326`
- SearchView: `Views/Search/SearchView.swift:59`
