# Backend-LastFM

Folder `Backroom/Backend/LastFM`: 5 files, 10 types, 55 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Scrobble (7), Core-Models (4), Backend-Create (3), Backend-Support (3), Backend-Settings (2), Backend-SavedData (1), Core-Playback (1), Core-Shared (1).

Its types are used from: Backend-Playback (4), Views-Settings (2), Backend-Create (1), Views-Stats (1).

## Files

- `Backend/LastFM/BackroomScrobbleAccount.swift`: BackroomScrobbleAccount
- `Backend/LastFM/LastFMClient.swift`: FMResponse, LastFMClient, LastFMClient.LastFMError, LastFMClient.ScrobbleReceipt, LastFMClient.Session
- `Backend/LastFM/LastFMSettings.swift`: LastFMSettings, LastFMSettings.Keys
- `Backend/LastFM/ScrobbleService.swift`: ScrobbleService
- `Backend/LastFM/Scrobblers.swift`: Scrobblers

## Types

### BackroomScrobbleAccount (enum)

Declared: `Backend/LastFM/BackroomScrobbleAccount.swift:3`

Used by 3 files: `Backend/Create/CreateService.swift` 1, `Backend/LastFM/LastFMClient.swift` 3, `Backend/LastFM/ScrobbleService.swift` 3

Uses: BackroomScrobbleSession, CreateService, KeychainStore, ModSettings

- `static func stored() -> BackroomScrobbleSession?` (Backend/LastFM/BackroomScrobbleAccount.swift:6)
- `static var isOn: Bool` (Backend/LastFM/BackroomScrobbleAccount.swift:12)
- `static func renew() async throws -> BackroomScrobbleSession` (Backend/LastFM/BackroomScrobbleAccount.swift:17)
- `static func forget()` (Backend/LastFM/BackroomScrobbleAccount.swift:25)

### FMResponse (struct)

Declared: `Backend/LastFM/LastFMClient.swift:200`

Used by: no other file.

Uses: BackroomScrobbleAccount, CreateService, KeychainStore, LastFMClient, LastFMClient.LastFMError, LastFMClient.ScrobbleReceipt, LastFMSettings, ScrobbleDestination, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, SongLength

- `let status: String` (Backend/LastFM/LastFMClient.swift:201)
- `let sawEnvelope: Bool` (Backend/LastFM/LastFMClient.swift:202)
- `let errorCode: Int?` (Backend/LastFM/LastFMClient.swift:203)
- `let errorMessage: String?` (Backend/LastFM/LastFMClient.swift:204)
- `let sessionName: String?` (Backend/LastFM/LastFMClient.swift:205)
- `let sessionKey: String?` (Backend/LastFM/LastFMClient.swift:206)
- `let accepted: Int?` (Backend/LastFM/LastFMClient.swift:207)
- `let ignored: Int?` (Backend/LastFM/LastFMClient.swift:208)
- `init(data: Data)` (Backend/LastFM/LastFMClient.swift:210)
- `var error: LastFMClient.LastFMError?` (Backend/LastFM/LastFMClient.swift:222)

### LastFMClient (actor)

Declared: `Backend/LastFM/LastFMClient.swift:3`

Used by 3 files: `Backend/LastFM/ScrobbleService.swift` 9, `Views/Settings/BackendSettingsView.swift` 2, `Views/Stats/RadioView.swift` 1

Uses: BackroomScrobbleAccount, CreateService, FMResponse, KeychainStore, LastFMSettings, ScrobbleDestination, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, SongLength

- `static let endpoint` (Backend/LastFM/LastFMClient.swift:4)
- `let destination: ScrobbleDestination` (Backend/LastFM/LastFMClient.swift:6)
- `init(destination: ScrobbleDestination = .lastFM)` (Backend/LastFM/LastFMClient.swift:8)
- `nonisolated static func storedAPIKey() -> String?` (Backend/LastFM/LastFMClient.swift:45)
- `nonisolated static func storedAPISecret() -> String?` (Backend/LastFM/LastFMClient.swift:50)
- `nonisolated static func storedSession() -> Session?` (Backend/LastFM/LastFMClient.swift:59)
- `func authenticate(username: String, password: String) async throws -> Session` (Backend/LastFM/LastFMClient.swift:70)
- `func signOut()` (Backend/LastFM/LastFMClient.swift:85)
- `func updateNowPlaying(_ item: ScrobbleItem) async throws` (Backend/LastFM/LastFMClient.swift:91)
- `func scrobble(_ items: [ScrobbleItem]) async throws -> ScrobbleReceipt` (Backend/LastFM/LastFMClient.swift:101)
- `nonisolated static func signature(for params: [String: String], secret: String) -> String` (Backend/LastFM/LastFMClient.swift:181)
- `static func urlEncodedBody(for params: [String: String]) -> Data?` (Backend/LastFM/LastFMClient.swift:185)

### LastFMClient.LastFMError (enum)

Declared: `Backend/LastFM/LastFMClient.swift:17`

Used by 1 files: `Backend/LastFM/ScrobbleService.swift` 4

Uses: BackroomScrobbleAccount, CreateService, FMResponse, KeychainStore, LastFMClient.ScrobbleReceipt, LastFMSettings, ScrobbleDestination, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, SongLength

Cases: notConfigured, notAuthenticated, invalidSession, retryable, rejected

- `var errorDescription: String?` (Backend/LastFM/LastFMClient.swift:24)

### LastFMClient.ScrobbleReceipt (struct)

Declared: `Backend/LastFM/LastFMClient.swift:35`

Used by: no other file.

Uses: BackroomScrobbleAccount, CreateService, FMResponse, KeychainStore, LastFMClient.LastFMError, LastFMSettings, ScrobbleDestination, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, SongLength

- `let accepted: Int` (Backend/LastFM/LastFMClient.swift:36)
- `let ignored: Int` (Backend/LastFM/LastFMClient.swift:37)

### LastFMClient.Session (struct)

Declared: `Backend/LastFM/LastFMClient.swift:12`

Used by: not traced (another type has the same name).

Uses: BackroomScrobbleAccount, CreateService, FMResponse, KeychainStore, LastFMClient.LastFMError, LastFMClient.ScrobbleReceipt, LastFMSettings, ScrobbleDestination, ScrobbleItem, ScrobbleRetry, ScrobbleSigning, SongLength

- `let username: String` (Backend/LastFM/LastFMClient.swift:13)
- `let key: String` (Backend/LastFM/LastFMClient.swift:14)

### LastFMSettings (class)

Declared: `Backend/LastFM/LastFMSettings.swift:5`

Used by 3 files: `Backend/LastFM/LastFMClient.swift` 3, `Backend/LastFM/ScrobbleService.swift` 1, `Views/Settings/BackendSettingsView.swift` 1

Uses: KeychainStore

- `static let shared` (Backend/LastFM/LastFMSettings.swift:6)
- `var apiKey: String` (Backend/LastFM/LastFMSettings.swift:8)
- `var apiSecret: String` (Backend/LastFM/LastFMSettings.swift:11)
- `var isConfigured: Bool` (Backend/LastFM/LastFMSettings.swift:15)

### LastFMSettings.Keys (enum)

Declared: `Backend/LastFM/LastFMSettings.swift:20`

Used by: not traced (another type has the same name).

Uses: KeychainStore

- `static let apiKey` (Backend/LastFM/LastFMSettings.swift:21)
- `static let apiSecret` (Backend/LastFM/LastFMSettings.swift:22)

### ScrobbleService (class)

Declared: `Backend/LastFM/ScrobbleService.swift:14`

Used by 3 files: `Backend/LastFM/Scrobblers.swift` 4, `Backend/Playback/MusicBackend.swift` 4, `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: BackroomScrobbleAccount, LastFMClient, LastFMClient.LastFMError, LastFMSettings, MediaItem, PlaybackRules, SavedFile, ScrobbleDestination, ScrobbleItem

- `private(set) var pendingCount` (Backend/LastFM/ScrobbleService.swift:15)
- `private(set) var lastError: String?` (Backend/LastFM/ScrobbleService.swift:16)
- `let destination: ScrobbleDestination` (Backend/LastFM/ScrobbleService.swift:18)
- `init(destination: ScrobbleDestination = .lastFM, client: LastFMClient? = nil, cacheURL: URL? = nil, isSignedIn: (() -> Bool)? = nil)` (Backend/LastFM/ScrobbleService.swift:33)
- `var isConfigured: Bool` (Backend/LastFM/ScrobbleService.swift:52)
- `var isAuthenticated: Bool` (Backend/LastFM/ScrobbleService.swift:58)
- `var username: String?` (Backend/LastFM/ScrobbleService.swift:59)
- `func playbackStarted(track: MediaItem, at date: Date = Date())` (Backend/LastFM/ScrobbleService.swift:67)
- `func playbackProgress(secondsPlayed: TimeInterval)` (Backend/LastFM/ScrobbleService.swift:95)
- `func playbackEnded()` (Backend/LastFM/ScrobbleService.swift:104)
- `func flushCache() async` (Backend/LastFM/ScrobbleService.swift:110)

### Scrobblers (class)

Declared: `Backend/LastFM/Scrobblers.swift:4`

Used by 2 files: `Backend/Playback/MusicBackend.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 3

Uses: CreateService, MediaItem, ModSettings, ScrobbleDestination, ScrobbleService, ScrobbleTargets

- `let services: [ScrobbleService]` (Backend/LastFM/Scrobblers.swift:5)
- `init(_ services: [ScrobbleService])` (Backend/LastFM/Scrobblers.swift:8)
- `func service(_ destination: ScrobbleDestination) -> ScrobbleService?` (Backend/LastFM/Scrobblers.swift:12)
- `func playbackStarted(track: MediaItem)` (Backend/LastFM/Scrobblers.swift:25)
- `func playbackProgress(secondsPlayed: TimeInterval)` (Backend/LastFM/Scrobblers.swift:37)
- `func playbackEnded()` (Backend/LastFM/Scrobblers.swift:41)
- `func flushCache() async` (Backend/LastFM/Scrobblers.swift:46)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### accepted (2 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:207`
- LastFMClient.ScrobbleReceipt: `Backend/LastFM/LastFMClient.swift:36`

### apiKey (3 types)

- BackroomScrobbleSession: `Core/Scrobble/ScrobbleDestination.swift:62`
- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:8`
- LastFMSettings.Keys: `Backend/LastFM/LastFMSettings.swift:21`

### apiSecret (2 types)

- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:11`
- LastFMSettings.Keys: `Backend/LastFM/LastFMSettings.swift:22`

### destination (4 types)

- AlbumPageLink: `Views/Album/AlbumPageLink.swift:41`
- LastFMClient: `Backend/LastFM/LastFMClient.swift:6`
- PreloadStore: `Backend/Playback/PreloadStore.swift:16`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:18`

### endpoint (2 types)

- LastFMClient: `Backend/LastFM/LastFMClient.swift:4`
- ScrobbleDestination: `Core/Scrobble/ScrobbleDestination.swift:21`

### error (4 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:222`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

### errorDescription (11 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:43`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:24`
- ModuleError: `Backend/Modules/ModuleEngine.swift:819`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- StallError: `Core/Playback/StallWatch.swift:41`

### flushCache (2 types)

- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:110`
- Scrobblers: `Backend/LastFM/Scrobblers.swift:46`

### forget (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- BackroomScrobbleAccount: `Backend/LastFM/BackroomScrobbleAccount.swift:25`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:177`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### ignored (2 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:208`
- LastFMClient.ScrobbleReceipt: `Backend/LastFM/LastFMClient.swift:37`

### isConfigured (3 types)

- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:15`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:52`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:28`

### isOn (6 types)

- BackroomScrobbleAccount: `Backend/LastFM/BackroomScrobbleAccount.swift:12`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:35`
- MusicFolderWatchSwitch: `Core/Library/MusicFolderChange.swift:18`
- ScreenPictures: `Debug/ScreenPictures.swift:18`
- SelectionMark: `Views/Trackers/ArtistCatalogView.swift:778`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:5`

### lastError (3 types)

- ProviderHealth: `Backend/Search/SearchProvider.swift:43`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:16`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:9`

### playbackEnded (2 types)

- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:104`
- Scrobblers: `Backend/LastFM/Scrobblers.swift:41`

### playbackProgress (2 types)

- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:95`
- Scrobblers: `Backend/LastFM/Scrobblers.swift:37`

### playbackStarted (2 types)

- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:67`
- Scrobblers: `Backend/LastFM/Scrobblers.swift:25`

### signOut (2 types)

- CreateService: `Backend/Create/CreateService.swift:291`
- LastFMClient: `Backend/LastFM/LastFMClient.swift:85`

### signature (2 types)

- LastFMClient: `Backend/LastFM/LastFMClient.swift:181`
- ScrobbleSigning: `Core/Scrobble/ScrobbleDestination.swift:43`

### status (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:12`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:6`
- CommentRow: `Core/Comments/CommentWire.swift:84`
- CreateService.APIError: `Backend/Create/CreateService.swift:40`
- FMResponse: `Backend/LastFM/LastFMClient.swift:201`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:257`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### stored (2 types)

- BackroomScrobbleAccount: `Backend/LastFM/BackroomScrobbleAccount.swift:6`
- ModuleOrigin: `Core/Modules/ModuleMoves.swift:65`

### username (2 types)

- LastFMClient.Session: `Backend/LastFM/LastFMClient.swift:13`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:59`
