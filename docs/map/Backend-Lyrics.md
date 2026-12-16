# Backend-Lyrics

Folder `Backroom/Backend/Lyrics`: 5 files, 12 types, 55 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (6), Backend-Store (4), Backend-SavedData (3), Backend-Settings (3), Core-Lyrics (3), Backend-Playback (2), Backend-Work (2), Core-Shared (2), Backend-Artwork (1), Backend-Library (1), Backend-Modules (1), Backend-State (1), Backend-Support (1), Core-Modules (1), Debug (1), Views-Shared (1).

Its types are used from: Views-Lyrics (5), Backend-Playback (2), Views-NowPlaying (2), App (1), Backend-Artwork (1), Backend-AudioFiles (1), Backend-Clean (1), Backend-Library (1), Backend-Modules (1), Views-MCUIHost (1), Views-Search (1), Vitrine (1).

## Files

- `Backend/Lyrics/LyricFileRead.swift`: LyricFileRead, TagLyrics
- `Backend/Lyrics/LyricLockScreenService.swift`: LyricLockScreenService
- `Backend/Lyrics/LyricLookup.swift`: LyricLookup, LyricOutcome, LyricsUnreachable
- `Backend/Lyrics/LyricsService.swift`: LyricIndexEntry, LyricsService, LyricsService.Availability, LyricsService.GeniusMeanings, LyricsService.GeniusMeanings.Referent
- `Backend/Lyrics/TTMLParser.swift`: TTMLParser

## Types

### LyricFileRead (struct)

Declared: `Backend/Lyrics/LyricFileRead.swift:3`

Used by 1 files: `Backend/Lyrics/LyricsService.swift` 4

Uses: LyricSidecar, LyricsService, MediaItem, TTMLParser, TagLyrics

- `var lines: [String]?` (Backend/Lyrics/LyricFileRead.swift:4)
- `var saved: [String]?` (Backend/Lyrics/LyricFileRead.swift:5)
- `var embeddedKey: String?` (Backend/Lyrics/LyricFileRead.swift:6)
- `var audio: URL?` (Backend/Lyrics/LyricFileRead.swift:7)
- `static func read(_ track: MediaItem, pinned: [String]?, saved: () -> Lyrics?) -> LyricFileRead` (Backend/Lyrics/LyricFileRead.swift:9)
- `func lines(embedded: [String]?) -> [String]?` (Backend/Lyrics/LyricFileRead.swift:18)
- `static func texts(_ sheet: Lyrics) -> [String]` (Backend/Lyrics/LyricFileRead.swift:22)
- `static func sidecar(beside audio: URL, saved: Lyrics?) -> Lyrics?` (Backend/Lyrics/LyricFileRead.swift:26)

### LyricIndexEntry (struct)

Declared: `Backend/Lyrics/LyricsService.swift:4`

Used by: no other file.

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LibraryState, LyricFileRead, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService, LyricsService.Availability, LyricsService.GeniusMeanings, LyricsService.GeniusMeanings.Referent, MediaItem, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `let track: MediaItem` (Backend/Lyrics/LyricsService.swift:5)
- `let lines: [String]` (Backend/Lyrics/LyricsService.swift:6)

### LyricLockScreenService (class)

Declared: `Backend/Lyrics/LyricLockScreenService.swift:5`

Used by 2 files: `Backend/Playback/MusicBackend.swift` 5, `Backend/Playback/PlaybackCoordinator+NowPlayingInfo.swift` 1

Uses: CacheMisses, Covers, LyricsService, MediaItem, ModSettings, MusicBackend, PlaybackCoordinator, Work

- `static let shared` (Backend/Lyrics/LyricLockScreenService.swift:6)
- `func follow(_ player: PlaybackCoordinator)` (Backend/Lyrics/LyricLockScreenService.swift:20)
- `func startMonitoring(player: PlaybackCoordinator, track: MediaItem)` (Backend/Lyrics/LyricLockScreenService.swift:36)
- `func isLyricsIntended(for track: MediaItem) -> Bool` (Backend/Lyrics/LyricLockScreenService.swift:67)
- `func syncedLyrics(for track: MediaItem) -> Lyrics?` (Backend/Lyrics/LyricLockScreenService.swift:83)
- `nonisolated static func activeLineIndex(in lyrics: Lyrics, at time: TimeInterval) -> Int?` (Backend/Lyrics/LyricLockScreenService.swift:104)

### LyricLookup (enum)

Declared: `Backend/Lyrics/LyricLookup.swift:16`

Used by 2 files: `Backend/Lyrics/LyricsService.swift` 3, `Backend/Modules/ModuleRegistry.swift` 1

Uses: LyricOutcome, LyricsUnreachable, Store, StorePolicy

- `static func policy(nothingKeptFor: TimeInterval = 30 * 60) -> StorePolicy<Lyrics?>` (Backend/Lyrics/LyricLookup.swift:17)
- `static func rows<Source, Row>(from sources: [Source], ask: (Source) async throws -> [Row]) async throws -> [Row]` (Backend/Lyrics/LyricLookup.swift:26)
- `static func synced(_ found: Lyrics?, unreachable: Bool) throws -> Lyrics?` (Backend/Lyrics/LyricLookup.swift:41)
- `static func outcome(_ key: String, in store: Store<String, Lyrics?>, label: String, onUpdate: ((Lyrics?) -> Void)? = nil, fetch: () async throws -> Lyrics?) async -> LyricOutcome` (Backend/Lyrics/LyricLookup.swift:46)

### LyricOutcome (enum)

Declared: `Backend/Lyrics/LyricLookup.swift:5`

Used by 2 files: `Backend/Lyrics/LyricsService.swift` 3, `Views/Lyrics/LyricsPane.swift` 1

Uses: LyricLookup, LyricsUnreachable, Store, StorePolicy

Cases: found, nothing, unreachable

- `var sheet: Lyrics?` (Backend/Lyrics/LyricLookup.swift:10)

### LyricsService (enum)

Declared: `Backend/Lyrics/LyricsService.swift:10`

Used by 14 files: `App/BackroomApp.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 3, `Backend/AudioFiles/SilenceTrimmer.swift` 2, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Lyrics/LyricFileRead.swift` 2, `Backend/Lyrics/LyricLockScreenService.swift` 3, `Views/Lyrics/AttachLyricsSheet.swift` 7, `Views/Lyrics/LyricsPane.swift` 9, `Views/Lyrics/LyricsPopovers.swift` 1, `Views/NowPlaying/NowPlayingView+Panes.swift` 2, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Search/SearchView.swift` 1, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LibraryState, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, MediaItem, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `static let availability` (Backend/Lyrics/LyricsService.swift:29)
- `static func lyrics(for track: MediaItem, onUpdate: ((Lyrics?) -> Void)? = nil) async -> Lyrics?` (Backend/Lyrics/LyricsService.swift:36)
- `static func outcome(for track: MediaItem, onUpdate: ((Lyrics?) -> Void)? = nil) async -> LyricOutcome` (Backend/Lyrics/LyricsService.swift:40)
- `static func syncedLyrics(for track: MediaItem, first: Lyrics?) async -> Lyrics?` (Backend/Lyrics/LyricsService.swift:53)
- `static func cachedHasLyrics(for track: MediaItem) -> Bool?` (Backend/Lyrics/LyricsService.swift:86)
- `static func prefetch(_ tracks: [MediaItem])` (Backend/Lyrics/LyricsService.swift:91)
- `static func libraryLyricsIndex() async -> [LyricIndexEntry]` (Backend/Lyrics/LyricsService.swift:115)
- `static func candidates(for track: MediaItem) async -> (sheets: [Lyrics], unreachable: Bool)` (Backend/Lyrics/LyricsService.swift:154)
- `static nonisolated func groupCandidates(_ sheets: [Lyrics]) -> [Lyrics]` (Backend/Lyrics/LyricsService.swift:173)
- `static nonisolated func isSameSheet(_ a: Lyrics, _ b: Lyrics) -> Bool` (Backend/Lyrics/LyricsService.swift:193)
- `static nonisolated func lyricSimilarity(_ a: Lyrics, _ b: Lyrics) -> Double` (Backend/Lyrics/LyricsService.swift:197)
- `static func adoptCandidate(_ candidate: Lyrics, for track: MediaItem)` (Backend/Lyrics/LyricsService.swift:221)
- `static func lyricOverride(for track: MediaItem, file: SavedFile<[String: Lyrics]> = overrides, defaults: FileDefaults = .shared) -> Lyrics?` (Backend/Lyrics/LyricsService.swift:229)
- `static func setLyricOverride(_ sheet: Lyrics?, for track: MediaItem)` (Backend/Lyrics/LyricsService.swift:249)
- `static func carryLyrics(fromItemID sourceID: String, toLocalAudio audioURL: URL)` (Backend/Lyrics/LyricsService.swift:288)
- `static func setAsideOldAppCopies() async` (Backend/Lyrics/LyricsService.swift:296)
- `static nonisolated func exportLRC(_ lyrics: Lyrics) -> String` (Backend/Lyrics/LyricsService.swift:324)
- `static nonisolated func parseUserAttachedText(_ raw: String, sourceLabel: String = "Attached") -> Lyrics?` (Backend/Lyrics/LyricsService.swift:338)
- `static func manualSearch(title: String, artist: String, duration: TimeInterval?) async throws -> [Lyrics]` (Backend/Lyrics/LyricsService.swift:359)
- `static nonisolated func timingOffset(for trackID: String) -> TimeInterval` (Backend/Lyrics/LyricsService.swift:378)
- `static func setTimingOffset(_ offset: TimeInterval, for trackID: String)` (Backend/Lyrics/LyricsService.swift:382)
- `static nonisolated func stripVersionTag(_ raw: String) -> String` (Backend/Lyrics/LyricsService.swift:436)
- `static nonisolated func stripEmoji(_ raw: String) -> String` (Backend/Lyrics/LyricsService.swift:445)
- `static nonisolated func sanitizeTrackQuery(_ raw: String) -> String` (Backend/Lyrics/LyricsService.swift:457)
- `static nonisolated func sheet(_ raw: [String: Any]) -> Lyrics?` (Backend/Lyrics/LyricsService.swift:474)
- `static nonisolated func parseLRC(_ text: String) -> Lyrics` (Backend/Lyrics/LyricsService.swift:517)

### LyricsService.Availability (class)

Declared: `Backend/Lyrics/LyricsService.swift:25`

Used by 1 files: `Views/MCUIHost/MCUIFeed.swift` 1

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LibraryState, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService.GeniusMeanings, LyricsService.GeniusMeanings.Referent, MediaItem, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `private(set) var revision` (Backend/Lyrics/LyricsService.swift:26)

### LyricsService.GeniusMeanings (enum)

Declared: `Backend/Lyrics/LyricsService.swift:522`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LibraryState, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService.Availability, MediaItem, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `static func annotated(_ lyrics: Lyrics, for track: MediaItem) async -> Lyrics?` (Backend/Lyrics/LyricsService.swift:536)
- `nonisolated static func apply(_ referents: [Referent], to lyrics: Lyrics) -> Lyrics` (Backend/Lyrics/LyricsService.swift:575)

### LyricsService.GeniusMeanings.Referent (struct)

Declared: `Backend/Lyrics/LyricsService.swift:523`

Used by: no other file.

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LibraryState, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService.Availability, MediaItem, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `let fragment: String` (Backend/Lyrics/LyricsService.swift:524)
- `let meaning: String` (Backend/Lyrics/LyricsService.swift:525)

### LyricsUnreachable (struct)

Declared: `Backend/Lyrics/LyricLookup.swift:3`

Used by: no other file.

Uses: LyricLookup, LyricOutcome, Store, StorePolicy

### TTMLParser (enum)

Declared: `Backend/Lyrics/TTMLParser.swift:3`

Used by 2 files: `Backend/Lyrics/LyricFileRead.swift` 1, `Backend/Lyrics/LyricsService.swift` 2

Uses: FilePicker.Delegate, LyricLine, LyricWord

- `static func parse(_ text: String) -> Lyrics?` (Backend/Lyrics/TTMLParser.swift:4)

### TagLyrics (enum)

Declared: `Backend/Lyrics/LyricFileRead.swift:39`

Used by 1 files: `Backend/Lyrics/LyricsService.swift` 2

Uses: LyricFileRead, LyricSidecar, LyricsService, MediaItem, TTMLParser

Cases: found, nothing, unread

- `var sheet: Lyrics?` (Backend/Lyrics/LyricFileRead.swift:44)
- `func canKeep(cancelled: Bool) -> Bool` (Backend/Lyrics/LyricFileRead.swift:49)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### apply (7 types)

- ArtMorphController: `Views/NowPlaying/ArtMorphController.swift:104`
- CleanBook: `Core/Clean/CleanRun.swift:58`
- LibraryState: `Backend/State/LibraryState.swift:331`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:575`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController+Apply.swift:6`

### candidates (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:25`
- LyricsService: `Backend/Lyrics/LyricsService.swift:154`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:69`

### follow (14 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:87`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/MusicVideoScreen.swift:22`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### lines (9 types)

- ChatThreads: `Core/Models/ChatThreads.swift:62`
- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- ModuleReview: `Core/Modules/ModuleReview.swift:35`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### lyrics (4 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:29`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:36`
- LyricsService: `Backend/Lyrics/LyricsService.swift:36`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:6`

### meaning (3 types)

- LyricLine: `Core/Models/MusicModels.swift:167`
- LyricsService.GeniusMeanings.Referent: `Backend/Lyrics/LyricsService.swift:525`
- MeaningContent: `Views/Lyrics/LyricsPopovers.swift:79`

### outcome (6 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:8`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:5`
- CommentOutbox: `Core/Comments/CommentWire.swift:274`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`
- SignUpReply: `Core/Create/AccountForm.swift:52`

### parse (9 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:76`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:203`, `Backend/Search/AppleSearchRanking.swift:207`
- FLACTags: `Core/AudioFiles/FLACTags.swift:58`
- LRCParser: `Core/Lyrics/LRCParser.swift:4`
- OverpassRoads: `Core/History/RoadLimits.swift:75`
- RoadManifest: `Core/History/RoadPack.swift:64`
- RoadPack: `Core/History/RoadPack.swift:28`
- SpeedLimit: `Core/History/RoadLimits.swift:7`
- TTMLParser: `Backend/Lyrics/TTMLParser.swift:4`

### prefetch (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:70`
- Covers: `Backend/Artwork/Covers.swift:67`
- LyricsService: `Backend/Lyrics/LyricsService.swift:91`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:112`

### read (17 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:80`
- DeezerSession: `Backend/Import/WebSessionImport/DeezerSession.swift:33`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:25`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- SoundCloudSession: `Backend/Import/WebSessionImport/SoundCloudSession.swift:57`
- SpotifySession: `Backend/Import/WebSessionImport/SpotifySession.swift:69`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- TidalSession: `Backend/Import/WebSessionImport/TidalSession.swift:38`
- WebSessionImport: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:129`
- Work.Lane: `Backend/Work/Work.swift:56`
- YouTubeMusicSession: `Backend/Import/WebSessionImport/YouTubeMusicSession.swift:187`

### revision (3 types)

- HistoryStore: `Backend/History/HistoryStore.swift:34`
- LyricsService.Availability: `Backend/Lyrics/LyricsService.swift:26`
- NamedSnapshot: `Core/History/HistoryModels.swift:107`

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

### saved (11 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:165`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:21`

### sheet (3 types)

- LyricOutcome: `Backend/Lyrics/LyricLookup.swift:10`
- LyricsService: `Backend/Lyrics/LyricsService.swift:474`
- TagLyrics: `Backend/Lyrics/LyricFileRead.swift:44`

### syncedLyrics (2 types)

- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:83`
- LyricsService: `Backend/Lyrics/LyricsService.swift:53`

### texts (2 types)

- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:22`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:4`

### track (18 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:73`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:349`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlaybackCoordinator.OverlapState: `Backend/Playback/PlaybackCoordinator.swift:69`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:201`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- SearchView.LyricHit: `Views/Search/SearchView+Lyrics.swift:7`
- SongStats: `Core/Stats/PlayStats.swift:62`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:83`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`
