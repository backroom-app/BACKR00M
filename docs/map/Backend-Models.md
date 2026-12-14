# Backend-Models

Folder `Backroom/Backend/Models`: 2 files, 4 types, 42 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (2), Backend-Albums (1), Backend-Downloads (1), Backend-Library (1), Core-Models (1).

Its types are used from: Views-Album (1).

## Files

- `Backend/Models/Models.swift`: Album, Album (extension), AlbumSection, Song
- `Backend/Models/SourceState.swift`: LocalAlbum (extension), MediaItem (extension), SourceState

## Types

### Album (struct)

Declared: `Backend/Models/Models.swift:76`; extended: `Backend/Models/Models.swift:182`

Used by: not traced (another type has the same name).

Uses: AlbumQuality, AlbumSection, ListRowIDs, MediaItem, SongLength

- `let id` (Backend/Models/Models.swift:77)
- `let title: String` (Backend/Models/Models.swift:78)
- `let artists: String` (Backend/Models/Models.swift:79)
- `let metadata: String` (Backend/Models/Models.swift:80)
- `let songs: [Song]` (Backend/Models/Models.swift:81)
- `var description: String?` (Backend/Models/Models.swift:84)
- `var artworkURL: URL?` (Backend/Models/Models.swift:87)
- `var genreLine: String?` (Backend/Models/Models.swift:91)
- `var quality: AlbumQuality?` (Backend/Models/Models.swift:93)
- `var footerText: String` (Backend/Models/Models.swift:95)
- `var sections: [AlbumSection]` (Backend/Models/Models.swift:107)
- `func markingDuplicates(_ sourceIDs: Set<String>) -> Album` (Backend/Models/Models.swift:112)
- `static let sample` (Backend/Models/Models.swift:183)
- `static let multiDiscSample` (Backend/Models/Models.swift:201)

### AlbumSection (struct)

Declared: `Backend/Models/Models.swift:128`

Used by 1 files: `Views/Album/AlbumDetailView.swift` 5

Uses: AlbumQuality, ListRowIDs, MediaItem, SongLength

- `let id: String` (Backend/Models/Models.swift:130)
- `let header: String?` (Backend/Models/Models.swift:132)
- `let songs: [Song]` (Backend/Models/Models.swift:134)
- `static func groups(of songs: [Song]) -> [AlbumSection]` (Backend/Models/Models.swift:146)

### Song (struct)

Declared: `Backend/Models/Models.swift:3`

Used by: not traced (another type has the same name).

Uses: AlbumQuality, AlbumSection, ListRowIDs, MediaItem, SongLength

- `var id: String` (Backend/Models/Models.swift:6)
- `var trackKey: String` (Backend/Models/Models.swift:7)
- `let number: Int` (Backend/Models/Models.swift:8)
- `let title: String` (Backend/Models/Models.swift:9)
- `let durationSeconds: Int` (Backend/Models/Models.swift:10)
- `var backendIndex: Int?` (Backend/Models/Models.swift:14)
- `var sourceID: String?` (Backend/Models/Models.swift:16)
- `var discNumber: Int?` (Backend/Models/Models.swift:20)
- `var unnumbered: Bool` (Backend/Models/Models.swift:27)
- `var isDuplicate: Bool` (Backend/Models/Models.swift:32)
- `var artworkName: String` (Backend/Models/Models.swift:35)
- `var artworkURL: URL?` (Backend/Models/Models.swift:39)
- `var pending: Bool` (Backend/Models/Models.swift:43)
- `var isExplicit: Bool` (Backend/Models/Models.swift:46)
- `var artists: String?` (Backend/Models/Models.swift:51)
- `var isMusicVideo: Bool` (Backend/Models/Models.swift:54)
- `var previewOnly: Bool` (Backend/Models/Models.swift:55)
- `var videoBackendIndex: Int?` (Backend/Models/Models.swift:56)
- `var isOffline: Bool` (Backend/Models/Models.swift:61)
- `var coverInRow: Bool` (Backend/Models/Models.swift:62)
- `var rowID: String?` (Backend/Models/Models.swift:63)
- `var item: MediaItem?` (Backend/Models/Models.swift:64)
- `static func rows(_ songs: [Song]) -> [Song]` (Backend/Models/Models.swift:66)

### SourceState (enum)

Declared: `Backend/Models/SourceState.swift:3`

Used by: no other file.

Uses: AlbumDownloads, DatabaseStore, LocalAlbum, MediaItem

Cases: localOnly, streamed

- `static func downloadedPaths() -> Set<String>` (Backend/Models/SourceState.swift:7)

## Extensions here of types from elsewhere

### LocalAlbum (from Backend-Library)

Extended in: `Backend/Models/SourceState.swift:28`

- `func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState` (Backend/Models/SourceState.swift:29)

### MediaItem (from Core-Models)

Extended in: `Backend/Models/SourceState.swift:16`

- `func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState` (Backend/Models/SourceState.swift:17)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### artists (14 types)

- Album: `Backend/Models/Models.swift:79`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView.swift:1800`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:71`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:79`
- SocialSample: `Views/Social/SocialSample.swift:202`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:146`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:85`

### header (4 types)

- AlbumSection: `Backend/Models/Models.swift:132`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- PlaySession: `Core/History/PlaySessions.swift:5`

### isExplicit (8 types)

- ApplePageCard: `Core/Search/ArtistPage.swift:8`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:95`
- MediaItem: `Core/Models/MusicModels.swift:36`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:63`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:12`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:9`
- Song: `Backend/Models/Models.swift:46`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:88`

### isMusicVideo (2 types)

- MediaItem: `Core/Models/MusicModels.swift:39`
- Song: `Backend/Models/Models.swift:54`

### isOffline (2 types)

- PlainReason: `Core/Playback/PlainReason.swift:24`
- Song: `Backend/Models/Models.swift:61`

### item (20 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:524`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:101`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:257`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:64`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### number (3 types)

- CatalogRow: `Core/Search/CatalogRow.swift:9`
- Song: `Backend/Models/Models.swift:8`
- SongShown: `Core/SongState/SongState.swift:37`

### pending (4 types)

- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:190`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### quality (4 types)

- Album: `Backend/Models/Models.swift:93`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:9`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:695`
- QualityPopover: `Views/Album/AlbumDetailPieces.swift:169`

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
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:188`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:66`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### sections (3 types)

- Album: `Backend/Models/Models.swift:107`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:26`
- SearchService: `Backend/Search/SearchService.swift:17`

### songs (25 types)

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
- SoundCloudLibrary: `Core/Import/WebSession/SoundCloudLibrary.swift:111`
- StatsDay: `Core/Stats/PlayStats.swift:106`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:19`
- YouTubeMusicLibrary: `Core/Import/WebSession/YouTubeMusicLibrary.swift:30`

### sourceID (3 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:66`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### sourceState (2 types)

- LocalAlbum: `Backend/Models/SourceState.swift:29`
- MediaItem: `Backend/Models/SourceState.swift:17`
