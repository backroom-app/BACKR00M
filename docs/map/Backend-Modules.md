# Backend-Modules

Folder `Backroom/Backend/Modules`: 7 files, 17 types, 128 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Modules (19), Backend-Playback (3), Backend-Settings (3), Backend-Work (3), Core-Search (3), Core-Shared (3), Core-Support (3), Backend-History (2), Backend-Store (2), Core-Models (2), Backend-Artwork (1), Backend-Lyrics (1), Backend-SavedData (1), Backend-Support (1), Core-History (1), Core-Playback (1).

Its types are used from: Backend-Search (10), Views-Settings (9), Backend-Artwork (4), Backend-Playback (4), Backend-Import (3), Views-Search (3), Backend-Library (2), App (1), Backend-Lyrics (1), Views-Trackers (1).

## Files

- `Backend/Modules/JSValueReading.swift`: JSValue (extension)
- `Backend/Modules/ModuleEngine.swift`: ModuleEngine, ModuleEngine.Prepared, ModuleError, ModuleRedirects
- `Backend/Modules/ModuleHostScripts.swift`: ModuleEngine (extension), ModuleFetchReply
- `Backend/Modules/ModuleModels.swift`: ModuleInfo, ModuleSetting, ModuleSetting.Option, ModuleStreamResult, ModuleTrack
- `Backend/Modules/ModuleRegistry.swift`: ModuleRegistry, ModuleRegistry.CatalogEntry, ModuleRegistry.FailedModule, ModuleRegistry.PendingModule
- `Backend/Modules/ModuleRoles.swift`: ModuleRole, ModuleRoles
- `Backend/Modules/ModuleSearchFanout.swift`: ModuleRegistry (extension), ModuleSearchSection

## Types

### ModuleEngine (class)

Declared: `Backend/Modules/ModuleEngine.swift:8`; extended: `Backend/Modules/ModuleHostScripts.swift:19`

Used by 3 files: `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 8, `Views/Settings/ModulesView.swift` 2

Uses: FileDefaults, KeychainStore, ListenerFacingError, Locked, ModuleError, ModuleFetchReply, ModuleHash, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModuleOrigin, ModulePins, ModuleRedirects, ModuleReview, ModuleSetting, ModuleSetting.Option, ModuleStreamResult, ModuleTrack, NetworkActivity, NetworkLedger, RecordingPick.Result, SongLength, TagText, Work

- `static let shared` (Backend/Modules/ModuleEngine.swift:9)
- `nonisolated static func rows(_ value: Any?) -> [[String: Any]]` (Backend/Modules/ModuleEngine.swift:51)
- `nonisolated static func webURL(_ text: String) -> URL?` (Backend/Modules/ModuleEngine.swift:55)
- `nonisolated static var moduleFetchConfiguration: URLSessionConfiguration` (Backend/Modules/ModuleEngine.swift:61)
- `func activate(_ module: Prepared) -> ModuleInfo` (Backend/Modules/ModuleEngine.swift:346)
- `func discard(_ module: Prepared)` (Backend/Modules/ModuleEngine.swift:369)
- `func prepare(script rawScript: String, sourceURL: URL) throws -> Prepared` (Backend/Modules/ModuleEngine.swift:373)
- `func remove(moduleID: String)` (Backend/Modules/ModuleEngine.swift:489)
- `func isInstalled(_ moduleID: String) -> Bool` (Backend/Modules/ModuleEngine.swift:513)
- `func reachableHosts(_ moduleID: String) -> [String]` (Backend/Modules/ModuleEngine.swift:517)
- `func handBackHosts(_ moduleID: String) -> [String]` (Backend/Modules/ModuleEngine.swift:521)
- `static func unwrapModuleScript(_ script: String) -> String` (Backend/Modules/ModuleEngine.swift:525)
- `func searchTracks(moduleID: String, query: String, limit: Int = 25) async throws -> [ModuleTrack]` (Backend/Modules/ModuleEngine.swift:602)
- `func streamURL(moduleID: String, trackID: String) async throws -> ModuleStreamResult` (Backend/Modules/ModuleEngine.swift:608)
- `func downloadURL(moduleID: String, trackID: String) async throws -> URL?` (Backend/Modules/ModuleEngine.swift:629)
- `func callAny(moduleID: String, method name: String, args: [Any]) async throws -> Any?` (Backend/Modules/ModuleEngine.swift:643)
- `static func settingValue(_ module: ModuleInfo, key: String) -> String?` (Backend/Modules/ModuleEngine.swift:666)
- `static func setSettingValue(_ value: String?, module: ModuleInfo, key: String)` (Backend/Modules/ModuleEngine.swift:670)
- `static func moveSettings(moduleID: String, from old: URL, to new: URL)` (Backend/Modules/ModuleEngine.swift:683)
- `static func adoptLegacySettings(_ installed: [ModuleInfo])` (Backend/Modules/ModuleEngine.swift:700)
- `func text(moduleID: String, key: String) -> String?` (Backend/Modules/ModuleEngine.swift:731)
- `static func quality(in namespace: String?, declared: [ModuleSetting]) -> String` (Backend/Modules/ModuleEngine.swift:743)
- `static func settings(from value: JSValue?) -> [ModuleSetting]` (Backend/Modules/ModuleEngine.swift:794)
- `static let webPolyfills` (Backend/Modules/ModuleHostScripts.swift:20)

### ModuleEngine.Prepared (struct)

Declared: `Backend/Modules/ModuleEngine.swift:339`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 1

Uses: FileDefaults, KeychainStore, ListenerFacingError, Locked, ModuleError, ModuleFetchReply, ModuleHash, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModuleOrigin, ModulePins, ModuleRedirects, ModuleReview, ModuleSetting, ModuleSetting.Option, ModuleStreamResult, ModuleTrack, NetworkActivity, NetworkLedger, RecordingPick.Result, SongLength, TagText, Work

- `let info: ModuleInfo` (Backend/Modules/ModuleEngine.swift:340)

### ModuleError (enum)

Declared: `Backend/Modules/ModuleEngine.swift:825`

Used by 2 files: `Backend/Import/LibraryImporter.swift` 1, `Backend/Modules/ModuleRegistry.swift` 13

Uses: FileDefaults, KeychainStore, ListenerFacingError, Locked, ModuleEngine, ModuleEngine.Prepared, ModuleFetchReply, ModuleHash, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModuleOrigin, ModulePins, ModuleRedirects, ModuleReview, ModuleSetting, ModuleSetting.Option, ModuleStreamResult, ModuleTrack, NetworkActivity, NetworkLedger, RecordingPick.Result, SongLength, TagText, Work

Cases: notInstalled, loadFailed, scriptBroken, callFailed, threw, methodMissing, noStream

- `var errorDescription: String?` (Backend/Modules/ModuleEngine.swift:834)
- `var detail: String?` (Backend/Modules/ModuleEngine.swift:846)

### ModuleFetchReply (struct)

Declared: `Backend/Modules/ModuleHostScripts.swift:3`

Used by 1 files: `Backend/Modules/ModuleEngine.swift` 2

Uses: ModuleEngine

- `let meta: String` (Backend/Modules/ModuleHostScripts.swift:4)
- `let body: String` (Backend/Modules/ModuleHostScripts.swift:5)
- `let bytes: Int` (Backend/Modules/ModuleHostScripts.swift:6)
- `init(status: Int, data: Data, url: String, headers: [String: String], statusText: String)` (Backend/Modules/ModuleHostScripts.swift:8)

### ModuleInfo (struct)

Declared: `Backend/Modules/ModuleModels.swift:33`; extended: `Views/Settings/ModulesView.swift:253`

Used by 7 files: `Backend/Artwork/AnimatedArtworkService.swift` 3, `Backend/Import/LibraryImporter.swift` 1, `Backend/Modules/ModuleEngine.swift` 7, `Backend/Modules/ModuleRegistry.swift` 14, `Backend/Modules/ModuleRoles.swift` 8, `Backend/Modules/ModuleSearchFanout.swift` 1, `Backend/Search/PlaybackResolver.swift` 4

Uses: Design, Design.List, Design.Space, DestructiveButton, ErrorNotice, GlassField, GlassFieldBox, ListActionSection, ModSettings, ModuleEngine, ModuleHosts, ModuleRegistry, ModuleRegistry.CatalogEntry, ModuleRegistry.PendingModule, ModuleReviewSheet, ModuleRole, ModuleRoles, ModuleSetting, ModuleSetting.Option, ModuleStreamResult, ModuleTrack, ModulesScreen, ModulesView, SearchService.Section, TopBarButton, TrailingSwipeMarker.View

- `var id: String` (Backend/Modules/ModuleModels.swift:34)
- `let moduleID: String` (Backend/Modules/ModuleModels.swift:35)
- `let name: String` (Backend/Modules/ModuleModels.swift:36)
- `let version: String` (Backend/Modules/ModuleModels.swift:37)
- `let author: String?` (Backend/Modules/ModuleModels.swift:38)
- `let description: String?` (Backend/Modules/ModuleModels.swift:39)
- `let capabilities: [String]` (Backend/Modules/ModuleModels.swift:40)
- `let sourceURL: URL` (Backend/Modules/ModuleModels.swift:41)
- `let settings: [ModuleSetting]` (Backend/Modules/ModuleModels.swift:42)
- `var hosts: [String]` (Backend/Modules/ModuleModels.swift:43)
- `func hasCapability(_ capability: String) -> Bool` (Backend/Modules/ModuleModels.swift:45)
- `var roles: [ModuleRole]` (Views/Settings/ModulesView.swift:255)

### ModuleRedirects (class)

Declared: `Backend/Modules/ModuleEngine.swift:814`

Used by: no other file.

Uses: FileDefaults, KeychainStore, ListenerFacingError, Locked, ModuleEngine, ModuleEngine.Prepared, ModuleError, ModuleFetchReply, ModuleHash, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModuleOrigin, ModulePins, ModuleReview, ModuleSetting, ModuleSetting.Option, ModuleStreamResult, ModuleTrack, NetworkActivity, NetworkLedger, RecordingPick.Result, SongLength, TagText, Work

- `let hosts` (Backend/Modules/ModuleEngine.swift:815)
- `func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest) async -> URLRequest?` (Backend/Modules/ModuleEngine.swift:817)

### ModuleRegistry (class)

Declared: `Backend/Modules/ModuleRegistry.swift:7`; extended: `Backend/Modules/ModuleSearchFanout.swift:11`

Used by 22 files: `App/BackroomApp.swift` 1, `Backend/Artwork/AnimatedArtworkService.swift` 3, `Backend/Import/LibraryImporter.swift` 2, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/MusicBackend.swift` 2, `Backend/Playback/PlaybackCoordinator+Engine.swift` 2, `Backend/Playback/PlaybackCoordinator+StreamURL.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 3, `Backend/Search/CatalogProviders.swift` 2, `Backend/Search/DescriptionLookup.swift` 4, `Backend/Search/PlaybackResolver.swift` 1, `Backend/Search/SearchProvider.swift` 1, `Backend/Search/SearchService.swift` 3, `Views/Search/SearchView.swift` 1, `Views/Settings/ModuleReviewSheet.swift` 1, `Views/Settings/ModuleServersAsk.swift` 1, `Views/Settings/ModulesView.swift` 10, `Views/Trackers/HomeExploreView.swift` 2

Uses: Covers, DefaultModules, DefaultModules.Record, DescriptionSource, FileDefaults, Hashing, LyricLookup, MediaItem, ModuleEngine, ModuleEngine.Prepared, ModuleError, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModulePins, ModuleRank, ModuleReview, ModuleReview.Previous, ModuleRole, ModuleRoles, ModuleSearchSection, ModuleStreamLinks, ModuleTrack, NetworkActivity, PlaybackCoordinator, PlaybackCoordinator.PlaybackError, SafeLog, SavedFile, Store, StorePolicy, StreamAssetLoader, WikipediaText, Work

- `static let shared` (Backend/Modules/ModuleRegistry.swift:8)
- `private(set) var installed: [ModuleInfo]` (Backend/Modules/ModuleRegistry.swift:10)
- `var isBusy: Bool` (Backend/Modules/ModuleRegistry.swift:12)
- `private(set) var failedToLoad: [FailedModule]` (Backend/Modules/ModuleRegistry.swift:13)
- `private(set) var asking: PendingModule?` (Backend/Modules/ModuleRegistry.swift:15)
- `func answer(_ module: PendingModule, allowed: Bool)` (Backend/Modules/ModuleRegistry.swift:19)
- `static let catalog: [CatalogEntry]` (Backend/Modules/ModuleRegistry.swift:75)
- `static let catalog: [CatalogEntry]` (Backend/Modules/ModuleRegistry.swift:86)
- `func warmUp()` (Backend/Modules/ModuleRegistry.swift:91)
- `func installModule(from given: URL, automatic: Bool = false) async throws -> ModuleInfo` (Backend/Modules/ModuleRegistry.swift:174)
- `static let scriptSession: URLSession` (Backend/Modules/ModuleRegistry.swift:192)
- `func review(from given: URL) async throws -> PendingModule` (Backend/Modules/ModuleRegistry.swift:201)
- `func cancel(_ pending: PendingModule)` (Backend/Modules/ModuleRegistry.swift:234)
- `func install(_ pending: PendingModule) throws -> ModuleInfo` (Backend/Modules/ModuleRegistry.swift:238)
- `func uninstall(moduleID: String)` (Backend/Modules/ModuleRegistry.swift:280)
- `func addModule(urlString: String, automatic: Bool = false) async throws -> ModuleInfo` (Backend/Modules/ModuleRegistry.swift:298)
- `func reviewModule(urlString: String) async throws -> PendingModule` (Backend/Modules/ModuleRegistry.swift:305)
- `func lyricsSheets(_ query: [String: Any]) async throws -> [[String: Any]]` (Backend/Modules/ModuleRegistry.swift:314)
- `func rolesChanged()` (Backend/Modules/ModuleRegistry.swift:354)
- `func webPage(_ path: String) async -> String?` (Backend/Modules/ModuleRegistry.swift:391)
- `func ampGet(_ pathAndQuery: String) async -> Data?` (Backend/Modules/ModuleRegistry.swift:395)
- `func artistBio(_ name: String) async -> String?` (Backend/Modules/ModuleRegistry.swift:403)
- `var describes: Bool` (Backend/Modules/ModuleRegistry.swift:407)
- `func description(_ query: [String: Any]) async throws -> WikipediaText?` (Backend/Modules/ModuleRegistry.swift:409)
- `func meanings(_ query: [String: Any]) async -> [[String: Any]]` (Backend/Modules/ModuleRegistry.swift:425)
- `var searchSources: [ModuleInfo]` (Backend/Modules/ModuleRegistry.swift:432)
- `var playbackSource: ModuleInfo?` (Backend/Modules/ModuleRegistry.swift:436)
- `func isPlaybackSource(moduleID: String) -> Bool` (Backend/Modules/ModuleRegistry.swift:438)
- `func tracks(query: String, module: ModuleInfo, limit: Int = 25) async throws -> [ModuleTrack]` (Backend/Modules/ModuleRegistry.swift:442)
- `func search(query: String, module: ModuleInfo, limit: Int = 25) async throws -> [MediaItem]` (Backend/Modules/ModuleRegistry.swift:446)
- `func resolvePlaybackURL(for item: MediaItem) async throws -> URL` (Backend/Modules/ModuleRegistry.swift:463)
- `func freshStreamURL(replacing dead: URL) async throws -> URL?` (Backend/Modules/ModuleRegistry.swift:470)
- `func streamLinkFailed(_ url: URL)` (Backend/Modules/ModuleRegistry.swift:544)
- `func clearStreamCache()` (Backend/Modules/ModuleRegistry.swift:548)
- `func searchSections(query trimmed: String, sources: [ModuleInfo], limit: Duration = .seconds(12)) async -> (sections: [ModuleSearchSection], answered: Bool)?` (Backend/Modules/ModuleSearchFanout.swift:12)

### ModuleRegistry.CatalogEntry (struct)

Declared: `Backend/Modules/ModuleRegistry.swift:65`

Used by 1 files: `Views/Settings/ModulesView.swift` 2

Uses: Covers, DefaultModules, DefaultModules.Record, DescriptionSource, FileDefaults, Hashing, LyricLookup, MediaItem, ModuleEngine, ModuleEngine.Prepared, ModuleError, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModulePins, ModuleRank, ModuleRegistry.FailedModule, ModuleRegistry.PendingModule, ModuleReview, ModuleReview.Previous, ModuleRole, ModuleRoles, ModuleStreamLinks, ModuleTrack, NetworkActivity, PlaybackCoordinator, PlaybackCoordinator.PlaybackError, SafeLog, SavedFile, Store, StorePolicy, StreamAssetLoader, WikipediaText

- `var id: String` (Backend/Modules/ModuleRegistry.swift:66)
- `let name: String` (Backend/Modules/ModuleRegistry.swift:67)
- `let kind: String` (Backend/Modules/ModuleRegistry.swift:68)
- `let roles: [ModuleRole]` (Backend/Modules/ModuleRegistry.swift:69)
- `let description: String` (Backend/Modules/ModuleRegistry.swift:70)
- `let url: URL` (Backend/Modules/ModuleRegistry.swift:71)

### ModuleRegistry.FailedModule (struct)

Declared: `Backend/Modules/ModuleRegistry.swift:33`

Used by: no other file.

Uses: Covers, DefaultModules, DefaultModules.Record, DescriptionSource, FileDefaults, Hashing, LyricLookup, MediaItem, ModuleEngine, ModuleEngine.Prepared, ModuleError, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModulePins, ModuleRank, ModuleRegistry.CatalogEntry, ModuleRegistry.PendingModule, ModuleReview, ModuleReview.Previous, ModuleRole, ModuleRoles, ModuleStreamLinks, ModuleTrack, NetworkActivity, PlaybackCoordinator, PlaybackCoordinator.PlaybackError, SafeLog, SavedFile, Store, StorePolicy, StreamAssetLoader, WikipediaText

- `var id: String` (Backend/Modules/ModuleRegistry.swift:34)
- `let moduleID: String` (Backend/Modules/ModuleRegistry.swift:35)
- `let url: String` (Backend/Modules/ModuleRegistry.swift:36)
- `let reason: String` (Backend/Modules/ModuleRegistry.swift:37)

### ModuleRegistry.PendingModule (struct)

Declared: `Backend/Modules/ModuleRegistry.swift:54`

Used by 2 files: `Views/Settings/ModuleReviewSheet.swift` 1, `Views/Settings/ModulesView.swift` 4

Uses: Covers, DefaultModules, DefaultModules.Record, DescriptionSource, FileDefaults, Hashing, LyricLookup, MediaItem, ModuleEngine, ModuleEngine.Prepared, ModuleError, ModuleHostConsent, ModuleHosts, ModuleInfo, ModuleLoadMark, ModuleMoves, ModulePins, ModuleRank, ModuleRegistry.CatalogEntry, ModuleRegistry.FailedModule, ModuleReview, ModuleReview.Previous, ModuleRole, ModuleRoles, ModuleStreamLinks, ModuleTrack, NetworkActivity, PlaybackCoordinator, PlaybackCoordinator.PlaybackError, SafeLog, SavedFile, Store, StorePolicy, StreamAssetLoader, WikipediaText

- `let id` (Backend/Modules/ModuleRegistry.swift:55)
- `let url: URL` (Backend/Modules/ModuleRegistry.swift:56)
- `let script: String` (Backend/Modules/ModuleRegistry.swift:57)
- `let prepared: ModuleEngine.Prepared` (Backend/Modules/ModuleRegistry.swift:58)
- `let review: ModuleReview` (Backend/Modules/ModuleRegistry.swift:59)
- `var info: ModuleInfo` (Backend/Modules/ModuleRegistry.swift:60)

### ModuleRole (enum)

Declared: `Backend/Modules/ModuleRoles.swift:3`; extended: `Views/Settings/ModulesView.swift:242`

Used by 1 files: `Backend/Modules/ModuleRegistry.swift` 1

Uses: Design, Design.List, Design.Space, DestructiveButton, ErrorNotice, FileDefaults, GlassField, GlassFieldBox, ListActionSection, ModSettings, ModuleEngine, ModuleHosts, ModuleInfo, ModuleRank, ModuleRegistry, ModuleRegistry.CatalogEntry, ModuleRegistry.PendingModule, ModuleReviewSheet, ModuleRoles, ModuleSetting, ModulesScreen, ModulesView, SearchService.Section, TopBarButton, TrailingSwipeMarker.View

Cases: catalog, streaming, lyrics, trackers

- `var id: String` (Backend/Modules/ModuleRoles.swift:5)
- `var icon: String` (Backend/Modules/ModuleRoles.swift:7)
- `var capabilities: Set<String>` (Backend/Modules/ModuleRoles.swift:16)

### ModuleRoles (enum)

Declared: `Backend/Modules/ModuleRoles.swift:26`

Used by 4 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Modules/ModuleRegistry.swift` 5, `Views/Settings/ModulesView.swift` 4

Uses: FileDefaults, ModuleInfo, ModuleRank, ModuleRole

- `static func isOn(_ moduleID: String, _ role: ModuleRole) -> Bool` (Backend/Modules/ModuleRoles.swift:35)
- `static func setOn(_ on: Bool, moduleID: String, role: ModuleRole)` (Backend/Modules/ModuleRoles.swift:39)
- `static func eligible(_ role: ModuleRole, in installed: [ModuleInfo]) -> [ModuleInfo]` (Backend/Modules/ModuleRoles.swift:48)
- `static func listed(in installed: [ModuleInfo]) -> [ModuleInfo]` (Backend/Modules/ModuleRoles.swift:54)
- `static func move(from offsets: [Int], to destination: Int, in installed: [ModuleInfo])` (Backend/Modules/ModuleRoles.swift:58)
- `static func active(_ role: ModuleRole, in installed: [ModuleInfo]) -> [ModuleInfo]` (Backend/Modules/ModuleRoles.swift:69)
- `static func forget(_ moduleID: String)` (Backend/Modules/ModuleRoles.swift:73)

### ModuleSearchSection (struct)

Declared: `Backend/Modules/ModuleSearchFanout.swift:4`

Used by 2 files: `Views/Search/SearchView+Playback.swift` 1, `Views/Search/SearchView.swift` 2

Uses: MediaItem, ModuleInfo, ModuleRegistry, SafeLog, Work

- `var id: String` (Backend/Modules/ModuleSearchFanout.swift:5)
- `let moduleID: String` (Backend/Modules/ModuleSearchFanout.swift:6)
- `let name: String` (Backend/Modules/ModuleSearchFanout.swift:7)
- `let hits: [MediaItem]` (Backend/Modules/ModuleSearchFanout.swift:8)

### ModuleSetting (struct)

Declared: `Backend/Modules/ModuleModels.swift:19`

Used by 2 files: `Backend/Modules/ModuleEngine.swift` 6, `Views/Settings/ModulesView.swift` 1

Uses: ModuleInfo, ModuleStreamResult, ModuleTrack

- `let key: String` (Backend/Modules/ModuleModels.swift:25)
- `let label: String` (Backend/Modules/ModuleModels.swift:26)
- `let type: String` (Backend/Modules/ModuleModels.swift:27)
- `let description: String?` (Backend/Modules/ModuleModels.swift:28)
- `let options: [Option]` (Backend/Modules/ModuleModels.swift:29)
- `let defaultValue: String?` (Backend/Modules/ModuleModels.swift:30)

### ModuleSetting.Option (struct)

Declared: `Backend/Modules/ModuleModels.swift:20`

Used by 1 files: `Backend/Modules/ModuleEngine.swift` 2

Uses: ModuleInfo, ModuleStreamResult, ModuleTrack

- `let label: String` (Backend/Modules/ModuleModels.swift:21)
- `let value: String` (Backend/Modules/ModuleModels.swift:22)

### ModuleStreamResult (struct)

Declared: `Backend/Modules/ModuleModels.swift:13`

Used by 1 files: `Backend/Modules/ModuleEngine.swift` 2

Uses: ModuleInfo, ModuleSetting, ModuleSetting.Option, ModuleTrack

- `let streamURL: URL` (Backend/Modules/ModuleModels.swift:14)
- `let declaredQuality: String?` (Backend/Modules/ModuleModels.swift:15)
- `let bitrate: Int?` (Backend/Modules/ModuleModels.swift:16)

### ModuleTrack (struct)

Declared: `Backend/Modules/ModuleModels.swift:3`

Used by 3 files: `Backend/Modules/ModuleEngine.swift` 3, `Backend/Modules/ModuleRegistry.swift` 2, `Backend/Search/PlaybackResolver.swift` 4

Uses: ModuleInfo, ModuleSetting, ModuleSetting.Option, ModuleStreamResult

- `let id: String` (Backend/Modules/ModuleModels.swift:4)
- `let title: String` (Backend/Modules/ModuleModels.swift:5)
- `let artistName: String` (Backend/Modules/ModuleModels.swift:6)
- `let albumTitle: String?` (Backend/Modules/ModuleModels.swift:7)
- `let albumArtistName: String?` (Backend/Modules/ModuleModels.swift:8)
- `let duration: TimeInterval?` (Backend/Modules/ModuleModels.swift:9)
- `let artworkURL: URL?` (Backend/Modules/ModuleModels.swift:10)

## Extensions here of types from elsewhere

### JSValue (a system type)

Extended in: `Backend/Modules/JSValueReading.swift:3`

- `func property(_ key: String) -> JSValue?` (Backend/Modules/JSValueReading.swift:4)
- `func text(_ key: String) -> String?` (Backend/Modules/JSValueReading.swift:9)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### active (3 types)

- AlbumOpenClock: `Views/Album/AlbumZoomPush.swift:11`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:69`
- SessionTracker: `Core/History/ListeningSession.swift:105`

### albumArtistName (5 types)

- ArtistSongIndex.Song: `Backend/State/LibraryArtistIndex.swift:7`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:26`
- FileTags: `Core/Library/FileTags.swift:7`
- MediaItem: `Core/Models/MusicModels.swift:27`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:8`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### answer (4 types)

- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:130`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:14`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:19`
- Store: `Backend/Store/Cache.swift:123`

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

### author (2 types)

- ArtistPhotoRules.CommonsImage: `Core/Search/ArtistPhotoRules.swift:74`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:38`

### bitrate (3 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:7`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:12`
- ModuleStreamResult: `Backend/Modules/ModuleModels.swift:16`

### bytes (9 types)

- BackdropBlurMask: `Views/NowPlaying/BackdropBlurMask.swift:40`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:8`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:10`
- ModuleFetchReply: `Backend/Modules/ModuleHostScripts.swift:6`
- NetworkHost: `Core/History/NetworkLedger.swift:16`
- NetworkVisit: `Core/History/NetworkLedger.swift:7`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:110`
- ScreenPictureBook.Limits: `Debug/ScreenPictureBook.swift:15`
- ScreenPictureBook.Picture: `Debug/ScreenPictureBook.swift:20`

### cancel (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:49`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LibraryImporter: `Backend/Import/LibraryImporter.swift:77`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:468`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:234`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:640`

### capabilities (2 types)

- ModuleInfo: `Backend/Modules/ModuleModels.swift:40`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:16`

### catalog (3 types)

- MediaItem: `Backend/Search/SearchProvider.swift:258`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:75`, `Backend/Modules/ModuleRegistry.swift:86`
- SearchView: `Views/Search/SearchView.swift:52`

### defaultValue (2 types)

- MarqueeWidthKey: `Views/NowPlaying/MarqueeText.swift:109`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:30`

### detail (14 types)

- ActivityItem: `Core/Support/ActivityItem.swift:34`
- ActivityRow: `Backend/Support/WorkActivity.swift:158`
- ActivityScan: `Backend/Support/WorkActivity.swift:13`
- AlbumQuality.Row: `Backend/Albums/AlbumQuality.swift:7`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:9`
- HistorySongLine: `Views/History/HistorySongSection.swift:5`
- HistorySongRow: `Views/History/HistoryPieces.swift:6`
- ModuleError: `Backend/Modules/ModuleEngine.swift:846`
- OperationText: `Core/History/OperationText.swift:91`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:10`
- SocialSign: `Views/Social/SocialSample.swift:89`
- SongCommentMatchPicker: `Views/NowPlaying/SongCommentsViews.swift:231`
- StatsRow: `Views/Shared/StatsLook.swift:66`
- WeeklyRecapData.Sign: `Core/Stats/WeeklyRecapData.swift:26`

### duration (13 types)

- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:31`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:145`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:275`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:8`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### errorDescription (13 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:43`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:834`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- RoadPackFailure: `Core/History/RoadPack.swift:6`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:13`
- StallError: `Core/Playback/StallWatch.swift:41`

### failedToLoad (2 types)

- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:13`
- WebSignIn: `Core/Import/WebSignIn.swift:39`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:293`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:179`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### hits (5 types)

- CacheRow: `Backend/Support/WorkActivity.swift:167`
- LibrarySearch: `Backend/Library/LocalSearchIndex.swift:89`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:43`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:8`
- SearchService.Section: `Backend/Search/SearchService.swift:14`

### hosts (3 types)

- ModuleInfo: `Backend/Modules/ModuleModels.swift:43`
- ModuleRedirects: `Backend/Modules/ModuleEngine.swift:815`
- ModuleReview.Previous: `Core/Modules/ModuleReview.swift:6`

### icon (20 types)

- ActionPill: `Views/Album/AlbumActionRow.swift:155`
- AlbumMenuAction: `Views/Album/AlbumDetailPieces.swift:153`
- BackroomShareTile: `Views/Social/SongShareSheet.swift:194`
- ChangeCover: `Views/History/LibraryChangesView.swift:401`
- CircleActionButton: `Views/Album/AlbumActionRow.swift:136`
- FilterPill: `Views/History/SessionsHeader.swift:56`
- FriendSymbol: `Views/Social/SocialProfile.swift:6`
- HistorySongAction: `Views/History/HistorySongSection.swift:25`
- HistorySongMark: `Views/History/HistorySongSection.swift:9`
- LibraryChangesView: `Views/History/LibraryChangesView.swift:209`
- ModuleRole: `Backend/Modules/ModuleRoles.swift:7`
- PagerArrow: `Views/Shared/PagerArrow.swift:4`
- SocialIcon: `Views/Social/SocialProfile.swift:25`
- SocialIconButton: `Views/Social/SocialProfile.swift:38`
- SongSwipeAdd: `Views/Shared/ToolbarChrome.swift:56`
- StatsRow: `Views/Shared/StatsLook.swift:64`
- StorageCategory: `Backend/Support/StorageBreakdown.swift:12`
- Toast.Item: `Views/Shared/Toast.swift:20`
- UIImage: `Views/Shared/HandIcons.swift:93`, `Views/Shared/HandIcons.swift:98`
- VersionRow: `Views/History/PlaylistHistoryView.swift:138`

### info (4 types)

- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:21`
- ModuleEngine.Prepared: `Backend/Modules/ModuleEngine.swift:340`
- ModuleRegistry.PendingModule: `Backend/Modules/ModuleRegistry.swift:60`
- SocialProfileHeader: `Views/Social/SocialProfile.swift:60`

### install (8 types)

- DefaultModules: `Core/Modules/DefaultModules.swift:37`
- DefaultModules.Plan: `Core/Modules/DefaultModules.swift:10`
- HangStack: `App/BackroomApp.swift:405`
- MCUIMiniSwipe: `Views/MCUIHost/MCUIMount.swift:126`
- MiniBarLoading: `Views/NowPlaying/PopupBar.swift:68`
- MiniBarMenu: `Views/NowPlaying/PlaybackMenuContent.swift:270`
- MiniBarSlide: `Views/NowPlaying/PopupBar.swift:86`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:238`

### isBusy (3 types)

- CleanBook: `Core/Clean/CleanRun.swift:40`
- CleanJobs: `Backend/Clean/CleanJobs.swift:19`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:12`

### isOn (5 types)

- ModuleRoles: `Backend/Modules/ModuleRoles.swift:35`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:778`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

### kind (24 types)

- ActivityItem.Key: `Core/Support/ActivityItem.swift:28`
- AppDataRegistry.Change: `Backend/SavedData/AppDataRegistry.swift:24`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:83`
- ArtistPhotoFind: `Core/Search/ArtistPhotoRules.swift:12`
- ChatLine: `Core/Models/ChatThreads.swift:28`
- CommentNotice: `Core/Comments/CommentNotice.swift:11`
- DownloadJobSnapshot.Failure: `Core/Downloads/DownloadJobSnapshot.swift:19`
- InboxEvent: `Core/Models/InboxGroups.swift:9`
- InboxGroup: `Core/Models/InboxGroups.swift:16`
- InboxNotice: `Core/Models/InboxNotices.swift:40`
- InboxNoticeRow: `Core/Models/InboxNotices.swift:18`
- LibraryEditOffer: `Backend/State/LibraryFiles.swift:5`
- LibraryEditUndo: `Core/History/LibraryEditUndo.swift:20`
- LibraryOperation: `Core/History/HistoryModels.swift:93`
- LibraryPin: `Core/Library/LibraryPinList.swift:16`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:68`
- PlayedSource: `Core/Playback/PlayedSource.swift:13`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:5`
- PlaylistHistoryModel.VersionLine: `Core/History/PlaylistHistoryModel.swift:8`
- SearchSwipeModel: `Core/Search/SearchSwipeModel.swift:10`
- SessionOrigin: `Core/History/ListeningSession.swift:6`
- StatsGraphView: `Views/Stats/StatsGraph.swift:9`
- TrackJumpPage: `Views/NowPlaying/TrackDestination.swift:85`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:74`

### listed (3 types)

- ModuleHosts: `Core/Modules/ModuleHosts.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:54`
- RegistryPrune: `Core/Artwork/RegistryPrune.swift:9`

### moduleID (4 types)

- ModuleInfo: `Backend/Modules/ModuleModels.swift:35`
- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:35`
- ModuleSearchSection: `Backend/Modules/ModuleSearchFanout.swift:6`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:146`

### move (7 types)

- AlbumOrder.Slots: `Core/Library/AlbumOrder.swift:232`
- ArtToy: `Core/Album/ArtToy.swift:42`
- ArtistSectionStore: `Views/Artist/ArtistShelves.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:58`
- PlaylistBook: `Core/Library/PlaylistBook.swift:62`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:84`
- SocialChartSong: `Views/Social/SocialSample.swift:166`

### options (3 types)

- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:407`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:261`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:29`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:15`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:373`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:104`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### quality (4 types)

- Album: `Backend/Models/Models.swift:94`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:9`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:743`
- QualityPopover: `Views/Album/AlbumDetailPieces.swift:169`

### reason (5 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- ModuleRegistry.FailedModule: `Backend/Modules/ModuleRegistry.swift:37`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- SocialReport: `Core/Models/SocialReport.swift:20`
- SocialReportCall: `Core/Models/SocialReport.swift:40`

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:489`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- Shelf: `Backend/Store/Cache.swift:360`
- StoreDisk: `Backend/Store/StoreDisk.swift:56`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### review (2 types)

- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:201`
- ModuleRegistry.PendingModule: `Backend/Modules/ModuleRegistry.swift:59`

### roles (2 types)

- ModuleInfo: `Views/Settings/ModulesView.swift:255`
- ModuleRegistry.CatalogEntry: `Backend/Modules/ModuleRegistry.swift:69`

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
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:51`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:7`
- SchoolSearch: `Core/Models/SchoolSearch.swift:23`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:67`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### search (10 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:53`
- LibraryFiles: `Backend/State/LibraryFiles.swift:31`
- LibraryState: `Backend/State/LibraryState.swift:890`
- LocalSearchIndex: `Backend/Library/LocalSearchIndex.swift:35`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:446`
- MusicBackend: `Backend/Playback/MusicBackend.swift:9`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:20`
- SearchProvider: `Backend/Search/SearchProvider.swift:156`
- SearchService: `Backend/Search/SearchService.swift:126`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:14`

### settings (4 types)

- ModuleEngine: `Backend/Modules/ModuleEngine.swift:794`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:42`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:88`
- SocialSettingsSync: `Views/Social/SocialSettings.swift:23`

### streamURL (2 types)

- ModuleEngine: `Backend/Modules/ModuleEngine.swift:608`
- ModuleStreamResult: `Backend/Modules/ModuleModels.swift:14`

### tracks (21 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:667`
- AlbumTrackList: `Backend/Search/SearchProvider.swift:92`
- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:53`
- CreateService: `Backend/Create/CreateService.swift:596`
- CreateService.Drop: `Backend/Create/CreateService.swift:22`
- DeezerProfile: `Core/Import/ImportBatch.swift:64`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:20`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:9`
- LocalAlbumPageModel.Snapshot: `Views/Album/LocalAlbumView.swift:17`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:10`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:25`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:442`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:274`
- ScanProgressList: `Core/Library/ScanProgressList.swift:27`
- SearchService: `Backend/Search/SearchService.swift:366`
- SearchView.LyricIndex: `Views/Search/SearchView+Lyrics.swift:13`
- SocialRecap: `Views/Social/SocialSample.swift:97`
- SocialRecapArtist: `Views/Social/SocialSample.swift:83`
- SocialRecapTracks: `Views/Social/SocialRecapReveal.swift:136`
- SpotifyLibrary: `Core/Import/WebSession/SpotifyLibrary.swift:41`
- WeeklyRecapData: `Core/Stats/WeeklyRecapData.swift:30`

### type (2 types)

- FLACMetadata.Block: `Core/AudioFiles/FLACTags.swift:5`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:27`

### value (17 types)

- CoverColorsVersion: `Backend/Library/CoverColors.swift:7`
- LRUCache: `Core/Shared/LRUCache.swift:27`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:90`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- Shelf: `Backend/Store/Cache.swift:333`, `Backend/Store/Cache.swift:353`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:116`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:114`

### version (18 types)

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
- RoadPacks: `Backend/History/RoadPacks.swift:52`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:33`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### warmUp (2 types)

- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:91`
- MusicBackend: `Backend/Playback/MusicBackend.swift:69`
