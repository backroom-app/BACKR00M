# Backend-Lyrics

Folder `Backroom/Backend/Lyrics`: 5 files, 13 types, 58 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Store (7), Core-Models (6), Backend-Artwork (3), Backend-Settings (3), Core-Lyrics (3), Backend-Library (2), Backend-Playback (2), Backend-Support (2), Backend-Modules (1), Core-Modules (1), Core-Shared (1), Debug (1), Views-Shared (1).

Its types are used from: Views-Lyrics (6), Backend-Playback (2), App (1), Backend-Artwork (1), Backend-AudioFiles (1), Backend-Clean (1), Backend-Library (1), Backend-Modules (1), Views-MCUIHost (1), Views-NowPlaying (1), Views-Search (1), Vitrine (1).

## Files

- `Backend/Lyrics/LyricFileRead.swift`: LyricFileRead, TagLyrics
- `Backend/Lyrics/LyricLockScreenService.swift`: LyricLockScreenService
- `Backend/Lyrics/LyricLookup.swift`: LyricLookup, LyricOutcome, LyricTurn, LyricsUnreachable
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

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LyricFileRead, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService, LyricsService.Availability, LyricsService.GeniusMeanings, LyricsService.GeniusMeanings.Referent, MediaItem, MediaLibrary, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `let track: MediaItem` (Backend/Lyrics/LyricsService.swift:5)
- `let lines: [String]` (Backend/Lyrics/LyricsService.swift:6)

### LyricLockScreenService (class)

Declared: `Backend/Lyrics/LyricLockScreenService.swift:5`

Used by 2 files: `Backend/Playback/MusicBackend.swift` 9, `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: AnimatedArtworkService, ArtworkDiary, LyricVideoStore, LyricsService, MediaItem, ModSettings, MusicBackend, PlaybackCoordinator

- `static let shared` (Backend/Lyrics/LyricLockScreenService.swift:6)
- `func follow(_ player: PlaybackCoordinator)` (Backend/Lyrics/LyricLockScreenService.swift:20)
- `func startMonitoring(player: PlaybackCoordinator, track: MediaItem)` (Backend/Lyrics/LyricLockScreenService.swift:36)
- `func noteProvider(_ msg: String)` (Backend/Lyrics/LyricLockScreenService.swift:78)
- `func isLyricsIntended(for track: MediaItem) -> Bool` (Backend/Lyrics/LyricLockScreenService.swift:84)
- `func syncedLyrics(for track: MediaItem) -> Lyrics?` (Backend/Lyrics/LyricLockScreenService.swift:100)
- `nonisolated static func activeLineIndex(in lyrics: Lyrics, at time: TimeInterval) -> Int?` (Backend/Lyrics/LyricLockScreenService.swift:124)

### LyricLookup (enum)

Declared: `Backend/Lyrics/LyricLookup.swift:29`

Used by 2 files: `Backend/Lyrics/LyricsService.swift` 3, `Backend/Modules/ModuleRegistry.swift` 1

Uses: LyricOutcome, LyricTurn, LyricsUnreachable, Store, StorePolicy

- `static func policy(nothingKeptFor: TimeInterval = 30 * 60) -> StorePolicy<Lyrics?>` (Backend/Lyrics/LyricLookup.swift:30)
- `static func rows<Source, Row>(from sources: [Source], ask: (Source) async throws -> [Row]) async throws -> [Row]` (Backend/Lyrics/LyricLookup.swift:39)
- `static func synced(_ found: Lyrics?, unreachable: Bool) throws -> Lyrics?` (Backend/Lyrics/LyricLookup.swift:54)
- `static func outcome(_ key: String, in store: Store<String, Lyrics?>, label: String, onUpdate: ((Lyrics?) -> Void)? = nil, fetch: () async throws -> Lyrics?) async -> LyricOutcome` (Backend/Lyrics/LyricLookup.swift:59)

### LyricOutcome (enum)

Declared: `Backend/Lyrics/LyricLookup.swift:5`

Used by 2 files: `Backend/Lyrics/LyricsService.swift` 3, `Views/Lyrics/LyricsPane.swift` 1

Uses: LyricLookup, LyricTurn, LyricsUnreachable, Store, StorePolicy

Cases: found, nothing, unreachable

- `var sheet: Lyrics?` (Backend/Lyrics/LyricLookup.swift:10)

### LyricTurn (class)

Declared: `Backend/Lyrics/LyricLookup.swift:16`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: LyricLookup, LyricOutcome, LyricsUnreachable, Store, StorePolicy

- `func next()` (Backend/Lyrics/LyricLookup.swift:19)
- `func ask<Value>(_ work: () async -> Value) async -> Value?` (Backend/Lyrics/LyricLookup.swift:21)

### LyricsService (enum)

Declared: `Backend/Lyrics/LyricsService.swift:10`

Used by 13 files: `App/BackroomApp.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 3, `Backend/AudioFiles/SilenceTrimmer.swift` 2, `Backend/Clean/CleanPipeline.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Lyrics/LyricFileRead.swift` 2, `Backend/Lyrics/LyricLockScreenService.swift` 3, `Views/Lyrics/AttachLyricsSheet.swift` 4, `Views/Lyrics/LyricsPane.swift` 13, `Views/Lyrics/LyricsPopovers.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 3, `Views/Search/SearchView.swift` 1, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, MediaItem, MediaLibrary, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `static let availability` (Backend/Lyrics/LyricsService.swift:29)
- `static func lyrics(for track: MediaItem, onUpdate: ((Lyrics?) -> Void)? = nil) async -> Lyrics?` (Backend/Lyrics/LyricsService.swift:36)
- `static func outcome(for track: MediaItem, onUpdate: ((Lyrics?) -> Void)? = nil) async -> LyricOutcome` (Backend/Lyrics/LyricsService.swift:40)
- `static func syncedLyrics(for track: MediaItem, first: Lyrics?) async -> Lyrics?` (Backend/Lyrics/LyricsService.swift:53)
- `static func cachedHasLyrics(for track: MediaItem) -> Bool?` (Backend/Lyrics/LyricsService.swift:86)
- `static func prefetch(_ tracks: [MediaItem])` (Backend/Lyrics/LyricsService.swift:91)
- `static func libraryLyricsIndex() async -> [LyricIndexEntry]` (Backend/Lyrics/LyricsService.swift:115)
- `static func candidates(for track: MediaItem) async -> (sheets: [Lyrics], unreachable: Bool)` (Backend/Lyrics/LyricsService.swift:155)
- `static nonisolated func groupCandidates(_ sheets: [Lyrics]) -> [Lyrics]` (Backend/Lyrics/LyricsService.swift:174)
- `static nonisolated func isSameSheet(_ a: Lyrics, _ b: Lyrics) -> Bool` (Backend/Lyrics/LyricsService.swift:194)
- `static nonisolated func lyricSimilarity(_ a: Lyrics, _ b: Lyrics) -> Double` (Backend/Lyrics/LyricsService.swift:198)
- `static func adoptCandidate(_ candidate: Lyrics, for track: MediaItem)` (Backend/Lyrics/LyricsService.swift:222)
- `static func lyricOverride(for track: MediaItem, file: SavedFile<[String: Lyrics]> = overrides, defaults: FileDefaults = .shared) -> Lyrics?` (Backend/Lyrics/LyricsService.swift:230)
- `static func setLyricOverride(_ sheet: Lyrics?, for track: MediaItem)` (Backend/Lyrics/LyricsService.swift:250)
- `static func carryLyrics(fromItemID sourceID: String, toLocalAudio audioURL: URL)` (Backend/Lyrics/LyricsService.swift:289)
- `static func setAsideOldAppCopies() async` (Backend/Lyrics/LyricsService.swift:297)
- `static nonisolated func exportLRC(_ lyrics: Lyrics) -> String` (Backend/Lyrics/LyricsService.swift:326)
- `static nonisolated func parseUserAttachedText(_ raw: String, sourceLabel: String = "Attached") -> Lyrics?` (Backend/Lyrics/LyricsService.swift:340)
- `static func manualSearch(title: String, artist: String, duration: TimeInterval?) async throws -> [Lyrics]` (Backend/Lyrics/LyricsService.swift:361)
- `static nonisolated func timingOffset(for trackID: String) -> TimeInterval` (Backend/Lyrics/LyricsService.swift:380)
- `static func setTimingOffset(_ offset: TimeInterval, for trackID: String)` (Backend/Lyrics/LyricsService.swift:384)
- `static nonisolated func stripVersionTag(_ raw: String) -> String` (Backend/Lyrics/LyricsService.swift:438)
- `static nonisolated func stripEmoji(_ raw: String) -> String` (Backend/Lyrics/LyricsService.swift:447)
- `static nonisolated func sanitizeTrackQuery(_ raw: String) -> String` (Backend/Lyrics/LyricsService.swift:459)
- `static nonisolated func sheet(_ raw: [String: Any]) -> Lyrics?` (Backend/Lyrics/LyricsService.swift:476)
- `static nonisolated func parseLRC(_ text: String) -> Lyrics` (Backend/Lyrics/LyricsService.swift:519)

### LyricsService.Availability (class)

Declared: `Backend/Lyrics/LyricsService.swift:25`

Used by 1 files: `Views/MCUIHost/MCUIFeed.swift` 1

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService.GeniusMeanings, LyricsService.GeniusMeanings.Referent, MediaItem, MediaLibrary, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `private(set) var revision` (Backend/Lyrics/LyricsService.swift:26)

### LyricsService.GeniusMeanings (enum)

Declared: `Backend/Lyrics/LyricsService.swift:524`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService.Availability, MediaItem, MediaLibrary, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `static func annotated(_ lyrics: Lyrics, for track: MediaItem) async -> Lyrics?` (Backend/Lyrics/LyricsService.swift:538)
- `nonisolated static func apply(_ referents: [Referent], to lyrics: Lyrics) -> Lyrics` (Backend/Lyrics/LyricsService.swift:577)

### LyricsService.GeniusMeanings.Referent (struct)

Declared: `Backend/Lyrics/LyricsService.swift:525`

Used by: no other file.

Uses: Activity, DatabaseStore, FileDefaults, LRCParser, LyricFileRead, LyricIndexEntry, LyricLine, LyricLookup, LyricOutcome, LyricSidecar, LyricsService.Availability, MediaItem, MediaLibrary, ModSettings, ModuleRank, ModuleRegistry, SavedFile, SavedFolder, SavedMoveLog, Store, StoreLookup, StorePolicy, TTMLParser, TagLyrics, TouchLog, Work

- `let fragment: String` (Backend/Lyrics/LyricsService.swift:526)
- `let meaning: String` (Backend/Lyrics/LyricsService.swift:527)

### LyricsUnreachable (struct)

Declared: `Backend/Lyrics/LyricLookup.swift:3`

Used by: no other file.

Uses: LyricLookup, LyricOutcome, LyricTurn, Store, StorePolicy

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
- LibraryState: `Backend/State/LibraryState.swift:323`
- LyricsService.GeniusMeanings: `Backend/Lyrics/LyricsService.swift:577`
- MCUIFeed: `Views/MCUIHost/MCUIFeed.swift:143`
- PlayHistoryList: `Core/Library/PlayHistoryList.swift:44`
- SharedGlassController: `Views/NowPlaying/SharedGlassController.swift:309`

### candidates (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:25`
- LyricsService: `Backend/Lyrics/LyricsService.swift:155`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:65`

### follow (15 types)

- AlbumPageCloser: `Views/Album/AlbumPageLink.swift:5`
- AlbumPageDismissAction: `Views/Album/AlbumPageLink.swift:35`
- AlbumPageRetirement: `Views/Album/AlbumPageHost.swift:33`
- BottomStack: `Core/Shared/BottomStack.swift:94`
- CleanRun: `Core/Clean/CleanRun.swift:118`
- DeadLinkRecovery: `Backend/Playback/DeadLinkRecovery.swift:9`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:84`
- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:20`
- MusicVideoScreen: `Views/NowPlaying/NowPlayingView.swift:1616`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:417`
- ScrubSnap: `Core/NowPlaying/ScrubSnap.swift:23`
- SongLoudness: `Backend/Playback/SongLoudness.swift:48`
- Toast: `Views/Shared/Toast.swift:67`
- ToastTopBarHiding.MarkView: `Views/Shared/Toast.swift:247`
- ZoomCoverHost: `Views/Album/ZoomCoverHost.swift:46`

### lines (7 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### lyrics (3 types)

- BackroomItem: `Views/MCUIHost/BackroomAccessories.swift:29`
- BackroomToggles: `Views/MCUIHost/BackroomAccessories.swift:36`
- LyricsService: `Backend/Lyrics/LyricsService.swift:36`

### meaning (3 types)

- LyricLine: `Core/Models/MusicModels.swift:167`
- LyricsService.GeniusMeanings.Referent: `Backend/Lyrics/LyricsService.swift:527`
- MeaningContent: `Views/Lyrics/LyricsPopovers.swift:79`

### next (6 types)

- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:87`
- LyricTurn: `Backend/Lyrics/LyricLookup.swift:19`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:34`
- ScreenSettle: `Core/Support/NamedScreen.swift:152`
- SocialRecapStep: `Views/Social/SocialRecapReveal.swift:12`
- TourController: `Views/Onboarding/Tour.swift:116`

### outcome (4 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:14`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:5`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:59`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`

### parse (5 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:76`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:188`, `Backend/Search/AppleSearchRanking.swift:192`
- FLACTags: `Core/AudioFiles/FLACTags.swift:58`
- LRCParser: `Core/Lyrics/LRCParser.swift:4`
- TTMLParser: `Backend/Lyrics/TTMLParser.swift:4`

### prefetch (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:72`
- Covers: `Backend/Artwork/Covers.swift:43`
- LyricsService: `Backend/Lyrics/LyricsService.swift:91`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:112`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:48`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/Store/SavedFolder.swift:45`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Support/Work.swift:53`

### revision (3 types)

- HistoryStore: `Backend/History/HistoryStore.swift:34`
- LyricsService.Availability: `Backend/Lyrics/LyricsService.swift:26`
- NamedSnapshot: `Core/History/HistoryModels.swift:107`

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

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/AlbumDownloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### sheet (3 types)

- LyricOutcome: `Backend/Lyrics/LyricLookup.swift:10`
- LyricsService: `Backend/Lyrics/LyricsService.swift:476`
- TagLyrics: `Backend/Lyrics/LyricFileRead.swift:44`

### syncedLyrics (2 types)

- LyricLockScreenService: `Backend/Lyrics/LyricLockScreenService.swift:100`
- LyricsService: `Backend/Lyrics/LyricsService.swift:53`

### texts (2 types)

- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:22`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:4`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:370`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:192`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`
