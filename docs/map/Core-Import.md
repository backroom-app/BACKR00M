# Core-Import

Folder `Backroom/Core/Import`: 2 files, 6 types, 25 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1), Core-Search (1).

Its types are used from: Backend-Import (6), Views-Settings (3), Backend-Search (2), Core-Create (2), Backend-Create (1), Views-Social (1).

## Files

- `Core/Import/ImportPlaylist.swift`: ImportPlaylist
- `Core/Import/LibraryImportFile.swift`: ImportMatch, ImportService, ImportedList, ImportedSong, LibraryImportFile

## Types

### ImportMatch (enum)

Declared: `Core/Import/LibraryImportFile.swift:244`

Used by 2 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Create/SocialSongFind.swift` 2

Uses: CatalogMerge, ImportService, ImportedList, ImportedSong, LibraryImportFile

- `static func best(_ song: ImportedSong, among candidates: [(title: String, artist: String)]) -> Int?` (Core/Import/LibraryImportFile.swift:245)

### ImportPlaylist (struct)

Declared: `Core/Import/ImportPlaylist.swift:3`

Used by 1 files: `Backend/Import/LibraryImporter.swift` 1

Uses: MediaItem

- `private(set) var id: UUID?` (Core/Import/ImportPlaylist.swift:4)
- `private(set) var found: [MediaItem]` (Core/Import/ImportPlaylist.swift:5)
- `mutating func open(_ name: String, making make: () -> UUID = UUID.init, create: (UUID, String) -> Void) -> (id: UUID, created: Bool)` (Core/Import/ImportPlaylist.swift:7)
- `mutating func keep(_ item: MediaItem)` (Core/Import/ImportPlaylist.swift:16)
- `mutating func save(_ add: ([MediaItem], UUID) -> Void)` (Core/Import/ImportPlaylist.swift:20)
- `mutating func close()` (Core/Import/ImportPlaylist.swift:26)
- `mutating func reset()` (Core/Import/ImportPlaylist.swift:30)

### ImportService (enum)

Declared: `Core/Import/LibraryImportFile.swift:15`

Used by 2 files: `Backend/Import/ImportAppIcons.swift` 4, `Views/Settings/ImportLibraryView.swift` 3

Uses: CatalogMerge, ImportMatch, ImportedList, ImportedSong, LibraryImportFile

Cases: spotify, appleMusic, youtubeMusic, tidal, deezer, amazonMusic, soundcloud

- `var id: String` (Core/Import/LibraryImportFile.swift:24)
- `var appStoreID: String` (Core/Import/LibraryImportFile.swift:26)
- `init?(appStoreID: String)` (Core/Import/LibraryImportFile.swift:38)
- `var steps: [String]` (Core/Import/LibraryImportFile.swift:43)
- `var readsLink: Bool` (Core/Import/LibraryImportFile.swift:69)
- `var readsPhone: Bool` (Core/Import/LibraryImportFile.swift:70)

### ImportedList (struct)

Declared: `Core/Import/LibraryImportFile.swift:10`

Used by 3 files: `Backend/Import/LibraryImporter.swift` 6, `Backend/Search/SpotifyClient.swift` 2, `Views/Settings/ImportLibraryView.swift` 1

Uses: CatalogMerge, ImportMatch, ImportService, ImportedSong, LibraryImportFile

- `var name: String` (Core/Import/LibraryImportFile.swift:11)
- `var songs: [ImportedSong]` (Core/Import/LibraryImportFile.swift:12)

### ImportedSong (struct)

Declared: `Core/Import/LibraryImportFile.swift:3`

Used by 5 files: `Backend/Create/SocialSongFinder.swift` 3, `Backend/Import/LibraryImporter.swift` 5, `Backend/Search/SpotifyClient.swift` 2, `Core/Create/SocialSongFind.swift` 14, `Views/Social/SocialSample.swift` 2

Uses: CatalogMerge, ImportMatch, ImportService, ImportedList, LibraryImportFile

- `let title: String` (Core/Import/LibraryImportFile.swift:4)
- `let artist: String` (Core/Import/LibraryImportFile.swift:5)
- `var album: String?` (Core/Import/LibraryImportFile.swift:6)
- `var storeID: String?` (Core/Import/LibraryImportFile.swift:7)

### LibraryImportFile (enum)

Declared: `Core/Import/LibraryImportFile.swift:73`

Used by 2 files: `Backend/Import/LibraryImporter.swift` 1, `Views/Settings/ImportLibraryView.swift` 2

Uses: CatalogMerge, ImportMatch, ImportService, ImportedList, ImportedSong

- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:79)
- `static func listName(_ fileName: String) -> String` (Core/Import/LibraryImportFile.swift:90)
- `static func spotifyPlaylistID(_ link: String) -> String?` (Core/Import/LibraryImportFile.swift:96)
- `static func rows(_ text: String) -> [[String]]` (Core/Import/LibraryImportFile.swift:116)
- `static func clean(_ lists: [ImportedList]) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:235)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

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

### artist (20 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:71`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:236`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### close (5 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:26`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### found (8 types)

- CleanText: `Core/Clean/CleanRun.swift:166`
- CoverMisses: `Core/Artwork/SongCover.swift:140`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:31`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:5`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:10`
- StartPlayback: `Backend/Playback/StartPlayback.swift:26`
- TabBarControllerProbe: `Views/Shared/TabBarStripBlocker.swift:5`
- TabBarControllerProbe.ProbeView: `Views/Shared/TabBarStripBlocker.swift:16`

### keep (5 types)

- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:16`
- Lantern: `Backend/Support/Lantern+Device.swift:129`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:163`

### lists (2 types)

- LibraryImportFile: `Core/Import/LibraryImportFile.swift:79`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:9`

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

### reset (2 types)

- ImportPlaylist: `Core/Import/ImportPlaylist.swift:30`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:231`

### rows (19 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:83`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:385`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:459`
- CacheBook: `Backend/Support/WorkActivity.swift:233`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:116`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:39`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:27`
- Song: `Backend/Models/Models.swift:65`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:129`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:143`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:20`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/Store/SavedFile.swift:94`
- SavedFolder: `Backend/Store/SavedFolder.swift:145`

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

### steps (3 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:43`
- TourController: `Views/Onboarding/Tour.swift:83`

### storeID (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:496`
- ApplePageCard: `Core/Search/ArtistPage.swift:9`
- ImportedSong: `Core/Import/LibraryImportFile.swift:7`
