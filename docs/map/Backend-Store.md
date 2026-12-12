# Backend-Store

Folder `Backroom/Backend/Store`: 4 files, 12 types, 50 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Support (3), Backend-Library (2), Backend-SavedData (2), Backend-Work (2), Core-Shared (2), Debug (1).

Its types are used from: Backend-Search (16), Backend-Albums (4), Backend-Lyrics (4), Backend-Artwork (3), Backend-Library (3), Backend-Support (2), Views-Artist (2), Backend-Create (1).

## Files

- `Backend/Store/Cache.swift`: Store, StoreGone, StoreKey, StoreLoad, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, String (extension)
- `Backend/Store/LRUCache.swift`: LRUCache
- `Backend/Store/LibraryFirstScreen.swift`: LibraryFirstScreen, LibraryFirstScreen.Tile
- `Backend/Store/StoreDisk.swift`: StoreDisk

## Types

### LRUCache (struct)

Declared: `Backend/Store/LRUCache.swift:1`

Used by 1 files: `Backend/Store/Cache.swift` 3

- `init(limit: Int)` (Backend/Store/LRUCache.swift:11)
- `var count: Int` (Backend/Store/LRUCache.swift:15)
- `mutating func value(for key: Key) -> Value?` (Backend/Store/LRUCache.swift:17)
- `func peek(_ key: Key) -> Value?` (Backend/Store/LRUCache.swift:24)
- `mutating func set(_ value: Value, for key: Key)` (Backend/Store/LRUCache.swift:28)
- `mutating func removeValue(forKey key: Key)` (Backend/Store/LRUCache.swift:36)

### LibraryFirstScreen (struct)

Declared: `Backend/Store/LibraryFirstScreen.swift:3`

Used by 1 files: `Backend/Library/MediaLibrary.swift` 2

Uses: LocalAlbum, MediaLibrary, SavedFile, Work

- `static let currentVersion` (Backend/Store/LibraryFirstScreen.swift:4)
- `let version: Int` (Backend/Store/LibraryFirstScreen.swift:14)
- `let tiles: [Tile]` (Backend/Store/LibraryFirstScreen.swift:15)
- `let recent: [Int]` (Backend/Store/LibraryFirstScreen.swift:16)
- `init(albums: [LocalAlbum], home: String = NSHomeDirectory())` (Backend/Store/LibraryFirstScreen.swift:18)
- `func shelf(home: String = NSHomeDirectory()) -> (albums: [LocalAlbum], recent: [LocalAlbum])?` (Backend/Store/LibraryFirstScreen.swift:27)
- `static func artworkKey(_ url: URL?, home: String) -> String?` (Backend/Store/LibraryFirstScreen.swift:37)
- `static func artworkURL(_ key: String?, home: String) -> URL?` (Backend/Store/LibraryFirstScreen.swift:47)
- `static let file` (Backend/Store/LibraryFirstScreen.swift:64)
- `static func saved() -> (albums: [LocalAlbum], recent: [LocalAlbum])?` (Backend/Store/LibraryFirstScreen.swift:70)
- `static func save(albums: [LocalAlbum], to target: SavedFile<LibraryFirstScreen> = file)` (Backend/Store/LibraryFirstScreen.swift:74)

### LibraryFirstScreen.Tile (struct)

Declared: `Backend/Store/LibraryFirstScreen.swift:6`

Used by: no other file.

Uses: LocalAlbum, MediaLibrary, SavedFile, Work

- `let id: String` (Backend/Store/LibraryFirstScreen.swift:7)
- `let title: String` (Backend/Store/LibraryFirstScreen.swift:8)
- `let artist: String` (Backend/Store/LibraryFirstScreen.swift:9)
- `let artwork: String?` (Backend/Store/LibraryFirstScreen.swift:10)
- `let year: Int?` (Backend/Store/LibraryFirstScreen.swift:11)

### Store (class)

Declared: `Backend/Store/Cache.swift:57`; extended: `Backend/Create/SocialSongFinder.swift:3`

Used by 16 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Albums/AlbumVersions.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Library/CoverColors.swift` 1, `Backend/Lyrics/LyricLookup.swift` 1, `Backend/Lyrics/LyricsService.swift` 3, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/AppleStoreLookup.swift` 3, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/PlaybackResolver.swift` 2, `Backend/Search/SavedMatches.swift` 2, `Backend/Search/SearchService.swift` 4, `Backend/Support/StorageBreakdown.swift` 1, `Views/Artist/LocalArtistSections.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, ITunesProvider, ImportedSong, LRUCache, LocalSearchIndex, MediaItem, SocialSongFind, SocialSongFinder, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `init(_ policy: StorePolicy<Value>, directory: URL? = nil)` (Backend/Store/Cache.swift:76)
- `func cached(_ key: Key) -> StoreLookup<Value>` (Backend/Store/Cache.swift:92)
- `func peek(_ key: Key) -> StoreLookup<Value>` (Backend/Store/Cache.swift:98)
- `func isLoading(_ key: Key) -> Bool` (Backend/Store/Cache.swift:108)
- `func value(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> Value` (Backend/Store/Cache.swift:112)
- `func answer(_ key: Key, subject: String? = nil, onUpdate: ((Value) -> Void)? = nil, load: (StoreLoad<Value>) async throws -> Value) async throws -> (value: Value, origin: StoreOrigin)` (Backend/Store/Cache.swift:119)
- `func restore(_ key: Key) async -> Value?` (Backend/Store/Cache.swift:139)
- `func restoring(_ key: Key) async -> StoreRestore<Value>` (Backend/Store/Cache.swift:143)
- `func put(_ value: Value, for key: Key)` (Backend/Store/Cache.swift:158)
- `func invalidate(_ key: Key)` (Backend/Store/Cache.swift:171)
- `func invalidateAll()` (Backend/Store/Cache.swift:180)

### StoreDisk (class)

Declared: `Backend/Store/StoreDisk.swift:3`

Used by 1 files: `Backend/Store/Cache.swift` 2

Uses: FreezeLog.Saved, SavedFiles, StoreKey

- `init(directory: URL, version: Int, discardAfter: TimeInterval)` (Backend/Store/StoreDisk.swift:14)
- `func read(_ key: Key) -> (value: Value, savedAt: Date)?` (Backend/Store/StoreDisk.swift:20)
- `func write(_ value: Value, key: Key, savedAt: Date)` (Backend/Store/StoreDisk.swift:32)
- `func prune()` (Backend/Store/StoreDisk.swift:42)
- `func remove(_ key: Key)` (Backend/Store/StoreDisk.swift:53)
- `func removeAll()` (Backend/Store/StoreDisk.swift:57)

### StoreGone (struct)

Declared: `Backend/Store/Cache.swift:248`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

### StoreKey (protocol)

Declared: `Backend/Store/Cache.swift:3`

Used by 2 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Store/StoreDisk.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `var fileName: String` (Backend/Store/Cache.swift:4)

### StoreLoad (class)

Declared: `Backend/Store/Cache.swift:44`

Used by 1 files: `Backend/Search/SearchService.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, StoreRestore, Work

- `private(set) var current: Value?` (Backend/Store/Cache.swift:45)
- `func publish(_ value: Value)` (Backend/Store/Cache.swift:50)

### StoreOrigin (enum)

Declared: `Backend/Store/Cache.swift:21`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StorePersistence, StorePolicy, StoreRestore, Work

Cases: memory, disk, loaded

### StorePersistence (enum)

Declared: `Backend/Store/Cache.swift:27`

Used by: no other file.

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePolicy, StoreRestore, Work

Cases: disk, memory

### StorePolicy (struct)

Declared: `Backend/Store/Cache.swift:11`

Used by 16 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Albums/AlbumVersions.swift` 2, `Backend/Artwork/AnimatedArtworkService.swift` 2, `Backend/Create/SocialSongFinder.swift` 1, `Backend/Library/CoverColors.swift` 1, `Backend/Lyrics/LyricLookup.swift` 2, `Backend/Lyrics/LyricsService.swift` 2, `Backend/Search/ApplePlaylist.swift` 1, `Backend/Search/AppleSearchRanking.swift` 1, `Backend/Search/AppleSearchSuggestions.swift` 1, `Backend/Search/AppleStoreLookup.swift` 1, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/PlaybackResolver.swift` 1, `Backend/Search/SearchService.swift` 4, `Backend/Support/StorageBreakdown.swift` 1, `Views/Artist/LocalArtistSections.swift` 1

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StoreRestore, Work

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

Uses: Activity, CacheBook, CacheRow, Hashing, LRUCache, Store, StoreDisk, StoreGone, StoreKey, StoreLoad, StoreLookup, StoreOrigin, StorePersistence, StorePolicy, Work

Cases: found, notSaved, dropped

- `var value: Value?` (Backend/Store/Cache.swift:37)

## Extensions here of types from elsewhere

### String (a system type)

Extended in: `Backend/Store/Cache.swift:7`

- `var fileName: String` (Backend/Store/Cache.swift:8)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### answer (2 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:18`
- Store: `Backend/Store/Cache.swift:119`

### artist (22 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:58`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:9`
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

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:509`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### cached (9 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:143`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:839`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:19`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:169`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:92`

### count (17 types)

- ActivityItem: `Backend/Support/WorkActivity.swift:36`
- ActivityRow: `Backend/Support/WorkActivity.swift:207`
- CreateService.Drop.Count: `Backend/Create/CreateService.swift:23`
- FreezeEntry: `Debug/FreezeEntry.swift:21`
- HomeUnread: `Views/Library/LibraryView.swift:195`
- LRUCache: `Backend/Store/LRUCache.swift:15`
- LibraryArtistRow: `Core/Library/LibraryLists.swift:22`
- LoudnessBars: `Backend/Playback/SongLoudness.swift:4`
- RevisionHeader: `Core/History/HistoryModels.swift:67`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:107`
- SearchGenres.Card: `Views/Search/SearchGenres.swift:7`
- ShowAllButton: `Views/History/HistoryPieces.swift:68`
- SongComments: `Views/NowPlaying/SongComments.swift:94`
- StatsPageDots: `Views/Stats/StatsPageDots.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:11`
- SwipePager: `Views/Shared/SwipePager.swift:19`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:90`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:550`
- CleanRun: `Core/Clean/CleanRun.swift:113`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:86`
- LibraryPins: `Views/Library/LibraryPins.swift:21`
- ListeningSession: `Core/History/ListeningSession.swift:49`
- Locked: `Backend/Work/Locked.swift:14`
- ModuleMoves: `Core/Modules/ModuleMoves.swift:39`
- NowPlayingHost: `Views/NowPlaying/NowPlayingHost.swift:19`
- PlaySessions.Key: `Core/History/PlaySessions.swift:25`
- PlayerSnapshot: `Core/History/ListeningSession.swift:97`
- ScreenFacts: `Debug/ScreenFacts+Current.swift:6`
- SheetSpike: `Debug/LaunchHooks.swift:400`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### currentVersion (2 types)

- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:4`
- TermsAcceptance: `Views/Onboarding/OnboardingView.swift:370`

### file (6 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:9`
- CleanRecord: `Backend/Clean/CleanLibrary.swift:5`
- FreezeLog: `Debug/FreezeLog.swift:9`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:64`
- SongCover.Shown: `Core/Artwork/SongCover.swift:15`
- SongDownload: `Backend/Playback/RangedDownload.swift:133`

### fileName (5 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:31`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:217`
- ScreenPictureBook: `Debug/ScreenPictureBook.swift:55`
- StoreKey: `Backend/Store/Cache.swift:4`
- String: `Backend/Store/Cache.swift:8`

### invalidate (2 types)

- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:16`
- Store: `Backend/Store/Cache.swift:171`

### isFresh (3 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:127`
- SongComment: `Views/NowPlaying/SongComments.swift:16`
- StorePolicy: `Backend/Store/Cache.swift:15`

### isLoading (3 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:205`
- Store: `Backend/Store/Cache.swift:108`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

### peek (7 types)

- HistoryChunks: `Backend/History/HistoryChunks.swift:14`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:183`
- LRUCache: `Backend/Store/LRUCache.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:196`
- SearchGenres: `Views/Search/SearchGenres.swift:12`
- Store: `Backend/Store/Cache.swift:98`
- VersionedMemo: `Core/Library/VersionedMemo.swift:19`

### prune (2 types)

- PreloadStore: `Backend/Playback/PreloadStore.swift:46`
- StoreDisk: `Backend/Store/StoreDisk.swift:42`

### put (4 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Artwork/ImageStore.swift:222`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:158`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Library/CoverColors.swift:48`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:45`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Work/Work.swift:55`

### recent (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:70`
- ActivityFeed: `Backend/Support/WorkActivity.swift:244`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:16`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:227`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:57`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### removeAll (4 types)

- CleanLibrary: `Backend/Clean/CleanLibrary.swift:82`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:181`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:153`
- StoreDisk: `Backend/Store/StoreDisk.swift:57`

### restore (8 types)

- ClipRelease: `Core/Shared/ClipRelease.swift:42`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:146`
- HistoryStore: `Backend/History/HistoryStore.swift:417`
- Lantern: `Backend/Support/Lantern+Store.swift:39`
- PlaylistBook: `Core/Library/PlaylistBook.swift:97`
- SessionRecorder: `Backend/History/SessionRecorder.swift:146`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:14`
- Store: `Backend/Store/Cache.swift:139`

### restoring (2 types)

- Store: `Backend/Store/Cache.swift:143`
- VersionComparison: `Backend/History/PlaylistDiff.swift:57`

### save (10 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:116`
- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:49`
- CoverPlayhead: `Views/Shared/AnimatedCover.swift:142`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:17`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:18`
- KeychainStore: `Backend/Support/KeychainStore.swift:127`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:74`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:61`
- SavedFile: `Backend/SavedData/SavedFile.swift:94`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:145`

### saved (10 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:23`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:66`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:155`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`

### set (11 types)

- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:9`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:97`
- FileDefaults: `Backend/Settings/FileDefaults.swift:72`
- LRUCache: `Backend/Store/LRUCache.swift:28`
- LibraryShelf: `Backend/State/LibraryShelf.swift:45`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:103`
- Locked: `Backend/Work/Locked.swift:18`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:114`, `Views/NowPlaying/PanacheDirect.swift:124`
- SocialInboxState: `Views/Social/SocialView.swift:14`
- SongLoading: `Backend/Playback/StartPlayback.swift:70`
- SystemVolume: `Backend/Playback/SystemVolume.swift:58`

### shelf (4 types)

- AppleSearchRanking.Snapshot: `Backend/Search/AppleSearchRanking.swift:55`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:27`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:6`
- ShelfItem: `Views/Album/OnlineAlbumView.swift:293`

### shouldSave (2 types)

- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:132`
- StorePolicy: `Backend/Store/Cache.swift:16`

### value (15 types)

- LRUCache: `Backend/Store/LRUCache.swift:17`
- LibraryHomeShelves.Entry: `Core/Library/LibraryPinList.swift:123`
- LibraryShelf: `Backend/State/LibraryShelf.swift:28`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:22`
- SavedFile: `Backend/SavedData/SavedFile.swift:90`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:40`
- SavedRead: `Backend/State/LibraryShelf.swift:11`
- ScrubSnap.Step: `Core/NowPlaying/ScrubSnap.swift:5`
- SocialFriends.Lossy: `Backend/Create/SocialFriends.swift:34`
- StatNumber: `Views/Shared/StatsLook.swift:4`
- Store: `Backend/Store/Cache.swift:112`
- StoreLookup: `Core/Shared/StoreLookup.swift:8`
- StoreRestore: `Backend/Store/Cache.swift:37`
- VersionedMemo: `Core/Library/VersionedMemo.swift:8`
- Work: `Backend/Work/Work.swift:113`

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Store/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:281`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### write (3 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:229`, `Backend/SavedData/AppDataRegistry.swift:289`
- StoreDisk: `Backend/Store/StoreDisk.swift:32`
- Work.Lane: `Backend/Work/Work.swift:38`

### year (10 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:60`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:116`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:6`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:30`
- FileTags: `Core/Library/FileTags.swift:11`
- LibraryFirstScreen.Tile: `Backend/Store/LibraryFirstScreen.swift:11`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:22`
- MediaItem: `Core/Models/MusicModels.swift:34`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:77`
- OnlineVideo: `Backend/Search/SearchProvider.swift:126`
