# Views-Artist

Folder `Backroom/Views/Artist`: 6 files, 17 types, 70 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (19), Backend-Search (17), Views-Shared (16), Views-Library (9), Core-Search (5), Views-Album (5), Backend-State (4), Core-Artist (4), Backend-Artwork (3), Core-Models (3), Backend-Library (2), Backend-Playback (2), Backend-Settings (2), Backend-Store (2), Backend-Work (2), Core-SongState (2), Core-Support (2), Debug (2), Core-Album (1), Core-Library (1).

Its types are used from: Views-Library (14), Views-Album (3), Views-Stats (3), Views-NowPlaying (2), Views-Search (2), Views-Social (2), Views-Trackers (2), Views-History (1), Views-Shared (1).

## Files

- `Views/Artist/AppleSeeAllViews.swift`: AppleCardsSeeAllView, TopSongsSeeAllView
- `Views/Artist/ArtistPhotoView.swift`: ArtistPhotoView
- `Views/Artist/ArtistSectionHeader.swift`: ArtistEraTitle, ArtistSectionHeader
- `Views/Artist/ArtistShelves.swift`: ArtistPageView, ArtistSectionStore, ArtistSectionsSheet, OnlineArtist (extension)
- `Views/Artist/LocalArtistSections.swift`: ArtistAlbumGroup (extension), ArtistSongIndex, ArtistSongIndex.Song, LibraryArtistLookup, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache
- `Views/Artist/OnlineArtistView.swift`: ArtistMotionHeader, OnlineArtistView

## Types

### AppleCardsSeeAllView (struct)

Declared: `Views/Artist/AppleSeeAllViews.swift:95`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 2

Uses: AddToPlaylist, AddressCheck, ApplePageCard, ArtistAlbumIndex, ArtworkView, ClipRelease.Link, Design, Design.Artist, Design.Control, Design.Page, Design.Space, Design.TextSize, ExplicitBadge, LibraryState, MediaItem, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, SongShown, StartPlayback, TopSongsSeeAllView, TrailingSwipeMarker.View

- `let title: String` (Views/Artist/AppleSeeAllViews.swift:96)
- `var artist: String` (Views/Artist/AppleSeeAllViews.swift:97)
- `let cards: [ApplePageCard]` (Views/Artist/AppleSeeAllViews.swift:98)
- `var body: some View` (Views/Artist/AppleSeeAllViews.swift:100)

### ArtistEraTitle (struct)

Declared: `Views/Artist/ArtistSectionHeader.swift:3`

Used by 1 files: `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistSectionHeader, Design, Design.Page, Design.Space, Palette, TrailingSwipeMarker.View

- `let text: String` (Views/Artist/ArtistSectionHeader.swift:4)
- `var body: some View` (Views/Artist/ArtistSectionHeader.swift:6)

### ArtistMotionHeader (struct)

Declared: `Views/Artist/OnlineArtistView.swift:1134`

Used by: no other file.

Uses: AddToPlaylist, AddressCheck, AlbumShelfOrder, AppleArtistPage, AppleCardsSeeAllView, ApplePageCard, AppleStorefront, ArtistAlbumGroup, ArtistAlbumIndex, ArtistAppleReleases, ArtistCustomGroups, ArtistLogo, ArtistPage, ArtistPhotoView, ArtistPhotos, ArtistPlayButton, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistShelf, ArtworkView, CatalogMerge, ClipRelease.Link, CoverPicture, Covers, Design, Design.Artist, Design.Control, Design.Page, Design.Space, Design.TextSize, ErrorNotice, ExplicitBadge, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, ModSettings, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlineArtistView, OnlinePlaylist, OnlineVideo, SearchService, SearchService.ArtistContent, ShelfItem, ShelfPager, SongPages, SongShown, StartPlayback, TopBarMenu, TopSongsSeeAllView, TouchLog, TrailingSwipeMarker.View, Work

- `let url: URL` (Views/Artist/OnlineArtistView.swift:1135)
- `let posterURL: URL?` (Views/Artist/OnlineArtistView.swift:1136)
- `let size: CGFloat` (Views/Artist/OnlineArtistView.swift:1137)
- `var body: some View` (Views/Artist/OnlineArtistView.swift:1142)

### ArtistPageView (struct)

Declared: `Views/Artist/ArtistShelves.swift:48`

Used by 5 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: ArtistPageLink, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistShelf, Design.List, FileDefaults, OnlineArtist, OnlineArtistView, TrailingSwipeMarker.View

- `let name: String` (Views/Artist/ArtistShelves.swift:49)
- `init(name: String)` (Views/Artist/ArtistShelves.swift:53)
- `var body: some View` (Views/Artist/ArtistShelves.swift:60)

### ArtistPhotoView (struct)

Declared: `Views/Artist/ArtistPhotoView.swift:3`

Used by 12 files: `Views/Album/AlbumArtistsPopover.swift` 1, `Views/Artist/OnlineArtistView.swift` 2, `Views/History/SessionsHeader.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/PinHistoryView.swift` 1, `Views/Search/SearchView.swift` 1, `Views/Shared/StatsLook.swift` 1, `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialRecapReveal.swift` 2, `Views/Stats/RadioView.swift` 1, `Views/Stats/StatsGraph.swift` 1

Uses: ArtistPhotoRules, ArtistPhotos, ArtworkView, LibraryListsMemo, LibraryState, TrailingSwipeMarker.View

- `let name: String` (Views/Artist/ArtistPhotoView.swift:4)
- `let size: CGFloat` (Views/Artist/ArtistPhotoView.swift:5)
- `var known: URL?` (Views/Artist/ArtistPhotoView.swift:6)
- `var fallback: URL?` (Views/Artist/ArtistPhotoView.swift:7)
- `var body: some View` (Views/Artist/ArtistPhotoView.swift:22)

### ArtistSectionHeader (struct)

Declared: `Views/Artist/ArtistSectionHeader.swift:14`

Used by 2 files: `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistEraTitle, Design, Design.Page, Design.Space, Palette, TrailingSwipeMarker.View

- `let title: String` (Views/Artist/ArtistSectionHeader.swift:15)
- `let subtitle: String?` (Views/Artist/ArtistSectionHeader.swift:16)
- `let action: () -> Action` (Views/Artist/ArtistSectionHeader.swift:17)
- `var body: some View` (Views/Artist/ArtistSectionHeader.swift:19)

### ArtistSectionStore (class)

Declared: `Views/Artist/ArtistShelves.swift:4`

Used by 2 files: `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: ArtistPageLink, ArtistPageView, ArtistSectionOrder, ArtistSectionsSheet, ArtistShelf, Design.List, FileDefaults, OnlineArtist, OnlineArtistView, TrailingSwipeMarker.View

- `static let shared` (Views/Artist/ArtistShelves.swift:5)
- `private(set) var order: [ArtistShelf]` (Views/Artist/ArtistShelves.swift:6)
- `func move(from source: IndexSet, to destination: Int)` (Views/Artist/ArtistShelves.swift:12)

### ArtistSectionsSheet (struct)

Declared: `Views/Artist/ArtistShelves.swift:18`

Used by 2 files: `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: ArtistPageLink, ArtistPageView, ArtistSectionOrder, ArtistSectionStore, ArtistShelf, Design.List, FileDefaults, OnlineArtist, OnlineArtistView, TrailingSwipeMarker.View

- `var body: some View` (Views/Artist/ArtistShelves.swift:21)

### ArtistSongIndex (struct)

Declared: `Views/Artist/LocalArtistSections.swift:86`

Used by 1 files: `Views/Library/LibraryListsView.swift` 2

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, Covers, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `init(_ songs: [Song])` (Views/Artist/LocalArtistSections.swift:96)
- `static func positions(of names: [String]) -> [String: [Int]]` (Views/Artist/LocalArtistSections.swift:111)
- `func songs(by artist: String, primary: String) -> [Int]` (Views/Artist/LocalArtistSections.swift:123)

### ArtistSongIndex.Song (struct)

Declared: `Views/Artist/LocalArtistSections.swift:87`

Used by: not traced (another type has the same name).

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, Covers, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `let libraryArtist: String` (Views/Artist/LocalArtistSections.swift:88)
- `let artistName: String` (Views/Artist/LocalArtistSections.swift:89)
- `let albumArtistName: String?` (Views/Artist/LocalArtistSections.swift:90)

### LibraryArtistLookup (struct)

Declared: `Views/Artist/LocalArtistSections.swift:128`

Used by 2 files: `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 3

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistSongIndex, Covers, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `let songs: [MediaItem]` (Views/Artist/LocalArtistSections.swift:129)
- `let albums: [LocalAlbum]` (Views/Artist/LocalArtistSections.swift:130)
- `let albumOfSong: [Int]` (Views/Artist/LocalArtistSections.swift:131)
- `let libraryArtists: [String]` (Views/Artist/LocalArtistSections.swift:132)
- `let named: [String: [Int]]` (Views/Artist/LocalArtistSections.swift:133)
- `init(albums: [LocalAlbum], song: (MediaItem) -> MediaItem?)` (Views/Artist/LocalArtistSections.swift:135)
- `static func make(_ state: LibraryState) -> LibraryArtistLookup` (Views/Artist/LocalArtistSections.swift:154)
- `func matchIndex() -> ArtistSongIndex` (Views/Artist/LocalArtistSections.swift:158)
- `func songs(named artist: String) -> [MediaItem]` (Views/Artist/LocalArtistSections.swift:165)

### LocalArtistSection (struct)

Declared: `Views/Artist/LocalArtistSections.swift:5`

Used by 2 files: `Views/Artist/OnlineArtistView.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistSongIndex, Covers, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `let id: String` (Views/Artist/LocalArtistSections.swift:6)
- `let name: String` (Views/Artist/LocalArtistSections.swift:7)
- `let subtitle: String` (Views/Artist/LocalArtistSections.swift:8)
- `let coverURL: URL?` (Views/Artist/LocalArtistSections.swift:9)
- `let tracks: [MediaItem]` (Views/Artist/LocalArtistSections.swift:10)
- `let group: ArtistAlbumGroup` (Views/Artist/LocalArtistSections.swift:11)
- `let albumID: String?` (Views/Artist/LocalArtistSections.swift:12)
- `var online: OnlineAlbum?` (Views/Artist/LocalArtistSections.swift:13)

### LocalArtistSections (struct)

Declared: `Views/Artist/LocalArtistSections.swift:16`

Used by 2 files: `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LocalArtistCatalogView.swift` 2

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistSongIndex, Covers, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `static let unsorted` (Views/Artist/LocalArtistSections.swift:22)
- `let version: Int` (Views/Artist/LocalArtistSections.swift:24)
- `let tracks: [MediaItem]` (Views/Artist/LocalArtistSections.swift:25)
- `let sections: [LocalArtistSection]` (Views/Artist/LocalArtistSections.swift:26)
- `let albums: [String: AlbumMatch]` (Views/Artist/LocalArtistSections.swift:27)
- `static func build(artist: String, lookup: LibraryArtistLookup, index: ArtistSongIndex, version: Int) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:29)
- `func searched(_ text: String) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:47)

### LocalArtistSections.AlbumMatch (struct)

Declared: `Views/Artist/LocalArtistSections.swift:17`

Used by: no other file.

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistSongIndex, Covers, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `let id: String` (Views/Artist/LocalArtistSections.swift:18)
- `let group: ArtistAlbumGroup` (Views/Artist/LocalArtistSections.swift:19)

### LocalArtistSectionsCache (enum)

Declared: `Views/Artist/LocalArtistSections.swift:171`

Used by 2 files: `Views/Artist/OnlineArtistView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 3

Uses: AlbumPresentation, ArtistAlbumGroup, ArtistCredits, ArtistSongIndex, Covers, LibraryArtistLookup, LibraryListsMemo, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `static let store` (Views/Artist/LocalArtistSections.swift:172)
- `static func now(artist: String, state: LibraryState) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:183)
- `static func peek(artist: String, state: LibraryState) -> LocalArtistSections?` (Views/Artist/LocalArtistSections.swift:196)
- `static func load(artist: String, state: LibraryState) async -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:200)
- `static func searched(_ base: LocalArtistSections, artist: String, search: String) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:218)

### OnlineArtistView (struct)

Declared: `Views/Artist/OnlineArtistView.swift:16`

Used by 4 files: `Views/Album/AlbumDetailView.swift` 1, `Views/Artist/ArtistShelves.swift` 2, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Search/SearchView.swift` 1

Uses: AddToPlaylist, AddressCheck, AlbumShelfOrder, AppleArtistPage, AppleCardsSeeAllView, ApplePageCard, AppleStorefront, ArtistAlbumGroup, ArtistAlbumIndex, ArtistAppleReleases, ArtistCustomGroups, ArtistLogo, ArtistMotionHeader, ArtistPage, ArtistPhotoView, ArtistPhotos, ArtistPlayButton, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistShelf, ArtworkView, CatalogMerge, ClipRelease.Link, CoverPicture, Covers, Design, Design.Artist, Design.Control, Design.Page, Design.Space, Design.TextSize, ErrorNotice, ExplicitBadge, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, ModSettings, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlinePlaylist, OnlineVideo, SearchService, SearchService.ArtistContent, ShelfItem, ShelfPager, SongPages, SongShown, StartPlayback, TopBarMenu, TopSongsSeeAllView, TouchLog, TrailingSwipeMarker.View, Work

- `let artist: OnlineArtist` (Views/Artist/OnlineArtistView.swift:17)
- `init(artist: OnlineArtist)` (Views/Artist/OnlineArtistView.swift:55)
- `var body: some View` (Views/Artist/OnlineArtistView.swift:153)

### TopSongsSeeAllView (struct)

Declared: `Views/Artist/AppleSeeAllViews.swift:17`

Used by 1 files: `Views/Artist/OnlineArtistView.swift` 1

Uses: AddToPlaylist, AddressCheck, AppleCardsSeeAllView, ApplePageCard, ArtistAlbumIndex, ArtworkView, ClipRelease.Link, Design, Design.Artist, Design.Control, Design.Page, Design.Space, Design.TextSize, ExplicitBadge, LibraryState, MediaItem, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, SongShown, StartPlayback, TrailingSwipeMarker.View

- `let artistName: String` (Views/Artist/AppleSeeAllViews.swift:18)
- `let songs: [MediaItem]` (Views/Artist/AppleSeeAllViews.swift:19)
- `let albumIndex: ArtistAlbumIndex` (Views/Artist/AppleSeeAllViews.swift:20)
- `var body: some View` (Views/Artist/AppleSeeAllViews.swift:24)

## Extensions here of types from elsewhere

### ArtistAlbumGroup (from Views-Library)

Extended in: `Views/Artist/LocalArtistSections.swift:3`


### OnlineArtist (from Backend-Search)

Extended in: `Views/Artist/ArtistShelves.swift:40`

- `static func library(_ name: String) -> OnlineArtist` (Views/Artist/ArtistShelves.swift:41)
- `var isLibraryOnly: Bool` (Views/Artist/ArtistShelves.swift:45)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### action (21 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:159`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:53`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:295`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:138`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:77`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:89`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:81`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:120`
- TourStep: `Views/Onboarding/Tour.swift:39`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:90`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:52`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:48`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:57`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumIndex (2 types)

- MediaLibrary: `Backend/Library/MediaLibrary.swift:125`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:20`

### albums (12 types)

- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:4`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:35`
- ArtworkLimits.MotionLeft: `Core/Artwork/ArtworkLimits.swift:106`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:130`
- LibraryState: `Backend/State/LibraryState.swift:264`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:27`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:11`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:93`
- SearchService: `Backend/Search/SearchService.swift:25`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:400`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:85`
- StatsDay: `Core/Stats/PlayStats.swift:105`

### artist (24 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:45`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:97`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PastRecap: `Core/Stats/WeeklyRecapNotice.swift:27`
- PastRecapRow.Payload: `Backend/Create/CreateService.swift:863`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:273`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:7`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### artistName (13 types)

- AlbumStats: `Core/Stats/PlayStats.swift:70`
- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:89`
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

### build (2 types)

- LazyMenuItems: `Views/Album/AlbumRowDownloads.swift:231`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:29`

### cards (5 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:35`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:98`
- ApplePageShelf: `Core/Search/ArtistPage.swift:14`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:78`
- SwipePager: `Views/Shared/SwipePager.swift:24`

### coverURL (2 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:9`

### fallback (2 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:7`
- AvatarImage: `Views/Shared/AvatarImage.swift:6`

### group (8 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### known (3 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:6`
- SameRecording: `Backend/Albums/AlbumVersions.swift:167`
- SongCover: `Core/Artwork/SongCover.swift:65`

### library (3 types)

- OnlineArtist: `Views/Artist/ArtistShelves.swift:41`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:402`
- SongShown.State: `Core/SongState/SongState.swift:22`

### libraryArtist (3 types)

- ArtistSongIndex.Song: `Views/Artist/LocalArtistSections.swift:88`
- LibraryState: `Backend/State/LibraryStateFiles.swift:4`
- MediaItem: `Backend/Library/MediaLibrary.swift:64`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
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

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:154`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:26`

### move (6 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- BarWatch: `Core/Shared/BarMotion.swift:47`, `Core/Shared/BarMotion.swift:72`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:147`

### now (2 types)

- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:183`
- NowPlayingClose: `Views/Library/LibraryJump.swift:21`

### order (7 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:48`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:100`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:196`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:299`
- Store: `Backend/Store/Cache.swift:101`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### positions (2 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:37`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:111`

### searched (2 types)

- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:47`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:218`

### sections (3 types)

- Album: `Backend/Models/Models.swift:107`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:26`
- SearchService: `Backend/Search/SearchService.swift:17`

### size (22 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1137`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:158`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:36`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:370`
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

### songs (23 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:50`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Views/Artist/LocalArtistSections.swift:123`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:74`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:99`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:30`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:129`, `Views/Artist/LocalArtistSections.swift:165`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:265`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:399`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:862`
- SocialListener: `Views/Social/SocialSample.swift:157`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### store (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:67`
- CreateService: `Backend/Create/CreateService.swift:432`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:172`

### subtitle (18 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:516`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:86`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:239`
- ContentView: `App/ContentView.swift:543`
- GridTile: `Views/Shared/StatsLook.swift:155`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- OnlineArtist: `Backend/Search/SearchProvider.swift:101`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:654`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`

### tracks (16 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:661`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:508`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:306`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:249`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SocialRecap: `Views/Social/SocialSample.swift:78`
- SocialRecapArtist: `Views/Social/SocialSample.swift:64`

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:317`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`
