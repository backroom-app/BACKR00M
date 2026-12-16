# Core-AudioFiles

Folder `Backroom/Core/AudioFiles`: 2 files, 5 types, 16 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-AudioFiles (2), Backend-Library (1).

## Files

- `Core/AudioFiles/FLACTags.swift`: FLACMetadata, FLACMetadata.Block, FLACTags
- `Core/AudioFiles/FramedAudioCut.swift`: FramedAudioCut, FramedAudioCut.Unreadable

## Types

### FLACMetadata (enum)

Declared: `Core/AudioFiles/FLACTags.swift:3`

Used by 2 files: `Backend/AudioFiles/AudioFileFormat.swift` 1, `Core/AudioFiles/FramedAudioCut.swift` 2

Uses: FLACTags

- `static func id3v2Length<Bytes: RandomAccessCollection<UInt8>>(_ bytes: Bytes) -> Int where Bytes.Index == Int` (Core/AudioFiles/FLACTags.swift:10)
- `static func blocks<Bytes: RandomAccessCollection<UInt8>>(_ bytes: Bytes) -> (blocks: [Block], audioStart: Int)?` (Core/AudioFiles/FLACTags.swift:18)
- `static func bitsPerSample(_ data: Data) -> Int?` (Core/AudioFiles/FLACTags.swift:37)

### FLACMetadata.Block (struct)

Declared: `Core/AudioFiles/FLACTags.swift:4`

Used by: no other file.

Uses: FLACTags

- `let type: UInt8` (Core/AudioFiles/FLACTags.swift:5)
- `let isLast: Bool` (Core/AudioFiles/FLACTags.swift:6)
- `let body: Range<Int>` (Core/AudioFiles/FLACTags.swift:7)

### FLACTags (struct)

Declared: `Core/AudioFiles/FLACTags.swift:45`

Used by 1 files: `Backend/Library/LibraryScanner.swift` 1

Uses: FLACMetadata, FLACMetadata.Block

- `private(set) var fields: [String: String]` (Core/AudioFiles/FLACTags.swift:46)
- `private(set) var picture: Data?` (Core/AudioFiles/FLACTags.swift:47)
- `subscript(_ names: String...) -> String?` (Core/AudioFiles/FLACTags.swift:49)
- `static func read(_ url: URL) -> FLACTags?` (Core/AudioFiles/FLACTags.swift:53)
- `static func parse(_ data: Data) -> FLACTags?` (Core/AudioFiles/FLACTags.swift:58)

### FramedAudioCut (enum)

Declared: `Core/AudioFiles/FramedAudioCut.swift:3`

Used by 1 files: `Backend/AudioFiles/SilenceTrimmer.swift` 1

Uses: FLACMetadata

- `static func cut(_ data: Data, ext: String, keepFrom start: Double, to end: Double) throws -> Data` (Core/AudioFiles/FramedAudioCut.swift:14)
- `static func crc8(_ bytes: ArraySlice<UInt8>) -> UInt8` (Core/AudioFiles/FramedAudioCut.swift:41)
- `static func crc16(_ bytes: ArraySlice<UInt8>) -> UInt16` (Core/AudioFiles/FramedAudioCut.swift:50)

### FramedAudioCut.Unreadable (struct)

Declared: `Core/AudioFiles/FramedAudioCut.swift:4`

Used by: not traced (another type has the same name).

Uses: FLACMetadata

- `let why: String` (Core/AudioFiles/FramedAudioCut.swift:5)
- `var errorDescription: String?` (Core/AudioFiles/FramedAudioCut.swift:6)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### cut (2 types)

- FramedAudioCut: `Core/AudioFiles/FramedAudioCut.swift:14`
- MapScrub: `Core/History/MapSpan.swift:42`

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

### fields (5 types)

- AccountFlow: `Core/Create/AccountForm.swift:31`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:59`
- ChatOutgoing: `Core/Models/ChatThreads.swift:52`
- FLACTags: `Core/AudioFiles/FLACTags.swift:46`
- SocialFriends: `Backend/Create/SocialFriends.swift:126`

### parse (9 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:76`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:203`, `Backend/Search/AppleSearchRanking.swift:207`
- FLACTags: `Core/AudioFiles/FLACTags.swift:58`
- LRCParser: `Core/Lyrics/LRCParser.swift:4`
- OverpassRoads: `Core/History/RoadLimits.swift:75`
- RoadManifest: `Core/History/RoadPack.swift:64`
- RoadPack: `Core/History/RoadPack.swift:28`
- SpeedLimit: `Core/History/RoadLimits.swift:7`
- TTMLParser: `Backend/Lyrics/TTMLParser.swift:4`

### picture (5 types)

- FLACTags: `Core/AudioFiles/FLACTags.swift:47`
- PickListPopover: `Views/Shared/ArrowPopover.swift:46`
- PictureNest: `Core/Shared/Picture.swift:14`
- SongCover.Shown: `Core/Artwork/SongCover.swift:25`
- View: `Views/Shared/ArtworkView.swift:120`, `Views/Shared/ArtworkView.swift:124`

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

### type (2 types)

- FLACMetadata.Block: `Core/AudioFiles/FLACTags.swift:5`
- ModuleSetting: `Backend/Modules/ModuleModels.swift:27`
