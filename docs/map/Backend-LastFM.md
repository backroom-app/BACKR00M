# Backend-LastFM

Folder `Backroom/Backend/LastFM`: 3 files, 8 types, 41 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (3), Backend-Support (2), Core-Shared (2), Backend-SavedData (1), Core-Playback (1).

Its types are used from: Backend-Playback (2), Views-Settings (2), Views-Stats (1).

## Files

- `Backend/LastFM/LastFMClient.swift`: FMResponse, LastFMClient, LastFMClient.LastFMError, LastFMClient.ScrobbleReceipt, LastFMClient.Session
- `Backend/LastFM/LastFMSettings.swift`: LastFMSettings, LastFMSettings.Keys
- `Backend/LastFM/ScrobbleService.swift`: ScrobbleService

## Types

### FMResponse (struct)

Declared: `Backend/LastFM/LastFMClient.swift:177`

Used by: no other file.

Uses: Hashing, KeychainStore, LastFMClient, LastFMClient.LastFMError, LastFMClient.ScrobbleReceipt, LastFMSettings, ScrobbleItem, SongLength

- `let status: String` (Backend/LastFM/LastFMClient.swift:178)
- `let sawEnvelope: Bool` (Backend/LastFM/LastFMClient.swift:179)
- `let errorCode: Int?` (Backend/LastFM/LastFMClient.swift:180)
- `let errorMessage: String?` (Backend/LastFM/LastFMClient.swift:181)
- `let sessionName: String?` (Backend/LastFM/LastFMClient.swift:182)
- `let sessionKey: String?` (Backend/LastFM/LastFMClient.swift:183)
- `let accepted: Int?` (Backend/LastFM/LastFMClient.swift:184)
- `let ignored: Int?` (Backend/LastFM/LastFMClient.swift:185)
- `init(data: Data)` (Backend/LastFM/LastFMClient.swift:187)
- `var error: LastFMClient.LastFMError?` (Backend/LastFM/LastFMClient.swift:199)

### LastFMClient (actor)

Declared: `Backend/LastFM/LastFMClient.swift:3`

Used by 3 files: `Backend/LastFM/ScrobbleService.swift` 9, `Views/Settings/BackendSettingsView.swift` 2, `Views/Stats/RadioView.swift` 1

Uses: FMResponse, Hashing, KeychainStore, LastFMSettings, ScrobbleItem, SongLength

- `static let endpoint` (Backend/LastFM/LastFMClient.swift:4)
- `nonisolated static func storedAPIKey() -> String?` (Backend/LastFM/LastFMClient.swift:39)
- `nonisolated static func storedAPISecret() -> String?` (Backend/LastFM/LastFMClient.swift:44)
- `nonisolated static func storedSession() -> Session?` (Backend/LastFM/LastFMClient.swift:53)
- `func authenticate(username: String, password: String) async throws -> Session` (Backend/LastFM/LastFMClient.swift:64)
- `func signOut()` (Backend/LastFM/LastFMClient.swift:79)
- `func updateNowPlaying(_ item: ScrobbleItem) async throws` (Backend/LastFM/LastFMClient.swift:85)
- `func scrobble(_ items: [ScrobbleItem]) async throws -> ScrobbleReceipt` (Backend/LastFM/LastFMClient.swift:97)
- `nonisolated static func signature(for params: [String: String], secret: String) -> String` (Backend/LastFM/LastFMClient.swift:156)
- `static func urlEncodedBody(for params: [String: String]) -> Data?` (Backend/LastFM/LastFMClient.swift:162)

### LastFMClient.LastFMError (enum)

Declared: `Backend/LastFM/LastFMClient.swift:11`

Used by 1 files: `Backend/LastFM/ScrobbleService.swift` 4

Uses: FMResponse, Hashing, KeychainStore, LastFMClient.ScrobbleReceipt, LastFMSettings, ScrobbleItem, SongLength

Cases: notConfigured, notAuthenticated, invalidSession, retryable, rejected

- `var errorDescription: String?` (Backend/LastFM/LastFMClient.swift:18)

### LastFMClient.ScrobbleReceipt (struct)

Declared: `Backend/LastFM/LastFMClient.swift:29`

Used by: no other file.

Uses: FMResponse, Hashing, KeychainStore, LastFMClient.LastFMError, LastFMSettings, ScrobbleItem, SongLength

- `let accepted: Int` (Backend/LastFM/LastFMClient.swift:30)
- `let ignored: Int` (Backend/LastFM/LastFMClient.swift:31)

### LastFMClient.Session (struct)

Declared: `Backend/LastFM/LastFMClient.swift:6`

Used by: not traced (another type has the same name).

Uses: FMResponse, Hashing, KeychainStore, LastFMClient.LastFMError, LastFMClient.ScrobbleReceipt, LastFMSettings, ScrobbleItem, SongLength

- `let username: String` (Backend/LastFM/LastFMClient.swift:7)
- `let key: String` (Backend/LastFM/LastFMClient.swift:8)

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

Used by 2 files: `Backend/Playback/MusicBackend.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 2

Uses: LastFMClient, LastFMClient.LastFMError, LastFMSettings, MediaItem, PlaybackRules, SavedFile, ScrobbleItem

- `private(set) var pendingCount` (Backend/LastFM/ScrobbleService.swift:15)
- `private(set) var lastError: String?` (Backend/LastFM/ScrobbleService.swift:16)
- `init(client: LastFMClient = LastFMClient(), cacheURL: URL? = nil, isSignedIn: () -> Bool = { LastFMClient.storedSession() != nil })` (Backend/LastFM/ScrobbleService.swift:32)
- `var isConfigured: Bool` (Backend/LastFM/ScrobbleService.swift:42)
- `var isAuthenticated: Bool` (Backend/LastFM/ScrobbleService.swift:43)
- `var username: String?` (Backend/LastFM/ScrobbleService.swift:44)
- `func playbackStarted(track: MediaItem, at date: Date = Date())` (Backend/LastFM/ScrobbleService.swift:47)
- `func playbackProgress(secondsPlayed: TimeInterval)` (Backend/LastFM/ScrobbleService.swift:75)
- `func playbackEnded()` (Backend/LastFM/ScrobbleService.swift:84)
- `func flushCache() async` (Backend/LastFM/ScrobbleService.swift:90)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### accepted (2 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:184`
- LastFMClient.ScrobbleReceipt: `Backend/LastFM/LastFMClient.swift:30`

### apiKey (2 types)

- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:8`
- LastFMSettings.Keys: `Backend/LastFM/LastFMSettings.swift:21`

### apiSecret (2 types)

- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:11`
- LastFMSettings.Keys: `Backend/LastFM/LastFMSettings.swift:22`

### error (5 types)

- DownloadJobSnapshot: `Core/Downloads/AlbumDownloadSummary.swift:13`
- FMResponse: `Backend/LastFM/LastFMClient.swift:199`
- Notice: `Core/Shared/Notice.swift:20`
- OfflineDownloadManager.JobProgress: `Backend/Library/OfflineDownloadManager.swift:31`
- SafeLog: `Core/Support/SafeLog.swift:4`

### errorDescription (8 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:772`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- SearchError: `Backend/Search/SearchProvider.swift:188`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:246`

### ignored (2 types)

- FMResponse: `Backend/LastFM/LastFMClient.swift:185`
- LastFMClient.ScrobbleReceipt: `Backend/LastFM/LastFMClient.swift:31`

### isConfigured (3 types)

- LastFMSettings: `Backend/LastFM/LastFMSettings.swift:15`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:42`
- SpotifySettings: `Backend/Search/SpotifySettings.swift:28`

### key (25 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:34`
- AlbumEditionKey: `Core/Library/AlbumEditionKey.swift:19`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:104`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:89`
- ArtistCredit: `Core/Search/ArtistCredit.swift:35`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:28`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:20`
- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:398`
- ArtworkStore.ArtworkAlbumRecord: `Backend/Artwork/ArtworkStore.swift:29`
- BarWatch.Move: `Core/Shared/BarMotion.swift:41`
- DatabaseStore.MergeMember: `Backend/Library/DatabaseStore.swift:41`
- FavoritesFile: `Core/Library/FavoritesFile.swift:18`
- HistoryHash: `Backend/History/HistoryHash.swift:4`
- Lantern: `Backend/Support/Lantern.swift:81`
- LastFMClient.Session: `Backend/LastFM/LastFMClient.swift:8`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:121`
- LibraryPin: `Core/Library/LibraryPinList.swift:17`
- LoadingSong: `Core/Playback/PlaybackRules.swift:109`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:25`
- PlaySessions.Listing: `Core/History/PlaySessions.swift:32`
- SocialSongFind: `Core/Create/SocialSongFind.swift:22`
- SongShown: `Core/SongState/SongState.swift:31`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:369`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:8`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:18`

### lastError (3 types)

- ProviderHealth: `Backend/Search/SearchProvider.swift:44`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:16`
- SpotifyClient: `Backend/Search/SpotifyClient.swift:9`

### signOut (2 types)

- CreateService: `Backend/Create/CreateService.swift:287`
- LastFMClient: `Backend/LastFM/LastFMClient.swift:79`

### status (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:10`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- RowDownloadMark: `Views/Album/AlbumRowDownloads.swift:283`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### username (2 types)

- LastFMClient.Session: `Backend/LastFM/LastFMClient.swift:7`
- ScrobbleService: `Backend/LastFM/ScrobbleService.swift:44`
