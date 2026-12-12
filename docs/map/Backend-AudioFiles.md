# Backend-AudioFiles

Folder `Backroom/Backend/AudioFiles`: 2 files, 4 types, 23 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-AudioFiles (2), Backend-Library (1), Backend-Lyrics (1), Backend-Support (1), Core-Models (1).

Its types are used from: Views-Settings (2), Backend-Albums (1), Backend-Duplicates (1), Backend-Library (1).

## Files

- `Backend/AudioFiles/AudioFileFormat.swift`: AudioFileFormat, AudioFileFormat (extension)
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

### SilenceTrimmer (enum)

Declared: `Backend/AudioFiles/SilenceTrimmer.swift:5`

Used by 2 files: `Backend/Library/DatabaseStore.swift` 2, `Views/Settings/TrimManagerView.swift` 11

Uses: FramedAudioCut, LibraryScanner, LyricsService, MediaItem, Work

- `static let rulesVersion` (Backend/AudioFiles/SilenceTrimmer.swift:6)
- `static func analyze(url: URL) async -> TrimResult?` (Backend/AudioFiles/SilenceTrimmer.swift:22)
- `static func trim(url: URL, headCut: Double, tailCut: Double) async throws -> URL` (Backend/AudioFiles/SilenceTrimmer.swift:188)
- `static func trimInPlace(_ song: MediaItem, result: TrimResult) async throws` (Backend/AudioFiles/SilenceTrimmer.swift:222)
- `static func lyricOffset(was offset: TimeInterval, afterHeadCut headCut: Double) -> TimeInterval` (Backend/AudioFiles/SilenceTrimmer.swift:237)

### SilenceTrimmer.TrimError (enum)

Declared: `Backend/AudioFiles/SilenceTrimmer.swift:241`

Used by: no other file.

Uses: FramedAudioCut, LibraryScanner, LyricsService, MediaItem, SilenceTrimmer.TrimResult, Work

Cases: unsupportedFormat, nothingToKeep, exportFailed

- `var errorDescription: String?` (Backend/AudioFiles/SilenceTrimmer.swift:246)

### SilenceTrimmer.TrimResult (struct)

Declared: `Backend/AudioFiles/SilenceTrimmer.swift:11`

Used by 1 files: `Views/Settings/TrimManagerView.swift` 6

Uses: FramedAudioCut, LibraryScanner, LyricsService, MediaItem, SilenceTrimmer.TrimError, Work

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
- TrackInfoPopoverView.AudioSpecs: `Views/NowPlaying/TrackInfoPopoverView.swift:19`

### codec (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:17`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:9`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:13`

### duration (13 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:329`
- HistoryText: `Core/History/HistoryText.swift:34`
- LocalAlbum: `Backend/Library/MediaLibrary.swift:26`
- MCUIFrame.Time: `Views/MCUIHost/MCUIFrame.swift:14`
- MediaItem: `Core/Models/MusicModels.swift:28`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:9`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:57`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:181`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:30`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:129`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:277`
- ScrobbleItem: `Core/Models/MusicModels.swift:186`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:14`

### errorDescription (8 types)

- CreateService.APIError: `Backend/Create/CreateService.swift:42`
- FramedAudioCut.Unreadable: `Core/AudioFiles/FramedAudioCut.swift:6`
- LastFMClient.LastFMError: `Backend/LastFM/LastFMClient.swift:18`
- ModuleError: `Backend/Modules/ModuleEngine.swift:772`
- PlaybackCoordinator.PlaybackError: `Backend/Playback/PlaybackCoordinator.swift:16`
- PlaybackResolver.ResolveError: `Backend/Search/PlaybackResolver.swift:44`
- SearchError: `Backend/Search/SearchProvider.swift:188`
- SilenceTrimmer.TrimError: `Backend/AudioFiles/SilenceTrimmer.swift:246`

### fileExtension (2 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:10`
- SongDownload: `Backend/Playback/RangedDownload.swift:129`

### headCut (2 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:327`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:12`

### isLossless (4 types)

- AlbumQuality: `Backend/Albums/AlbumQuality.swift:12`
- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:13`
- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:6`
- DuplicateLibrary.Info: `Backend/Duplicates/DuplicateLibrary.swift:11`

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

### rulesVersion (2 types)

- RecordingPick: `Core/Search/CatalogIdentity.swift:270`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:6`

### sampleRate (3 types)

- AudioFileFormat: `Backend/AudioFiles/AudioFileFormat.swift:9`
- SoundMatch: `Backend/Albums/SoundMatch.swift:6`
- StereoAudio: `Backend/Clean/CleanAudio.swift:9`

### tailCut (2 types)

- DatabaseStore.SilenceCacheEntry: `Backend/Library/DatabaseStore.swift:328`
- SilenceTrimmer.TrimResult: `Backend/AudioFiles/SilenceTrimmer.swift:13`

### trim (2 types)

- FolderTrim: `Core/Artwork/FolderTrim.swift:28`
- SilenceTrimmer: `Backend/AudioFiles/SilenceTrimmer.swift:188`
