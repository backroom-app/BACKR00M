# Core-Lyrics

Folder `Backroom/Core/Lyrics`: 3 files, 4 types, 9 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Models (1).

Its types are used from: Backend-Lyrics (3), Views-Search (1).

## Files

- `Core/Lyrics/LRCParser.swift`: LRCParser
- `Core/Lyrics/LyricMatch.swift`: Array (extension), LyricMatch, LyricSearchIndex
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

### LyricSearchIndex (struct)

Declared: `Core/Lyrics/LyricMatch.swift:18`

Used by 1 files: `Views/Search/SearchView.swift` 2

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

### label (25 types)

- AlbumDownloadIcon: `Views/Album/LocalAlbumView.swift:654`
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
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:536`
- OperationSummary: `Core/History/HistoryModels.swift:84`
- PlaylistHistoryChange: `Core/History/PlaylistHistoryChange.swift:8`
- RevisionDetailView: `Views/History/PlaylistHistoryView.swift:175`
- SocialIconButton: `Views/Social/SocialProfile.swift:39`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:183`
- SongCommentCountButton: `Views/NowPlaying/SongCommentsViews.swift:32`
- StatNumber: `Views/Shared/StatsLook.swift:5`
- TopBarButton: `Views/Shared/ToolbarChrome.swift:109`
- TopBarCheckmark: `Views/Shared/ToolbarChrome.swift:150`
- TopBarMenu: `Views/Shared/ToolbarChrome.swift:140`

### matches (5 types)

- ArtistCredit: `Core/Search/ArtistCredit.swift:28`
- LibraryLedger: `Backend/History/LibraryLedger.swift:181`
- LibraryTwin: `Core/Search/CatalogIdentity.swift:220`
- LyricSearchIndex: `Core/Lyrics/LyricMatch.swift:31`
- SettingsSearch: `Views/Settings/BackendSettingsView.swift:521`

### parse (5 types)

- ApplePlaylistStore: `Backend/Search/ApplePlaylist.swift:76`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:203`, `Backend/Search/AppleSearchRanking.swift:207`
- FLACTags: `Core/AudioFiles/FLACTags.swift:58`
- LRCParser: `Core/Lyrics/LRCParser.swift:4`
- TTMLParser: `Backend/Lyrics/TTMLParser.swift:4`
