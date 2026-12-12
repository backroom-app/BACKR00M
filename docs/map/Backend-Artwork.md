# Backend-Artwork

Folder `Backroom/Backend/Artwork`: 12 files, 35 types, 214 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Artwork (22), Backend-Work (11), Core-Shared (9), Core-Models (7), Backend-Library (6), Backend-Playback (5), Core-Support (5), Backend-Modules (4), Backend-Search (4), Backend-Support (4), Backend-Settings (3), Backend-Store (3), Debug (3), Backend-SavedData (2), Backend-Lyrics (1), Backend-State (1), Core-Library (1), Core-Tracker (1), Views-Shared (1).

Its types are used from: Backend-Playback (9), Backend-Library (7), Views-Album (7), Views-Artist (7), Views-NowPlaying (7), Backend-Search (6), Views-Settings (5), Views-Library (4), Views-Shared (4), App (3), Backend-Lyrics (3), Views-QueueTab (2), Backend-Create (1), Backend-Modules (1), Backend-Support (1), Views-Social (1), Vitrine (1).

## Files

- `Backend/Artwork/AnimatedArtworkService.swift`: AnimatedArtworkService
- `Backend/Artwork/ArtworkCache.swift`: ArtworkCache, ArtworkDiary
- `Backend/Artwork/ArtworkDownload.swift`: ArtworkDownload, ArtworkDownload.Answer
- `Backend/Artwork/ArtworkStore.swift`: ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions
- `Backend/Artwork/BakeSelfTest.swift`: BakeSelfTest
- `Backend/Artwork/Covers.swift`: CoverPicture, Covers, Covers (extension)
- `Backend/Artwork/ImageStore.swift`: ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, ImageStore (extension), ImageVariant
- `Backend/Artwork/LockScreenSlot.swift`: LockScreenSlot
- `Backend/Artwork/LyricClipRenderer.swift`: LyricClipRenderer, LyricClipRenderer.ClipResult
- `Backend/Artwork/LyricVideoRenderer.swift`: CMSampleBuffer (extension), LyricVideoRenderer, LyricVideoRenderer.Background, LyricVideoRenderer.Background (extension), LyricVideoRenderer.CancellationHandle
- `Backend/Artwork/LyricVideoStore.swift`: LyricVideoStore
- `Backend/Artwork/NowPlayingArtwork.swift`: NowPlayingAnimatedArtwork, NowPlayingArtwork, NowPlayingArtworkStore

## Types

### AnimatedArtworkService (class)

Declared: `Backend/Artwork/AnimatedArtworkService.swift:7`

Used by 5 files: `Backend/Artwork/BakeSelfTest.swift` 2, `Backend/Artwork/Covers.swift` 8, `Backend/Artwork/LyricClipRenderer.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 4

Uses: AddressCheck, ArtworkDownload, ArtworkLimits, ArtworkLimits.MotionLeft, ArtworkLimits.MotionReads, ArtworkLimits.MotionShown, ArtworkLoader, FileDefaults, FolderTrim, FreezeLog.Saved, Hashing, ITunesProvider, Locked, MediaItem, ModSettings, ModuleEngine, ModuleInfo, ModuleRegistry, ModuleRoles, MusicBackend, NetworkPath, NowPlayingAnimatedArtwork, PlaybackCoordinator, Store, StoreKey, StorePolicy, Work

- `static let shared` (Backend/Artwork/AnimatedArtworkService.swift:8)
- `nonisolated static var motionFolder: URL` (Backend/Artwork/AnimatedArtworkService.swift:53)
- `nonisolated static func motionFile(_ name: String, checked: Bool = true) -> URL` (Backend/Artwork/AnimatedArtworkService.swift:60)
- `func cachedArtwork(for track: MediaItem) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/AnimatedArtworkService.swift:79)
- `func motionAssetURL(for track: MediaItem) -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:88)
- `func prepare(for track: MediaItem) async` (Backend/Artwork/AnimatedArtworkService.swift:127)
- `func forget(moduleID: String, servedMotion: Bool?)` (Backend/Artwork/AnimatedArtworkService.swift:294)
- `func forgetMisses()` (Backend/Artwork/AnimatedArtworkService.swift:315)
- `func cachedAlbumMotionVideo(albumTitle: String, artist: String, type: String = "square") -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:337)
- `nonisolated static func checkedMotion(_ name: String) async -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:369)
- `nonisolated static func sweepMotionFiles() async` (Backend/Artwork/AnimatedArtworkService.swift:392)
- `func albumMotionVideo(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil) async -> URL?` (Backend/Artwork/AnimatedArtworkService.swift:418)

### ArtworkCache (class)

Declared: `Backend/Artwork/ArtworkCache.swift:5`

Used by 1 files: `Backend/Artwork/Covers.swift` 5

Uses: ArtworkDiary, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, PictureAddress, Work

- `static let shared` (Backend/Artwork/ArtworkCache.swift:6)
- `nonisolated static func pixels(for points: CGFloat) -> Int` (Backend/Artwork/ArtworkCache.swift:12)
- `nonisolated static func source(_ url: URL) -> ImageSource` (Backend/Artwork/ArtworkCache.swift:16)
- `nonisolated static func key(_ url: URL, pixels: Int) -> ImageKey` (Backend/Artwork/ArtworkCache.swift:20)
- `func image(for url: URL?) -> UIImage?` (Backend/Artwork/ArtworkCache.swift:24)
- `func isCached(_ url: URL, minPixels: Int) -> Bool` (Backend/Artwork/ArtworkCache.swift:37)
- `func remember(_ url: URL, pixels: Int, keepsOnDisk: Bool = false) async` (Backend/Artwork/ArtworkCache.swift:41)
- `func loadInOrder(_ urls: [URL], pixels: Int)` (Backend/Artwork/ArtworkCache.swift:52)
- `func prefetch(_ urls: [URL], pixels: Int) async` (Backend/Artwork/ArtworkCache.swift:72)

### ArtworkDiary (enum)

Declared: `Backend/Artwork/ArtworkCache.swift:106`

Used by 7 files: `Backend/Artwork/BakeSelfTest.swift` 4, `Backend/Artwork/Covers.swift` 4, `Backend/Artwork/LyricClipRenderer.swift` 7, `Backend/Artwork/LyricVideoRenderer.swift` 18, `Backend/Artwork/LyricVideoStore.swift` 19, `Backend/Lyrics/LyricLockScreenService.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: ArtworkCache, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, PictureAddress, Work

- `static func note(_ message: String)` (Backend/Artwork/ArtworkCache.swift:115)

### ArtworkDownload (enum)

Declared: `Backend/Artwork/ArtworkDownload.swift:3`

Used by 8 files: `Backend/Artwork/AnimatedArtworkService.swift` 1, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/ImageStore.swift` 1, `Backend/Artwork/LyricVideoRenderer.swift` 1, `Backend/Artwork/LyricVideoStore.swift` 1, `Backend/Playback/RangedDownload.swift` 1, `Backend/Search/ArtistPhotos.swift` 2, `Backend/Search/SearchProvider.swift` 1

Uses: ArtworkLimits, ArtworkLimits.Intake, Locked

- `static func data(for request: URLRequest, limit: Int) async -> Data?` (Backend/Artwork/ArtworkDownload.swift:10)
- `static func outcome(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool = false) async -> ArtworkLimits.Outcome` (Backend/Artwork/ArtworkDownload.swift:14)
- `static func answer(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool) async -> Answer` (Backend/Artwork/ArtworkDownload.swift:18)

### ArtworkDownload.Answer (struct)

Declared: `Backend/Artwork/ArtworkDownload.swift:4`

Used by: not traced (another type has the same name).

Uses: ArtworkLimits, ArtworkLimits.Intake, Locked

- `let outcome: ArtworkLimits.Outcome` (Backend/Artwork/ArtworkDownload.swift:5)
- `let status: Int?` (Backend/Artwork/ArtworkDownload.swift:6)
- `let contentRange: String?` (Backend/Artwork/ArtworkDownload.swift:7)

### ArtworkStore (enum)

Declared: `Backend/Artwork/ArtworkStore.swift:3`

Used by 14 files: `Backend/Artwork/Covers.swift` 20, `Backend/Artwork/NowPlayingArtwork.swift` 1, `Backend/Library/DatabaseStore.swift` 6, `Backend/Library/LibraryScanner.swift` 6, `Backend/Library/MediaLibrary.swift` 6, `Backend/Library/OfflineDownloadManager.swift` 3, `Backend/Library/PlayHistoryStore.swift` 2, `Backend/Search/AlbumFactsStore.swift` 5, `Views/Album/AlbumEditPanel.swift` 1, `Views/Library/LibraryAlbumOrdering.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/QueueTab/QueueFileRows.swift` 3, `Views/Settings/ArchiveView.swift` 2, `Views/Settings/ArtworkManagerView.swift` 9

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `static var artworkFolder: URL` (Backend/Artwork/ArtworkStore.swift:4)
- `static var artworkRegistryURL: URL` (Backend/Artwork/ArtworkStore.swift:8)
- `static var artworkChoicesURL: URL` (Backend/Artwork/ArtworkStore.swift:12)
- `static func storeSlotArtwork(data: Data, key: String, disc: Int, ext: String? = nil) -> URL?` (Backend/Artwork/ArtworkStore.swift:90)
- `static func storeFileArtwork(data: Data, for path: String) -> URL?` (Backend/Artwork/ArtworkStore.swift:102)
- `static func rebasedArtworkURL(_ url: URL?) -> URL?` (Backend/Artwork/ArtworkStore.swift:111)
- `static func fetchRemoteArtwork(from url: URL, request asked: URLRequest? = nil) async -> Data?` (Backend/Artwork/ArtworkStore.swift:115)
- `static func albumKey(for item: MediaItem) -> String?` (Backend/Artwork/ArtworkStore.swift:169)
- `nonisolated static func normalizedKeyArtist(for item: MediaItem) -> String` (Backend/Artwork/ArtworkStore.swift:178)
- `static func reconcileArtwork(_ entries: inout [String: DatabaseStore.StoredEntry]) -> Bool` (Backend/Artwork/ArtworkStore.swift:193)
- `static func albumKey(title: String, artist: String) -> String` (Backend/Artwork/ArtworkStore.swift:333)
- `static func albumKey(title: String) -> String` (Backend/Artwork/ArtworkStore.swift:338)
- `static func applyArtworkPass() -> Bool` (Backend/Artwork/ArtworkStore.swift:343)
- `static func chooseDiscArtwork(albumKey: String, disc: Int, contentID: String?) -> Bool` (Backend/Artwork/ArtworkStore.swift:351)
- `static func albumViewDiscs() -> [String: Int]` (Backend/Artwork/ArtworkStore.swift:365)
- `static func setAlbumViewDisc(albumKey: String, disc: Int)` (Backend/Artwork/ArtworkStore.swift:369)
- `static func artworkChoicesModel() -> [AlbumArtworkOptions]` (Backend/Artwork/ArtworkStore.swift:408)
- `static func removable(_ files: [URL], holders: CoverHolders, regenerating: Bool) -> [URL]` (Backend/Artwork/ArtworkStore.swift:472)
- `static func automaticContent(_ rows: [CoverRow], bytes: (String) -> Int) -> String?` (Backend/Artwork/ArtworkStore.swift:554)
- `static func removeUnreferencedArtwork()` (Backend/Artwork/ArtworkStore.swift:564)
- `static func ensureFolderExists()` (Backend/Artwork/ArtworkStore.swift:572)
- `static func wipeExtractedFiles()` (Backend/Artwork/ArtworkStore.swift:578)

### ArtworkStore.AlbumArtworkOptions (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:396`

Used by 3 files: `Backend/Artwork/Covers.swift` 1, `Views/QueueTab/QueueFileRows.swift` 2, `Views/Settings/ArtworkManagerView.swift` 4

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var id: String` (Backend/Artwork/ArtworkStore.swift:397)
- `let key: String` (Backend/Artwork/ArtworkStore.swift:398)
- `let title: String` (Backend/Artwork/ArtworkStore.swift:399)
- `let albumViewDisc: Int` (Backend/Artwork/ArtworkStore.swift:400)
- `let discs: [DiscArtworkOptions]` (Backend/Artwork/ArtworkStore.swift:401)
- `var hasChoices: Bool` (Backend/Artwork/ArtworkStore.swift:403)

### ArtworkStore.ArtworkAlbumRecord (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:28`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let key: String` (Backend/Artwork/ArtworkStore.swift:29)
- `let title: String` (Backend/Artwork/ArtworkStore.swift:30)
- `var discs: [ArtworkDiscRecord]` (Backend/Artwork/ArtworkStore.swift:31)

### ArtworkStore.ArtworkCandidate (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:16`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let contentID: String` (Backend/Artwork/ArtworkStore.swift:17)
- `let ext: String` (Backend/Artwork/ArtworkStore.swift:18)
- `let byteCount: Int` (Backend/Artwork/ArtworkStore.swift:19)
- `var rows: Int` (Backend/Artwork/ArtworkStore.swift:20)

### ArtworkStore.ArtworkChoices (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:34`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var albumViewDisc: [String: Int]` (Backend/Artwork/ArtworkStore.swift:35)
- `var discAssignments: [String: [Int: String]]` (Backend/Artwork/ArtworkStore.swift:36)

### ArtworkStore.ArtworkDiscRecord (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:23`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let disc: Int` (Backend/Artwork/ArtworkStore.swift:24)
- `var candidates: [ArtworkCandidate]` (Backend/Artwork/ArtworkStore.swift:25)

### ArtworkStore.ArtworkOption (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:380`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var id: String` (Backend/Artwork/ArtworkStore.swift:381)
- `let contentID: String` (Backend/Artwork/ArtworkStore.swift:382)
- `let fileURL: URL?` (Backend/Artwork/ArtworkStore.swift:383)
- `let byteCount: Int` (Backend/Artwork/ArtworkStore.swift:384)
- `let rows: Int` (Backend/Artwork/ArtworkStore.swift:385)

### ArtworkStore.CoverHolders (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:458`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverRow, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var rows: [URL?]` (Backend/Artwork/ArtworkStore.swift:459)
- `var registry: [String: ArtworkAlbumRecord]` (Backend/Artwork/ArtworkStore.swift:460)
- `var userFiles: [URL?]` (Backend/Artwork/ArtworkStore.swift:461)
- `var assigned: Set<String>` (Backend/Artwork/ArtworkStore.swift:462)

### ArtworkStore.CoverRow (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:549`

Used by: no other file.

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.DiscArtworkOptions, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `let current: String` (Backend/Artwork/ArtworkStore.swift:550)
- `let original: String?` (Backend/Artwork/ArtworkStore.swift:551)

### ArtworkStore.DiscArtworkOptions (struct)

Declared: `Backend/Artwork/ArtworkStore.swift:388`

Used by 2 files: `Backend/Artwork/Covers.swift` 1, `Views/Settings/ArtworkManagerView.swift` 1

Uses: AddressCheck, AlbumFactsStore, ArtistCredits, ArtworkDownload, ArtworkLimits, ArtworkStore.AlbumArtworkOptions, ArtworkStore.ArtworkAlbumRecord, ArtworkStore.ArtworkCandidate, ArtworkStore.ArtworkChoices, ArtworkStore.ArtworkDiscRecord, ArtworkStore.ArtworkOption, ArtworkStore.CoverHolders, ArtworkStore.CoverRow, DatabaseStore, DatabaseStore.StoredEntry, ImageStore, LibraryScanner, MediaItem, MediaLibrary, PlaylistStore, RegistryPrune, SavedFile, SavedFiles, SongCover, TouchLog, TrackerRules

- `var id: Int` (Backend/Artwork/ArtworkStore.swift:389)
- `let disc: Int` (Backend/Artwork/ArtworkStore.swift:390)
- `let currentContentID: String?` (Backend/Artwork/ArtworkStore.swift:391)
- `let assignedContentID: String?` (Backend/Artwork/ArtworkStore.swift:392)
- `let options: [ArtworkOption]` (Backend/Artwork/ArtworkStore.swift:393)

### BakeSelfTest (enum)

Declared: `Backend/Artwork/BakeSelfTest.swift:3`

Used by 2 files: `App/BackroomApp.swift` 1, `Backend/Artwork/Covers.swift` 1

Uses: AnimatedArtworkService, ArtworkDiary, DatabaseStore, LyricLine, LyricVideoRenderer, LyricVideoRenderer.Background, LyricVideoRenderer.CancellationHandle

- `static func runIfFlagged() async` (Backend/Artwork/BakeSelfTest.swift:4)

### CoverPicture (struct)

Declared: `Backend/Artwork/Covers.swift:5`; extended: `Views/Shared/ArtworkView.swift:367`

Used by 1 files: `Views/Album/AlbumBackdrop.swift` 2

Uses: AnimatedArtworkService, ArtworkCache, ArtworkDiary, ArtworkLimits, ArtworkLoader, ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions, ArtworkView, BakeSelfTest, BoxRowPlace, CacheRow, Covers, Design, Design.List, Design.Shared, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, LibraryState, LockScreenSlot, LyricVideoStore, MediaItem, NowPlayingArtworkStore, Palette, PictureAddress, PictureBoxRow, PictureCard, PictureCardBackground, PictureCardFill, PictureCardLook, PictureCardShape, PictureColumnCard, PictureColumnInset, PictureEdge, PictureFit, SongCover, SongCover.Shown, TrailingSwipeMarker.View, Work

- `let payload: ImagePayload` (Backend/Artwork/Covers.swift:6)
- `init?(_ payload: ImagePayload?)` (Backend/Artwork/Covers.swift:8)
- `init(made object: AnyObject, cost: Int)` (Backend/Artwork/Covers.swift:13)
- `var made: AnyObject` (Backend/Artwork/Covers.swift:17)
- `var uiImage: UIImage?` (Views/Shared/ArtworkView.swift:368)
- `init?(drawn image: UIImage?)` (Views/Shared/ArtworkView.swift:370)

### Covers (enum)

Declared: `Backend/Artwork/Covers.swift:21`; extended: `Backend/Artwork/Covers.swift:129`, `Backend/Artwork/Covers.swift:165`, `Backend/Artwork/Covers.swift:265`

Used by 26 files: `App/BackroomApp.swift` 1, `App/ContentView.swift` 4, `Backend/Create/OwnAvatar.swift` 1, `Backend/Lyrics/LyricLockScreenService.swift` 2, `Backend/Modules/ModuleRegistry.swift` 2, `Backend/Playback/MusicBackend.swift` 4, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Backend/Search/SearchService.swift` 2, `Views/Album/AlbumBackdrop.swift` 5, `Views/Album/AlbumDrawClock.swift` 3, `Views/Album/AlbumZoomPush.swift` 2, `Views/Album/OnlineAlbumView.swift` 1, `Views/Artist/LocalArtistSections.swift` 1, `Views/Artist/OnlineArtistView.swift` 4, `Views/Library/FavoritesView.swift` 1, `Views/Library/OnlinePlaylistView.swift` 1, `Views/Library/PlaylistsView.swift` 1, `Views/NowPlaying/FlightVideo.swift` 1, `Views/NowPlaying/NativeMorphDriver.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 2, `Views/Settings/BackendSettingsView.swift` 2, `Views/Shared/AnimatedCover.swift` 4, `Views/Shared/ArtworkView.swift` 19, `Views/Shared/AvatarImage.swift` 2, `Views/Social/SongShareSheet.swift` 2, `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: AnimatedArtworkService, ArtworkCache, ArtworkDiary, ArtworkLimits, ArtworkStore, ArtworkStore.AlbumArtworkOptions, ArtworkStore.DiscArtworkOptions, BakeSelfTest, CacheRow, CoverPicture, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, LibraryState, LockScreenSlot, LyricVideoStore, MediaItem, NowPlayingArtworkStore, PictureAddress, SongCover, SongCover.Shown, Work

- `static func shown(for song: MediaItem, audioGone: Bool? = nil) -> SongCover.Shown` (Backend/Artwork/Covers.swift:22)
- `nonisolated static func listCover(_ songs: [MediaItem]) -> URL?` (Backend/Artwork/Covers.swift:27)
- `nonisolated static func pixels(points: CGFloat) -> Int` (Backend/Artwork/Covers.swift:31)
- `nonisolated static func image(_ url: URL?, pixels: Int) -> CoverPicture?` (Backend/Artwork/Covers.swift:35)
- `nonisolated static func has(_ url: URL, pixels: Int) -> Bool` (Backend/Artwork/Covers.swift:43)
- `static func load(_ url: URL?, pixels: Int, keepsOnDisk: Bool = false) async -> CoverPicture?` (Backend/Artwork/Covers.swift:50)
- `static func prefetch(_ urls: [URL], pixels: Int, inOrder: Bool = false) async` (Backend/Artwork/Covers.swift:59)
- `nonisolated static func madeNow(_ key: String, pixels: Int) -> CoverPicture?` (Backend/Artwork/Covers.swift:76)
- `nonisolated static func made(_ key: String, pixels: Int, make: () async -> CoverPicture?) async -> CoverPicture?` (Backend/Artwork/Covers.swift:80)
- `static func motion(for song: MediaItem) async -> URL?` (Backend/Artwork/Covers.swift:131)
- `static func motionNow(for song: MediaItem) -> URL?` (Backend/Artwork/Covers.swift:136)
- `static func lockScreenMotion(for song: MediaItem) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/Covers.swift:140)
- `static func albumMotion(albumTitle: String, artist: String, type: String = "square", storeID: String? = nil) async -> URL?` (Backend/Artwork/Covers.swift:144)
- `static func albumMotionNow(albumTitle: String, artist: String, type: String = "square") -> URL?` (Backend/Artwork/Covers.swift:148)
- `static func forgetMotion(moduleID: String, servedMotion: Bool?)` (Backend/Artwork/Covers.swift:152)
- `static func forgetMotionMisses()` (Backend/Artwork/Covers.swift:156)
- `nonisolated static func sweepMotionFiles() async` (Backend/Artwork/Covers.swift:160)
- `nonisolated static func keep(_ data: Data?, for song: MediaItem, filePath: String) -> URL?` (Backend/Artwork/Covers.swift:170)
- `nonisolated static func keep(from remote: URL, album: String, disc: Int) async -> URL?` (Backend/Artwork/Covers.swift:178)
- `nonisolated static func keepPicked(album title: String, disc: Int, _ pictures: () async -> [Data]) async -> URL?` (Backend/Artwork/Covers.swift:183)
- `nonisolated static func keptFile(_ url: URL?) -> URL?` (Backend/Artwork/Covers.swift:194)
- `nonisolated static func dropFileCovers()` (Backend/Artwork/Covers.swift:204)
- `nonisolated static func fetch(_ request: URLRequest) async -> Data?` (Backend/Artwork/Covers.swift:208)
- `nonisolated static func rgba(_ picture: Data, side: Int) -> [UInt8]?` (Backend/Artwork/Covers.swift:213)
- `nonisolated static func jpeg(_ data: Data?, side: Int, maxBytes: Int) -> Data?` (Backend/Artwork/Covers.swift:217)
- `nonisolated static func albumKey(for song: MediaItem) -> String?` (Backend/Artwork/Covers.swift:225)
- `nonisolated static func albumKey(title: String, artist: String) -> String` (Backend/Artwork/Covers.swift:229)
- `nonisolated static func albumKey(title: String) -> String` (Backend/Artwork/Covers.swift:233)
- `nonisolated static func albumViewDiscs() -> [String: Int]` (Backend/Artwork/Covers.swift:237)
- `nonisolated static func chooseDiscCover(album: String, disc: Int, contentID: String?) -> Bool` (Backend/Artwork/Covers.swift:242)
- `nonisolated static func setAlbumViewDisc(album: String, disc: Int)` (Backend/Artwork/Covers.swift:246)
- `nonisolated static func albumChoices(key: String? = nil) -> [AlbumChoices]` (Backend/Artwork/Covers.swift:250)
- `nonisolated static func cacheRow() -> CacheRow` (Backend/Artwork/Covers.swift:256)
- `nonisolated static func runBakeSelfTestIfFlagged() async` (Backend/Artwork/Covers.swift:260)
- `static func lockScreenMoving(for song: MediaItem, lyrics: Lyrics?, lyricsPending: Bool, at time: TimeInterval, playing: Bool) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/Covers.swift:269)
- `static func lockScreenStill(for song: MediaItem, lyrics: Lyrics?, at time: TimeInterval) -> MPMediaItemArtwork?` (Backend/Artwork/Covers.swift:295)
- `static func prepareLockScreen(for song: MediaItem) async -> Bool` (Backend/Artwork/Covers.swift:303)
- `static func makeLyricVideo(for song: MediaItem, lyrics: Lyrics, duration: TimeInterval)` (Backend/Artwork/Covers.swift:307)
- `static func keepLyricVideos(playing: MediaItem, next: MediaItem?)` (Backend/Artwork/Covers.swift:314)

### ImageKey (struct)

Declared: `Backend/Artwork/ImageStore.swift:39`

Used by 5 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 3, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 2, `Views/NowPlaying/AppleBackdropView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let source: ImageSource` (Backend/Artwork/ImageStore.swift:40)
- `let pixels: Int` (Backend/Artwork/ImageStore.swift:41)
- `let variant: ImageVariant` (Backend/Artwork/ImageStore.swift:42)

### ImageOrigin (enum)

Declared: `Backend/Artwork/ImageStore.swift:67`

Used by 1 files: `Backend/Artwork/NowPlayingArtwork.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImagePayload, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

Cases: disk, decode

- `var shown: String` (Backend/Artwork/ImageStore.swift:70)

### ImagePayload (struct)

Declared: `Backend/Artwork/ImageStore.swift:45`

Used by 6 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 5, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 1, `Views/NowPlaying/AppleBackdropView.swift` 1, `Views/Shared/ArtworkView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImageResult, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let object: AnyObject` (Backend/Artwork/ImageStore.swift:46)
- `let cost: Int` (Backend/Artwork/ImageStore.swift:47)
- `init(_ image: UIImage)` (Backend/Artwork/ImageStore.swift:49)
- `init(object: AnyObject, cost: Int)` (Backend/Artwork/ImageStore.swift:54)
- `var image: UIImage?` (Backend/Artwork/ImageStore.swift:59)
- `static func cost(of image: UIImage) -> Int` (Backend/Artwork/ImageStore.swift:61)

### ImageResult (struct)

Declared: `Backend/Artwork/ImageStore.swift:78`

Used by 4 files: `Backend/Artwork/ArtworkCache.swift` 2, `Backend/Artwork/Covers.swift` 2, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageSource, ImageStore, ImageVariant, Locked, TouchLog, Work

- `let payload: ImagePayload` (Backend/Artwork/ImageStore.swift:79)
- `let origin: ImageOrigin` (Backend/Artwork/ImageStore.swift:80)
- `init(_ payload: ImagePayload, from origin: ImageOrigin)` (Backend/Artwork/ImageStore.swift:82)

### ImageSource (enum)

Declared: `Backend/Artwork/ImageStore.swift:4`

Used by 4 files: `Backend/Artwork/ArtworkCache.swift` 1, `Backend/Artwork/Covers.swift` 2, `Backend/Artwork/NowPlayingArtwork.swift` 2, `Views/Artist/OnlineArtistView.swift` 1

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageStore, ImageVariant, Locked, TouchLog, Work

Cases: file, remote, id

- `init(_ url: URL)` (Backend/Artwork/ImageStore.swift:9)
- `var label: String` (Backend/Artwork/ImageStore.swift:13)
- `var subject: ActivitySubject` (Backend/Artwork/ImageStore.swift:21)

### ImageStore (class)

Declared: `Backend/Artwork/ImageStore.swift:88`; extended: `Backend/Artwork/ImageStore.swift:291`

Used by 14 files: `Backend/Artwork/ArtworkCache.swift` 8, `Backend/Artwork/ArtworkStore.swift` 1, `Backend/Artwork/Covers.swift` 18, `Backend/Artwork/LyricVideoRenderer.swift` 2, `Backend/Artwork/LyricVideoStore.swift` 4, `Backend/Artwork/NowPlayingArtwork.swift` 6, `Backend/Library/CoverColors.swift` 1, `Backend/Library/LibraryScanner.swift` 1, `Backend/Search/ArtistPhotos.swift` 1, `Backend/Search/SearchProvider.swift` 1, `Backend/Support/WorkActivity.swift` 1, `Views/Album/AlbumEditPanel.swift` 3, `Views/Artist/OnlineArtistView.swift` 4, `Views/NowPlaying/AppleBackdropView.swift` 2

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageVariant, Locked, TouchLog, Work

- `static let shared` (Backend/Artwork/ImageStore.swift:89)
- `init(costLimit: Int)` (Backend/Artwork/ImageStore.swift:161)
- `func cached(_ key: ImageKey) -> ImagePayload?` (Backend/Artwork/ImageStore.swift:169)
- `var row: CacheRow` (Backend/Artwork/ImageStore.swift:176)
- `func image(_ key: ImageKey) -> UIImage?` (Backend/Artwork/ImageStore.swift:180)
- `func largest(_ source: ImageSource, _ variant: ImageVariant) -> (pixels: Int, payload: ImagePayload)?` (Backend/Artwork/ImageStore.swift:184)
- `func reusable(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> ImagePayload?` (Backend/Artwork/ImageStore.swift:193)
- `func largestPixels(_ source: ImageSource, _ variant: ImageVariant) -> Int?` (Backend/Artwork/ImageStore.swift:201)
- `func isLoading(_ key: ImageKey) -> Bool` (Backend/Artwork/ImageStore.swift:205)
- `func running(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>?` (Backend/Artwork/ImageStore.swift:209)
- `func runningAny(_ source: ImageSource, _ variant: ImageVariant, atLeast pixels: Int) -> Task<ImagePayload?, Never>?` (Backend/Artwork/ImageStore.swift:216)
- `func put(_ payload: ImagePayload, for key: ImageKey)` (Backend/Artwork/ImageStore.swift:222)
- `func remove(_ source: ImageSource)` (Backend/Artwork/ImageStore.swift:227)
- `func load(_ key: ImageKey, priority: TaskPriority = .userInitiated, _ work: () async -> ImageResult?) async -> ImagePayload?` (Backend/Artwork/ImageStore.swift:242)
- `func start(_ key: ImageKey, priority: TaskPriority = .userInitiated, _ work: () async -> ImageResult?) -> Task<ImagePayload?, Never>` (Backend/Artwork/ImageStore.swift:250)
- `static func decode(_ data: Data, maxPixel: Int) -> UIImage?` (Backend/Artwork/ImageStore.swift:292)
- `static func colors(of data: Data, side: Int) -> [UInt8]?` (Backend/Artwork/ImageStore.swift:297)
- `static func decodeFile(atPath path: String, maxPixel: Int) -> UIImage?` (Backend/Artwork/ImageStore.swift:310)
- `static func decodeLockScreen(_ data: Data) -> UIImage?` (Backend/Artwork/ImageStore.swift:316)
- `static func decodeLockScreenFile(atPath path: String) -> UIImage?` (Backend/Artwork/ImageStore.swift:320)
- `static func canDecode(_ data: Data) -> Bool` (Backend/Artwork/ImageStore.swift:330)
- `static func savableCover(_ data: Data?) -> Data?` (Backend/Artwork/ImageStore.swift:335)
- `static func pickedCover(_ data: Data?) -> Data?` (Backend/Artwork/ImageStore.swift:340)
- `static func pastedPicture(_ image: UIImage) -> Data?` (Backend/Artwork/ImageStore.swift:347)
- `static func pixelSize(atPath path: String) -> (width: Int, height: Int)?` (Backend/Artwork/ImageStore.swift:359)
- `static func fetchRemote(_ url: URL, request: URLRequest? = nil, maxPixel: Int, keepOnDisk: Bool) async -> (image: UIImage, origin: ImageOrigin)?` (Backend/Artwork/ImageStore.swift:387)

### ImageVariant (enum)

Declared: `Backend/Artwork/ImageStore.swift:30`

Used by: no other file.

Uses: Activity, ActivitySubject, ArtworkDownload, ArtworkLimits, CacheRow, Hashing, ImageKey, ImageOrigin, ImagePayload, ImageResult, ImageSource, ImageStore, Locked, TouchLog, Work

Cases: plain, blurredBackdrop, backdropTextures, lockScreen, bar, made

### LockScreenSlot (enum)

Declared: `Backend/Artwork/LockScreenSlot.swift:1`

Used by 2 files: `Backend/Artwork/Covers.swift` 1, `Backend/Playback/MusicBackend.swift` 1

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

Used by 4 files: `Backend/Artwork/Covers.swift` 7, `Backend/Lyrics/LyricLockScreenService.swift` 3, `Backend/Playback/MusicBackend.swift` 5, `Backend/Playback/PlaybackCoordinator.swift` 1

Uses: AddressCheck, AnimatedArtworkService, ArtworkDiary, ArtworkDownload, ArtworkLimits, Design.Line, FolderTrim, ImageStore, Locked, LyricClipRenderer, LyricVideoRenderer, LyricVideoRenderer.CancellationHandle, LyricsService, MediaItem, ModSettings, MusicBackend, SearchHTTP, SongCover, Work

- `static let shared` (Backend/Artwork/LyricVideoStore.swift:9)
- `func artwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/LyricVideoStore.swift:24)
- `func heldArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/LyricVideoStore.swift:87)
- `func bakeFrozen(trackID: String, bgKey: String, lines: [LyricClipRenderer.Line], index: Int, duration: TimeInterval)` (Backend/Artwork/LyricVideoStore.swift:110)
- `func slotArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?, playing: Bool) -> MPMediaItemAnimatedArtwork?` (Backend/Artwork/LyricVideoStore.swift:224)
- `func ownsAnimatedSlot(lyrics: Lyrics?) -> Bool` (Backend/Artwork/LyricVideoStore.swift:231)
- `nonisolated static func coverFile(trackID: String, artURL: URL?, in folder: URL) async -> URL?` (Backend/Artwork/LyricVideoStore.swift:259)
- `func stillArtwork(for track: MediaItem, at time: TimeInterval, lyrics: Lyrics?) -> MPMediaItemArtwork?` (Backend/Artwork/LyricVideoStore.swift:310)
- `func renderUnlessReady(track: MediaItem, lyrics: Lyrics, duration: TimeInterval, motion: URL?)` (Backend/Artwork/LyricVideoStore.swift:367)
- `func cancel(exceptTrackIDs keep: Set<String>)` (Backend/Artwork/LyricVideoStore.swift:471)
- `func preloadNext(track: MediaItem)` (Backend/Artwork/LyricVideoStore.swift:480)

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

Used by 3 files: `Backend/Artwork/Covers.swift` 2, `Backend/Playback/MusicBackend.swift` 1, `Backend/Playback/PlaybackCoordinator.swift` 2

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

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:169`, `Backend/Artwork/ArtworkStore.swift:333`, `Backend/Artwork/ArtworkStore.swift:338`
- Covers: `Backend/Artwork/Covers.swift:225`, `Backend/Artwork/Covers.swift:229`, `Backend/Artwork/Covers.swift:233`

### albumViewDisc (2 types)

- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:400`
- ArtworkStore.ArtworkChoices: `Backend/Artwork/ArtworkStore.swift:35`

### albumViewDiscs (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:365`
- Covers: `Backend/Artwork/Covers.swift:237`

### answer (2 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:18`
- Store: `Backend/Store/Cache.swift:119`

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
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:384`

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

### canDecode (2 types)

- ArtworkLimits: `Core/Artwork/ArtworkLimits.swift:14`
- ImageStore: `Backend/Artwork/ImageStore.swift:330`

### cancel (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:48`
- AlbumDrawClock: `Views/Album/AlbumDrawClock.swift:30`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:98`
- KeyboardPeek: `Views/Search/PullDownToOpen.swift:241`
- LyricVideoRenderer.CancellationHandle: `Backend/Artwork/LyricVideoRenderer.swift:700`
- LyricVideoStore: `Backend/Artwork/LyricVideoStore.swift:471`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:773`

### candidates (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:25`
- LyricsService: `Backend/Lyrics/LyricsService.swift:155`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:65`

### colors (4 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:297`
- SocialConfetti: `Views/Social/SocialRecapReveal.swift:113`
- SocialMedal: `Views/Social/SocialRecapReveal.swift:5`
- SocialSong: `Views/Social/SocialSample.swift:21`

### contentID (2 types)

- ArtworkStore.ArtworkCandidate: `Backend/Artwork/ArtworkStore.swift:17`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:382`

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

### data (4 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:10`
- ArtworkLimits.Outcome: `Core/Artwork/ArtworkLimits.swift:230`
- FileDefaults: `Backend/Settings/FileDefaults.swift:67`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:7`

### disc (4 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:390`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`
- SongShown: `Core/SongState/SongState.swift:38`

### discs (2 types)

- ArtworkStore.AlbumArtworkOptions: `Backend/Artwork/ArtworkStore.swift:401`
- ArtworkStore.ArtworkAlbumRecord: `Backend/Artwork/ArtworkStore.swift:31`

### fetch (3 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:125`
- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:197`
- Covers: `Backend/Artwork/Covers.swift:208`

### fileURL (4 types)

- AppDataRegistry: `Backend/SavedData/AppDataRegistry.swift:94`
- ArtworkStore.ArtworkOption: `Backend/Artwork/ArtworkStore.swift:383`
- CleanLibrary: `Backend/Clean/CleanLibrary.swift:40`
- PreloadStore: `Backend/Playback/PreloadStore.swift:26`

### fingerprint (3 types)

- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:64`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:389`
- ScreenSettle.Tick: `Core/Support/NamedScreen.swift:108`

### forget (5 types)

- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:294`
- Lantern: `Backend/Support/Lantern+Device.swift:157`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:57`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:176`

### image (20 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:29`
- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:24`
- Covers: `Backend/Artwork/Covers.swift:35`
- DebugSnapshot: `Backend/Support/DebugSnapshot.swift:6`
- ImagePayload: `Backend/Artwork/ImageStore.swift:59`
- ImageStore: `Backend/Artwork/ImageStore.swift:180`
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

- ImageStore: `Backend/Artwork/ImageStore.swift:205`
- Store: `Backend/Store/Cache.swift:108`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

### isMoving (2 types)

- LyricVideoRenderer.Background: `Backend/Artwork/LyricVideoRenderer.swift:16`
- TourController: `Views/Onboarding/Tour.swift:87`

### keep (6 types)

- Covers: `Backend/Artwork/Covers.swift:170`, `Backend/Artwork/Covers.swift:178`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:164`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:129`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:163`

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

### label (24 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:670`
- AlbumPageLink: `Views/Album/AlbumPageLink.swift:42`
- AlbumQuality: `Backend/Albums/AlbumQuality.swift:10`
- AlbumSort: `Core/Library/AlbumOrder.swift:11`
- BackroomCodeCard: `Views/Social/SocialProfileCode.swift:34`
- BackroomCodeSheetBody: `Views/Social/SocialProfileCode.swift:99`
- FriendSymbol: `Views/Social/SocialProfile.swift:14`
- HomePage.TopButton: `Core/Library/HomePage.swift:20`
- ImageSource: `Backend/Artwork/ImageStore.swift:13`
- LibrarySongSort: `Core/Library/LibraryLists.swift:6`
- LyricSidecar: `Core/Lyrics/LyricSidecar.swift:4`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:26`
- ModuleSetting.Option: `Backend/Modules/ModuleModels.swift:21`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:682`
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

- Covers: `Backend/Artwork/Covers.swift:27`
- SongCover: `Core/Artwork/SongCover.swift:92`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:50`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:242`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### made (3 types)

- CleanRecord: `Backend/Clean/CleanLibrary.swift:11`
- CoverPicture: `Backend/Artwork/Covers.swift:17`
- Covers: `Backend/Artwork/Covers.swift:80`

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
- Covers: `Backend/Artwork/Covers.swift:131`
- Toast: `Views/Shared/Toast.swift:10`

### note (6 types)

- Activity: `Backend/Support/WorkActivity.swift:136`
- ArtworkDiary: `Backend/Artwork/ArtworkCache.swift:115`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:60`
- HistorySongSection: `Views/History/HistorySongSection.swift:36`
- SearchTapGuard: `Core/Search/SearchSwipeModel.swift:57`
- TransitionFrameCapture: `Views/NowPlaying/TransitionFrameCapture.swift:93`

### object (3 types)

- FileDefaults: `Backend/Settings/FileDefaults.swift:63`
- ImagePayload: `Backend/Artwork/ImageStore.swift:46`
- LaunchHooks: `Debug/LaunchHooks.swift:45`

### options (3 types)

- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:393`
- GlassSwitcher: `Views/Shared/ToolbarChrome.swift:230`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:29`

### origin (6 types)

- AppleArtistPage: `Core/Search/ArtistPage.swift:24`
- ImageResult: `Backend/Artwork/ImageStore.swift:80`
- ListeningSession: `Core/History/ListeningSession.swift:34`
- PlayerSnapshot: `Core/History/ListeningSession.swift:95`
- SessionHeader: `Core/History/ListeningSession.swift:58`
- SessionRecorder: `Backend/History/SessionRecorder.swift:128`

### outcome (4 types)

- ArtworkDownload: `Backend/Artwork/ArtworkDownload.swift:14`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:5`
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:46`
- LyricsService: `Backend/Lyrics/LyricsService.swift:40`

### payload (2 types)

- CoverPicture: `Backend/Artwork/Covers.swift:6`
- ImageResult: `Backend/Artwork/ImageStore.swift:79`

### pixels (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:12`
- Covers: `Backend/Artwork/Covers.swift:31`
- ImageKey: `Backend/Artwork/ImageStore.swift:41`
- PictureAddress: `Core/Artwork/PictureAddress.swift:13`

### prefetch (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:72`
- Covers: `Backend/Artwork/Covers.swift:59`
- LyricsService: `Backend/Lyrics/LyricsService.swift:91`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:112`

### prepare (7 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:148`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:127`
- FlightVideoPrewarm: `Views/NowPlaying/FlightVideo.swift:14`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:346`
- NowPlayingArtworkStore: `Backend/Artwork/NowPlayingArtwork.swift:105`
- PageSwipeHaptic: `Views/Shared/SwipePager.swift:325`
- SystemVolume: `Backend/Playback/SystemVolume.swift:42`

### put (4 types)

- BackdropTextures: `Views/NowPlaying/AppleBackdropView.swift:18`
- ImageStore: `Backend/Artwork/ImageStore.swift:222`
- SocialSongFind.Shelf: `Core/Create/SocialSongFind.swift:15`
- Store: `Backend/Store/Cache.swift:158`

### remember (5 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:41`
- CreateService: `Backend/Create/CreateService.swift:266`
- FavoritesStore: `Backend/Library/FavoritesStore.swift:114`
- Lantern: `Backend/Support/Lantern+Device.swift:177`
- LibraryWriter: `Backend/State/LibraryState.swift:66`

### remove (13 types)

- AlbumOfflineCopies: `Views/Album/AlbumActionMenu.swift:229`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:89`
- HistoryChunks: `Backend/History/HistoryChunks.swift:64`
- ImageStore: `Backend/Artwork/ImageStore.swift:227`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:454`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:49`
- PlaylistBook: `Core/Library/PlaylistBook.swift:54`
- PlaylistStore: `Backend/Library/PlaylistStore.swift:72`
- PreloadStore: `Backend/Playback/PreloadStore.swift:59`
- SavedFile: `Backend/SavedData/SavedFile.swift:123`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:149`
- StoreDisk: `Backend/Store/StoreDisk.swift:53`
- UserPlaylist: `Core/Library/UserPlaylist.swift:28`

### render (3 types)

- CleanMixer: `Backend/Clean/CleanAudio.swift:315`
- LyricVideoRenderer: `Backend/Artwork/LyricVideoRenderer.swift:22`
- NowPlayingArtwork: `Backend/Artwork/NowPlayingArtwork.swift:26`

### resolve (4 types)

- AlbumArtistTarget: `Core/Search/CatalogIdentity.swift:111`
- AlbumLookup: `Core/Library/AlbumLookup.swift:4`
- LibraryState: `Backend/State/LibraryState.swift:265`
- LockScreenSlot: `Backend/Artwork/LockScreenSlot.swift:7`

### row (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:36`
- HistorySessionPlays: `Views/History/HistorySessionPlays.swift:9`
- ImageStore: `Backend/Artwork/ImageStore.swift:176`
- SocialChartRow: `Views/Social/SocialProfile.swift:690`
- SocialFriends.Settings: `Backend/Create/SocialFriends.swift:75`
- SongPages: `Views/Shared/SongPages.swift:6`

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
- LyricLookup: `Backend/Lyrics/LyricLookup.swift:26`
- ModuleEngine: `Backend/Modules/ModuleEngine.swift:41`
- SearchService: `Backend/Search/SearchService.swift:27`
- Song: `Backend/Models/Models.swift:65`
- StorageBreakdown: `Backend/Support/StorageBreakdown.swift:41`
- TrackNavMenuRows: `Views/MCUIHost/BackroomAccessories.swift:5`

### running (3 types)

- Activity.Snapshot: `Backend/Support/WorkActivity.swift:69`
- ActivityFeed: `Backend/Support/WorkActivity.swift:243`
- ImageStore: `Backend/Artwork/ImageStore.swift:209`

### segment (2 types)

- DemucsLayout: `Core/Clean/DemucsLayout.swift:8`
- LyricClipRenderer: `Backend/Artwork/LyricClipRenderer.swift:31`

### setAlbumViewDisc (2 types)

- ArtworkStore: `Backend/Artwork/ArtworkStore.swift:369`
- Covers: `Backend/Artwork/Covers.swift:246`

### shown (19 types)

- AlbumDownloadSummary: `Core/Downloads/AlbumDownloadSummary.swift:73`
- AlbumEditDotLayer: `Views/Album/AlbumEditPanel.swift:374`
- AppleBackdropView.Coordinator: `Views/NowPlaying/AppleBackdropView.swift:125`
- ArtistPhotoRules: `Core/Search/ArtistPhotoRules.swift:21`
- BatchStatusLines: `Backend/Library/OfflineDownloadManager.swift:15`
- Covers: `Backend/Artwork/Covers.swift:22`
- DuplicateFinder.Review: `Core/Duplicates/DuplicateFinder.swift:89`
- HistoryPreview: `Core/History/HistoryPreview.swift:4`
- HomePage: `Core/Library/HomePage.swift:5`, `Core/Library/HomePage.swift:7`
- ImageOrigin: `Backend/Artwork/ImageStore.swift:70`
- LibraryState: `Backend/State/LibraryStateShown.swift:4`, `Backend/State/LibraryStateShown.swift:8`
- PagerPages: `Core/Shared/PagerPages.swift:4`
- ScreenFacts: `Debug/ScreenFacts.swift:7`
- SearchGlassInput: `Views/Search/SearchGlassModel.swift:17`
- SearchRepeat: `Core/Search/SearchRepeat.swift:6`
- SocialSchoolList: `Views/Social/SocialProfile.swift:675`
- SongComments: `Views/NowPlaying/SongComments.swift:98`
- Toast.Item: `Views/Shared/Toast.swift:22`
- TopController: `Views/Shared/ShareKit.swift:72`

### size (22 types)

- ArtistMotionHeader: `Views/Artist/OnlineArtistView.swift:1145`
- ArtistPhotoView: `Views/Artist/ArtistPhotoView.swift:5`
- ArtworkView: `Views/Shared/ArtworkView.swift:154`
- BackdropLUT: `Views/NowPlaying/BackdropLUT.swift:71`
- BigIcon: `Views/Shared/HandIcons.swift:36`
- ChangeCover: `Views/History/LibraryChangesView.swift:402`
- DuplicateText: `Views/QueueTab/DuplicatesView.swift:4`
- FittedMarquee: `Views/Library/LibraryListsView.swift:371`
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

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:16`
- ImageKey: `Backend/Artwork/ImageStore.swift:40`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

### start (24 types)

- AlbumDockPath: `Core/Album/AlbumDockPath.swift:4`
- AlbumLandingMeter: `Views/Album/AlbumDrawClock.swift:105`
- ArtworkLimits.Intake: `Core/Artwork/ArtworkLimits.swift:188`
- AutoLibraryDownloader: `Backend/Downloads/AutoLibraryDownloader.swift:20`
- CleanFade: `Core/Clean/CleanPlan.swift:18`
- CleanJobs: `Backend/Clean/CleanJobs.swift:22`
- CleanRun: `Core/Clean/CleanRun.swift:130`
- FrameHitchMeter: `Debug/FrameHitchMeter.swift:40`
- HeardWord: `Core/Clean/CleanPlan.swift:5`
- ImageStore: `Backend/Artwork/ImageStore.swift:250`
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
- StatsDay: `Views/Stats/StatsGraph.swift:11`
- TimedLyricLine: `Core/Clean/CleanPlan.swift:12`
- TourController: `Views/Onboarding/Tour.swift:106`

### status (7 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:9`
- AlbumRowDownload: `Views/Album/AlbumRowDownloads.swift:6`
- ArtworkDownload.Answer: `Backend/Artwork/ArtworkDownload.swift:6`
- CreateService.APIError: `Backend/Create/CreateService.swift:39`
- FMResponse: `Backend/LastFM/LastFMClient.swift:178`
- KeychainStore.KeyUnavailable: `Backend/Support/KeychainStore.swift:7`
- SocialFriends.Friendship: `Backend/Create/SocialFriends.swift:44`

### subject (2 types)

- ActivityItem.Key: `Backend/Support/WorkActivity.swift:31`
- ImageSource: `Backend/Artwork/ImageStore.swift:21`

### sweepMotionFiles (2 types)

- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:392`
- Covers: `Backend/Artwork/Covers.swift:160`

### version (15 types)

- CoverColors: `Backend/Library/CoverColors.swift:7`
- DatabaseStore.StoredEntry: `Backend/Library/DatabaseStore.swift:59`
- HistorySchema: `Core/History/HistoryModels.swift:4`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:4`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:14`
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
