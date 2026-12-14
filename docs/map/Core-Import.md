# Core-Import

Folder `Backroom/Core/Import`: 6 files, 18 types, 66 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Search (2), Core-Models (1).

Its types are used from: Backend-Import (15), Views-Settings (8), Backend-Search (2), Core-Create (2), Backend-Create (1), Views-Social (1).

## Files

- `Core/Import/ImportBatch.swift`: DeezerProfile, DeezerProfile.Page, DeezerProfile.Playlist, ImportBatch
- `Core/Import/ImportCapture.swift`: ImportCapture
- `Core/Import/ImportPlaylist.swift`: ImportPlaylist
- `Core/Import/LibraryImportFile.swift`: ImportMatch, ImportService, ImportedList, ImportedSong, LibraryImportFile, WebImportSite
- `Core/Import/WebSession/SpotifyLibrary.swift`: SpotifyLibrary, SpotifyLibrary.Page, SpotifyLibrary.Playlist
- `Core/Import/WebSession/YouTubeMusicLibrary.swift`: YouTubeMusicLibrary, YouTubeMusicLibrary.Page, YouTubeMusicLibrary.Playlist

## Types

### DeezerProfile (enum)

Declared: `Core/Import/ImportBatch.swift:30`

Used by 2 files: `Backend/Import/DeezerClient.swift` 7, `Views/Settings/ImportLibraryView.swift` 1

Uses: ImportBatch, ImportedList, ImportedSong

- `static let apiHost` (Core/Import/ImportBatch.swift:41)
- `static func userID(_ link: String) -> String?` (Core/Import/ImportBatch.swift:43)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/ImportBatch.swift:54)
- `static func tracks(_ data: Data) -> Page<ImportedSong>?` (Core/Import/ImportBatch.swift:64)

### DeezerProfile.Page (struct)

Declared: `Core/Import/ImportBatch.swift:31`

Used by: not traced (another type has the same name).

Uses: ImportBatch, ImportedList, ImportedSong

- `var items: [Item]` (Core/Import/ImportBatch.swift:32)
- `var next: URL?` (Core/Import/ImportBatch.swift:33)

### DeezerProfile.Playlist (struct)

Declared: `Core/Import/ImportBatch.swift:36`

Used by: not traced (another type has the same name).

Uses: ImportBatch, ImportedList, ImportedSong

- `let id: String` (Core/Import/ImportBatch.swift:37)
- `let title: String` (Core/Import/ImportBatch.swift:38)

### ImportBatch (enum)

Declared: `Core/Import/ImportBatch.swift:3`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 2

Uses: DeezerProfile, ImportedList, ImportedSong

- `static func merge(_ batches: [[ImportedList]]) -> [ImportedList]` (Core/Import/ImportBatch.swift:4)
- `static func songCount(_ lists: [ImportedList]) -> Int` (Core/Import/ImportBatch.swift:21)

### ImportCapture (enum)

Declared: `Core/Import/ImportCapture.swift:3`

Used by 1 files: `Views/Settings/ExportifyImportView.swift` 4

Uses: ImportedList, LibraryImportFile

- `static let largestFile` (Core/Import/ImportCapture.swift:4)
- `static func accepts(mimeType: String?, fileName: String?) -> Bool` (Core/Import/ImportCapture.swift:11)
- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/ImportCapture.swift:20)
- `static func storedEntries(_ data: Data) -> [(name: String, data: Data)]` (Core/Import/ImportCapture.swift:28)

### ImportMatch (enum)

Declared: `Core/Import/LibraryImportFile.swift:298`

Used by 2 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Create/SocialSongFind.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportService, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

- `static func best(_ song: ImportedSong, among candidates: [(title: String, artist: String)]) -> Int?` (Core/Import/LibraryImportFile.swift:299)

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

Declared: `Core/Import/LibraryImportFile.swift:51`

Used by 2 files: `Backend/Import/ImportAppIcons.swift` 4, `Views/Settings/ImportLibraryView.swift` 3

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportedList, ImportedSong, LibraryImportFile, WebImportSite

Cases: spotify, appleMusic, youtubeMusic, tidal, deezer, amazonMusic, soundcloud

- `var id: String` (Core/Import/LibraryImportFile.swift:60)
- `var appStoreID: String` (Core/Import/LibraryImportFile.swift:62)
- `init?(appStoreID: String)` (Core/Import/LibraryImportFile.swift:74)
- `var steps: [String]` (Core/Import/LibraryImportFile.swift:79)
- `var webSite: WebImportSite?` (Core/Import/LibraryImportFile.swift:113)
- `var fallbackSite: WebImportSite?` (Core/Import/LibraryImportFile.swift:121)
- `var readsLink: Bool` (Core/Import/LibraryImportFile.swift:122)
- `var readsDeezerProfile: Bool` (Core/Import/LibraryImportFile.swift:123)
- `var readsPhone: Bool` (Core/Import/LibraryImportFile.swift:124)

### ImportedList (struct)

Declared: `Core/Import/LibraryImportFile.swift:10`

Used by 9 files: `Backend/Import/DeezerClient.swift` 4, `Backend/Import/LibraryImporter.swift` 6, `Backend/Import/WebSessionImport/SpotifySession.swift` 4, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 4, `Backend/Search/SpotifyClient.swift` 2, `Core/Import/ImportBatch.swift` 5, `Core/Import/ImportCapture.swift` 1, `Views/Settings/ExportifyImportView.swift` 4, `Views/Settings/ImportLibraryView.swift` 1

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedSong, LibraryImportFile, WebImportSite

- `var name: String` (Core/Import/LibraryImportFile.swift:11)
- `var songs: [ImportedSong]` (Core/Import/LibraryImportFile.swift:12)

### ImportedSong (struct)

Declared: `Core/Import/LibraryImportFile.swift:3`

Used by 9 files: `Backend/Create/SocialSongFinder.swift` 3, `Backend/Import/LibraryImporter.swift` 5, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 2, `Backend/Search/SpotifyClient.swift` 2, `Core/Create/SocialSongFind.swift` 14, `Core/Import/ImportBatch.swift` 3, `Core/Import/WebSession/SpotifyLibrary.swift` 3, `Core/Import/WebSession/YouTubeMusicLibrary.swift` 4, `Views/Social/SocialSample.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, LibraryImportFile, WebImportSite

- `let title: String` (Core/Import/LibraryImportFile.swift:4)
- `let artist: String` (Core/Import/LibraryImportFile.swift:5)
- `var album: String?` (Core/Import/LibraryImportFile.swift:6)
- `var storeID: String?` (Core/Import/LibraryImportFile.swift:7)

### LibraryImportFile (enum)

Declared: `Core/Import/LibraryImportFile.swift:127`

Used by 3 files: `Backend/Import/LibraryImporter.swift` 1, `Core/Import/ImportCapture.swift` 2, `Views/Settings/ImportLibraryView.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, ImportedSong, WebImportSite

- `static func lists(_ data: Data, fileName: String) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:133)
- `static func listName(_ fileName: String) -> String` (Core/Import/LibraryImportFile.swift:144)
- `static func spotifyPlaylistID(_ link: String) -> String?` (Core/Import/LibraryImportFile.swift:150)
- `static func rows(_ text: String) -> [[String]]` (Core/Import/LibraryImportFile.swift:170)
- `static func clean(_ lists: [ImportedList]) -> [ImportedList]` (Core/Import/LibraryImportFile.swift:289)

### SpotifyLibrary (enum)

Declared: `Core/Import/WebSession/SpotifyLibrary.swift:3`

Used by 2 files: `Backend/Import/WebSessionImport/SpotifySession.swift` 10, `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 1

Uses: ImportedSong

- `static let likedName` (Core/Import/WebSession/SpotifyLibrary.swift:14)
- `static let host` (Core/Import/WebSession/SpotifyLibrary.swift:15)
- `static let likedAddress` (Core/Import/WebSession/SpotifyLibrary.swift:16)
- `static let playlistsAddress` (Core/Import/WebSession/SpotifyLibrary.swift:17)
- `static func tracksAddress(playlist id: String) -> URL?` (Core/Import/WebSession/SpotifyLibrary.swift:19)
- `static func bearer(from header: String) -> String?` (Core/Import/WebSession/SpotifyLibrary.swift:24)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/WebSession/SpotifyLibrary.swift:31)
- `static func tracks(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/SpotifyLibrary.swift:41)

### SpotifyLibrary.Page (struct)

Declared: `Core/Import/WebSession/SpotifyLibrary.swift:9`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `var items: [Item]` (Core/Import/WebSession/SpotifyLibrary.swift:10)
- `var next: URL?` (Core/Import/WebSession/SpotifyLibrary.swift:11)

### SpotifyLibrary.Playlist (struct)

Declared: `Core/Import/WebSession/SpotifyLibrary.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `let id: String` (Core/Import/WebSession/SpotifyLibrary.swift:5)
- `let name: String` (Core/Import/WebSession/SpotifyLibrary.swift:6)

### WebImportSite (enum)

Declared: `Core/Import/LibraryImportFile.swift:15`

Used by 2 files: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 3, `Views/Settings/ExportifyImportView.swift` 2

Uses: ArtistCredit, CatalogMerge, ImportMatch, ImportService, ImportedList, ImportedSong, LibraryImportFile

Cases: exportify, tuneMyMusic, youtubeMusic, spotify

- `var readsSession: Bool` (Core/Import/LibraryImportFile.swift:17)
- `var address: URL` (Core/Import/LibraryImportFile.swift:19)
- `var title: String` (Core/Import/LibraryImportFile.swift:28)
- `var tip: String?` (Core/Import/LibraryImportFile.swift:37)
- `var note: String` (Core/Import/LibraryImportFile.swift:41)

### YouTubeMusicLibrary (enum)

Declared: `Core/Import/WebSession/YouTubeMusicLibrary.swift:3`

Used by 1 files: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift` 7

Uses: ImportedSong

- `static let likedBrowseID` (Core/Import/WebSession/YouTubeMusicLibrary.swift:14)
- `static let likedName` (Core/Import/WebSession/YouTubeMusicLibrary.swift:15)
- `static let playlistsBrowseID` (Core/Import/WebSession/YouTubeMusicLibrary.swift:16)
- `static func playlists(_ data: Data) -> Page<Playlist>?` (Core/Import/WebSession/YouTubeMusicLibrary.swift:18)
- `static func songs(_ data: Data) -> Page<ImportedSong>?` (Core/Import/WebSession/YouTubeMusicLibrary.swift:30)

### YouTubeMusicLibrary.Page (struct)

Declared: `Core/Import/WebSession/YouTubeMusicLibrary.swift:9`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `var items: [Item]` (Core/Import/WebSession/YouTubeMusicLibrary.swift:10)
- `var next: String?` (Core/Import/WebSession/YouTubeMusicLibrary.swift:11)

### YouTubeMusicLibrary.Playlist (struct)

Declared: `Core/Import/WebSession/YouTubeMusicLibrary.swift:4`

Used by: not traced (another type has the same name).

Uses: ImportedSong

- `let browseID: String` (Core/Import/WebSession/YouTubeMusicLibrary.swift:5)
- `let title: String` (Core/Import/WebSession/YouTubeMusicLibrary.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### address (3 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:124`
- ExportifyWebView: `Views/Settings/ExportifyImportView.swift:98`
- WebImportSite: `Core/Import/LibraryImportFile.swift:19`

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

### host (2 types)

- NowPlayingHostMount: `Views/NowPlaying/NowPlayingHost.swift:41`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:15`

### items (18 types)

- AddToPlaylistSheet: `Views/Library/PlaylistsView.swift:331`
- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:54`
- ChangeCover: `Views/History/LibraryChangesView.swift:400`
- DeezerProfile.Page: `Core/Import/ImportBatch.swift:32`
- EraActionRow: `Views/Album/AlbumActionRow.swift:50`
- HistoryStore: `Backend/History/HistoryStore.swift:370`
- LibraryLedger.Recorded: `Backend/History/LibraryLedger.swift:9`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:261`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:537`
- PickListPopover: `Views/Shared/ArrowPopover.swift:43`
- PlaylistState: `Core/History/HistoryModels.swift:9`
- ReorderGrid: `Views/Library/LibraryAlbumOrdering.swift:79`
- ShareKit: `Views/Shared/ShareKit.swift:55`
- ShelfPager: `Views/Album/OnlineAlbumView.swift:291`
- SongPages: `Views/Shared/SongPages.swift:4`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:10`
- UserPlaylist: `Core/Library/UserPlaylist.swift:6`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:10`

### keep (8 types)

- Covers: `Backend/Artwork/Covers.swift:170`, `Backend/Artwork/Covers.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:162`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:129`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:163`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### likedName (2 types)

- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:14`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:15`

### lists (3 types)

- ImportCapture: `Core/Import/ImportCapture.swift:20`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:133`
- LibraryImporter.Summary: `Backend/Import/LibraryImporter.swift:9`

### merge (4 types)

- CatalogMerge: `Backend/Search/CatalogMerge.swift:9`
- ImportBatch: `Core/Import/ImportBatch.swift:4`
- LibraryWriter: `Backend/State/LibraryState.swift:72`
- ScanProgressList: `Core/Library/ScanProgressList.swift:21`

### next (9 types)

- DeezerProfile.Page: `Core/Import/ImportBatch.swift:33`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- NewestAnswer: `Core/Work/Newest.swift:15`
- NewestAnswerByKey: `Core/Work/Newest.swift:42`
- ScreenSettle: `Core/Support/NamedScreen.swift:155`
- SpotifyLibrary.Page: `Core/Import/WebSession/SpotifyLibrary.swift:11`
- TourController: `Views/Onboarding/Tour.swift:116`
- YouTubeMusicLibrary.Page: `Core/Import/WebSession/YouTubeMusicLibrary.swift:11`

### note (8 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- DescriptionSource: `Core/Search/DescriptionSource.swift:23`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`
- WebImportSite: `Core/Import/LibraryImportFile.swift:41`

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

### playlists (8 types)

- DeezerProfile: `Core/Import/ImportBatch.swift:54`
- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:134`
- LibraryOperation: `Core/History/HistoryModels.swift:96`
- LibraryState: `Backend/State/LibraryState.swift:277`
- PlaylistBook: `Core/Library/PlaylistBook.swift:10`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:15`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:31`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:18`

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
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:170`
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

### songCount (3 types)

- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:6`
- ImportBatch: `Core/Import/ImportBatch.swift:21`
- OperationText: `Core/History/OperationText.swift:8`

### songs (24 types)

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
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:30`

### steps (3 types)

- CleanRun: `Core/Clean/CleanRun.swift:102`
- ImportService: `Core/Import/LibraryImportFile.swift:79`
- TourController: `Views/Onboarding/Tour.swift:83`

### storeID (3 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:496`
- ApplePageCard: `Core/Search/ArtistPage.swift:9`
- ImportedSong: `Core/Import/LibraryImportFile.swift:7`

### tip (3 types)

- LoadingRing.Pose: `Core/Shared/LoadingRing.swift:6`
- SlidingPageTitle: `Views/Shared/SwipePager.swift:429`
- WebImportSite: `Core/Import/LibraryImportFile.swift:37`

### tracks (18 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:653`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:508`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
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
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`

### userID (3 types)

- DeezerProfile: `Core/Import/ImportBatch.swift:43`
- SocialFriends: `Backend/Create/SocialFriends.swift:223`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:83`
