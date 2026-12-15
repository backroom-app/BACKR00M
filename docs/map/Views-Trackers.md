# Views-Trackers

Folder `Backroom/Views/Trackers`: 5 files, 14 types, 49 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (14), Views-Shared (10), Core-Tracker (6), Backend-Tracker (3), Backend-Work (3), App (2), Backend-Playback (2), Core-Models (2), Views-Album (2), Views-Artist (2), Backend-Downloads (1), Backend-Modules (1), Backend-Settings (1), Backend-State (1), Debug (1), Views-Library (1), Views-Settings (1).

Its types are used from: App (1), Backend-Library (1), Backend-Search (1), Backend-State (1), Views-Library (1).

## Files

- `Views/Trackers/ArtistCatalogRegroup.swift`: CatalogRegroup, CatalogRegroup.EraGroup, CatalogRegroup.Inputs, CatalogRegroup.Output, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel
- `Views/Trackers/ArtistCatalogView.swift`: ArtistCatalogView, ArtistCatalogView.CatalogRow, ArtistCatalogView.EraDownloadConfirm, ArtistCatalogView.VersionGroup, SelectionMark
- `Views/Trackers/HomeExploreView.swift`: HomeExploreView
- `Views/Trackers/TrackerArtistPhotos.swift`: TrackerArtistPhotos
- `Views/Trackers/TrackerSongs.swift`: TrackerSongs

## Types

### ArtistCatalogView (struct)

Declared: `Views/Trackers/ArtistCatalogView.swift:12`

Used by 3 files: `Views/Trackers/ArtistCatalogRegroup.swift` 15, `Views/Trackers/HomeExploreView.swift` 1, `Views/Trackers/TrackerSongs.swift` 2

Uses: AlbumDownloads, ArtistEraTitle, ArtistSectionHeader, ArtworkView, CatalogRegroup, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, Design, Design.Artist, Design.Line, Design.Space, Design.TextSize, Design.Trackers, DownloadMenuSymbol, EraActionRow, ErrorNotice, LaunchProbe, LibraryState, MediaItem, ModSettings, NetworkPath, Palette, SelectionMark, StartPlayback, TopBarButton, TrackerLinks, TrackerRules, TrackerSongs, TrackerTakes, TrailingSwipeMarker.View, Work

- `let artist: Artist` (Views/Trackers/ArtistCatalogView.swift:13)
- `var jumpToEra: String?` (Views/Trackers/ArtistCatalogView.swift:17)
- `var body: some View` (Views/Trackers/ArtistCatalogView.swift:86)
- `static func eraAnchor(_ name: String) -> String` (Views/Trackers/ArtistCatalogView.swift:354)
- `static func versionGroups(_ rows: [CatalogRow]) -> [VersionGroup]` (Views/Trackers/ArtistCatalogView.swift:385)

### ArtistCatalogView.CatalogRow (struct)

Declared: `Views/Trackers/ArtistCatalogView.swift:70`

Used by: not traced (another type has the same name).

Uses: AlbumDownloads, ArtistCatalogView.EraDownloadConfirm, ArtistCatalogView.VersionGroup, ArtistEraTitle, ArtistSectionHeader, ArtworkView, CatalogRegroup, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, Design, Design.Artist, Design.Line, Design.Space, Design.TextSize, Design.Trackers, DownloadMenuSymbol, EraActionRow, ErrorNotice, LaunchProbe, LibraryState, MediaItem, ModSettings, NetworkPath, Palette, SelectionMark, StartPlayback, TopBarButton, TrackerLinks, TrackerRules, TrackerSongs, TrackerTakes, TrailingSwipeMarker.View, Work

- `let eraName: String` (Views/Trackers/ArtistCatalogView.swift:71)
- `let coverURL: URL?` (Views/Trackers/ArtistCatalogView.swift:72)
- `let track: V3Track` (Views/Trackers/ArtistCatalogView.swift:73)
- `let indexInEra: Int` (Views/Trackers/ArtistCatalogView.swift:74)
- `var id: String` (Views/Trackers/ArtistCatalogView.swift:75)

### ArtistCatalogView.EraDownloadConfirm (struct)

Declared: `Views/Trackers/ArtistCatalogView.swift:80`

Used by: no other file.

Uses: AlbumDownloads, ArtistCatalogView.VersionGroup, ArtistEraTitle, ArtistSectionHeader, ArtworkView, CatalogRegroup, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, Design, Design.Artist, Design.Line, Design.Space, Design.TextSize, Design.Trackers, DownloadMenuSymbol, EraActionRow, ErrorNotice, LaunchProbe, LibraryState, MediaItem, ModSettings, NetworkPath, Palette, SelectionMark, StartPlayback, TopBarButton, TrackerLinks, TrackerRules, TrackerSongs, TrackerTakes, TrailingSwipeMarker.View, Work

- `let eraName: String` (Views/Trackers/ArtistCatalogView.swift:81)
- `let rows: [CatalogRow]` (Views/Trackers/ArtistCatalogView.swift:82)
- `var id: String` (Views/Trackers/ArtistCatalogView.swift:83)

### ArtistCatalogView.VersionGroup (struct)

Declared: `Views/Trackers/ArtistCatalogView.swift:372`

Used by 1 files: `Views/Trackers/ArtistCatalogRegroup.swift` 4

Uses: AlbumDownloads, ArtistCatalogView.EraDownloadConfirm, ArtistEraTitle, ArtistSectionHeader, ArtworkView, CatalogRegroup, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, Design, Design.Artist, Design.Line, Design.Space, Design.TextSize, Design.Trackers, DownloadMenuSymbol, EraActionRow, ErrorNotice, LaunchProbe, LibraryState, MediaItem, ModSettings, NetworkPath, Palette, SelectionMark, StartPlayback, TopBarButton, TrackerLinks, TrackerRules, TrackerSongs, TrackerTakes, TrailingSwipeMarker.View, Work

- `let latest: CatalogRow` (Views/Trackers/ArtistCatalogView.swift:373)
- `let older: [CatalogRow]` (Views/Trackers/ArtistCatalogView.swift:374)
- `var id: String` (Views/Trackers/ArtistCatalogView.swift:375)

### CatalogRegroup (enum)

Declared: `Views/Trackers/ArtistCatalogRegroup.swift:4`

Used by 2 files: `Views/Trackers/ArtistCatalogView.swift` 3, `Views/Trackers/TrackerSongs.swift` 1

Uses: ArtistCatalogView, ArtistCatalogView.VersionGroup, CatalogRegroupModel, TouchLog, TrackerRules, TrackerTakes, Work

- `static let offMainThreshold` (Views/Trackers/ArtistCatalogRegroup.swift:32)
- `static func rows(from response: V3Response) -> [ArtistCatalogView.CatalogRow]` (Views/Trackers/ArtistCatalogRegroup.swift:34)
- `static func eraNames(_ rows: [ArtistCatalogView.CatalogRow]) -> [String]` (Views/Trackers/ArtistCatalogRegroup.swift:63)
- `static func versionGroups(_ rows: [ArtistCatalogView.CatalogRow]) -> [ArtistCatalogView.VersionGroup]` (Views/Trackers/ArtistCatalogRegroup.swift:72)
- `static func compute(_ inputs: Inputs) -> Output` (Views/Trackers/ArtistCatalogRegroup.swift:91)

### CatalogRegroup.EraGroup (struct)

Declared: `Views/Trackers/ArtistCatalogRegroup.swift:12`

Used by: no other file.

Uses: ArtistCatalogView, ArtistCatalogView.VersionGroup, CatalogRegroup.Inputs, CatalogRegroup.Output, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, TouchLog, TrackerRules, TrackerTakes, Work

- `let name: String` (Views/Trackers/ArtistCatalogRegroup.swift:13)
- `let rows: [ArtistCatalogView.CatalogRow]` (Views/Trackers/ArtistCatalogRegroup.swift:14)
- `let versions: [ArtistCatalogView.VersionGroup]` (Views/Trackers/ArtistCatalogRegroup.swift:15)
- `let dead: Int` (Views/Trackers/ArtistCatalogRegroup.swift:16)
- `var id: String` (Views/Trackers/ArtistCatalogRegroup.swift:17)

### CatalogRegroup.Inputs (struct)

Declared: `Views/Trackers/ArtistCatalogRegroup.swift:5`

Used by: no other file.

Uses: ArtistCatalogView, ArtistCatalogView.VersionGroup, CatalogRegroup.EraGroup, CatalogRegroup.Output, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, TouchLog, TrackerRules, TrackerTakes, Work

- `let rows: [ArtistCatalogView.CatalogRow]` (Views/Trackers/ArtistCatalogRegroup.swift:6)
- `let needle: String` (Views/Trackers/ArtistCatalogRegroup.swift:7)
- `let failed: Set<String>` (Views/Trackers/ArtistCatalogRegroup.swift:8)
- `let resolved: [String: URL]` (Views/Trackers/ArtistCatalogRegroup.swift:9)

### CatalogRegroup.Output (struct)

Declared: `Views/Trackers/ArtistCatalogRegroup.swift:26`

Used by 2 files: `Backend/Library/LocalSearchIndex.swift` 1, `Backend/State/LibraryMirrors.swift` 1

Uses: ArtistCatalogView, ArtistCatalogView.VersionGroup, CatalogRegroup.EraGroup, CatalogRegroup.Inputs, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, TouchLog, TrackerRules, TrackerTakes, Work

- `var eras: [EraGroup]` (Views/Trackers/ArtistCatalogRegroup.swift:27)
- `var playable: [PlayableEraGroup]` (Views/Trackers/ArtistCatalogRegroup.swift:28)
- `var ready` (Views/Trackers/ArtistCatalogRegroup.swift:29)

### CatalogRegroup.PlayableEraGroup (struct)

Declared: `Views/Trackers/ArtistCatalogRegroup.swift:20`

Used by 1 files: `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistCatalogView, ArtistCatalogView.VersionGroup, CatalogRegroup.EraGroup, CatalogRegroup.Inputs, CatalogRegroup.Output, CatalogRegroupModel, TouchLog, TrackerRules, TrackerTakes, Work

- `let name: String` (Views/Trackers/ArtistCatalogRegroup.swift:21)
- `let rows: [ArtistCatalogView.CatalogRow]` (Views/Trackers/ArtistCatalogRegroup.swift:22)
- `var id: String` (Views/Trackers/ArtistCatalogRegroup.swift:23)

### CatalogRegroupModel (class)

Declared: `Views/Trackers/ArtistCatalogRegroup.swift:119`

Used by 1 files: `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistCatalogView, ArtistCatalogView.VersionGroup, CatalogRegroup, CatalogRegroup.EraGroup, CatalogRegroup.Inputs, CatalogRegroup.Output, CatalogRegroup.PlayableEraGroup, TouchLog, TrackerRules, TrackerTakes, Work

- `private(set) var output` (Views/Trackers/ArtistCatalogRegroup.swift:120)
- `private(set) var allRows: [ArtistCatalogView.CatalogRow]` (Views/Trackers/ArtistCatalogRegroup.swift:121)
- `func setResponse(_ response: V3Response)` (Views/Trackers/ArtistCatalogRegroup.swift:127)
- `func submit(needle: String, failed: Set<String>, resolved: [String: URL])` (Views/Trackers/ArtistCatalogRegroup.swift:131)

### HomeExploreView (struct)

Declared: `Views/Trackers/HomeExploreView.swift:14`

Used by 1 files: `App/ContentView.swift` 1

Uses: ArtistCatalogView, ArtistMenu, ArtworkView, BackendSettingsView, Design, Design.Artist, Design.Space, Design.TextSize, Design.Trackers, ErrorNotice, GridTile, LaunchProbe, ModuleRegistry, SettingsTopBarButton, TileGrid, TileGridView, TrailingSwipeMarker.View

- `var body: some View` (Views/Trackers/HomeExploreView.swift:33)

### SelectionMark (struct)

Declared: `Views/Trackers/ArtistCatalogView.swift:773`

Used by: no other file.

Uses: AlbumDownloads, ArtistCatalogView, ArtistCatalogView.EraDownloadConfirm, ArtistCatalogView.VersionGroup, ArtistEraTitle, ArtistSectionHeader, ArtworkView, CatalogRegroup, CatalogRegroup.PlayableEraGroup, CatalogRegroupModel, Design, Design.Artist, Design.Line, Design.Space, Design.TextSize, Design.Trackers, DownloadMenuSymbol, EraActionRow, ErrorNotice, LaunchProbe, LibraryState, MediaItem, ModSettings, NetworkPath, Palette, StartPlayback, TopBarButton, TrackerLinks, TrackerRules, TrackerSongs, TrackerTakes, TrailingSwipeMarker.View, Work

- `let isOn: Bool` (Views/Trackers/ArtistCatalogView.swift:774)
- `var body: some View` (Views/Trackers/ArtistCatalogView.swift:776)

### TrackerArtistPhotos (enum)

Declared: `Views/Trackers/TrackerArtistPhotos.swift:5`

Used by 1 files: `Backend/Search/ArtistPhotos.swift` 1

Uses: TrackerArtistMatch

- `static func photo(_ name: String) async -> URL?` (Views/Trackers/TrackerArtistPhotos.swift:6)

### TrackerSongs (enum)

Declared: `Views/Trackers/TrackerSongs.swift:5`

Used by 2 files: `Views/Library/LibraryPins.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 1

Uses: ArtistCatalogView, CatalogRegroup, Design.Artist, MediaItem, TrackerLinks, TrackerRules, TrackerTakes, Work

- `static let wantedWhenUnchecked` (Views/Trackers/TrackerSongs.swift:6)
- `static let triedWhenUnchecked` (Views/Trackers/TrackerSongs.swift:7)
- `static let resolveConcurrency` (Views/Trackers/TrackerSongs.swift:8)
- `static func item(_ row: ArtistCatalogView.CatalogRow, artist: Artist, url: URL) -> MediaItem` (Views/Trackers/TrackerSongs.swift:10)
- `static func playable(for artist: Artist) async -> [MediaItem]` (Views/Trackers/TrackerSongs.swift:26)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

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
- SocialListenersPage: `Views/Social/SocialProfile.swift:840`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:767`
- SocialSong: `Views/Social/SocialSample.swift:39`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### coverURL (2 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:72`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:9`

### eraName (2 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:71`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:81`

### failed (7 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:8`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:93`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

### isOn (5 types)

- ModuleRoles: `Backend/Modules/ModuleRoles.swift:34`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:774`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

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
- SocialPlay: `Views/Social/SocialSample.swift:120`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:257`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:64`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### latest (5 types)

- ArtistCatalogView.VersionGroup: `Views/Trackers/ArtistCatalogView.swift:373`
- InboxGroup: `Core/Models/InboxGroups.swift:20`
- NewestAnswer: `Core/Work/Newest.swift:12`
- NewestAnswerByKey: `Core/Work/Newest.swift:37`
- SongCover: `Core/Artwork/SongCover.swift:82`

### photo (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:138`, `Core/Search/ArtistPhotoRules.swift:143`, `Core/Search/ArtistPhotoRules.swift:148`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:30`
- TrackerArtistPhotos: `Views/Trackers/TrackerArtistPhotos.swift:6`

### playable (2 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:28`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:26`

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:19`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### resolved (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:102`, `Backend/Search/AlbumFactsStore.swift:106`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:9`
- PrivateSymbol: `Backend/Support/PrivateSymbol.swift:20`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:6`

### rows (21 types)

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
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:192`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:66`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:347`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SongStats: `Core/Stats/PlayStats.swift:62`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### versionGroups (2 types)

- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:385`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:72`

### versions (11 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:14`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:15`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:42`
- LibraryDuplicatePairs: `Backend/State/LibraryState.swift:804`
- LibraryFiles: `Backend/State/LibraryState.swift:797`
- LibraryMonth: `Core/History/HistoryModels.swift:135`
- LibraryState: `Backend/State/LibraryState.swift:269`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:129`
- MediaLibrary.DuplicateCandidates: `Backend/Library/MediaLibrary.swift:677`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:66`
- SongComments: `Views/NowPlaying/SongComments.swift:77`
