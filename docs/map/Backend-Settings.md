# Backend-Settings

Folder `Backroom/Backend/Settings`: 2 files, 4 types, 63 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-SavedData (3), Core-History (2), Core-Models (1).

Its types are used from: Backend-Playback (6), Views-Social (6), Views-Album (5), Views-Library (5), Views-Settings (5), Backend-Library (4), Views-History (4), Backend-Artwork (3), Backend-History (3), Backend-Lyrics (3), Backend-Modules (3), Views-Onboarding (3), Views-Shared (3), App (2), Backend-Downloads (2), Backend-Search (2), Views-Artist (2), Views-NowPlaying (2), Backend-Albums (1), Backend-Clean (1), Backend-Duplicates (1), Debug (1), Views-Create (1), Views-Search (1), Views-Stats (1), Views-Trackers (1).

## Files

- `Backend/Settings/FileDefaults.swift`: FileDefaults, FileStorage
- `Backend/Settings/ModSettings.swift`: ModSettings, ModSettings.Key

## Types

### FileDefaults (class)

Declared: `Backend/Settings/FileDefaults.swift:4`

Used by 27 files: `App/BackroomApp.swift` 2, `Backend/Albums/AlbumVersions.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 12, `Backend/Downloads/AutoLibraryDownloader.swift` 2, `Backend/Duplicates/DuplicateLibrary.swift` 4, `Backend/Library/FavoritesStore.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 7, `Backend/Library/PlayHistoryStore.swift` 3, `Backend/Lyrics/LyricsService.swift` 8, `Backend/Modules/ModuleEngine.swift` 4, `Backend/Modules/ModuleRegistry.swift` 2, `Backend/Modules/ModuleRoles.swift` 7, `Backend/Playback/PlaybackCoordinator+Crossfade.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1, `Backend/Playback/PlaybackSessionStore.swift` 2, `Backend/Search/AlbumFactsStore.swift` 1, `Backend/Search/SpotifySettings.swift` 2, `Backend/Settings/ModSettings.swift` 2, `Debug/ScreenPictures.swift` 2, `Views/Album/SongVideoSwitch.swift` 2, `Views/Artist/ArtistShelves.swift` 2, `Views/Library/LibraryListsView.swift` 2, `Views/Library/LibraryPins.swift` 2, `Views/Onboarding/OnboardingView.swift` 2, `Views/Onboarding/Tips.swift` 2, `Views/Social/SocialProfile.swift` 6, `Views/Social/SocialSettings.swift` 4

Uses: FileStorage, SavedFile, SavedFileFormat, SavedFileUnreadable

- `static let shared` (Backend/Settings/FileDefaults.swift:5)
- `static let didChangeNotification` (Backend/Settings/FileDefaults.swift:6)
- `init(url: URL, backupURL: URL)` (Backend/Settings/FileDefaults.swift:27)
- `func reload()` (Backend/Settings/FileDefaults.swift:57)
- `var keys: [String]` (Backend/Settings/FileDefaults.swift:61)
- `func object(forKey key: String) -> Any?` (Backend/Settings/FileDefaults.swift:63)
- `func string(forKey key: String) -> String?` (Backend/Settings/FileDefaults.swift:64)
- `func stringArray(forKey key: String) -> [String]?` (Backend/Settings/FileDefaults.swift:65)
- `func dictionary(forKey key: String) -> [String: Any]?` (Backend/Settings/FileDefaults.swift:66)
- `func data(forKey key: String) -> Data?` (Backend/Settings/FileDefaults.swift:67)
- `func bool(forKey key: String) -> Bool` (Backend/Settings/FileDefaults.swift:68)
- `func integer(forKey key: String) -> Int` (Backend/Settings/FileDefaults.swift:69)
- `func double(forKey key: String) -> Double` (Backend/Settings/FileDefaults.swift:70)
- `func set(_ value: Any?, forKey key: String)` (Backend/Settings/FileDefaults.swift:72)
- `func removeObject(forKey key: String)` (Backend/Settings/FileDefaults.swift:77)

### FileStorage (struct)

Declared: `Backend/Settings/FileDefaults.swift:82`

Used by 4 files: `Views/Library/LibraryListsView.swift` 2, `Views/Search/SearchView.swift` 3, `Views/Social/SocialProfile.swift` 2, `Views/Social/SocialSettings.swift` 6

Uses: FileDefaults, SavedFile, SavedFileFormat, SavedFileUnreadable

- `init(wrappedValue: String, _ key: String)` (Backend/Settings/FileDefaults.swift:86)
- `var wrappedValue: String` (Backend/Settings/FileDefaults.swift:91)
- `var projectedValue: Binding<String>` (Backend/Settings/FileDefaults.swift:95)

### ModSettings (class)

Declared: `Backend/Settings/ModSettings.swift:6`

Used by 41 files: `App/ContentView.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 4, `Backend/Artwork/LyricVideoStore.swift` 6, `Backend/Clean/CleanJobs.swift` 1, `Backend/Downloads/AutoLibraryDownloader.swift` 3, `Backend/History/PlaceLookupStore.swift` 2, `Backend/History/SessionPlaceFinder.swift` 9, `Backend/History/TrailRecorder.swift` 3, `Backend/Library/OfflineDownloadManager.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 3, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Playback/PlaybackCoordinator+Preload.swift` 3, `Backend/Playback/PlaybackCoordinator+QueueNeighbours.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 2, `Views/Album/AlbumDetailView.swift` 2, `Views/Album/AlbumMergerView.swift` 1, `Views/Album/AlbumSongRow.swift` 1, `Views/Album/SongVideoSwitch.swift` 1, `Views/Artist/OnlineArtistView+About.swift` 2, `Views/Create/CreateView.swift` 7, `Views/History/HistoryMapView.swift` 1, `Views/History/HistoryPieces.swift` 1, `Views/History/HistorySessionPlays.swift` 1, `Views/History/SessionDetailView.swift` 1, `Views/Library/LibraryHome.swift` 2, `Views/Library/PlaylistsView.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/NowPlaying/PlaybackMenuContent.swift` 1, `Views/Onboarding/Tips.swift` 1, `Views/Settings/ArchiveView.swift` 1, `Views/Settings/ArtworkManagerView.swift` 1, `Views/Settings/BackendSettingsView.swift` 4, `Views/Settings/ModulesView.swift` 2, `Views/Settings/SettingRow.swift` 1, `Views/Shared/Theme.swift` 1, `Views/Shared/ToolbarChrome.swift` 1, `Views/Shared/UniversalButton.swift` 3, `Views/Social/SocialChatPage.swift` 1, `Views/Social/SongShareSheet.swift` 1, `Views/Stats/RadioView.swift` 1, `Views/Trackers/ArtistCatalogView.swift` 2

Uses: FileDefaults, MapColorBy, MediaItem, PlaceLookup

- `static let shared` (Backend/Settings/ModSettings.swift:7)
- `var animatedCovers: Bool` (Backend/Settings/ModSettings.swift:31)
- `var fetchOfflineLyrics: Bool` (Backend/Settings/ModSettings.swift:34)
- `var cleanAhead: Bool` (Backend/Settings/ModSettings.swift:37)
- `var playClean: Bool` (Backend/Settings/ModSettings.swift:40)
- `var sessionPlaces: Bool` (Backend/Settings/ModSettings.swift:43)
- `var mapTrail: Bool` (Backend/Settings/ModSettings.swift:46)
- `var mapColorBy: MapColorBy` (Backend/Settings/ModSettings.swift:49)
- `var speedAndSleep: Bool` (Backend/Settings/ModSettings.swift:52)
- `var placeLookup: Bool` (Backend/Settings/ModSettings.swift:55)
- `private(set) var placeLookupAnswered: Bool` (Backend/Settings/ModSettings.swift:61)
- `private(set) var statsOpens: Int` (Backend/Settings/ModSettings.swift:64)
- `func statsOpened() -> Bool` (Backend/Settings/ModSettings.swift:68)
- `func answerPlaceLookup(_ allowed: Bool)` (Backend/Settings/ModSettings.swift:73)
- `var lockScreenLyrics: Bool` (Backend/Settings/ModSettings.swift:77)
- `var pinAnimatedArtwork: Bool` (Backend/Settings/ModSettings.swift:83)
- `var pinnedArtworkTrack: MediaItem?` (Backend/Settings/ModSettings.swift:90)
- `var accentColor: Color` (Backend/Settings/ModSettings.swift:100)
- `var downloadLatestVersion: Bool` (Backend/Settings/ModSettings.swift:114)
- `var autoDownloadLibrary: Bool` (Backend/Settings/ModSettings.swift:117)
- `var preloadWindow: Int` (Backend/Settings/ModSettings.swift:120)
- `static let preloadChoices` (Backend/Settings/ModSettings.swift:127)
- `var preloadWifiOnly: Bool` (Backend/Settings/ModSettings.swift:128)
- `var pinnedArtworkLabel: String?` (Backend/Settings/ModSettings.swift:135)
- `nonisolated static var accent: Color` (Backend/Settings/ModSettings.swift:140)
- `static var themePink: Color` (Backend/Settings/ModSettings.swift:152)

### ModSettings.Key (enum)

Declared: `Backend/Settings/ModSettings.swift:9`

Used by: not traced (another type has the same name).

Uses: FileDefaults, MapColorBy, MediaItem, PlaceLookup

- `static let lockScreenLyrics` (Backend/Settings/ModSettings.swift:10)
- `static let pinAnimatedArtwork` (Backend/Settings/ModSettings.swift:11)
- `static let pinnedArtworkTrack` (Backend/Settings/ModSettings.swift:12)
- `static let accentColor` (Backend/Settings/ModSettings.swift:13)
- `static let downloadLatestVersion` (Backend/Settings/ModSettings.swift:14)
- `static let autoDownloadLibrary` (Backend/Settings/ModSettings.swift:15)
- `static let preloadWindow` (Backend/Settings/ModSettings.swift:16)
- `static let preloadWifiOnly` (Backend/Settings/ModSettings.swift:17)
- `static let animatedCovers` (Backend/Settings/ModSettings.swift:18)
- `static let fetchOfflineLyrics` (Backend/Settings/ModSettings.swift:19)
- `static let cleanAhead` (Backend/Settings/ModSettings.swift:20)
- `static let playClean` (Backend/Settings/ModSettings.swift:21)
- `static let byPlace` (Backend/Settings/ModSettings.swift:22)
- `static let speedAndSleep` (Backend/Settings/ModSettings.swift:23)
- `static let placeLookup` (Backend/Settings/ModSettings.swift:24)
- `static let placeLookupAnswered` (Backend/Settings/ModSettings.swift:25)
- `static let statsOpens` (Backend/Settings/ModSettings.swift:26)
- `static let mapTrail` (Backend/Settings/ModSettings.swift:27)
- `static let mapColorBy` (Backend/Settings/ModSettings.swift:28)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### accent (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:140`
- Palette: `Views/Shared/Theme.swift:4`

### accentColor (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:100`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:13`

### animatedCovers (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:31`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:18`

### autoDownloadLibrary (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:117`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:15`

### cleanAhead (3 types)

- CleanJobs: `Backend/Clean/CleanJobs.swift:45`
- ModSettings: `Backend/Settings/ModSettings.swift:37`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:20`

### data (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:4`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:10`
- BoundedIntake.Outcome: `Core/Shared/BoundedIntake.swift:72`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### double (2 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:70`
- LaunchHooks: `Debug/LaunchHooks.swift:38`

### downloadLatestVersion (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:114`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:14`

### fetchOfflineLyrics (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:34`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:19`

### keys (7 types)

- AppleSearchRanking.Order: `Backend/Search/AppleSearchRanking.swift:11`
- AppleSearchRanking.Order.Positions: `Backend/Search/AppleSearchRanking.swift:23`
- ArtistCredit: `Core/Search/ArtistCredit.swift:5`
- FavoriteMove.Favorites: `Core/Library/FavoriteMove.swift:5`
- FileDefaults: `Backend/Settings/FileDefaults.swift:61`
- LRUCache: `Core/Shared/LRUCache.swift:25`
- SentKeys: `Core/Models/SocialReport.swift:89`

### lockScreenLyrics (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:77`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:10`

### mapColorBy (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:49`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:28`

### mapTrail (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:46`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:27`

### object (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:63`
- ImagePayload: `Backend/Artwork/ImageStore.swift:47`
- LaunchHooks: `Debug/LaunchHooks.swift:45`

### pinAnimatedArtwork (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:83`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:11`

### pinnedArtworkTrack (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:90`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:12`

### placeLookup (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:55`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:24`

### placeLookupAnswered (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:61`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:25`

### playClean (3 types)

- CleanRecord: `Backend/Clean/CleanLibrary.swift:10`
- ModSettings: `Backend/Settings/ModSettings.swift:40`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:21`

### preloadWifiOnly (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:128`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:17`

### preloadWindow (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:120`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:16`

### reload (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:57`
- LibraryWriter: `Backend/State/LibraryState.swift:90`
- SavedFile: `Backend/SavedData/SavedFile.swift:114`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:102`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Core/Shared/LRUCache.swift:39`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### speedAndSleep (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:52`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:23`

### statsOpens (2 types)

- ModSettings: `Backend/Settings/ModSettings.swift:64`
- ModSettings.Key: `Backend/Settings/ModSettings.swift:26`

### wrappedValue (3 types)

- AlbumPageDismiss: `Views/Album/AlbumPageLink.swift:22`
- DefaultFalse: `Core/Models/MusicModels.swift:5`
- FileStorage: `Backend/Settings/FileDefaults.swift:91`
