# Core-Models

Folder `Backroom/Core/Models`: 1 files, 7 types, 81 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Core-Library (10), Backend-Library (8), Backend-Search (8), Views-Album (8), Backend-Artwork (7), Backend-Playback (7), Views-Library (7), Views-NowPlaying (7), Backend-Lyrics (6), Backend-State (6), Views-History (5), Views-MCUIHost (4), Backend-Clean (3), Backend-Downloads (3), Backend-LastFM (3), Debug (3), Views-Artist (3), Views-Lyrics (3), Views-Settings (3), Views-Shared (3), Views-Social (3), App (2), Backend-Albums (2), Backend-AudioFiles (2), Backend-Create (2), Backend-History (2), Backend-Modules (2), Core-Downloads (2), Views-Search (2), Views-Trackers (2), Vitrine (2), Backend-Duplicates (1), Backend-Import (1), Backend-Models (1), Backend-Settings (1), Core-Artwork (1), Core-Create (1), Core-History (1), Core-Import (1), Core-Lyrics (1), Core-Playback (1), Core-SongState (1), Core-Stats (1), Core-Tracker (1), Views-Create (1), Views-QueueTab (1), Views-Stats (1).

## Files

- `Core/Models/MusicModels.swift`: DefaultFalse, KeyedDecodingContainer (extension), LyricLine, LyricWord, Lyrics, MediaItem, MediaItem (extension), ScrobbleItem, TrackSource

## Types

### DefaultFalse (struct)

Declared: `Core/Models/MusicModels.swift:4`

Used by: no other file.

Uses: LyricLine, LyricWord, MediaItem, ScrobbleItem, TrackSource

- `var wrappedValue: Bool` (Core/Models/MusicModels.swift:5)
- `init(wrappedValue: Bool = false)` (Core/Models/MusicModels.swift:6)
- `init(from decoder: Decoder) throws` (Core/Models/MusicModels.swift:7)
- `func encode(to encoder: Encoder) throws` (Core/Models/MusicModels.swift:10)

### LyricLine (struct)

Declared: `Core/Models/MusicModels.swift:161`

Used by 8 files: `Backend/Artwork/BakeSelfTest.swift` 1, `Backend/Artwork/LyricClipRenderer.swift` 4, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Lyrics/TTMLParser.swift` 2, `Core/Lyrics/LRCParser.swift` 3, `Views/Lyrics/LyricsPane.swift` 4, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: DefaultFalse, LyricWord, MediaItem, ScrobbleItem, TrackSource

- `let id` (Core/Models/MusicModels.swift:163)
- `let time: TimeInterval?` (Core/Models/MusicModels.swift:164)
- `let text: String` (Core/Models/MusicModels.swift:165)
- `var words: [LyricWord]` (Core/Models/MusicModels.swift:166)
- `var meaning: String?` (Core/Models/MusicModels.swift:167)
- `var translation: String?` (Core/Models/MusicModels.swift:168)

### LyricWord (struct)

Declared: `Core/Models/MusicModels.swift:153`

Used by 1 files: `Backend/Lyrics/TTMLParser.swift` 1

Uses: DefaultFalse, LyricLine, MediaItem, ScrobbleItem, TrackSource

- `let id` (Core/Models/MusicModels.swift:155)
- `let start: TimeInterval` (Core/Models/MusicModels.swift:156)
- `let end: TimeInterval` (Core/Models/MusicModels.swift:157)
- `let text: String` (Core/Models/MusicModels.swift:158)

### Lyrics (struct)

Declared: `Core/Models/MusicModels.swift:171`

Used by: not traced (another type has the same name).

Uses: DefaultFalse, LyricLine, LyricWord, MediaItem, ScrobbleItem, TrackSource

- `var lines: [LyricLine]` (Core/Models/MusicModels.swift:172)
- `var isSynced: Bool` (Core/Models/MusicModels.swift:173)
- `var isWordSynced: Bool` (Core/Models/MusicModels.swift:174)
- `var source: String` (Core/Models/MusicModels.swift:175)
- `var altSources: [String]` (Core/Models/MusicModels.swift:176)
- `var offered: Bool?` (Core/Models/MusicModels.swift:177)

### MediaItem (struct)

Declared: `Core/Models/MusicModels.swift:22`; extended: `Backend/Library/DatabaseStore.swift:657`, `Backend/Library/MediaLibrary.swift:63`, `Backend/Models/SourceState.swift:16`, `Backend/Search/SearchProvider.swift:253`, `Core/Models/MusicModels.swift:84`, `Core/Models/MusicModels.swift:113`, `Core/Models/MusicModels.swift:189`, `Core/Support/TagText.swift:19`

Used by 135 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 2, `Backend/Albums/AlbumQuality.swift` 8, `Backend/Albums/AlbumVersions.swift` 6, `Backend/Artwork/AnimatedArtworkService.swift` 11, `Backend/Artwork/ArtworkStore.swift` 3, `Backend/Artwork/Covers.swift` 11, `Backend/Artwork/LyricVideoStore.swift` 9, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Backend/AudioFiles/AudioSpecs.swift` 4, `Backend/AudioFiles/SilenceTrimmer.swift` 1, `Backend/Clean/CleanJobs.swift` 5, `Backend/Clean/CleanPipeline.swift` 5, `Backend/Create/CreateService.swift` 5, `Backend/Create/SocialSongFinder.swift` 5, `Backend/Downloads/AutoLibraryDownloader.swift` 6, `Backend/Downloads/Downloads.swift` 15, `Backend/Downloads/OwnCopies.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 3, `Backend/History/HistoryStore.swift` 6, `Backend/History/SessionRecorder.swift` 5, `Backend/Import/LibraryImporter.swift` 2, `Backend/LastFM/ScrobbleService.swift` 1, `Backend/Library/FavoritesStore.swift` 16, `Backend/Library/LibraryAlbumIndex.swift` 2, `Backend/Library/LibraryScanner.swift` 41, `Backend/Library/LocalSearchIndex.swift` 7, `Backend/Library/OfflineDownloadManager.swift` 28, `Backend/Library/PlayHistoryStore.swift` 7, `Backend/Library/PlaylistStore.swift` 3, `Backend/Library/TrackOrder.swift` 4, `Backend/Lyrics/LyricFileRead.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 4, `Backend/Lyrics/LyricsService.swift` 21, `Backend/Models/Models.swift` 1, `Backend/Modules/ModuleRegistry.swift` 4, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Playback/MusicBackend.swift` 3, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 9, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift` 8, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 4, `Backend/Playback/PlaybackCoordinator.swift` 32, `Backend/Playback/PlaybackSessionStore.swift` 9, `Backend/Playback/StartPlayback.swift` 9, `Backend/Search/AlbumFactsStore.swift` 10, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleStoreLookup.swift` 5, `Backend/Search/ArtistAlbumIndex.swift` 1, `Backend/Search/CatalogMerge.swift` 12, `Backend/Search/CatalogProviders.swift` 8, `Backend/Search/PlaybackResolver.swift` 23, `Backend/Search/SearchService.swift` 44, `Backend/Settings/ModSettings.swift` 2, `Backend/State/LibraryArtistIndex.swift` 5, `Backend/State/LibraryState.swift` 59, `Backend/State/LibraryStateAlbums.swift` 1, `Backend/State/LibraryStateFiles.swift` 1, `Backend/State/LibraryStateLists.swift` 4, `Backend/State/LibraryStateShown.swift` 3, `Core/Artwork/SongCover.swift` 4, `Core/Create/SocialSongFind.swift` 20, `Core/Downloads/AlbumDownloadSummary.swift` 1, `Core/Downloads/DownloadPlan.swift` 4, `Core/History/PlaylistHistoryModel.swift` 2, `Core/Import/ImportPlaylist.swift` 3, `Core/Library/ArchivePick.swift` 2, `Core/Library/FavoriteMove.swift` 2, `Core/Library/FileTags.swift` 6, `Core/Library/LibraryArchive.swift` 1, `Core/Library/LibraryHit.swift` 1, `Core/Library/LibraryLists.swift` 5, `Core/Library/PlayHistoryList.swift` 1, `Core/Library/PlaylistBook.swift` 6, `Core/Library/ScanProgressList.swift` 6, `Core/Library/UserPlaylist.swift` 6, `Core/Playback/PlaybackRules.swift` 13, `Core/SongState/SongState.swift` 6, `Core/Stats/PlayStats.swift` 1, `Core/Tracker/TrackerTakes.swift` 9, `Debug/CornersView.swift` 2, `Debug/LaunchHooks.swift` 2, `Debug/LibraryWriteProbes.swift` 1, `Views/Album/AlbumActionMenu.swift` 2, `Views/Album/AlbumActionRow.swift` 2, `Views/Album/AlbumPresentation.swift` 8, `Views/Album/AlbumRowDownloads.swift` 1, `Views/Album/LocalAlbumView.swift` 19, `Views/Album/OnlineAlbumView.swift` 3, `Views/Album/SongVideoSwitch.swift` 2, `Views/Album/TagEditorPopoverView.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 4, `Views/Artist/LocalArtistSections.swift` 4, `Views/Artist/OnlineArtistView.swift` 5, `Views/Create/CreateView.swift` 2, `Views/History/HistoryPieces.swift` 1, `Views/History/HistorySongSection.swift` 1, `Views/History/LibraryChangesView.swift` 4, `Views/History/PlaylistHistoryView.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/FavoritesView.swift` 3, `Views/Library/LibraryHome.swift` 6, `Views/Library/LibraryListsView.swift` 2, `Views/Library/LibraryPins.swift` 3, `Views/Library/LocalArtistCatalogView.swift` 3, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 11, `Views/Lyrics/AttachLyricsSheet.swift` 2, `Views/Lyrics/LyricsPane.swift` 2, `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/MCUIHost/BackroomController.swift` 1, `Views/MCUIHost/MCUIFeed.swift` 1, `Views/MCUIHost/MCUIFrame.swift` 1, `Views/NowPlaying/CleanSongSheet.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 5, `Views/NowPlaying/PlaybackMenuContent.swift` 6, `Views/NowPlaying/QueueListView.swift` 6, `Views/NowPlaying/TrackDestination.swift` 3, `Views/NowPlaying/TrackInfoPopoverView.swift` 5, `Views/NowPlaying/UpNextList.swift` 6, `Views/QueueTab/QueueFileRows.swift` 2, `Views/Search/SearchGenres.swift` 2, `Views/Search/SearchView.swift` 15, `Views/Settings/ArchiveView.swift` 3, `Views/Settings/DirectoryListingView.swift` 2, `Views/Settings/TrimManagerView.swift` 12, `Views/Shared/NativeDotsMenu.swift` 1, `Views/Shared/ShareKit.swift` 3, `Views/Shared/SongMenu.swift` 5, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SocialSample.swift` 2, `Views/Social/SongShareSheet.swift` 4, `Views/Stats/RadioView.swift` 5, `Views/Trackers/ArtistCatalogView.swift` 5, `Views/Trackers/TrackerSongs.swift` 4, `Vitrine/VitrineNowPlayingAdapter.swift` 3

Uses: Activity, AddressCheck, AlbumDownloads, AlbumEditionKey, AlbumEditions, AlbumOrder, AlbumQualityScanner, AlbumTrackList, AlbumVersions, AppDataFile, AppDataRegistry, ArtistCredits, ArtistLogo, AudioQuality, CacheMisses, CatalogMerge, Covers, DatabaseStore, DatabaseStore.LinkCache, DatabaseStore.MergeMember, DatabaseStore.MergeRecord, DatabaseStore.SilenceCacheEntry, DatabaseStore.StoredEntry, DatabaseStore.TagOverride, DefaultFalse, DownloadNames, DownloadedVideos, FileTags, FirstScan, LaunchProbe, LibraryAlbumIndex, LibraryFirstScreen, LibraryLists, LibraryScanner, LibraryState, LocalAlbum, Locked, LyricLine, LyricWord, MediaLibrary, MediaLibrary.DuplicateCandidates, MediaLibrary.DuplicateCopy, ModuleRank, ModuleRegistry, Notice, OfflineDownloadManager, OnlineAlbum, OnlineArtist, OnlineVideo, ProviderHealth, SameRecording, SavedFile, SavedFileFormat, ScanDiff, ScanProgressList, ScanQueue, ScrobbleItem, SearchError, SearchHTTP, SearchProvider, SearchProviderID, SearchQuery, SearchRelevance, SilenceTrimmer, SongKey, SourceState, TagOverrideMatch, TagText, TouchLog, TrackNumberPrefix, TrackOrder, TrackSource, VersionDuplicates, Work

- `var listsAsMusicVideo: Bool` (Backend/Library/DatabaseStore.swift:658)
- `var libraryArtist: String` (Backend/Library/MediaLibrary.swift:64)
- `func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState` (Backend/Models/SourceState.swift:17)
- `static func catalog( provider: SearchProviderID, trackID: String, title: String, artist: String, album: String?, albumArtist: String? = nil, duration: TimeInterval?, artworkURL: URL?, streamURL: URL, genre: String? = nil, year: Int? = nil ) -> MediaItem` (Backend/Search/SearchProvider.swift:254)
- `var appleStoreID: String?` (Backend/Search/SearchProvider.swift:289)
- `var audioQuality: AudioQuality` (Backend/Search/SearchProvider.swift:295)
- `var sourceIdentity: String` (Backend/Search/SearchProvider.swift:306)
- `static func moduleLabel(_ moduleID: String, names: [String: String]) -> String` (Backend/Search/SearchProvider.swift:315)
- `var sourceLabel: String` (Backend/Search/SearchProvider.swift:323)
- `var metadataPriority: Int` (Backend/Search/SearchProvider.swift:337)
- `var primaryArtistName: String` (Backend/Search/SearchProvider.swift:348)
- `var id: String` (Core/Models/MusicModels.swift:23)
- `var title: String` (Core/Models/MusicModels.swift:24)
- `var artistName: String` (Core/Models/MusicModels.swift:25)
- `var albumTitle: String?` (Core/Models/MusicModels.swift:26)
- `var albumArtistName: String?` (Core/Models/MusicModels.swift:27)
- `var duration: TimeInterval?` (Core/Models/MusicModels.swift:28)
- `var artworkURL: URL?` (Core/Models/MusicModels.swift:29)
- `var source: TrackSource` (Core/Models/MusicModels.swift:30)
- `var discNumber: Int?` (Core/Models/MusicModels.swift:31)
- `var trackNumber: Int?` (Core/Models/MusicModels.swift:32)
- `var genre: String?` (Core/Models/MusicModels.swift:33)
- `var year: Int?` (Core/Models/MusicModels.swift:34)
- `var dateAdded: Date?` (Core/Models/MusicModels.swift:35)
- `var isExplicit: Bool` (Core/Models/MusicModels.swift:36)
- `var isrc: String?` (Core/Models/MusicModels.swift:37)
- `var isMusicVideo: Bool` (Core/Models/MusicModels.swift:39)
- `static func isTrackerProvider(_ provider: String) -> Bool` (Core/Models/MusicModels.swift:85)
- `var isTrackerStream: Bool` (Core/Models/MusicModels.swift:92)
- `static func trackerID(sheet: String, trackID: String) -> String` (Core/Models/MusicModels.swift:97)
- `var trackerSheetID: String?` (Core/Models/MusicModels.swift:99)
- `var trackerEraName: String?` (Core/Models/MusicModels.swift:107)
- `static let unknownArtist` (Core/Models/MusicModels.swift:114)
- `static let unknownAlbum` (Core/Models/MusicModels.swift:115)
- `static let unknownTitle` (Core/Models/MusicModels.swift:117)
- `static func nonBlank(_ raw: String?) -> String?` (Core/Models/MusicModels.swift:119)
- `static func artistOrUnknown(_ raw: String?) -> String` (Core/Models/MusicModels.swift:124)
- `static func coalesce(_ values: String?...) -> String?` (Core/Models/MusicModels.swift:126)
- `var displayTitle: String` (Core/Models/MusicModels.swift:133)
- `var displayArtist: String` (Core/Models/MusicModels.swift:134)
- `var localFileURL: URL?` (Core/Models/MusicModels.swift:136)
- `var displayAlbum: String` (Core/Models/MusicModels.swift:137)
- `var displayAlbumArtist: String` (Core/Models/MusicModels.swift:138)
- `var coverArtist: String` (Core/Models/MusicModels.swift:139)
- `var coverDisc: Int` (Core/Models/MusicModels.swift:141)
- `static func discNumber(_ raw: Int?) -> Int?` (Core/Models/MusicModels.swift:143)
- `var remoteIDs: [String]` (Core/Models/MusicModels.swift:147)
- `func withArtwork(_ url: URL?) -> MediaItem` (Core/Models/MusicModels.swift:190)
- `func withCappedTags() -> MediaItem` (Core/Support/TagText.swift:20)

### ScrobbleItem (struct)

Declared: `Core/Models/MusicModels.swift:180`

Used by 2 files: `Backend/LastFM/LastFMClient.swift` 3, `Backend/LastFM/ScrobbleService.swift` 4

Uses: DefaultFalse, LyricLine, LyricWord, MediaItem, TrackSource

- `let artist: String` (Core/Models/MusicModels.swift:181)
- `let track: String` (Core/Models/MusicModels.swift:182)
- `let album: String?` (Core/Models/MusicModels.swift:183)
- `let albumArtist: String?` (Core/Models/MusicModels.swift:184)
- `let timestamp: Date` (Core/Models/MusicModels.swift:185)
- `let duration: TimeInterval?` (Core/Models/MusicModels.swift:186)

### TrackSource (enum)

Declared: `Core/Models/MusicModels.swift:45`

Used by: no other file.

Uses: DefaultFalse, LyricLine, LyricWord, MediaItem, ScrobbleItem

Cases: localFile, moduleTrack, catalogTrack, createTrack

- `var isLocalFile: Bool` (Core/Models/MusicModels.swift:51)
- `var localFileURL: URL?` (Core/Models/MusicModels.swift:56)
- `var isModuleTrack: Bool` (Core/Models/MusicModels.swift:61)
- `var isCatalogTrack: Bool` (Core/Models/MusicModels.swift:66)
- `var isStream: Bool` (Core/Models/MusicModels.swift:71)
- `var isCreateTrack: Bool` (Core/Models/MusicModels.swift:78)

## Extensions here of types from elsewhere

### KeyedDecodingContainer (a system type)

Extended in: `Core/Models/MusicModels.swift:16`

- `func decode(_ type: DefaultFalse.Type, forKey key: Key) throws -> DefaultFalse` (Core/Models/MusicModels.swift:17)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:720`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:248`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:280`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:410`
- LibraryState: `Backend/State/LibraryState.swift:304`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:253`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:314`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:239`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:318`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumArtist (3 types)

- ScrobbleItem: `Core/Models/MusicModels.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:52`
- SongShown: `Core/SongState/SongState.swift:35`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumTitle (9 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:667`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### artist (22 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:45`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:97`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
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
- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:6`
- ArtistStats: `Core/Stats/PlayStats.swift:54`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:24`
- FileTags: `Core/Library/FileTags.swift:5`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:7`
- LocalArtistCatalogView: `Views/Library/LocalArtistCatalogView.swift:254`
- MediaItem: `Core/Models/MusicModels.swift:25`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:757`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:6`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:59`
- SearchLead: `Core/Search/SearchLead.swift:44`
- TopSongsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:18`

### discNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:27`
- FileTags: `Core/Library/FileTags.swift:8`
- MediaItem: `Core/Models/MusicModels.swift:31`, `Core/Models/MusicModels.swift:143`
- Song: `Backend/Models/Models.swift:20`

### displayArtist (2 types)

- MediaItem: `Core/Models/MusicModels.swift:134`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:31`

### displayTitle (2 types)

- MediaItem: `Core/Models/MusicModels.swift:133`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator+MissingTracks.swift:28`

### duration (13 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:293`
- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:30`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### end (12 types)

- Activity: `Backend/Support/WorkActivity.swift:124`
- CleanFade: `Core/Clean/CleanPlan.swift:19`
- DragEdgeScroller: `Views/Library/LibraryAlbumOrdering.swift:254`
- HeardWord: `Core/Clean/CleanPlan.swift:6`
- LyricWord: `Core/Models/MusicModels.swift:157`
- PlaySession: `Core/History/PlaySessions.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:20`
- SessionPlaceSteps.Wait: `Core/History/SessionPlaceSteps.swift:25`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:1040`
- SongComment: `Views/NowPlaying/SongComments.swift:13`
- StatsDay: `Core/Stats/PlayStats.swift:102`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:13`

### genre (4 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:46`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:29`
- FileTags: `Core/Library/FileTags.swift:10`
- MediaItem: `Core/Models/MusicModels.swift:33`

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

### isStream (2 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:6`
- TrackSource: `Core/Models/MusicModels.swift:71`

### lines (7 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### localFileURL (2 types)

- MediaItem: `Core/Models/MusicModels.swift:136`
- TrackSource: `Core/Models/MusicModels.swift:56`

### meaning (3 types)

- LyricLine: `Core/Models/MusicModels.swift:167`
- LyricsService.GeniusMeanings.Referent: `Backend/Lyrics/LyricsService.swift:525`
- MeaningContent: `Views/Lyrics/LyricsPopovers.swift:79`

### offered (2 types)

- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:11`
- Lyrics: `Core/Models/MusicModels.swift:177`

### remoteIDs (2 types)

- MediaItem: `Core/Models/MusicModels.swift:147`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:176`

### source (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:14`
- ImageKey: `Backend/Artwork/ImageStore.swift:41`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- BoundedIntake: `Core/Shared/BoundedIntake.swift:16`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:255`
- Lantern: `Backend/Support/Lantern+Device.swift:59`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:40`
- LibraryMirrors: `Backend/State/LibraryMirrors.swift:8`
- LyricWord: `Core/Models/MusicModels.swift:156`
- NetworkPath: `Backend/Playback/NetworkPath.swift:51`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:6`
- PlaySession: `Core/History/PlaySessions.swift:7`
- ScreenLaunch: `Debug/ScreenLaunch.swift:54`
- ScreenPictures: `Debug/ScreenPictures.swift:23`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:9`
- SocialListening: `Views/Social/SocialProfile.swift:308`
- StatsDay: `Core/Stats/PlayStats.swift:101`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### time (18 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:37`
- ActivityRow: `Backend/Support/WorkActivity.swift:208`
- HistoryText: `Core/History/HistoryText.swift:26`
- Lantern.Mark: `Backend/Support/Lantern.swift:25`
- LyricLine: `Core/Models/MusicModels.swift:164`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:56`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:27`
- PausingClock: `Core/Create/PausingClock.swift:7`
- PlaybackClock: `Backend/Playback/PlaybackClock.swift:5`
- SocialChatSummary: `Views/Social/SocialSample.swift:35`
- SocialListener: `Views/Social/SocialSample.swift:152`
- SocialMessage: `Views/Social/SocialChatPage.swift:8`
- SocialNote: `Views/Social/SocialSample.swift:28`
- SocialReaction: `Views/Social/SocialSample.swift:47`
- SocialRecap: `Views/Social/SocialSample.swift:77`
- SongComment: `Views/NowPlaying/SongComments.swift:12`
- SongCommentBubble: `Views/NowPlaying/SongCommentsViews.swift:87`
- SongCommentMoment: `Views/NowPlaying/SongComments.swift:51`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SongStats: `Core/Stats/PlayStats.swift:62`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackNumber (4 types)

- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:28`
- FileTags: `Core/Library/FileTags.swift:9`
- MediaItem: `Core/Models/MusicModels.swift:32`
- Palette: `Views/Shared/Theme.swift:13`

### translation (2 types)

- LyricLine: `Core/Models/MusicModels.swift:168`
- MCUIMiniSwipe.Transition: `Views/MCUIHost/MCUIMount.swift:99`

### words (4 types)

- CleanListener: `Backend/Clean/CleanListener.swift:15`, `Backend/Clean/CleanListener.swift:22`, `Backend/Clean/CleanListener.swift:45`
- LyricLine: `Core/Models/MusicModels.swift:166`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:14`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:16`

### wrappedValue (3 types)

- AlbumPageDismiss: `Views/Album/AlbumPageLink.swift:22`
- DefaultFalse: `Core/Models/MusicModels.swift:5`
- FileStorage: `Backend/Settings/FileDefaults.swift:91`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:47`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:62`
- OnlineVideo: `Backend/Search/SearchProvider.swift:111`
