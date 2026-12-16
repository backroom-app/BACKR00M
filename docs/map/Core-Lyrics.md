# Core-Lyrics

Folder `Backroom/Core/Lyrics`: 4 files, 5 types, 14 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1).

Its types are used from: Backend-Lyrics (3), Views-Search (2), Views-Lyrics (1).

## Files

- `Core/Lyrics/LRCParser.swift`: LRCParser
- `Core/Lyrics/LyricMatch.swift`: Array (extension), LyricMatch, LyricSearchIndex
- `Core/Lyrics/LyricReload.swift`: LyricReload
- `Core/Lyrics/LyricSidecar.swift`: LyricSidecar

## Types

### LRCParser (enum)

Declared: `Core/Lyrics/LRCParser.swift:3`

Used by 1 files: `Backend/Lyrics/LyricsService.swift` 1

Uses: LyricLine

- `static func parse(_ text: String) -> Lyrics` (Core/Lyrics/LRCParser.swift:4)

### LyricMatch (enum)

Declared: `Core/Lyrics/LyricMatch.swift:3`

Used by: no other file.

Uses: LyricSearchIndex

- `static func fold(_ text: String) -> String` (Core/Lyrics/LyricMatch.swift:4)

### LyricReload (enum)

Declared: `Core/Lyrics/LyricReload.swift:3`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 5

Cases: ready, looking, found, none

- `static func after(sheets: Int, unreachable: Bool) -> LyricReload` (Core/Lyrics/LyricReload.swift:9)
- `var symbol: String` (Core/Lyrics/LyricReload.swift:13)
- `var settles: Bool` (Core/Lyrics/LyricReload.swift:21)
- `var label: String` (Core/Lyrics/LyricReload.swift:23)
- `static func shows<Sheet>(_ sheet: Sheet?, heldFor holder: String?, current: String?) -> Sheet?` (Core/Lyrics/LyricReload.swift:31)

### LyricSearchIndex (struct)

Declared: `Core/Lyrics/LyricMatch.swift:18`

Used by 2 files: `Views/Search/SearchView+Lyrics.swift` 1, `Views/Search/SearchView.swift` 1

Uses: LyricMatch

- `init(songs: [(name: String, lines: [String])])` (Core/Lyrics/LyricMatch.swift:27)
- `func matches(_ query: String) -> [(song: Int, line: String)]` (Core/Lyrics/LyricMatch.swift:31)

### LyricSidecar (enum)

Declared: `Core/Lyrics/LyricSidecar.swift:3`

Used by 2 files: `Backend/Lyrics/LyricFileRead.swift` 2, `Backend/Lyrics/LyricsService.swift` 7

- `static let label` (Core/Lyrics/LyricSidecar.swift:4)
- `static func keepsAppCopy(source: String) -> Bool` (Core/Lyrics/LyricSidecar.swift:6)
- `static func hasAppCopy(beside audio: URL) -> Bool` (Core/Lyrics/LyricSidecar.swift:10)
- `static func setAsideAll(in music: URL, into backup: URL) -> Int` (Core/Lyrics/LyricSidecar.swift:14)
- `static func userText(for audio: URL, type: String, appExport: String?) -> String?` (Core/Lyrics/LyricSidecar.swift:38)

## Extensions here of types from elsewhere

### Array (a system type)

Extended in: `Core/Lyrics/LyricMatch.swift:12`

- `var automaticSynced: Lyrics?` (Core/Lyrics/LyricMatch.swift:13)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### after (3 types)

- LyricReload: `Core/Lyrics/LyricReload.swift:9`
- PlaylistChangeInput: `Core/History/HistoryModels.swift:141`
- PlaylistEdit: `Core/Library/PlaylistBook.swift:6`

### fold (2 types)

- AlbumVersions: `Backend/Albums/AlbumVersions.swift:121`
- LyricMatch: `Core/Lyrics/LyricMatch.swift:4`

### matches (5 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:181`
- LibraryTwin: `Core/Search/CatalogIdentity.swift:220`
- LyricSearchIndex: `Core/Lyrics/LyricMatch.swift:31`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:555`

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

### shows (8 types)

- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:56`
- BottomStack: `Core/Shared/BottomStack.swift:51`
- CommentVersionShelf: `Core/Comments/CommentVersions.swift:88`
- LanternAsk: `Core/Support/LanternOffer.swift:31`
- LoadingSong: `Core/Playback/PlaybackRules.swift:122`
- LyricReload: `Core/Lyrics/LyricReload.swift:31`
- OfflineCopyHint: `Core/Playback/OfflineCopyHint.swift:4`
- SongLoading: `Backend/Playback/StartPlayback.swift:105`

### symbol (4 types)

- DockedDownloadButton: `Views/Album/AlbumRowDownloads.swift:59`
- HomePage.TopButton: `Core/Library/HomePage.swift:30`
- LyricReload: `Core/Lyrics/LyricReload.swift:13`
- TourStep: `Views/Onboarding/Tour.swift:45`
