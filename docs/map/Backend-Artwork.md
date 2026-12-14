# Backend-Artwork

Folder `Backroom/Backend/Artwork`: 13 files, 36 types, 224 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Artwork (21), Backend-Work (11), Core-Shared (11), Core-Models (7), Backend-Store (6), Backend-Support (6), Backend-Library (5), Backend-Playback (5), Core-Support (5), Backend-Modules (4), Backend-Search (4), Backend-Settings (3), Debug (3), Backend-SavedData (2), Core-Library (2), Backend-Lyrics (1), Backend-State (1), Core-Tracker (1), Views-Shared (1).

Its types are used from: Backend-Library (6), Views-Album (6), Views-NowPlaying (6), Views-Library (5), Backend-Search (4), Views-Shared (4), Backend-Playback (3), Views-Artist (3), Views-Settings (3), App (2), Backend-Create (1), Backend-History (1), Backend-Lyrics (1), Backend-Modules (1), Views-MCUIHost (1), Views-QueueTab (1), Views-Social (1), Vitrine (1).

## Files

- `Backend/Artwork/AnimatedArtworkService.swift`: AnimatedArtworkService
- `Backend/Artwork/ArtworkCache.swift`: ArtworkCache, ArtworkDiary
- `Backend/Artwork/ArtworkDownload.swift`: ArtworkDownload
- `Backend/Artwork/ArtworkStore.swift`: ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions
- `Backend/Artwork/BakeSelfTest.swift`: BakeSelfTest
- `Backend/Artwork/CoverColors.swift`: CoverColors
- `Backend/Artwork/Covers.swift`: CoverPicture, CoverSlot, Covers, Covers (extension)
- `Backend/Artwork/ImageStore.swift`: ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, ImageStore (extension), ImageVariant
- `Backend/Artwork/LockScreenSlot.swift`: LockScreenSlot
- `Backend/Artwork/LyricClipRenderer.swift`: LyricClipRenderer, LyricClipRenderer.ClipResult
- `Backend/Artwork/LyricVideoRenderer.swift`: CMSampleBuffer (extension), LyricVideoRenderer, LyricVideoRenderer.Background, LyricVideoRenderer.Background (extension), LyricVideoRenderer.CancellationHandle
- `Backend/Artwork/LyricVideoStore.swift`: LyricVideoStore
- `Backend/Artwork/NowPlayingArtwork.swift`: NowPlayingAnimatedArtwork, NowPlayingArtwork, NowPlayingArtworkStore

## Types

### AnimatedArtworkService (class)

Declared: `Backend/Artwork/AnimatedArtworkService.swift:7`

Used by 5 files: `Backend/Artwork/BakeSelfTest.swift` 2, `Backend/Artwork/Covers.swift` 10, `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 4

Uses: AddressCheck, ArtworkDownload, ArtworkLimits, ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown, ArtworkLoader, CacheMisses, FileDefaults, FolderTrim, FreezeLog.Saved, Hashing, ITunesProvider, Locked, MediaItem, ModSettings, ModuleEngine, ModuleInfo, ModuleRegistry, ModuleRoles, MusicBackend, NetworkPath, NowPlayingAnimatedArtwork, PlaybackCoordinator, Store, StoreKey, StorePolicy, Work

- `static let shared` (Backend/Artwork/AnimatedArtworkService.swift:8)
- `nonisolated static var motionFolder: URL` (Backend/Artwork/AnimatedArtworkService.swift:53)
- `nonisolated static func motionFile(_ name: String, checked: Bool = true) -> URL` (Backend/Artwork/AnimatedArtworkService.swift:60)
- `func cachedArtwork(for track: MediaItem) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/AnimatedArtworkService.swift:79)
- `func motionAssetURL(for track: MediaItem) -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:88)
- `func prepare(for track: MediaItem) async` (Backend/Artwork/AnimatedArtworkService.swift:127)
- `func forget(moduleID: String, servedMotion: Bool?)` (Backend/Artwork/AnimatedArtworkService.swift:292)
- `func forgetMisses()` (Backend/Artwork/AnimatedArtworkService.swift:317)
- `func cachedAlbumMotionVideo(albumTitle: String, artist: String, type: String = "square") -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:339)
- `nonisolated static func checkedMotion(_ name: String) async -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:371)
- `nonisolated static func sweepMotionFiles() async` (Backend/Artwork/AnimatedArtworkService.swift:394)
- `func albumMotionVideo(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil) async -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:420)

### ArtworkCache (class)

Declared: `Backend/Artwork/ArtworkCache.swift:5`

Used by 1 files: `Backend/Artwork/Covers.swift` 5

Uses: ArtworkDiary, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, PictureAddress, Work

- `static let shared` (Backend/Artwork/ArtworkCache.swift:6)
- `nonisolated static func pixels(for points: CGFloat) -> Int` (Backend/Artwork/ArtworkCache.swift:10)
- `nonisolated static func source(_ url: URL) -> ImageSource` (Backend/Artwork/ArtworkCache.swift:14)
- `nonisolated static func key(_ url: URL, pixels: Int) -> ImageKey` (Backend/Artwork/ArtworkCache.swift:18)
- `func image(for url: URL?) -> UIImage?` (Backend/Artwork/ArtworkCache.swift:22)
- `func isCached(_ url: URL, minPixels: Int) -> Bool` (Backend/Artwork/ArtworkCache.swift:35)
- `func remember(_ url: URL, pixels: Int, keepsOnDisk: Bool = false) async` (Backend/Artwork/ArtworkCache.swift:39)
- `func loadInOrder(_ urls: [URL], pixels: Int)` (Backend/Artwork/ArtworkCache.swift:50)
- `func prefetch(_ urls: [URL], pixels: Int) async` (Backend/Artwork/ArtworkCache.swift:70)

### ArtworkDiary (enum)

Declared: `Backend/Artwork/ArtworkCache.swift:102`

Used by 5 files: `Backend/Artwork/BakeSelfTest.swift` 4, `Backend/Artwork/Covers.swift` 4, `Backend/Artwork/LyricClipRenderer.swift` 7, `Backend/Artwork/LyricVideoRenderer.swift` 18, `Backend/Artwork/LyricVideoStore.swift` 19

Uses: ArtworkCache, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, PictureAddress, Work

- `static func note(_ message: String)` (Backend/Artwork/ArtworkCache.swift:111)

### ArtworkDownload (enum)

Declared: `Backend/Artwork/ArtworkDownload.swift:3`

Used by 5 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/ImageStore.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 1

Uses: ArtworkLimits, BoundedFetch

- `static func data(for request: URLRequest, limit: Int) async -> Data?` (Backend/Artwork/ArtworkDownload.swift:4)
- `static func outcome(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool = false) async -> ArtworkLimits.Outcome` (Backend/Artwork/ArtworkDownload.swift:8)

### ArtworkStore (enum)

Declared: `Backend/Artwork/ArtworkStore.swift:3`

Used by 2 files: `Backend/Artwork/Covers.swift` 23, `Backend/Artwork/NowPlayingArtwork.swift` 1

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `static var artworkFolder: URL` (Backend/Artwork/ArtworkStore.swift:4)
- `static var artworkRegistryURL: URL` (Backend/Artwork/ArtworkStore.swift:8)
- `static var artworkChoicesURL: URL` (Backend/Artwork/ArtworkStore.swift:12)
- `static func storeSlotArtwork(data: Data, key: String, disc: Int, ext: String? = nil) -> URL?` (Backend/Artwork/ArtworkStore.swift:90)
- `static func storeFileArtwork(data: Data, for path: String) -> URL?` (Backend/Artwork/ArtworkStore.swift:102)
- `static func rebasedArtworkURL(_ url: URL?) -> URL?` (Backend/Artwork/ArtworkStore.swift:111)
- `static func fetchRemoteArtwork(from url: URL, request asked: URLRequest? = nil) async -> Data?` (Backend/Artwork/ArtworkStore.swift:115)
- `static func albumKey(for item: MediaItem) -> String?` (Backend/Artwork/ArtworkStore.swift:169)
- `nonisolated static func normalizedKeyArtist(for item: MediaItem) -> String` (Backend/Artwork/ArtworkStore.swift:178)
- `static func reconcileArtwork(_ entries: [String: CoverSlot]) -> [String: CoverSlot]` (Backend/Artwork/ArtworkStore.swift:193)
- `static func albumKey(title: String, artist: String) -> String` (Backend/Artwork/ArtworkStore.swift:331)
- `static func albumKey(title: String) -> String` (Backend/Artwork/ArtworkStore.swift:336)
- `static func applyArtworkPass() -> Bool` (Backend/Artwork/ArtworkStore.swift:341)
- `static func chooseDiscArtwork(albumKey: String, disc: Int, contentID: String?) -> Bool` (Backend/Artwork/ArtworkStore.swift:355)
- `static func albumViewDiscs() -> [String: Int]` (Backend/Artwork/ArtworkStore.swift:369)
- `static func setAlbumViewDisc(albumKey: String, disc: Int)` (Backend/Artwork/ArtworkStore.swift:373)
- `static func artworkChoicesModel() -> [AlbumArtworkOptions]` (Backend/Artwork/ArtworkStore.swift:412)
- `static func removable(_ files: [URL], holders: CoverHolders, regenerating: Bool) -> [URL]` (Backend/Artwork/ArtworkStore.swift:476)
- `static func automaticContent(_ rows: [CoverRow], bytes: (String) -> Int) -> String?` (Backend/Artwork/ArtworkStore.swift:558)
- `static func removeUnreferencedArtwork()` (Backend/Artwork/ArtworkStore.swift:568)
- `static func ensureFolderExists()` (Backend/Artwork/ArtworkStore.swift:576)
- `static func wipeExtractedFiles()` (Backend/Artwork/ArtworkStore.swift:582)

### ArtworkStore.AlbumArtworkOptions (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:400`

Used by 1 files: `Backend/Artwork/Covers.swift` 1

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var id: String` (Backend/Artwork/ArtworkStore.swift:401)
- `let key: String` (Backend/Artwork/ArtworkStore.swift:402)
- `let title: String` (Backend/Artwork/ArtworkStore.swift:403)
- `let albumViewDisc: Int` (Backend/Artwork/ArtworkStore.swift:404)
- `let discs: [DiscArtworkOptions]` (Backend/Artwork/ArtworkStore.swift:405)
- `var hasChoices: Bool` (Backend/Artwork/ArtworkStore.swift:407)

### ArtworkStore.ArtworkAlbumRecord (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:28`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let key: String` (Backend/Artwork/ArtworkStore.swift:29)
- `let title: String` (Backend/Artwork/ArtworkStore.swift:30)
- `var discs: [ArtworkDiscRecord]` (Backend/Artwork/ArtworkStore.swift:31)

### ArtworkStore.ArtworkCandidate (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:16`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let contentID: String` (Backend/Artwork/ArtworkStore.swift:17)
- `let ext: String` (Backend/Artwork/ArtworkStore.swift:18)
- `let byteCount: Int` (Backend/Artwork/ArtworkStore.swift:19)
- `var rows: Int` (Backend/Artwork/ArtworkStore.swift:20)

### ArtworkStore.ArtworkChoices (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:34`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var albumViewDisc: [String: Int]` (Backend/Artwork/ArtworkStore.swift:35)
- `var discAssignments: [String: [Int: String]]` (Backend/Artwork/ArtworkStore.swift:36)

### ArtworkStore.ArtworkDiscRecord (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:23`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let disc: Int` (Backend/Artwork/ArtworkStore.swift:24)
- `var candidates: [ArtworkCandidate]` (Backend/Artwork/ArtworkStore.swift:25)

### ArtworkStore.ArtworkOption (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:384`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var id: String` (Backend/Artwork/ArtworkStore.swift:385)
- `let contentID: String` (Backend/Artwork/ArtworkStore.swift:386)
- `let fileURL: URL?` (Backend/Artwork/ArtworkStore.swift:387)
- `let byteCount: Int` (Backend/Artwork/ArtworkStore.swift:388)
- `let rows: Int` (Backend/Artwork/ArtworkStore.swift:389)

### ArtworkStore.CoverHolders (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:462`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var rows: [URL?]` (Backend/Artwork/ArtworkStore.swift:463)
- `var registry: [String: ArtworkAlbumRecord]` (Backend/Artwork/ArtworkStore.swift:464)
- `var userFiles: [URL?]` (Backend/Artwork/ArtworkStore.swift:465)
- `var assigned: Set<String>` (Backend/Artwork/ArtworkStore.swift:466)

### ArtworkStore.CoverRow (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:553`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.DiscArtworkOptions, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let current: String` (Backend/Artwork/ArtworkStore.swift:554)
- `let original: String?` (Backend/Artwork/ArtworkStore.swift:555)

### ArtworkStore.DiscArtworkOptions (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:392`

Used by 1 files: `Backend/Artwork/Covers.swift` 1

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, CoverSlot, DatabaseStore, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var id: Int` (Backend/Artwork/ArtworkStore.swift:393)
- `let disc: Int` (Backend/Artwork/ArtworkStore.swift:394)
- `let currentContentID: String?` (Backend/Artwork/ArtworkStore.swift:395)
- `let assignedContentID: String?` (Backend/Artwork/ArtworkStore.swift:396)
- `let options: [ArtworkOption]` (Backend/Artwork/ArtworkStore.swift:397)

### BakeSelfTest (enum)

Declared: `Backend/Artwork/BakeSelfTest.swift:3`

Used by 1 files: `Backend/Artwork/Covers.swift` 1

Uses: AnimatedArtworkService, ArtworkDiary, DatabaseStore, LyricLine, LyricVideoRenderer, LyricVideoRenderer.Background, LyricVideoRenderer.CancellationHandle

- `static func runIfFlagged() async` (Backend/Artwork/BakeSelfTest.swift:4)

### CoverColors (class)

Declared: `Backend/Artwork/CoverColors.swift:4`

Used by 1 files: `Backend/Artwork/Covers.swift` 2

Uses: CoverShade, Covers, Store, StoreGone, StorePolicy, Work

- `static let shared` (Backend/Artwork/CoverColors.swift:5)
- `private(set) var version` (Backend/Artwork/CoverColors.swift:7)
- `func shade(for url: URL?) -> CoverShade?` (Backend/Artwork/CoverColors.swift:17)
- `func warm(_ urls: [URL?])` (Backend/Artwork/CoverColors.swift:22)
- `nonisolated static func read(_ path: String) -> CoverShade?` (Backend/Artwork/CoverColors.swift:45)

### CoverPicture (struct)

Declared: `Backend/Artwork/Covers.swift:5`; extended: `Views/Shared/ArtworkView.swift:367`

Used by 2 files: `Views/Album/AlbumBackdrop.swift` 2, `Views/Artist/OnlineArtistView.swift` 1

Uses: AnimatedArtworkService, ArtworkCache, ArtworkDiary, ArtworkLimits, ArtworkLoader, ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions, ArtworkView, BakeSelfTest, BoxRowPlace, CacheRow, CoverColors, CoverSlot, Covers, Design, Design.List, Design.Shared, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, LibraryState, LockScreenSlot, LyricVideoStore, MediaItem, NowPlayingArtworkStore, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureEdge, PictureFit, SongCover, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let payload: ImagePayload` (Backend/Artwork/Covers.swift:6)
- `init?(_ payload: ImagePayload?)` (Backend/Artwork/Covers.swift:8)
- `init(made object: AnyObject, cost: Int)` (Backend/Artwork/Covers.swift:13)
- `var made: AnyObject` (Backend/Artwork/Covers.swift:17)
- `var uiImage: UIImage?` (Views/Shared/ArtworkView.swift:368)
- `init?(drawn image: UIImage?)` (Views/Shared/ArtworkView.swift:370)

### CoverSlot (struct)

Declared: `Backend/Artwork/Covers.swift:22`

Used by 2 files: `Backend/Artwork/ArtworkStore.swift` 5, `Backend/Library/LibraryScanner.swift` 1

Uses: AnimatedArtworkService, ArtworkCache, ArtworkDiary, ArtworkLimits, ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions, BakeSelfTest, CacheRow, CoverColors, CoverPicture, Covers, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, LibraryState, LockScreenSlot, LyricVideoStore, MediaItem, NowPlayingArtworkStore, PictureAddress, SongCover, SongCover.Shown, Work

- `var item: MediaItem` (Backend/Artwork/Covers.swift:23)
- `var originalCover: String?` (Backend/Artwork/Covers.swift:24)

### Covers (enum)

Declared: `Backend/Artwork/Covers.swift:28`; extended: `Backend/Artwork/Covers.swift:154`, `Backend/Artwork/Covers.swift:182`, `Backend/Artwork/Covers.swift:295`

Used by 45 files: `App/BackroomApp.swift` 2, `App/ContentView.swift` 4, `Backend/Artwork/CoverColors.swift` 1, `Backend/Artwork/ImageStore.swift` 1, `Backend/Create/OwnAvatar.swift` 1, `Backend/History/PlayHistory.swift` 1, `Backend/Library/DatabaseStore.swift` 5, `Backend/Library/LibraryScanner.swift` 4, `Backend/Library/MediaLibrary.swift` 6, `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Library/PlayHistoryStore.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 2, `Backend/Playback/MusicBackend.swift` 5, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 2, `Backend/Playback/PlaybackCoordinator.swift` 2, `Backend/Search/AlbumFactsStore.swift` 4, `Backend/Search/ArtistPhotos.swift` 2, `Backend/Search/SearchProvider.swift` 1, `Backend/Search/SearchService.swift` 2, `Views/Album/AlbumBackdrop.swift` 5, `Views/Album/AlbumDrawClock.swift` 3, `Views/Album/AlbumEditPanel.swift` 2, `Views/Album/AlbumZoomPush.swift` 2, `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView.swift` 8, `Views/Library/FavoritesView.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 2, `Views/Library/LibraryListsView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/MCUIHost/BackroomController.swift` 1, `Views/NowPlaying/FlightVideo.swift` 1, `Views/NowPlaying/NativeMorphDriver.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/QueueTab/QueueFileRows.swift` 3, `Views/Settings/ArchiveView.swift` 2, `Views/Settings/ArtworkManagerView.swift` 9, `Views/Settings/BackendSettingsView.swift` 2, `Views/Shared/AnimatedCover.swift` 4, `Views/Shared/ArtworkView.swift` 20, `Views/Shared/AvatarImage.swift` 2, `Views/Social/SongShareSheet.swift` 2, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: AnimatedArtworkService, ArtworkCache, ArtworkDiary, ArtworkLimits, ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions, BakeSelfTest, CacheRow, CoverColors, CoverPicture, CoverSlot, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, LibraryState, LockScreenSlot, LyricVideoStore, MediaItem, NowPlayingArtworkStore, PictureAddress, SongCover, SongCover.Shown, Work

- `static func shown(for song: MediaItem, audioGone: Bool? = nil) -> SongCover.Shown` (Backend/Artwork/Covers.swift:29)
- `static var colors: CoverColors` (Backend/Artwork/Covers.swift:35)
- `nonisolated static func settle(_ songs: [String: CoverSlot]) -> [String: CoverSlot]` (Backend/Artwork/Covers.swift:38)
- `nonisolated static func sweepUnheld()` (Backend/Artwork/Covers.swift:43)
- `nonisolated static func makeFolder()` (Backend/Artwork/Covers.swift:48)
- `nonisolated static func listCover(_ songs: [MediaItem]) -> URL?` (Backend/Artwork/Covers.swift:52)
- `nonisolated static func pixels(points: CGFloat) -> Int` (Backend/Artwork/Covers.swift:56)
- `nonisolated static func image(_ url: URL?, pixels: Int) -> CoverPicture?` (Backend/Artwork/Covers.swift:60)
- `nonisolated static func has(_ url: URL, pixels: Int) -> Bool` (Backend/Artwork/Covers.swift:68)
- `static func load(_ url: URL?, pixels: Int, keepsOnDisk: Bool = false) async -> CoverPicture?` (Backend/Artwork/Covers.swift:75)
- `static func prefetch(_ urls: [URL], pixels: Int, inOrder: Bool = false) async` (Backend/Artwork/Covers.swift:84)
- `nonisolated static func madeNow(_ key: String, pixels: Int) -> CoverPicture?` (Backend/Artwork/Covers.swift:101)
- `nonisolated static func made(_ key: String, pixels: Int, make: () async -> CoverPicture?) async -> CoverPicture?` (Backend/Artwork/Covers.swift:105)
- `static func motion(for song: MediaItem) async -> URL?` (Backend/Artwork/Covers.swift:156)
- `static func albumMotion(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil) async -> URL?` (Backend/Artwork/Covers.swift:161)
- `static func albumMotionNow(albumTitle: String, artist: String, type: String = "square") -> URL?` (Backend/Artwork/Covers.swift:165)
- `static func forgetMotion(moduleID: String, servedMotion: Bool?)` (Backend/Artwork/Covers.swift:169)
- `static func forgetMotionMisses()` (Backend/Artwork/Covers.swift:173)
- `nonisolated static func sweepMotionFiles() async` (Backend/Artwork/Covers.swift:177)
- `nonisolated static func keep(_ data: Data?, for song: MediaItem, filePath: String) -> URL?` (Backend/Artwork/Covers.swift:187)
- `nonisolated static func keep(from remote: URL, album: String, disc: Int) async -> URL?` (Backend/Artwork/Covers.swift:195)
- `nonisolated static func keepPicked(album title: String, disc: Int, _ pictures: () async -> [Data]) async -> URL?` (Backend/Artwork/Covers.swift:200)
- `nonisolated static func keptFile(_ url: URL?) -> URL?` (Backend/Artwork/Covers.swift:211)
- `nonisolated static func dropFileCovers()` (Backend/Artwork/Covers.swift:220)
- `nonisolated static func fetch(_ request: URLRequest) async -> Data?` (Backend/Artwork/Covers.swift:224)
- `nonisolated static func rgba(_ picture: Data, side: Int) -> [UInt8]?` (Backend/Artwork/Covers.swift:229)
- `nonisolated static func rgba(file path: String, side: Int, decodedAt pixels: Int) -> [UInt8]?` (Backend/Artwork/Covers.swift:233)
- `static func pastedCover() -> (() async -> Data?)?` (Backend/Artwork/Covers.swift:238)
- `nonisolated static func savedCover(named name: String) -> URL?` (Backend/Artwork/Covers.swift:242)
- `nonisolated static func jpeg(_ data: Data?, side: Int, maxBytes: Int) -> Data?` (Backend/Artwork/Covers.swift:247)
- `nonisolated static func albumKey(for song: MediaItem) -> String?` (Backend/Artwork/Covers.swift:255)
- `nonisolated static func albumKey(title: String, artist: String) -> String` (Backend/Artwork/Covers.swift:259)
- `nonisolated static func albumKey(title: String) -> String` (Backend/Artwork/Covers.swift:263)
- `nonisolated static func albumViewDiscs() -> [String: Int]` (Backend/Artwork/Covers.swift:267)
- `nonisolated static func chooseDiscCover(album: String, disc: Int, contentID: String?) -> Bool` (Backend/Artwork/Covers.swift:272)
- `nonisolated static func setAlbumViewDisc(album: String, disc: Int)` (Backend/Artwork/Covers.swift:276)
- `nonisolated static func albumChoices(key: String? = nil) -> [AlbumChoices]` (Backend/Artwork/Covers.swift:280)
- `nonisolated static func cacheRow() -> CacheRow` (Backend/Artwork/Covers.swift:286)
- `nonisolated static func runBakeSelfTestIfFlagged() async` (Backend/Artwork/Covers.swift:290)
- `static func lockScreenMoving(for song: MediaItem, lyrics: Lyrics?, lyricsPending: Bool, at time: TimeInterval, playing: Bool) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/Covers.swift:299)
- `static func lockScreenStill(for song: MediaItem, lyrics: Lyrics?, at time: TimeInterval) -> MPMediaItemArtwork?` (Backend/Artwork/Covers.swift:325)
- `static func prepareLockScreen(for song: MediaItem) async -> Bool` (Backend/Artwork/Covers.swift:333)
- `static func makeLyricVideo(for song: MediaItem, lyrics: Lyrics, duration: TimeInterval)` (Backend/Artwork/Covers.swift:337)
- `static func keepLyricVideos(playing: MediaItem, next: MediaItem?)` (Backend/Artwork/Covers.swift:344)

### ImageKey (struct)

Declared: `Backend/Artwork/ImageStore.swift:40`

Used by 4 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 3, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/NowPlaying/AppleBackdropView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let source: ImageSource` (Backend/Artwork/ImageStore.swift:41)
- `let pixels: Int` (Backend/Artwork/ImageStore.swift:42)
- `let variant: ImageVariant` (Backend/Artwork/ImageStore.swift:43)

### ImageOrigin (enum)

Declared: `Backend/Artwork/ImageStore.swift:68`

Used by 1 files: `Backend/Artwork/NowPlayingArtwork.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

Cases: disk, decode

- `var shown: String` (Backend/Artwork/ImageStore.swift:71)

### ImagePayload (struct)

Declared: `Backend/Artwork/ImageStore.swift:46`

Used by 5 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 5, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/Shared/ArtworkView.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageKey, ImageOrigin, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let object: AnyObject` (Backend/Artwork/ImageStore.swift:47)
- `let cost: Int` (Backend/Artwork/ImageStore.swift:48)
- `init(_ image: UIImage)` (Backend/Artwork/ImageStore.swift:50)
- `init(object: AnyObject, cost: Int)` (Backend/Artwork/ImageStore.swift:55)
- `var image: UIImage?` (Backend/Artwork/ImageStore.swift:60)
- `static func cost(of image: UIImage) -> Int` (Backend/Artwork/ImageStore.swift:62)

### ImageResult (struct)

Declared: `Backend/Artwork/ImageStore.swift:79`

Used by 3 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 2, `Backend/Artwork/NowPlayingArtwork.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let payload: ImagePayload` (Backend/Artwork/ImageStore.swift:80)
- `let origin: ImageOrigin` (Backend/Artwork/ImageStore.swift:81)
- `init(_ payload: ImagePayload, from origin: ImageOrigin)` (Backend/Artwork/ImageStore.swift:83)

### ImageSource (enum)

Declared: `Backend/Artwork/ImageStore.swift:5`

Used by 3 files: `Backend/Artwork/ArtworkCache.swift` 1, `Backend/Artwork/Covers.swift` 2, `Backend/Artwork/NowPlayingArtwork.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageStore, ImageVariant, Locked, TouchLog, Work

Cases: file, remote, id

- `init(_ url: URL)` (Backend/Artwork/ImageStore.swift:10)
- `var label: String` (Backend/Artwork/ImageStore.swift:14)
- `var subject: ActivitySubject` (Backend/Artwork/ImageStore.swift:22)

### ImageStore (class)

Declared: `Backend/Artwork/ImageStore.swift:89`; extended: `Backend/Artwork/ImageStore.swift:296`

Used by 7 files: `Backend/Artwork/ArtworkCache.swift` 8, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/Covers.swift` 20, `Backend/Artwork/LyricVideoRenderer.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 4, `Backend/Artwork/NowPlayingArtwork.swift` 6, `Views/NowPlaying/AppleBackdropView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageVariant, Locked, TouchLog, Work

- `static let shared: ImageStore` (Backend/Artwork/ImageStore.swift:90)
- `init(costLimit: Int)` (Backend/Artwork/ImageStore.swift:166)
- `func cached(_ key: ImageKey) -> ImagePayload?` (Backend/Artwork/ImageStore.swift:174)
- `var row: CacheRow` (Backend/Artwork/ImageStore.swift:181)
- `func image(_ key: ImageKey) -> UIImage?` (Backend/Artwork/ImageStore.swift:185)
- `func largest(_ source: ImageSource, _ variant: ImageVariant) -> (pixels: Int, payload: ImagePayload)?` (Backend/Artwork/ImageStore.swift:189)
- `func reusable(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> ImagePayload?` (Backend/Artwork/ImageStore.swift:198)
- `func largestPixels(_ source: ImageSource, _ variant: ImageVariant) -> Int?` (Backend/Artwork/ImageStore.swift:206)
- `func isLoading(_ key: ImageKey) -> Bool` (Backend/Artwork/ImageStore.swift:210)
- `func running(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>?` (Backend/Artwork/ImageStore.swift:214)
- `func runningAny(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>?` (Backend/Artwork/ImageStore.swift:221)
- `func put(_ payload: ImagePayload, for key: ImageKey)` (Backend/Artwork/ImageStore.swift:227)
- `func remove(_ source: ImageSource)` (Backend/Artwork/ImageStore.swift:232)
- `func load(_ key: ImageKey, priority: TaskPriority = .userInitiated, _ work: () async -> ImageResult?) async -> ImagePayload?` (Backend/Artwork/ImageStore.swift:247)
- `func start(_ key: ImageKey, priority: TaskPriority = .userInitiated, _ work: () async -> ImageResult?) -> Task<ImagePayload?, Never>` (Backend/Artwork/ImageStore.swift:255)
- `static func decode(_ data: Data, maxPixel: Int) -> UIImage?` (Backend/Artwork/ImageStore.swift:297)
- `static func colors(of data: Data, side: Int) -> [UInt8]?` (Backend/Artwork/ImageStore.swift:302)
- `static func colors(ofFile path: String, side: Int, decodedAt pixels: Int) -> [UInt8]?` (Backend/Artwork/ImageStore.swift:306)
- `static func decodeFile(atPath path: String, maxPixel: Int) -> UIImage?` (Backend/Artwork/ImageStore.swift:322)
- `static func decodeLockScreen(_ data: Data) -> UIImage?` (Backend/Artwork/ImageStore.swift:328)
- `static func decodeLockScreenFile(atPath path: String) -> UIImage?` (Backend/Artwork/ImageStore.swift:332)
- `static func canDecode(_ data: Data) -> Bool` (Backend/Artwork/ImageStore.swift:342)
- `static func savableCover(_ data: Data?) -> Data?` (Backend/Artwork/ImageStore.swift:347)
- `static func pickedCover(_ data: Data?) -> Data?` (Backend/Artwork/ImageStore.swift:352)
- `static func pastedCover() -> (() async -> Data?)?` (Backend/Artwork/ImageStore.swift:360)
- `static func pastedPicture(_ image: UIImage) -> Data?` (Backend/Artwork/ImageStore.swift:372)
- `static func pixelSize(atPath path: String) -> (width: Int, height: Int)?` (Backend/Artwork/ImageStore.swift:384)
- `static func fetchRemote(_ url: URL, request: URLRequest? = nil, maxPixel: Int, keepOnDisk: Bool) async -> (image: UIImage, origin: ImageOrigin)?` (Backend/Artwork/ImageStore.swift:412)

### ImageVariant (enum)

Declared: `Backend/Artwork/ImageStore.swift:31`

Used by: no other file.

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheBook, CacheRow, Covers, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, Locked, TouchLog, Work

Cases: plain, blurredBackdrop, backdropTextures, lockScreen, bar, made

### LockScreenSlot (enum)

Declared: `Backend/Artwork/LockScreenSlot.swift:1`

Used by 1 files: `Backend/Artwork/Covers.swift` 1

Cases: lyricVideo, cover, pendingLyrics, empty

- `static func resolve(motionReady: Bool, lyricsOwn: Bool, lyricsPending: Bool, lyricVideo: () -> Art?, cover: () -> Art?) -> LockScreenSlot` (Backend/Artwork/LockScreenSlot.swift:7)

### LyricClipRenderer (enum)

Declared: `Backend/Artwork/LyricClipRenderer.swift:4`

Used by 1 files: `Backend/Artwork/LyricVideoStore.swift` 26

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, Design.Line, LyricLine, LyricVideoRenderer, LyricVideoRenderer.CancellationHandle, SongLength, Work

- `static func frozenName(trackID: String, bgKey: String, index: Int, lines: [Line]) -> String` (Backend/Artwork/LyricClipRenderer.swift:11)
- `static let size` (Backend/Artwork/LyricClipRenderer.swift:14)
- `static let version` (Backend/Artwork/LyricClipRenderer.swift:15)
- `nonisolated static func safe(_ id: String) -> String` (Backend/Artwork/LyricClipRenderer.swift:20)
- `static let windowTarget: TimeInterval` (Backend/Artwork/LyricClipRenderer.swift:28)
- `static let windowCap: TimeInterval` (Backend/Artwork/LyricClipRenderer.swift:29)
- `nonisolated static func segment(at index: Int, lines: [Line], duration: TimeInterval)` (Backend/Artwork/LyricClipRenderer.swift:31)
- `nonisolated static func clipName(trackID: String, bgKey: String, index: Int, lines: [Line]) -> String` (Backend/Artwork/LyricClipRenderer.swift:60)
- `nonisolated static func fingerprint(_ lines: [Line]) -> String` (Backend/Artwork/LyricClipRenderer.swift:64)
- `static func exportClip(trackID: String, lines: [Line], index: Int, duration: TimeInterval, coverURL: URL?, motion: URL?, folder: URL, cancel: LyricVideoRenderer.CancellationHandle) async -> ClipResult` (Backend/Artwork/LyricClipRenderer.swift:79)
- `nonisolated static func pruneClips(trackID: String, keeping output: URL, in folder: URL)` (Backend/Artwork/LyricClipRenderer.swift:136)
- `nonisolated static func sweepMasters(in folder: URL)` (Backend/Artwork/LyricClipRenderer.swift:152)
- `nonisolated static func motionLineRange(lines: [Line], index: Int, duration: TimeInterval)` (Backend/Artwork/LyricClipRenderer.swift:192)
- `static func freezeFrame(image: CGImage, length: TimeInterval, to output: URL) async -> Bool` (Backend/Artwork/LyricClipRenderer.swift:275)

### LyricClipRenderer.ClipResult (enum)

Declared: `Backend/Artwork/LyricClipRenderer.swift:5`

Used by: no other file.

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, Design.Line, LyricLine, LyricVideoRenderer, LyricVideoRenderer.CancellationHandle, SongLength, Work

Cases: ready, noArt, failed

### LyricVideoRenderer (enum)

Declared: `Backend/Artwork/LyricVideoRenderer.swift:7`

Used by 3 files: `Backend/Artwork/BakeSelfTest.swift` 3, `Backend/Artwork/LyricClipRenderer.swift` 8, `Backend/Artwork/LyricVideoStore.swift` 14

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, ArtworkDownload, ArtworkLimits, ImageStore, Locked, SearchHTTP, SongLength

- `static let size` (Backend/Artwork/LyricVideoRenderer.swift:8)
- `static let fps: Int32` (Backend/Artwork/LyricVideoRenderer.swift:9)
- `nonisolated static func render(lyrics: Lyrics, duration: TimeInterval, background: Background, to destination: URL, cancel: CancellationHandle) async -> (url: URL?, hadArt: Bool)` (Backend/Artwork/LyricVideoRenderer.swift:22)
- `nonisolated static func isPlayableM4V(_ url: URL) -> Bool` (Backend/Artwork/LyricVideoRenderer.swift:203)
- `nonisolated static func timeline(_ lyrics: Lyrics) -> [(time: TimeInterval, text: String, translation: String?)]` (Backend/Artwork/LyricVideoRenderer.swift:226)
- `nonisolated static func frameImage(lines: [(time: TimeInterval, text: String, translation: String?)], at time: TimeInterval, still: CGImage?) -> CGImage?` (Backend/Artwork/LyricVideoRenderer.swift:237)
- `nonisolated static func activeIndex(_ lines: [(time: TimeInterval, text: String, translation: String?)], at time: TimeInterval) -> Int?` (Backend/Artwork/LyricVideoRenderer.swift:578)

### LyricVideoRenderer.Background (enum)

Declared: `Backend/Artwork/LyricVideoRenderer.swift:12`; extended: `Backend/Artwork/LyricVideoRenderer.swift:704`

Used by 1 files: `Backend/Artwork/BakeSelfTest.swift` 1

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, ArtworkDownload, ArtworkLimits, ImageStore, Locked, LyricVideoRenderer.CancellationHandle, SearchHTTP, SongLength

Cases: motion, cover

- `var isMoving: Bool` (Backend/Artwork/LyricVideoRenderer.swift:16)

### LyricVideoRenderer.CancellationHandle (class)

Declared: `Backend/Artwork/LyricVideoRenderer.swift:697`

Used by 3 files: `Backend/Artwork/BakeSelfTest.swift` 1, `Backend/Artwork/LyricClipRenderer.swift` 3, `Backend/Artwork/LyricVideoStore.swift` 2

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, ArtworkDownload, ArtworkLimits, ImageStore, Locked, LyricVideoRenderer.Background, SearchHTTP, SongLength

- `var isCancelled: Bool` (Backend/Artwork/LyricVideoRenderer.swift:699)
- `func cancel()` (Backend/Artwork/LyricVideoRenderer.swift:700)

### LyricVideoStore (class)

Declared: `Backend/Artwork/LyricVideoStore.swift:8`

Used by 1 files: `Backend/Artwork/Covers.swift` 7

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, ArtworkDownload, ArtworkLimits, CacheMisses, Design.Line, FolderTrim, ImageStore, Locked, LyricClipRenderer, LyricVideoRenderer, LyricVideoRenderer.CancellationHandle, LyricsService, MediaItem, ModSettings, MusicBackend, SearchHTTP, SongCover, Work

- `static let shared` (Backend/Artwork/LyricVideoStore.swift:9)
- `func artwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/LyricVideoStore.swift:24)
- `func heldArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/LyricVideoStore.swift:87)
- `func bakeFrozen(trackID: String, bgKey: String, lines: [LyricClipRenderer.Line], index: Int, duration: TimeInterval)` (Backend/Artwork/LyricVideoStore.swift:110)
- `func slotArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?, playing: Bool) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/LyricVideoStore.swift:224)
- `func ownsAnimatedSlot(lyrics: Lyrics?) -> Bool` (Backend/Artwork/LyricVideoStore.swift:231)
- `nonisolated static func coverFile(trackID: String, artURL: URL?, in folder: URL) async -> URL?` (Backend/Artwork/LyricVideoStore.swift:259)
- `func stillArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemArtwork?` (Backend/Artwork/LyricVideoStore.swift:309)
- `func renderUnlessReady(track: MediaItem, lyrics: Lyrics, duration: TimeInterval, motion: URL?)` (Backend/Artwork/LyricVideoStore.swift:366)
- `func cancel(exceptTrackIDs keep: Set<String>)` (Backend/Artwork/LyricVideoStore.swift:467)
- `func preloadNext(track: MediaItem)` (Backend/Artwork/LyricVideoStore.swift:476)

### NowPlayingAnimatedArtwork (enum)

Declared: `Backend/Artwork/NowPlayingArtwork.swift:63`

Used by 1 files: `Backend/Artwork/AnimatedArtworkService.swift` 1

Uses: ArtworkStore, CacheMisses, Design, Design.Shared, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, MediaItem, MusicBackend, NowPlayingArtwork, NowPlayingArtworkStore, SongCover, SongCover.Shown

- `static func make(id: String, preview: UIImage?, video: URL) -> MPMediaItemAnimatedArtwork` (Backend/Artwork/NowPlayingArtwork.swift:64)

### NowPlayingArtwork (enum)

Declared: `Backend/Artwork/NowPlayingArtwork.swift:17`

Used by: no other file.

Uses: ArtworkStore, CacheMisses, Design, Design.Shared, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, MediaItem, MusicBackend, NowPlayingAnimatedArtwork, NowPlayingArtworkStore, SongCover, SongCover.Shown

- `static let maxPixel` (Backend/Artwork/NowPlayingArtwork.swift:18)
- `static func artwork(for image: UIImage, dimmed: Bool = false) -> MPMediaItemArtwork` (Backend/Artwork/NowPlayingArtwork.swift:20)
- `static func render(_ image: UIImage, at requested: CGSize, dimmed: Bool = false) -> UIImage` (Backend/Artwork/NowPlayingArtwork.swift:26)

### NowPlayingArtworkStore (class)

Declared: `Backend/Artwork/NowPlayingArtwork.swift:79`

Used by 1 files: `Backend/Artwork/Covers.swift` 2

Uses: ArtworkStore, CacheMisses, Design, Design.Shared, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, MediaItem, MusicBackend, NowPlayingAnimatedArtwork, NowPlayingArtwork, SongCover, SongCover.Shown

- `static let shared` (Backend/Artwork/NowPlayingArtwork.swift:80)
- `func artwork(for track: MediaItem) -> MPMediaItemArtwork?` (Backend/Artwork/NowPlayingArtwork.swift:92)
- `func prepare(for track: MediaItem) async -> Bool` (Backend/Artwork/NowPlayingArtwork.swift:105)

## Extensions here of types from elsewhere

### CMSampleBuffer (a system type)

Extended in: `Backend/Artwork/LyricVideoRenderer.swift:716`


## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albumKey (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:169`, `Backend/Artwork/ArtworkStore.swift:331`, `Backend/Artwork/ArtworkStore.swift:336`
- Covers: `Backend/Artwork/Covers.swift:255`, `Backend/Artwork/Covers.swift:259`, `Backend/Artwork/Covers.swift:263`

### albumViewDisc (2 types)

- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:404`
- ArtworkStore.ArtworkChoices: `Backend/Artwork/ArtworkStore.swift:35`

### albumViewDiscs (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:369`
- Covers: `Backend/Artwork/Covers.swift:267`

### artwork (8 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:509`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:165`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:10`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:24`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:20`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:92`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:10`
- SettingsSongRow: `Views/Settings/SettingRow.swift:21`

### artworkFolder (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:4`
- SongCover.Facts: `Core/Artwork/SongCover.swift:43`

### byteCount (2 types)

- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:19`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:388`

### cached (10 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:143`
- AlbumQualityScanner: `Backend/Albums/AlbumQuality.swift:39`
- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:113`
- ArtistPageLink: `Backend/Search/SearchService.swift:861`
- ArtistPhotos: `Backend/Search/ArtistPhotos.swift:20`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:38`
- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:174`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:13`
- Store: `Backend/Store/Cache.swift:95`

### canDecode (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:13`
- ImageStore: `Backend/Artwork/ImageStore.swift:342`

### cancel (8 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:75`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- Debounce: `Core/Work/Debounce.swift:31`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:467`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:616`

### candidates (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:25`
- LyricsService: `Backend/Lyrics/LyricsService.swift:154`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:67`

### colors (5 types)

- Covers: `Backend/Artwork/Covers.swift:35`
- ImageStore: `Backend/Artwork/ImageStore.swift:302`, `Backend/Artwork/ImageStore.swift:306`
- SocialConfetti: `Views/Social/SocialRecapReveal.swift:113`
- SocialMedal: `Views/Social/SocialRecapReveal.swift:5`
- SocialSong: `Views/Social/SocialSample.swift:21`

### contentID (2 types)

- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:17`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:386`

### current (18 types)

- AppStorageSizes: `Backend/Support/StorageBreakdown.swift:117`
- ArtworkStore.CoverRow: `Backend/Artwork/ArtworkStore.swift:554`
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
- SheetSpike: `Debug/LaunchHooks.swift:397`
- SocialGhost: `Views/Social/SocialProfile.swift:295`
- StoreLoad: `Backend/Store/Cache.swift:45`
- SystemVolume: `Backend/Playback/SystemVolume.swift:46`
- TourController: `Views/Onboarding/Tour.swift:95`
- VersionRow: `Views/History/PlaylistHistoryView.swift:142`

### data (5 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:4`
- BoundedFetch: `Backend/Support/BoundedFetch.swift:10`
- BoundedIntake.Outcome: `Core/Shared/BoundedIntake.swift:57`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### disc (4 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:394`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`
- SongShown: `Core/SongState/SongState.swift:38`

### discs (2 types)

- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:405`
- ArtworkStore.ArtworkAlbumRecord: `Backend/Artwork/ArtworkStore.swift:31`

### fetch (3 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:127`
- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:197`
- Covers: `Backend/Artwork/Covers.swift:224`

### fileURL (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:94`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:387`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### fingerprint (3 types)

- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:64`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:391`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:111`

### forget (6 types)

- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:157`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:57`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:176`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`

### image (20 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:22`
- Covers: `Backend/Artwork/Covers.swift:60`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Artwork/ImageStore.swift:60`
- ImageStore: `Backend/Artwork/ImageStore.swift:185`
- LongPressTip: `Views/Onboarding/Tips.swift:80`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:43`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:73`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:66`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:52`
- LyricsStarTip: `Views/Onboarding/Tips.swift:59`
- MiniBarTip: `Views/Onboarding/Tips.swift:15`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:22`
- ProfileQR: `Views/Social/SocialProfileCode.swift:7`
- QualityTip: `Views/Onboarding/Tips.swift:94`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:36`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:101`
- TipCard: `Views/Onboarding/Tips.swift:181`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:87`

### isLoading (3 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:210`
- Store: `Backend/Store/Cache.swift:111`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

### isMoving (2 types)

- LyricVideoRenderer.Background: `Backend/Artwork/LyricVideoRenderer.swift:16`
- TourController: `Views/Onboarding/Tour.swift:87`

### item (21 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:55`
- ArtistReleaseList.Entry: `Core/Artist/ArtistReleaseList.swift:7`
- CoverSlot: `Backend/Artwork/Covers.swift:23`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:58`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:134`
- HistorySongRow: `Views/History/HistoryPieces.swift:4`
- HistorySongSection: `Views/History/HistorySongSection.swift:37`
- ITunesProvider: `Backend/Search/CatalogProviders.swift:59`
- LibraryPinnedEntry: `Views/Library/LibraryHome.swift:83`
- OfflineDownloadManager.DownloadBatchWrites.PendingRepair: `Backend/Library/OfflineDownloadManager.swift:510`
- PlayHistoryEntry: `Core/Library/PlayHistoryList.swift:5`
- SocialPlay: `Views/Social/SocialSample.swift:97`
- SocialSentSongCard: `Views/Social/SongShareSheet.swift:257`
- SocialSongFind: `Core/Create/SocialSongFind.swift:41`, `Core/Create/SocialSongFind.swift:76`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:23`
- Song: `Backend/Models/Models.swift:64`
- SongCodeCard: `Views/Social/SongShareSheet.swift:217`
- SongShareSheet: `Views/Social/SongShareSheet.swift:6`
- Toast: `Views/Shared/Toast.swift:26`
- TrackerSongs: `Views/Trackers/TrackerSongs.swift:10`
- UpNextRow: `Views/NowPlaying/UpNextList.swift:227`

### keep (6 types)

- Covers: `Backend/Artwork/Covers.swift:187`, `Backend/Artwork/Covers.swift:195`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:162`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:129`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:163`

### label (25 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:661`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- DownloadBatchSnapshot: `Core/Downloads/DownloadBatchSnapshot.swift:5`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Artwork/ImageStore.swift:14`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:522`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:175`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:78`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:119`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:109`

### listCover (2 types)

- Covers: `Backend/Artwork/Covers.swift:52`
- SongCover: `Core/Artwork/SongCover.swift:92`

### load (17 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:42`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:75`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:247`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:65`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### made (3 types)

- CleanRecord: `Backend/Clean/CleanLibrary.swift:11`
- CoverPicture: `Backend/Artwork/Covers.swift:17`
- Covers: `Backend/Artwork/Covers.swift:105`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:154`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:26`

### motion (4 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:251`
- BarWatch: `Core/Shared/BarMotion.swift:59`
- Covers: `Backend/Artwork/Covers.swift:156`
- Toast: `Views/Shared/Toast.swift:10`

### note (6 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:111`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`

### object (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:63`
- ImagePayload: `Backend/Artwork/ImageStore.swift:47`
- LaunchHooks: `Debug/LaunchHooks.swift:45`

### options (3 types)

- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:397`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:230`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:29`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Artwork/ImageStore.swift:81`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:140`

### originalCover (2 types)

- CoverSlot: `Backend/Artwork/Covers.swift:24`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:60`

### outcome (4 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:8`
- BoundedFetch.Answer: `Backend/Support/BoundedFetch.swift:5`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`

### pastedCover (3 types)

- AlbumEdits: `Views/Album/AlbumEditPanel.swift:14`
- Covers: `Backend/Artwork/Covers.swift:238`
- ImageStore: `Backend/Artwork/ImageStore.swift:360`

### payload (2 types)

- CoverPicture: `Backend/Artwork/Covers.swift:6`
- ImageResult: `Backend/Artwork/ImageStore.swift:80`

### pixels (5 types)

- ArtistLogo: `Backend/Search/SearchProvider.swift:119`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:10`
- Covers: `Backend/Artwork/Covers.swift:56`
- ImageKey: `Backend/Artwork/ImageStore.swift:42`
- PictureAddress: `Core/Artwork/PictureAddress.swift:13`

### prefetch (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:70`
- Covers: `Backend/Artwork/Covers.swift:84`
- LyricsService: `Backend/Lyrics/LyricsService.swift:91`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:112`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:148`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:15`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:346`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:105`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### put (5 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Artwork/ImageStore.swift:227`
- Shelf: `Backend/Store/Cache.swift:303`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:163`

### read (10 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:54`
- CleanAudio: `Backend/Clean/CleanAudio.swift:26`
- CoverColors: `Backend/Artwork/CoverColors.swift:45`
- FLACTags: `Core/AudioFiles/FLACTags.swift:53`
- KeychainStore: `Backend/Support/KeychainStore.swift:114`
- LaunchSwitch: `Views/NowPlaying/NowPlayingHost.swift:7`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:9`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:40`
- StoreDisk: `Backend/Store/StoreDisk.swift:20`
- Work.Lane: `Backend/Work/Work.swift:56`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:39`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:128`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:74`

### remove (14 types)

- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:232`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- OwnCopies: `Backend/Downloads/OwnCopies.swift:26`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:140`
- SavedFolderFiles: `Backend/SavedData/SavedFolder.swift:144`
- Shelf: `Backend/Store/Cache.swift:318`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### render (3 types)

- CleanMixer: `Backend/Clean/CleanAudio.swift:315`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:22`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:26`

### resolve (4 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:304`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`

### row (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- ImageStore: `Backend/Artwork/ImageStore.swift:181`
- SocialChartRow: `Views/Social/SocialProfile.swift:690`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

### rows (19 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:11`
- AppleStoreLookup: `Backend/Search/AppleStoreLookup.swift:44`
- ArtistCatalogView.EraDownloadConfirm: `Views/Trackers/ArtistCatalogView.swift:82`
- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:20`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:389`
- ArtworkStore.CoverHolders: `Backend/Artwork/ArtworkStore.swift:463`
- CacheBook: `Backend/Support/WorkActivity.swift:233`
- CatalogMerge.Merged: `Backend/Search/CatalogMerge.swift:5`
- CatalogRegroup: `Views/Trackers/ArtistCatalogRegroup.swift:34`
- CatalogRegroup.EraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:14`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:6`
- CatalogRegroup.PlayableEraGroup: `Views/Trackers/ArtistCatalogRegroup.swift:22`
- LibraryImportFile: `Core/Import/LibraryImportFile.swift:116`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:28`
- Song: `Backend/Models/Models.swift:66`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### running (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:69`
- ActivityFeed: `Backend/Support/WorkActivity.swift:243`
- ImageStore: `Backend/Artwork/ImageStore.swift:214`

### segment (2 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:8`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:31`

### setAlbumViewDisc (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:373`
- Covers: `Backend/Artwork/Covers.swift:276`

### settle (2 types)

- ActionWheel: `Views/Album/AlbumActionRow.swift:233`
- Covers: `Backend/Artwork/Covers.swift:38`

### shade (3 types)

- AlbumSortKeys: `Core/Library/AlbumOrder.swift:119`
- CoverColors: `Backend/Artwork/CoverColors.swift:17`
- PageDotsPlacement: `Core/Library/PageDotsPlacement.swift:14`

### shown (25 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:73`
- AlbumDownloads: `Backend/Downloads/Downloads.swift:58`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:361`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:29`
- DownloadJobRows: `Core/Downloads/DownloadJobRows.swift:18`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Artwork/ImageStore.swift:71`
- LibrarySongRow: `Views/Library/LibraryHome.swift:486`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- RowDownloadAccessory: `Views/Album/AlbumRowDownloads.swift:232`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- SongRow: `Views/Album/AlbumSongRow.swift:10`
- SwipePreview: `Views/NowPlaying/LNPopupSkipInstaller.swift:19`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### size (22 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1137`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:154`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:36`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:369`
- FolderTrim.Entry: `Core/Artwork/FolderTrim.swift:6`
- IconBox: `Views/Shared/IconBox.swift:14`
- InitialLetter: `Core/Shared/InitialLetter.swift:9`
- ItemDelta: `Core/History/HistoryModels.swift:21`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:14`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:8`
- MarqueeText: `Views/NowPlaying/MarqueeText.swift:14`
- MosaicArtworkView: `Views/Library/PlaylistsView.swift:262`
- PanacheUniformBuffer: `Views/NowPlaying/PanacheDirect.swift:112`
- RealFFT: `Backend/Clean/CleanAudio.swift:114`
- ReorderDrag: `Views/Library/LibraryAlbumOrdering.swift:80`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:37`
- StorageBreakdown.Row: `Backend/Support/StorageBreakdown.swift:29`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:8`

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

### subject (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:31`
- ImageSource: `Backend/Artwork/ImageStore.swift:22`

### sweepMotionFiles (2 types)

- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:394`
- Covers: `Backend/Artwork/Covers.swift:177`

### version (15 types)

- CoverColors: `Backend/Artwork/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
- LibraryState: `Backend/State/LibraryState.swift:320`
- LocalArtistSections: `Views/Artist/LocalArtistSections.swift:24`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:15`
- ModuleInfo: `Backend/Modules/ModuleModels.swift:37`
- PlaylistHistoryModel: `Core/History/PlaylistHistoryModel.swift:43`
- ScanDiff.Row: `Core/Library/ScanDiff.swift:6`
- SongComment: `Views/NowPlaying/SongComments.swift:11`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:369`
- StorePolicy: `Backend/Store/Cache.swift:13`
- WorkSafeWords: `Core/Clean/WorkSafeWords.swift:4`

### warm (4 types)

- ArtistPageLink: `Backend/Search/SearchService.swift:882`
- CoverColors: `Backend/Artwork/CoverColors.swift:22`
- SocialPlay: `Views/Social/SocialSample.swift:93`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:27`
