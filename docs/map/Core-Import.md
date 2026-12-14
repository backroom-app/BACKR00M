# Core-Import

Folder `Backroom/Core/Import`: 3 files, 8 types, 31 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Search (2), Core-Models (1).

Its types are used from: Backend-Import (6), Views-Settings (6), Backend-Search (2), Core-Create (2), Backend-Create (1), Views-Social (1).

## Files

- `Core/Import/ImportCapture.swift`: ImportCapture
- `Core/Import/ImportPlaylist.swift`: ImportPlaylist
- `Core/Import/LibraryImportFile.swift`: ImportMatch, ImportService, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

## Types

### ImportCapture (enum)

Declared: `Core/Import/ImportCapture.swift:3`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 4

Uses: ImportedList, LibraryImportFile

- `static let largestFile` (Core/Import/ImportCapture.swift:4)
- `static func accepts(mimeType: String?, fileName: String?) -> Bool` (Core/Import/ImportCapture.swift:11)
- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/ImportCapture.swift:20)
- `static func storedEntries(_ data: Data) -> [(name: String, data: Data)]` (Core/Import/ImportCapture.swift:28)

### ImportMatch (enum)

Declared: `Core/Import/LibraryImportFile.swift:272`

Used by 2 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Create/SocialSongFind.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportService, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

- `static func best(_ song: ImportedSong, among candidates: [(title: String, artist: String)]) -> Int?` (Core/Import/LibraryImportFile.swift:273)

### ImportPlaylist (struct)

Declared: `Core/Import/ImportPlaylist.swift:3`

Used by 1 files: `Backend/Import/LibraryImporter.swift` 1

Uses: MediaItem

- `mutating func open() -> (id: UUID, created: Bool)` (Core/Import/ImportPlaylist.swift:7)
- `mutating func keep(_ item: MediaItem)` (Core/Import/ImportPlaylist.swift:14)
- `mutating func save() -> (items: [MediaItem], id: UUID)?` (Core/Import/ImportPlaylist.swift:18)
- `mutating func close()` (Core/Import/ImportPlaylist.swift:25)
- `mutating func reset()` (Core/Import/ImportPlaylist.swift:29)

### ImportService (enum)

Declared: `Core/Import/LibraryImportFile.swift:35`

Used by 2 files: `Backend/Import/ImportAppIcons.swift` 4, `Views/Settings/ImportLibraryView.swift` 3

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

Cases: spotify, appleMusic, youtubeMusic, tidal, deezer, amazonMusic, soundcloud

- `var id: String` (Core/Import/LibraryImportFile.swift:44)
- `var appStoreID: String` (Core/Import/LibraryImportFile.swift:46)
- `init?(appStoreID: String)` (Core/Import/LibraryImportFile.swift:58)
- `var steps: [String]` (Core/Import/LibraryImportFile.swift:63)
- `var webSite: WebImportSite?` (Core/Import/LibraryImportFile.swift:90)
- `var readsLink: Bool` (Core/Import/LibraryImportFile.swift:97)
- `var readsPhone: Bool` (Core/Import/LibraryImportFile.swift:98)

### ImportedList (struct)

Declared: `Core/Import/LibraryImportFile.swift:10`

Used by 5 files: `Backend/Import/LibraryImporter.swift` 6, `Backend/Search/SpotifyClient.swift` 2, `Core/Import/ImportCapture.swift` 1, `Views/Settings/ExportifyImportView.swift` 1, `Views/Settings/ImportLibraryView.swift` 1

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedSong, LibraryImportFile, WebImportSite

- `var name: String` (Core/Import/LibraryImportFile.swift:11)
- `var songs: [ImportedSong]` (Core/Import/LibraryImportFile.swift:12)

### ImportedSong (struct)

Declared: `Core/Import/LibraryImportFile.swift:3`

Used by 5 files: `Backend/Create/SocialSongFinder.swift` 3, `Backend/Import/LibraryImporter.swift` 5, `Backend/Search/SpotifyClient.swift` 2, `Core/Create/SocialSongFind.swift` 14, `Views/Social/SocialSample.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, LibraryImportFile, WebImportSite

- `let title: String` (Core/Import/LibraryImportFile.swift:4)
- `let artist: String` (Core/Import/LibraryImportFile.swift:5)
- `var album: String?` (Core/Import/LibraryImportFile.swift:6)
- `var storeID: String?` (Core/Import/LibraryImportFile.swift:7)

### LibraryImportFile (enum)

Declared: `Core/Import/LibraryImportFile.swift:101`

Used by 3 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Import/ImportCapture.swift` 2, `Views/Settings/ImportLibraryView.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, ImportedSong, WebImportSite

- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:107)
- `static func listName(_ fileName: String) -> String` (Core/Import/LibraryImportFile.swift:118)
- `static func spotifyPlaylistID(_ link: String) -> String?` (Core/Import/LibraryImportFile.swift:124)
- `static func rows(_ text: String) -> [[String]]` (Core/Import/LibraryImportFile.swift:144)
- `static func clean(_ lists: [ImportedList]) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:263)

### WebImportSite (enum)

Declared: `Core/Import/LibraryImportFile.swift:15`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 1

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, ImportedSong, LibraryImportFile

Cases: exportify, tuneMyMusic

- `var address: URL` (Core/Import/LibraryImportFile.swift:18)
- `var title: String` (Core/Import/LibraryImportFile.swift:25)
- `var note: String` (Core/Import/LibraryImportFile.swift:27)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### address (3 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:124`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:40`
- WebImportSite: `Core/Import/LibraryImportFile.swift:18`

### artist (25 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:45`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:97`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- DescriptionLookup: `Backend/Search/DescriptionLookup.swift:26`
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
- SocialListenersPage: `Views/Social/SocialProfile.swift:819`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:746`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### close (5 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:4`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:25`
- SessionTracker: `Core/History/ListeningSession.swift:177`
- SocialInboxState: `Views/Social/SocialView.swift:24`
- SongShareSheet: `Views/Social/SongShareSheet.swift:7`

### keep (8 types)

- Covers: `Backend/Artwork/Covers.swift:170`, `Backend/Artwork/Covers.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:162`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:129`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:163`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### lists (3 types)

- ImportCapture: `Core/Import/ImportCapture.swift:20`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:107`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:9`

### note (8 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:27`

### open (9 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:134`, `Views/Album/AlbumZoomPush.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:7`
- LibraryJump: `Views/Library/LibraryJump.swift:9`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1614`
- PagerGate: `Views/Shared/SwipePager.swift:15`
- SocialInboxState: `Views/Social/SocialView.swift:7`
- SocialLinkOpener: `Views/Social/SocialProfileCode.swift:219`
- SocialPush: `Views/Social/SocialView.swift:101`
- SocialRoute: `Views/Social/SocialView.swift:121`

### reset (2 types)

- ImportPlaylist: `Core/Import/ImportPlaylist.swift:29`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:231`

### rows (19 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:386`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:460`
- CacheBook: `Backend/Support/WorkActivity.swift:233`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:144`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:66`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:103`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

### songs (23 types)

- Album: `Backend/Models/Models.swift:81`
- AlbumDownloadHost: `Views/Album/AlbumRowDownloads.swift:22`
- AlbumSection: `Backend/Models/Models.swift:134`
- ArchivePick: `Core/Library/ArchivePick.swift:4`
- ArtistMenuPlace: `Core/Artist/ArtistSongSource.swift:21`
- ArtistSongIndex: `Backend/State/LibraryArtistIndex.swift:40`
- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:45`
- DockedDownloadGlyph: `Views/Album/AlbumRowDownloads.swift:69`
- DownloadPlan: `Core/Downloads/DownloadPlan.swift:16`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:20`
- ImportedList: `Core/Import/LibraryImportFile.swift:12`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:46`, `Backend/State/LibraryArtistIndex.swift:82`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:122`
- LibraryState: `Backend/State/LibraryState.swift:267`, `Backend/State/LibraryState.swift:948`, `Backend/State/LibraryStateLists.swift:50`, `Backend/State/LibraryStateLists.swift:54`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:10`
- OperationText: `Core/History/OperationText.swift:4`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:34`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:399`
- SessionHeader: `Core/History/ListeningSession.swift:59`
- SocialChips: `Views/Social/SocialProfile.swift:866`
- SocialListener: `Views/Social/SocialSample.swift:157`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`

### steps (3 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:63`
- TourController: `Views/Onboarding/Tour.swift:83`

### storeID (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:496`
- ApplePageCard: `Core/Search/ArtistPage.swift:9`
- ImportedSong: `Core/Import/LibraryImportFile.swift:7`
