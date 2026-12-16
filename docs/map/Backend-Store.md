# Backend-Store

Folder `Backroom/Backend/Store`: 3 files, 10 types, 41 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (4), Backend-Support (3), Backend-SavedData (2), Backend-Work (2), Backend-Library (1), Core-Support (1).

Its types are used from: Backend-Search (18), Backend-Albums (4), Backend-AudioFiles (4), Backend-Lyrics (4), Backend-Artwork (3), Backend-History (3), Backend-Library (3), Backend-Import (2), Backend-Modules (2), Backend-Playback (2), Backend-Support (2), Backend-Tracker (2), Views-Artist (2), Backend-Create (1).

## Files

- `Backend/Store/Cache.swift`: Shelf, Store, StoreGone, StoreKey, StoreLoad, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, String (extension)
- `Backend/Store/StoreAdopt.swift`: Store (extension)
- `Backend/Store/StoreDisk.swift`: StoreDisk

## Types

### Shelf (class)

Declared: `Backend/Store/Cache.swift:306`

Used by: not traced (another type has the same name).

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `let name: String` (Backend/Store/Cache.swift:313)
- `init(_ name: String, limit: Int, costLimit: Int? = nil, eviction: LRUCache<Key, Value>.Eviction = .leastRecent, dropped: ((Key) -> Void)? = nil)` (Backend/Store/Cache.swift:317)
- `func value(_ key: Key) -> Value?` (Backend/Store/Cache.swift:333)
- `func peek(_ key: Key) -> Value?` (Backend/Store/Cache.swift:341)
- `func put(_ value: Value, for key: Key, cost: Int = 0)` (Backend/Store/Cache.swift:345)
- `func update(_ key: Key, cost: Int = 0, _ change: (Value?) -> Value)` (Backend/Store/Cache.swift:349)
- `func value(_ key: Key, orMake make: () -> Value?) -> Value?` (Backend/Store/Cache.swift:353)
- `func remove(_ key: Key)` (Backend/Store/Cache.swift:360)
- `func removeAll()` (Backend/Store/Cache.swift:365)
- `func removeAll(where shouldRemove: (Key, Value) -> Bool)` (Backend/Store/Cache.swift:373)
- `var count: Int` (Backend/Store/Cache.swift:377)

### Store (class)

Declared: `Backend/Store/Cache.swift:57`; extended: `Backend/Create/SocialSongFinder.swift:3`, `Backend/Store/StoreAdopt.swift:3`

Used by 24 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Albums/AlbumVersions.swift` 3, `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/AudioFiles/AudioSpecs.swift` 1, `Backend/AudioFiles/SilenceScans.swift` 1, `Backend/History/SessionRecorder.swift` 1, `Backend/Import/ImportAppIcons.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Lyrics/LyricLookup.swift` 1, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlayedSources.swift` 1, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/AppleStoreLookup.swift` 3, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/DescriptionLookup.swift` 1, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Search/SavedMatches.swift` 2, `Backend/Search/SearchService.swift` 5, `Backend/Support/StorageBreakdown.swift` 1, `Backend/Tracker/TrackerLinks.swift` 1, `Views/Artist/LocalArtistSections.swift` 1

Uses: Activity, AppDataRegistry, CacheBook, CacheRow, DatabaseStore, Hashing, ITunesProvider, ImportedSong, LRUCache, LRUCache.Eviction, LibraryState, Locked, MediaItem, PlanState.Held, SocialSongFind, SocialSongFinder, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `init(_ policy: StorePolicy<Value>, directory: URL? = nil)` (Backend/Store/Cache.swift:80)
- `func cached(_ key: Key) -> StoreLookup<Value>` (Backend/Store/Cache.swift:96)
- `func peek(_ key: Key) -> StoreLookup<Value>` (Backend/Store/Cache.swift:102)
- `func isLoading(_ key: Key) -> Bool` (Backend/Store/Cache.swift:112)
- `func value(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> Value` (Backend/Store/Cache.swift:116)
- `func answer(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> (value: Value, origin: StoreOrigin)` (Backend/Store/Cache.swift:123)
- `func restore(_ key: Key) async -> Value?` (Backend/Store/Cache.swift:143)
- `func restoring(_ key: Key) async -> StoreRestore<Value>` (Backend/Store/Cache.swift:147)
- `func put(_ value: Value, for key: Key)` (Backend/Store/Cache.swift:164)
- `func invalidate(_ key: Key)` (Backend/Store/Cache.swift:180)
- `func invalidateAll()` (Backend/Store/Cache.swift:192)
- `func adopt<Old: Decodable & Sendable>(_ file: URL, backup: URL, as _: Old.Type, entries: (Old) -> [Key: Value]) async` (Backend/Store/Cache.swift:204)
- `func adoptSavedFile<Old: Decodable & Sendable>(_ name: String, as old: Old.Type, entries: (Old) -> [Key: Value]) async` (Backend/Store/StoreAdopt.swift:4)

### StoreDisk (class)

Declared: `Backend/Store/StoreDisk.swift:3`

Used by 1 files: `Backend/Store/Cache.swift` 2

Uses: SavedFiles, StoreKey

- `init(directory: URL, version: Int, discardAfter: TimeInterval)` (Backend/Store/StoreDisk.swift:14)
- `func read(_ key: Key) -> (value: Value, savedAt: Date)?` (Backend/Store/StoreDisk.swift:20)
- `func write(_ value: Value, key: Key, savedAt: Date) -> Bool` (Backend/Store/StoreDisk.swift:33)
- `func prune()` (Backend/Store/StoreDisk.swift:45)
- `func remove(_ key: Key)` (Backend/Store/StoreDisk.swift:56)
- `func removeAll()` (Backend/Store/StoreDisk.swift:60)

### StoreGone (struct)

Declared: `Backend/Store/Cache.swift:303`

Used by 1 files: `Backend/Library/CoverColors.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

### StoreKey (protocol)

Declared: `Backend/Store/Cache.swift:3`

Used by 3 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/History/SessionRecorder.swift` 1, `Backend/Store/StoreDisk.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `var fileName: String` (Backend/Store/Cache.swift:4)

### StoreLoad (class)

Declared: `Backend/Store/Cache.swift:44`

Used by 1 files: `Backend/Search/SearchService.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreKey, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `private(set) var current: Value?` (Backend/Store/Cache.swift:45)
- `func publish(_ value: Value)` (Backend/Store/Cache.swift:50)

### StoreOrigin (enum)

Declared: `Backend/Store/Cache.swift:21`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StorePersistence, StorePolicy, StoreRestore, Work

Cases: memory, disk, loaded

### StorePersistence (enum)

Declared: `Backend/Store/Cache.swift:27`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePolicy, StoreRestore, Work

Cases: disk, memory

### StorePolicy (struct)

Declared: `Backend/Store/Cache.swift:11`

Used by 24 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Albums/AlbumVersions.swift` 3, `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/AudioFiles/AudioSpecs.swift` 1, `Backend/AudioFiles/SilenceScans.swift` 1, `Backend/Create/SocialSongFinder.swift` 1, `Backend/History/SessionRecorder.swift` 1, `Backend/Import/ImportAppIcons.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Lyrics/LyricLookup.swift` 2, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 1, `Backend/Playback/PlayedSources.swift` 1, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/AppleStoreLookup.swift` 1, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/DescriptionLookup.swift` 1, `Backend/Search/PlaybackResolver.swift` 1, `Backend/Search/SearchService.swift` 5, `Backend/Support/StorageBreakdown.swift` 1, `Backend/Tracker/TrackerLinks.swift` 1, `Views/Artist/LocalArtistSections.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StoreRestore, Work

- `var name: String` (Backend/Store/Cache.swift:12)
- `var version: Int` (Backend/Store/Cache.swift:13)
- `var memoryLimit: Int` (Backend/Store/Cache.swift:14)
- `var isFresh: (Value, TimeInterval) -> Bool` (Backend/Store/Cache.swift:15)
- `var shouldSave: (Value) -> Bool` (Backend/Store/Cache.swift:16)
- `var discardAfter: TimeInterval` (Backend/Store/Cache.swift:17)
- `var persistence: StorePersistence` (Backend/Store/Cache.swift:18)

### StoreRestore (enum)

Declared: `Backend/Store/Cache.swift:32`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, LRUCache.Eviction, Locked, PlanState.Held, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, Work

Cases: found, notSaved, dropped

- `var value: Value?` (Backend/Store/Cache.swift:37)

## Extensions here of types from elsewhere

### String (a system type)

Extended in: `Backend/Store/Cache.swift:7`

- `var fileName: String` (Backend/Store/Cache.swift:8)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### adopt (2 types)

- SealedPlace: `Core/Store/SealedPlace.swift:18`
- Store: `Backend/Store/Cache.swift:204`

### answer (5 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:50`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:130`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:14`
- ModuleRegistry: `Backend/Modules/ModuleRegistry.swift:19`
- Store: `Backend/Store/Cache.swift:123`

### cached (10 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:152`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:861`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:20`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:40`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:142`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:96`

### count (21 types)

- ActivityItem: `Core/Support/ActivityItem.swift:35`
- ActivityRow: `Backend/Support/WorkActivity.swift:159`
- CacheMisses: `Core/Shared/StoreLookup.swift:59`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:199`
- ImportWindow: `Core/Import/ImportWindow.swift:6`
- LRUCache: `Core/Shared/LRUCache.swift:23`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- NoteMorph: `Core/Shared/NoteMorph.swift:11`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- Shelf: `Backend/Store/Cache.swift:377`
- ShowAllButton: `Views/History/HistoryPieces.swift:80`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (19 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:566`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:42`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlayOrigin: `Backend/Playback/StartPlayback.swift:72`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:298`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:114`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### invalidate (2 types)

- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:16`
- Store: `Backend/Store/Cache.swift:180`

### isFresh (4 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- DescriptionSource: `Core/Search/DescriptionSource.swift:19`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Cache.swift:15`

### isLoading (5 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:183`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:42`
- SongComments: `Views/NowPlaying/SongComments.swift:100`
- Store: `Backend/Store/Cache.swift:112`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

### peek (8 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Core/Shared/LRUCache.swift:34`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:108`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Shelf: `Backend/Store/Cache.swift:341`
- Store: `Backend/Store/Cache.swift:102`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### prune (3 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:82`
- PreloadStore: `Backend/Playback/PreloadStore.swift:46`
- StoreDisk: `Backend/Store/StoreDisk.swift:45`

### put (5 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Artwork/ImageStore.swift:200`
- Shelf: `Backend/Store/Cache.swift:345`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:164`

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

### remove (15 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:204`
- LibraryState: `Backend/State/LibraryStateFiles.swift:17`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:486`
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

### removeAll (6 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:92`
- LRUCache: `Core/Shared/LRUCache.swift:55`, `Core/Shared/LRUCache.swift:61`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:184`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- Shelf: `Backend/Store/Cache.swift:365`, `Backend/Store/Cache.swift:373`
- StoreDisk: `Backend/Store/StoreDisk.swift:60`

### restore (9 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:61`
- LanternShop: `Backend/Support/Lantern+Shop.swift:68`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:159`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:143`

### restoring (2 types)

- Store: `Backend/Store/Cache.swift:147`
- VersionComparison: `Backend/History/PlaylistDiff.swift:57`

### shouldSave (2 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:132`
- StorePolicy: `Backend/Store/Cache.swift:16`

### update (3 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:41`
- SavedFile: `Backend/SavedData/SavedFile.swift:103`
- Shelf: `Backend/Store/Cache.swift:349`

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

### version (19 types)

- AppAttestRequest: `Core/Support/AppAttestRequest.swift:4`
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
- RoadPacks: `Backend/History/RoadPacks.swift:46`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:478`
- StorePolicy: `Backend/Store/Cache.swift:13`
- TrailStore: `Backend/History/TrailStore.swift:10`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### write (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:230`, `Backend/SavedData/AppDataRegistry.swift:290`
- DefaultModules.Record: `Core/Modules/DefaultModules.swift:26`
- StoreDisk: `Backend/Store/StoreDisk.swift:33`
- Work.Lane: `Backend/Work/Work.swift:39`
