# Views-Artist

Folder `Backroom/Views/Artist`: 13 files, 14 types, 97 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (28), Core-Shared (26), Backend-Search (22), Core-Search (9), Views-Library (9), Views-Album (6), Backend-State (5), Core-Artist (4), Core-Models (4), Backend-Artwork (3), Core-Support (3), Backend-Library (2), Backend-Playback (2), Backend-Settings (2), Backend-Store (2), Backend-Work (2), Core-SongState (2), Debug (2), Core-Album (1).

Its types are used from: Views-Library (11), Views-Album (3), Views-Stats (3), Views-NowPlaying (2), Views-Search (2), Views-Social (2), Views-Trackers (2), Views-History (1), Views-Shared (1).

## Files

- `Views/Artist/AppleSeeAllViews.swift`: AppleCardsSeeAllView, TopSongsSeeAllView
- `Views/Artist/ArtistMotionHeader.swift`: ArtistMotionHeader
- `Views/Artist/ArtistPhotoView.swift`: ArtistPhotoView
- `Views/Artist/ArtistSectionHeader.swift`: ArtistEraTitle, ArtistSectionHeader
- `Views/Artist/ArtistShelves.swift`: ArtistPageView, ArtistSectionStore, ArtistSectionsSheet, OnlineArtist (extension)
- `Views/Artist/LocalArtistSections.swift`: ArtistAlbumGroup (extension), LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache
- `Views/Artist/OnlineArtistView+About.swift`: OnlineArtistView (extension)
- `Views/Artist/OnlineArtistView+Albums.swift`: OnlineArtistView (extension)
- `Views/Artist/OnlineArtistView+Header.swift`: OnlineArtistView (extension)
- `Views/Artist/OnlineArtistView+Similar.swift`: OnlineArtistView (extension)
- `Views/Artist/OnlineArtistView+TopSongs.swift`: OnlineArtistView (extension)
- `Views/Artist/OnlineArtistView+Videos.swift`: OnlineArtistView (extension)
- `Views/Artist/OnlineArtistView.swift`: OnlineArtistView

## Types

### AppleCardsSeeAllView (struct)

Declared: `Views/Artist/AppleSeeAllViews.swift:95`

Used by 1 files: `Views/Artist/OnlineArtistView+Videos.swift` 2

Uses: AddToPlaylist, AddressCheck, ApplePageCard, ArtistAlbumIndex, ArtworkView, Design, Design.Control, Design.Space, Design.TextSize, ExplicitBadge, LibraryState, MediaItem, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, SongShown, StartPlayback, TopSongsSeeAllView, TrailingSwipeMarker.View

- `let title: String` (Views/Artist/AppleSeeAllViews.swift:96)
- `var artist: String` (Views/Artist/AppleSeeAllViews.swift:97)
- `let cards: [ApplePageCard]` (Views/Artist/AppleSeeAllViews.swift:98)
- `var body: some View` (Views/Artist/AppleSeeAllViews.swift:100)

### ArtistEraTitle (struct)

Declared: `Views/Artist/ArtistSectionHeader.swift:3`

Used by 1 files: `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistSectionHeader, Design, Design.Space, Palette, TrailingSwipeMarker.View

- `let text: String` (Views/Artist/ArtistSectionHeader.swift:4)
- `var body: some View` (Views/Artist/ArtistSectionHeader.swift:6)

### ArtistMotionHeader (struct)

Declared: `Views/Artist/ArtistMotionHeader.swift:6`

Used by 1 files: `Views/Artist/OnlineArtistView+Header.swift` 1

Uses: ArtworkView, TrailingSwipeMarker.View

- `let url: URL` (Views/Artist/ArtistMotionHeader.swift:7)
- `let posterURL: URL?` (Views/Artist/ArtistMotionHeader.swift:8)
- `let size: CGFloat` (Views/Artist/ArtistMotionHeader.swift:9)
- `var body: some View` (Views/Artist/ArtistMotionHeader.swift:14)

### ArtistPageView (struct)

Declared: `Views/Artist/ArtistShelves.swift:48`

Used by 5 files: `Views/Album/AlbumDetailView+Artists.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Stats/RadioView.swift` 1

Uses: ArtistPageLink, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistShelf, Design.List, FileDefaults, OnlineArtist, OnlineArtistView, TrailingSwipeMarker.View

- `let name: String` (Views/Artist/ArtistShelves.swift:49)
- `init(name: String)` (Views/Artist/ArtistShelves.swift:53)
- `var body: some View` (Views/Artist/ArtistShelves.swift:60)

### ArtistPhotoView (struct)

Declared: `Views/Artist/ArtistPhotoView.swift:3`

Used by 13 files: `Views/Album/AlbumArtistsPopover.swift` 1, `Views/Artist/OnlineArtistView+Header.swift` 1, `Views/Artist/OnlineArtistView+Similar.swift` 1, `Views/History/SessionsHeader.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/Library/LibraryListsView.swift` 1, `Views/Library/PinHistoryView.swift` 1, `Views/Search/SearchView+FeatureRow.swift` 1, `Views/Shared/StatsLook.swift` 1, `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialRecapReveal.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Stats/StatsGraph.swift` 1

Uses: ArtistPhotoRules, ArtistPhotos, ArtworkView, LibraryState, TrailingSwipeMarker.View

- `let name: String` (Views/Artist/ArtistPhotoView.swift:4)
- `let size: CGFloat` (Views/Artist/ArtistPhotoView.swift:5)
- `var known: URL?` (Views/Artist/ArtistPhotoView.swift:6)
- `var fallback: URL?` (Views/Artist/ArtistPhotoView.swift:7)
- `var body: some View` (Views/Artist/ArtistPhotoView.swift:22)

### ArtistSectionHeader (struct)

Declared: `Views/Artist/ArtistSectionHeader.swift:14`

Used by 2 files: `Views/Library/LocalArtistCatalogView.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistEraTitle, Design, Design.Space, Palette, TrailingSwipeMarker.View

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

### LocalArtistSection (struct)

Declared: `Views/Artist/LocalArtistSections.swift:5`

Used by 2 files: `Views/Artist/OnlineArtistView+Albums.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 1

Uses: AlbumPresentation, ArtistAlbumGroup, Covers, LibraryState, LocalAlbum, LocalArtistSections, LocalArtistSections.AlbumMatch, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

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

Uses: AlbumPresentation, ArtistAlbumGroup, Covers, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `static let unsorted` (Views/Artist/LocalArtistSections.swift:22)
- `let version: Int` (Views/Artist/LocalArtistSections.swift:24)
- `let tracks: [MediaItem]` (Views/Artist/LocalArtistSections.swift:25)
- `let sections: [LocalArtistSection]` (Views/Artist/LocalArtistSections.swift:26)
- `let albums: [String: AlbumMatch]` (Views/Artist/LocalArtistSections.swift:27)
- `static func build(artist: String, found: [(song: MediaItem, album: LocalAlbum)], version: Int) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:29)
- `func searched(_ text: String) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:45)

### LocalArtistSections.AlbumMatch (struct)

Declared: `Views/Artist/LocalArtistSections.swift:17`

Used by: no other file.

Uses: AlbumPresentation, ArtistAlbumGroup, Covers, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSectionsCache, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `let id: String` (Views/Artist/LocalArtistSections.swift:18)
- `let group: ArtistAlbumGroup` (Views/Artist/LocalArtistSections.swift:19)

### LocalArtistSectionsCache (enum)

Declared: `Views/Artist/LocalArtistSections.swift:85`

Used by 2 files: `Views/Artist/OnlineArtistView.swift` 2, `Views/Library/LocalArtistCatalogView.swift` 3

Uses: AlbumPresentation, ArtistAlbumGroup, Covers, LibraryState, LocalAlbum, LocalArtistSection, LocalArtistSections, LocalArtistSections.AlbumMatch, MediaItem, OnlineAlbum, Store, StorePolicy, TouchLog, Work

- `static let store` (Views/Artist/LocalArtistSections.swift:86)
- `static func now(artist: String, state: LibraryState) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:97)
- `static func peek(artist: String, state: LibraryState) -> LocalArtistSections?` (Views/Artist/LocalArtistSections.swift:108)
- `static func load(artist: String, state: LibraryState) async -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:112)
- `static func searched(_ base: LocalArtistSections, artist: String, search: String) -> LocalArtistSections` (Views/Artist/LocalArtistSections.swift:129)

### OnlineArtistView (struct)

Declared: `Views/Artist/OnlineArtistView.swift:16`; extended: `Views/Artist/OnlineArtistView+About.swift:3`, `Views/Artist/OnlineArtistView+Albums.swift:3`, `Views/Artist/OnlineArtistView+Header.swift:3`, `Views/Artist/OnlineArtistView+Similar.swift:3`, `Views/Artist/OnlineArtistView+TopSongs.swift:3`, `Views/Artist/OnlineArtistView+Videos.swift:3`

Used by 4 files: `Views/Album/AlbumDetailView+Artists.swift` 1, `Views/Artist/ArtistShelves.swift` 2, `Views/NowPlaying/TrackDestination.swift` 1, `Views/Search/SearchView+Open.swift` 1

Uses: AddToPlaylist, AddressCheck, AlbumShelfOrder, AppleArtistPage, AppleCardsSeeAllView, ApplePageCard, AppleStorefront, ArtistAlbumGroup, ArtistAlbumIndex, ArtistAppleReleases, ArtistCustomGroups, ArtistLogo, ArtistMotionHeader, ArtistPage, ArtistPhotoView, ArtistPhotos, ArtistPlayButton, ArtistSectionOrder, ArtistSectionStore, ArtistSectionsSheet, ArtistShelf, ArtworkView, CatalogMerge, CoverPicture, Covers, DescriptionLookup, DescriptionText, Design, Design.Control, Design.Space, Design.TextSize, ErrorNotice, ExplicitBadge, LibraryState, LocalAlbum, LocalArtistCatalogView, LocalArtistSection, LocalArtistSections, LocalArtistSectionsCache, MediaItem, ModSettings, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, OnlineArtist, OnlinePlaylist, OnlineVideo, SearchService, SearchService.ArtistContent, ShelfItem, ShelfPager, SongPages, SongShown, StartPlayback, TopBarMenu, TopSongsSeeAllView, TouchLog, TrailingSwipeMarker.View, Work

- `var aboutFooter: some View` (Views/Artist/OnlineArtistView+About.swift:9)
- `func shelfSection(_ shelf: ArtistShelf) -> some View` (Views/Artist/OnlineArtistView+Albums.swift:116)
- `var appleReleases: ArtistAppleReleases` (Views/Artist/OnlineArtistView+Albums.swift:132)
- `var hasLibrary: Bool` (Views/Artist/OnlineArtistView+Albums.swift:140)
- `var canPlay: Bool` (Views/Artist/OnlineArtistView+Albums.swift:144)
- `var header: some View` (Views/Artist/OnlineArtistView+Header.swift:18)
- `func sectionHeader(_ text: String) -> some View` (Views/Artist/OnlineArtistView+Header.swift:110)
- `func shelfTitle(_ text: String, seeAll: ArtistPage?) -> some View` (Views/Artist/OnlineArtistView+Header.swift:119)
- `func sectionHeaderLink<Destination: View>(_ text: String, destination: () -> Destination) -> some View` (Views/Artist/OnlineArtistView+Header.swift:130)
- `func sectionHeaderButton(_ text: String, turned: Bool, action: () -> Void) -> some View` (Views/Artist/OnlineArtistView+Header.swift:142)
- `var similarSection: some View` (Views/Artist/OnlineArtistView+Similar.swift:8)
- `var latestReleaseBlock: some View` (Views/Artist/OnlineArtistView+TopSongs.swift:8)
- `var topSongsSection: some View` (Views/Artist/OnlineArtistView+TopSongs.swift:46)
- `var videosSection: some View` (Views/Artist/OnlineArtistView+Videos.swift:9)
- `let artist: OnlineArtist` (Views/Artist/OnlineArtistView.swift:17)
- `var songs: [MediaItem]` (Views/Artist/OnlineArtistView.swift:19)
- `var albums: [OnlineAlbum]` (Views/Artist/OnlineArtistView.swift:20)
- `var albumIndex` (Views/Artist/OnlineArtistView.swift:21)
- `var videos: [OnlineVideo]` (Views/Artist/OnlineArtistView.swift:23)
- `var bannerURL: URL?` (Views/Artist/OnlineArtistView.swift:24)
- `var page: AppleArtistPage?` (Views/Artist/OnlineArtistView.swift:25)
- `var showFullBio` (Views/Artist/OnlineArtistView.swift:26)
- `var photoCredit: String?` (Views/Artist/OnlineArtistView.swift:27)
- `var wikiBio: String?` (Views/Artist/OnlineArtistView.swift:28)
- `var shownBio: String?` (Views/Artist/OnlineArtistView.swift:30)
- `var shownBioText: AttributedString` (Views/Artist/OnlineArtistView.swift:34)
- `var similarExpanded` (Views/Artist/OnlineArtistView.swift:40)
- `var pendingDelete: LocalAlbum?` (Views/Artist/OnlineArtistView.swift:41)
- `var isLoading` (Views/Artist/OnlineArtistView.swift:42)
- `var openAlbum: OnlineAlbum?` (Views/Artist/OnlineArtistView.swift:44)
- `var logoImage: CoverPicture?` (Views/Artist/OnlineArtistView.swift:59)
- `var customStore` (Views/Artist/OnlineArtistView.swift:61)
- `var library: LocalArtistSections?` (Views/Artist/OnlineArtistView.swift:62)
- `let state` (Views/Artist/OnlineArtistView.swift:65)
- `init(artist: OnlineArtist)` (Views/Artist/OnlineArtistView.swift:67)
- `func pageCards(_ heading: String) -> [ApplePageCard]` (Views/Artist/OnlineArtistView.swift:93)
- `var fullLengths: [OnlineAlbum]` (Views/Artist/OnlineArtistView.swift:102)
- `var singlesEPs: [OnlineAlbum]` (Views/Artist/OnlineArtistView.swift:103)
- `var essentialCards: [ApplePageCard]` (Views/Artist/OnlineArtistView.swift:108)
- `var albumCards: [ApplePageCard]` (Views/Artist/OnlineArtistView.swift:112)
- `var singleCards: [ApplePageCard]` (Views/Artist/OnlineArtistView.swift:114)
- `func album(for card: ApplePageCard) -> OnlineAlbum?` (Views/Artist/OnlineArtistView.swift:118)
- `var body: some View` (Views/Artist/OnlineArtistView.swift:165)
- `func play(_ song: MediaItem)` (Views/Artist/OnlineArtistView.swift:288)
- `func playFirst()` (Views/Artist/OnlineArtistView.swift:332)

### TopSongsSeeAllView (struct)

Declared: `Views/Artist/AppleSeeAllViews.swift:17`

Used by 1 files: `Views/Artist/OnlineArtistView+TopSongs.swift` 1

Uses: AddToPlaylist, AddressCheck, AppleCardsSeeAllView, ApplePageCard, ArtistAlbumIndex, ArtworkView, Design, Design.Control, Design.Space, Design.TextSize, ExplicitBadge, LibraryState, MediaItem, MusicVideoPlayer, NativeDotsMenu, OnlineAlbum, OnlineAlbumVersionsPage, SongShown, StartPlayback, TrailingSwipeMarker.View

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

### action (22 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:158`
- AlbumDownloadControl: `Views/Album/AlbumActionMenu.swift:17`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:25`
- AlbumEditDot: `Views/Album/AlbumEditPanel.swift:295`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:155`
- ArtistPlayButton: `Views/Shared/UniversalButton.swift:83`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:17`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:137`
- DestructiveButton: `Views/Shared/UniversalButton.swift:64`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:48`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:3`
- HistorySongSection: `Views/History/HistorySongSection.swift:39`
- OperationText: `Core/History/OperationText.swift:46`
- SettingsTopBarButton: `Views/Shared/ToolbarChrome.swift:100`
- SocialFriendButton: `Views/Social/SocialProfile.swift:51`
- SocialIconButton: `Views/Social/SocialProfile.swift:40`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:90`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:6`
- Toast.Item: `Views/Shared/Toast.swift:21`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:112`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:151`
- TourStep: `Views/Onboarding/Tour.swift:52`

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:52`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:57`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumIndex (3 types)

- MediaLibrary: `Backend/Library/MediaLibrary.swift:125`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:21`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:20`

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

### bannerURL (3 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:18`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:24`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:405`

### build (2 types)

- LazyMenuItems: `Views/Album/AlbumRowDownloads.swift:202`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:29`

### cards (5 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:35`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:98`
- ApplePageShelf: `Core/Search/ArtistPage.swift:14`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:78`
- SwipePager: `Views/Shared/SwipePager.swift:24`

### coverURL (2 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:72`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:9`

### fallback (2 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:7`
- AvatarImage: `Views/Shared/AvatarImage.swift:7`

### group (9 types)

- AlbumEditions: `Core/Search/CatalogIdentity.swift:150`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:38`
- CoverShade: `Core/Library/AlbumOrder.swift:68`
- LanternShop: `Backend/Support/Lantern+Shop.swift:23`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:11`
- LocalArtistSections.AlbumMatch: `Views/Artist/LocalArtistSections.swift:19`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:554`
- PlaySessions: `Core/History/PlaySessions.swift:63`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:50`

### header (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Header.swift:81`
- AlbumSection: `Backend/Models/Models.swift:133`
- ChatThreads: `Core/Models/ChatThreads.swift:139`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:18`
- PlaySession: `Core/History/PlaySessions.swift:5`

### isLoading (5 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:183`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:42`
- SongComments: `Views/NowPlaying/SongComments.swift:100`
- Store: `Backend/Store/Cache.swift:112`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

### known (3 types)

- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:6`
- SameRecording: `Backend/Albums/AlbumVersions.swift:225`
- SongCover: `Core/Artwork/SongCover.swift:65`

### library (4 types)

- OnlineArtist: `Views/Artist/ArtistShelves.swift:41`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:62`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:402`
- SongShown.State: `Core/SongState/SongState.swift:22`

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

### move (7 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtToy: `Core/Album/ArtToy.swift:42`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:166`

### now (2 types)

- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:97`
- NowPlayingClose: `Views/Library/LibraryJump.swift:21`

### order (9 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:48`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:53`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:6`
- CommentMatchMemory: `Core/Comments/CommentMatch.swift:62`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:6`
- ImportModuleTurn: `Core/Import/ImportModuleTurn.swift:4`
- PlaySessions: `Core/History/PlaySessions.swift:100`
- PlaySessions.Key: `Core/History/PlaySessions.swift:26`
- SessionFilters: `Views/History/SessionsHeader.swift:5`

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

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:108`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:341`
- Store: `Backend/Store/Cache.swift:102`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### play (6 types)

- BackroomController: `Views/MCUIHost/BackroomController.swift:77`
- MusicVideoPlayer: `Backend/Search/CatalogProviders.swift:181`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:288`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:226`
- SavedMatches: `Backend/Search/SavedMatches.swift:18`
- SocialPlay: `Views/Social/SocialSample.swift:108`, `Views/Social/SocialSample.swift:124`

### searched (2 types)

- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:45`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:129`

### sectionHeader (2 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Sections.swift:79`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:110`

### sections (3 types)

- Album: `Backend/Models/Models.swift:108`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:26`
- SearchService: `Backend/Search/SearchService.swift:17`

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
- NetworkLedger: `Core/History/NetworkLedger.swift:72`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:59`
- SizePick: `Core/Artwork/SizePick.swift:4`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

### state (12 types)

- CleanRun: `Core/Clean/CleanRun.swift:116`
- FavoriteSymbol: `Core/Shared/FavoriteSymbol.swift:2`
- HistoryStore: `Backend/History/HistoryStore.swift:198`
- Lantern.Plan: `Backend/Support/LanternPlan.swift:10`
- LockScreenSync: `Core/Playback/LockScreenSync.swift:16`
- NativeMorph: `Views/NowPlaying/NativeNowPlaying.swift:26`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:291`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:65`
- PageSwipeShift: `Views/Shared/SwipePager.swift:253`
- SocialFriendButton: `Views/Social/SocialProfile.swift:50`
- SocialFriends: `Backend/Create/SocialFriends.swift:211`
- SongCommentVersionSwipe: `Views/NowPlaying/SongCommentsViews.swift:151`

### store (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:67`
- CreateService: `Backend/Create/CreateService.swift:477`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:86`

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

### version (19 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:4`
- CoverColors: `Backend/Library/CoverColors.swift:14`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:289`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- RoadPack: `Core/History/RoadPack.swift:11`
- RoadPacks: `Backend/History/RoadPacks.swift:46`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### videos (2 types)

- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:23`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:401`
