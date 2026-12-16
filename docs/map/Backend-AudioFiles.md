# Backend-AudioFiles

Folder `Backroom/Backend/AudioFiles`: 4 files, 7 types, 47 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Store (4), Backend-Playback (2), Backend-Work (2), Core-AudioFiles (2), Core-Models (2), Backend-Albums (1), Backend-Lyrics (1), Backend-State (1).

Its types are used from: Views-Settings (3), Backend-Albums (1), Backend-Duplicates (1), Views-NowPlaying (1).

## Files

- `Backend/AudioFiles/AudioFileFormat.swift`: AudioFileFormat, AudioFileFormat (extension)
- `Backend/AudioFiles/AudioSpecs.swift`: AudioSpecs
- `Backend/AudioFiles/SilenceScans.swift`: SilenceScans, SilenceScans.Saved
- `Backend/AudioFiles/SilenceTrimmer.swift`: SilenceTrimmer, SilenceTrimmer.TrimError, SilenceTrimmer.TrimResult

## Types

### AudioFileFormat (struct)

Declared: `Backend/AudioFiles/AudioFileFormat.swift:5`; extended: `Backend/AudioFiles/AudioFileFormat.swift:53`

Used by 2 files: `Backend/Albums/AlbumQuality.swift` 1, `Backend/Duplicates/DuplicateLibrary.swift` 1

Uses: FLACMetadata

- `let formatID: AudioFormatID` (Backend/AudioFiles/AudioFileFormat.swift:6)
- `let formatFlags: AudioFormatFlags` (Backend/AudioFiles/AudioFileFormat.swift:7)
- `let bitsPerChannel: UInt32` (Backend/AudioFiles/AudioFileFormat.swift:8)
- `let sampleRate: Double` (Backend/AudioFiles/AudioFileFormat.swift:9)
- `let fileExtension: String` (Backend/AudioFiles/AudioFileFormat.swift:10)
- `var flacSourceBits: Int?` (Backend/AudioFiles/AudioFileFormat.swift:11)
- `var isLossless: Bool` (Backend/AudioFiles/AudioFileFormat.swift:13)
- `var codec: String` (Backend/AudioFiles/AudioFileFormat.swift:17)
- `var bitDepth: Int?` (Backend/AudioFiles/AudioFileFormat.swift:28)
- `var sampleRateText: String` (Backend/AudioFiles/AudioFileFormat.swift:38)
- `nonisolated static func read(_ url: URL, asset: AVURLAsset? = nil) async -> AudioFileFormat?` (Backend/AudioFiles/AudioFileFormat.swift:54)

### AudioSpecs (struct)

Declared: `Backend/AudioFiles/AudioSpecs.swift:5`

Used by 1 files: `Views/NowPlaying/TrackInfoPopoverView.swift` 7

Uses: AudioEnvelope, MediaItem, PlayedSources, SameRecording, Store, StorePolicy

- `var formatName: String` (Backend/AudioFiles/AudioSpecs.swift:6)
- `var sampleRateHz: Double?` (Backend/AudioFiles/AudioSpecs.swift:7)
- `var bitDepth: Int?` (Backend/AudioFiles/AudioSpecs.swift:8)
- `var channels: Int?` (Backend/AudioFiles/AudioSpecs.swift:9)
- `var fileSizeBytes: Int64?` (Backend/AudioFiles/AudioSpecs.swift:10)
- `var estimatedBitrateKbps: Int?` (Backend/AudioFiles/AudioSpecs.swift:11)
- `var peakDB: Float?` (Backend/AudioFiles/AudioSpecs.swift:12)
- `var rmsDB: Float?` (Backend/AudioFiles/AudioSpecs.swift:13)
- `var filePath: String?` (Backend/AudioFiles/AudioSpecs.swift:14)
- `var source: String?` (Backend/AudioFiles/AudioSpecs.swift:15)
- `static func key(for track: MediaItem) -> String` (Backend/AudioFiles/AudioSpecs.swift:25)
- `static func cached(for track: MediaItem) -> AudioSpecs?` (Backend/AudioFiles/AudioSpecs.swift:40)
- `static func load(for track: MediaItem) async` (Backend/AudioFiles/AudioSpecs.swift:44)

### SilenceScans (enum)

Declared: `Backend/AudioFiles/SilenceScans.swift:4`

Used by 1 files: `Views/Settings/TrimManagerView.swift` 7

Uses: SilenceTrimmer, SilenceTrimmer.TrimResult, Store, StorePolicy, Work

- `static func results(for urls: [URL]) async -> [URL: SilenceTrimmer.TrimResult]` (Backend/AudioFiles/SilenceScans.swift:31)
- `static func keep(_ result: SilenceTrimmer.TrimResult, for url: URL) async` (Backend/AudioFiles/SilenceScans.swift:45)
- `static func forget(_ url: URL) async` (Backend/AudioFiles/SilenceScans.swift:53)
- `nonisolated static func isCurrent(_ saved: Saved) -> Bool` (Backend/AudioFiles/SilenceScans.swift:58)

### SilenceScans.Saved (struct)

Declared: `Backend/AudioFiles/SilenceScans.swift:5`

Used by: not traced (another type has the same name).

Uses: SilenceTrimmer, SilenceTrimmer.TrimResult, Store, StorePolicy, Work

- `var headCut: Double` (Backend/AudioFiles/SilenceScans.swift:6)
- `var tailCut: Double` (Backend/AudioFiles/SilenceScans.swift:7)
- `var duration: Double` (Backend/AudioFiles/SilenceScans.swift:8)
- `var fileSize: Int` (Backend/AudioFiles/SilenceScans.swift:9)
- `var modifiedAt: Double` (Backend/AudioFiles/SilenceScans.swift:10)
- `var rules: Int?` (Backend/AudioFiles/SilenceScans.swift:11)
- `var result: SilenceTrimmer.TrimResult` (Backend/AudioFiles/SilenceScans.swift:13)

### SilenceTrimmer (enum)

Declared: `Backend/AudioFiles/SilenceTrimmer.swift:5`

Used by 2 files: `Backend/AudioFiles/SilenceScans.swift` 7, `Views/Settings/TrimManagerView.swift` 8

Uses: FramedAudioCut, LibraryState, LyricsService, MediaItem, Work

- `static let rulesVersion` (Backend/AudioFiles/SilenceTrimmer.swift:6)
- `static func analyze(url: URL) async -> TrimResult?` (Backend/AudioFiles/SilenceTrimmer.swift:22)
- `static func trim(url: URL, headCut: Double, tailCut: Double) async throws -> URL` (Backend/AudioFiles/SilenceTrimmer.swift:188)
- `static func trimInPlace(_ song: MediaItem, result: TrimResult) async throws` (Backend/AudioFiles/SilenceTrimmer.swift:222)
- `static func lyricOffset(was offset: TimeInterval, afterHeadCut headCut: Double) -> TimeInterval` (Backend/AudioFiles/SilenceTrimmer.swift:231)

### SilenceTrimmer.TrimError (enum)

Declared: `Backend/AudioFiles/SilenceTrimmer.swift:235`

Used by: no other file.

Uses: FramedAudioCut, LibraryState, LyricsService, MediaItem, SilenceTrimmer.TrimResult, Work

Cases: unsupportedFormat, nothingToKeep, exportFailed

- `var errorDescription: String?` (Backend/AudioFiles/SilenceTrimmer.swift:240)

### SilenceTrimmer.TrimResult (struct)

Declared: `Backend/AudioFiles/SilenceTrimmer.swift:11`

Used by 2 files: `Backend/AudioFiles/SilenceScans.swift` 4, `Views/Settings/TrimManagerView.swift` 3

Uses: FramedAudioCut, LibraryState, LyricsService, MediaItem, SilenceTrimmer.TrimError, Work

- `let headCut: Double` (Backend/AudioFiles/SilenceTrimmer.swift:12)
- `let tailCut: Double` (Backend/AudioFiles/SilenceTrimmer.swift:13)
- `let duration: Double` (Backend/AudioFiles/SilenceTrimmer.swift:14)
- `static let negligibleCut: Double` (Backend/AudioFiles/SilenceTrimmer.swift:15)
- `var isAllSilent: Bool` (Backend/AudioFiles/SilenceTrimmer.swift:16)
- `var cutsAnything: Bool` (Backend/AudioFiles/SilenceTrimmer.swift:17)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### bitDepth (2 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:28`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:8`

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

### codec (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:17`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:9`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:13`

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
- ModuleError: `Backend/Modules/ModuleEngine.swift:819`
- OverpassFailure: `Core/History/RoadLimits.swift:34`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:17`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- PreviewRefused: `Core/Playback/PlayedSource.swift:51`
- RoadPackFailure: `Core/History/RoadPack.swift:6`
- SearchError: `Backend/Search/SearchProvider.swift:176`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:240`
- SourceBlock.Blocked: `Core/Playback/SourceBlock.swift:13`
- StallError: `Core/Playback/StallWatch.swift:41`

### fileExtension (2 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:10`
- SongDownload: `Backend/Playback/RangedDownload.swift:129`

### filePath (2 types)

- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:14`
- SongKey: `Core/Library/SongKey.swift:24`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:190`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:179`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### headCut (2 types)

- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:6`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:12`

### isCurrent (3 types)

- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:58`
- SongCover: `Core/Artwork/SongCover.swift:87`
- Work.Lane: `Backend/Work/Work.swift:35`

### isLossless (4 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:12`
- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:13`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:6`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:11`

### keep (9 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:162`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:166`
- QueueScrollAnchor: `Core/Playback/QueueScrollAnchor.swift:4`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### load (18 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:163`
- ArtistLogo: `Backend/Search/SearchProvider.swift:132`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:44`
- AvatarPicture: `Views/Shared/AvatarImage.swift:60`
- Covers: `Backend/Artwork/Covers.swift:58`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:211`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:24`
- LanternShop: `Backend/Support/Lantern+Shop.swift:39`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:112`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:144`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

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

### results (3 types)

- ITunesProvider: `Backend/Search/CatalogProviders.swift:13`
- SearchService.SearchSnapshot: `Backend/Search/SearchService.swift:83`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:31`

### rules (14 types)

- ArtistMenuTip: `Views/Onboarding/Tips.swift:26`
- LongPressTip: `Views/Onboarding/Tips.swift:77`
- LyricMeaningTip: `Views/Onboarding/Tips.swift:40`
- LyricsAttachTip: `Views/Onboarding/Tips.swift:70`
- LyricsOffsetTip: `Views/Onboarding/Tips.swift:63`
- LyricsReloadTip: `Views/Onboarding/Tips.swift:49`
- LyricsStarTip: `Views/Onboarding/Tips.swift:56`
- MiniBarTip: `Views/Onboarding/Tips.swift:12`
- NowPlayingSwipeTip: `Views/Onboarding/Tips.swift:19`
- QualityTip: `Views/Onboarding/Tips.swift:91`
- QueueSwipeTip: `Views/Onboarding/Tips.swift:33`
- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:11`
- StatsSwipeTip: `Views/Onboarding/Tips.swift:98`
- TrackSwipeTip: `Views/Onboarding/Tips.swift:84`

### rulesVersion (2 types)

- RecordingPick: `Core/Search/CatalogIdentity.swift:268`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:6`

### sampleRate (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:9`
- SoundMatch: `Backend/Albums/SoundMatch.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:9`

### source (8 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:14`
- AudioSpecs: `Backend/AudioFiles/AudioSpecs.swift:15`
- ImageKey: `Backend/Artwork/ImageStore.swift:41`
- Lyrics: `Core/Models/MusicModels.swift:175`
- MediaItem: `Core/Models/MusicModels.swift:30`
- PlanState: `Core/Support/PlanState.swift:15`
- RoadManifest: `Core/History/RoadPack.swift:70`
- SocialSongFind: `Core/Create/SocialSongFind.swift:53`

### tailCut (2 types)

- SilenceScans.Saved: `Backend/AudioFiles/SilenceScans.swift:7`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:13`

### trim (2 types)

- FolderTrim: `Core/Artwork/FolderTrim.swift:28`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:188`
