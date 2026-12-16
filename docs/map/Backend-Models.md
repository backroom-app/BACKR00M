# Backend-Models

Folder `Backroom/Backend/Models`: 2 files, 4 types, 43 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (2), Backend-Albums (1), Backend-Downloads (1), Backend-Library (1), Core-Models (1).

Its types are used from: Views-Album (3).

## Files

- `Backend/Models/Models.swift`: Album, Album (extension), AlbumSection, Song
- `Backend/Models/SourceState.swift`: LocalAlbum (extension), MediaItem (extension), SourceState

## Types

### Album (struct)

Declared: `Backend/Models/Models.swift:77`; extended: `Backend/Models/Models.swift:188`

Used by: not traced (another type has the same name).

Uses: AlbumQuality, AlbumSection, ListRowIDs, MediaItem, SongLength

- `let id` (Backend/Models/Models.swift:78)
- `let title: String` (Backend/Models/Models.swift:79)
- `let artists: String` (Backend/Models/Models.swift:80)
- `let metadata: String` (Backend/Models/Models.swift:81)
- `let songs: [Song]` (Backend/Models/Models.swift:82)
- `var description: String?` (Backend/Models/Models.swift:85)
- `var artworkURL: URL?` (Backend/Models/Models.swift:88)
- `var genreLine: String?` (Backend/Models/Models.swift:92)
- `var quality: AlbumQuality?` (Backend/Models/Models.swift:94)
- `var footerText: String` (Backend/Models/Models.swift:96)
- `var sections: [AlbumSection]` (Backend/Models/Models.swift:108)
- `func markingDuplicates(_ sourceIDs: Set<String>) -> Album` (Backend/Models/Models.swift:113)
- `static let sample` (Backend/Models/Models.swift:189)
- `static let multiDiscSample` (Backend/Models/Models.swift:207)

### AlbumSection (struct)

Declared: `Backend/Models/Models.swift:129`

Used by 3 files: `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Sections.swift` 2, `Views/Album/AlbumDetailView+SongList.swift` 2

Uses: AlbumQuality, ListRowIDs, MediaItem, SongLength

- `let id: String` (Backend/Models/Models.swift:131)
- `let header: String?` (Backend/Models/Models.swift:133)
- `let songs: [Song]` (Backend/Models/Models.swift:135)
- `static func groups(of all: [Song]) -> [AlbumSection]` (Backend/Models/Models.swift:147)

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
- `var deluxeExtra: Bool` (Backend/Models/Models.swift:63)
- `var rowID: String?` (Backend/Models/Models.swift:64)
- `var item: MediaItem?` (Backend/Models/Models.swift:65)
- `static func rows(_ songs: [Song]) -> [Song]` (Backend/Models/Models.swift:67)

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

### artists (16 types)

- Album: `Backend/Models/Models.swift:80`
- AlbumDetailView.RelatedAlbum: `Views/Album/AlbumDetailView+Footer.swift:28`
- LibraryState: `Backend/State/LibraryStateLists.swift:44`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:215`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:14`
- PlayHistory: `Backend/History/PlayHistory.swift:93`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:45`
- SessionArtists: `Core/History/SessionArtists.swift:16`
- SocialRecap: `Views/Social/SocialSample.swift:98`
- SocialRecapPodium: `Views/Social/SocialRecapReveal.swift:162`
- SocialSample: `Views/Social/SocialSample.swift:221`
- Song: `Backend/Models/Models.swift:51`
- StatsDay: `Core/Stats/PlayStats.swift:104`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:18`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:228`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:31`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### header (7 types)

- AlbumDetailView: `Views/Album/AlbumDetailView+Header.swift:81`
- AlbumSection: `Backend/Models/Models.swift:133`
- ChatThreads: `Core/Models/ChatThreads.swift:139`
- LibraryLedger: `Backend/History/LibraryLedger.swift:68`
- ListActionSection: `Views/Album/AlbumActionRow.swift:82`
- OnlineArtistView: `Views/Artist/OnlineArtistView+Header.swift:18`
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

- PlainReason: `Core/Playback/PlainReason.swift:27`
- Song: `Backend/Models/Models.swift:61`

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
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:535`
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
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`
- WeeklyRecapData.Track: `Core/Stats/WeeklyRecapData.swift:14`

### number (3 types)

- CatalogRow: `Core/Search/CatalogRow.swift:9`
- Song: `Backend/Models/Models.swift:8`
- SongShown: `Core/SongState/SongState.swift:37`

### pending (5 types)

- CommentOutbox: `Core/Comments/CommentWire.swift:251`
- EmptiedFolderPrompt: `Views/Album/AlbumActionMenu.swift:190`
- PageSwipeDrag: `Views/Shared/PageSwipeLanding.swift:92`
- PageSwipeState: `Views/Shared/SwipePager.swift:191`
- Song: `Backend/Models/Models.swift:43`

### quality (4 types)

- Album: `Backend/Models/Models.swift:94`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:9`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:731`
- QualityPopover: `Views/Album/AlbumDetailPieces.swift:169`

### rowID (2 types)

- Song: `Backend/Models/Models.swift:64`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:26`

### rows (22 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:399`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:473`
- CacheBook: `Backend/Support/WorkActivity.swift:185`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- CommentNoticeSamples: `Views/Social/CommentNoticeRows.swift:71`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:182`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:50`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### sections (3 types)

- Album: `Backend/Models/Models.swift:108`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:26`
- SearchService: `Backend/Search/SearchService.swift:17`

### sourceID (3 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:66`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### sourceState (2 types)

- LocalAlbum: `Backend/Models/SourceState.swift:29`
- MediaItem: `Backend/Models/SourceState.swift:17`
