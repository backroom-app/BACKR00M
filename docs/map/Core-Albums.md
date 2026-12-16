# Core-Albums

Folder `Backroom/Core/Albums`: 3 files, 7 types, 25 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Library (5), Backend-State (4), Backend-Albums (3), Backend-Clean (1), Core-SongState (1), Views-Album (1).

## Files

- `Core/Albums/DeluxeFold.swift`: DeluxeFold, DeluxeFold.Plan
- `Core/Albums/SoundMatchLimits.swift`: SoundMatchLimits
- `Core/Albums/VersionDuplicates.swift`: SameRecordings, VersionDuplicates, VersionDuplicates.Copy, VersionDuplicates.Entry

## Types

### DeluxeFold (enum)

Declared: `Core/Albums/DeluxeFold.swift:3`

Used by 2 files: `Backend/Albums/AlbumVersions.swift` 6, `Views/Album/LocalAlbumView.swift` 1

- `static func plan(standard: [String], deluxe: [String], same: (String, String) -> Bool?) -> Plan` (Core/Albums/DeluxeFold.swift:10)
- `static func onlyExtras(standard: [String], deluxe: [String]) -> Bool` (Core/Albums/DeluxeFold.swift:33)

### DeluxeFold.Plan (enum)

Declared: `Core/Albums/DeluxeFold.swift:4`

Used by: not traced (another type has the same name).

Cases: oneAlbum, swipe, waiting

### SameRecordings (struct)

Declared: `Core/Albums/VersionDuplicates.swift:86`

Used by 4 files: `Backend/Library/LibraryAlbumIndex.swift` 1, `Backend/Library/MediaLibrary.swift` 1, `Backend/State/LibraryFiles.swift` 1, `Backend/State/LibraryState.swift` 3

Uses: VersionDuplicates

- `let groups: [[String]]` (Core/Albums/VersionDuplicates.swift:87)
- `let copies: [String: [VersionDuplicates.Copy]]` (Core/Albums/VersionDuplicates.swift:88)
- `static let none` (Core/Albums/VersionDuplicates.swift:90)

### SoundMatchLimits (enum)

Declared: `Core/Albums/SoundMatchLimits.swift:3`

Used by 4 files: `Backend/Albums/AlbumVersions.swift` 3, `Backend/Albums/SoundMatch.swift` 2, `Backend/Clean/CleanAudio.swift` 1, `Backend/Library/LibraryScanner.swift` 1

- `static let longestSeconds: Double` (Core/Albums/SoundMatchLimits.swift:4)
- `static let largestBytes` (Core/Albums/SoundMatchLimits.swift:5)
- `static let mostTries` (Core/Albums/SoundMatchLimits.swift:6)
- `static func shouldDecode(seconds: Double?, bytes: Int?) -> Bool` (Core/Albums/SoundMatchLimits.swift:8)
- `static func mostFrames(sampleRate: Double) -> Int` (Core/Albums/SoundMatchLimits.swift:14)
- `static func shouldTry(after tries: Int) -> Bool` (Core/Albums/SoundMatchLimits.swift:18)
- `static func lengthsTooFarApart(_ a: Double, _ b: Double) -> Bool` (Core/Albums/SoundMatchLimits.swift:22)
- `static func rewritten(_ paths: [String], now: [String: TimeInterval], saved: (String) -> TimeInterval?) -> [String]` (Core/Albums/SoundMatchLimits.swift:27)

### VersionDuplicates (enum)

Declared: `Core/Albums/VersionDuplicates.swift:3`

Used by 5 files: `Backend/Library/LibraryAlbumIndex.swift` 15, `Backend/Library/MediaLibrary.swift` 12, `Backend/State/LibraryFiles.swift` 4, `Backend/State/LibraryState.swift` 2, `Core/SongState/SongState.swift` 3

Uses: SameRecordings

- `static func sameRecordings(_ entries: [Entry], release: [String: Int], titleBefore: (String, String) -> Bool, same: (String, String) -> Bool) -> SameRecordings` (Core/Albums/VersionDuplicates.swift:17)
- `static func copies(in groups: [[String]], entries: [Entry], release: [String: Int], titleBefore: (String, String) -> Bool) -> [String: [Copy]]` (Core/Albums/VersionDuplicates.swift:24)
- `static func recordings(_ entries: [Entry], release: [String: Int], same: (String, String) -> Bool) -> [[String]]` (Core/Albums/VersionDuplicates.swift:43)
- `static func candidates(_ entries: [Entry]) -> [[Entry]]` (Core/Albums/VersionDuplicates.swift:69)
- `static func sameRecording(_ a: Entry, _ b: Entry, release: [String: Int], same: (String, String) -> Bool) -> Bool` (Core/Albums/VersionDuplicates.swift:75)

### VersionDuplicates.Copy (struct)

Declared: `Core/Albums/VersionDuplicates.swift:12`

Used by: not traced (another type has the same name).

Uses: SameRecordings

- `let sourceID: String` (Core/Albums/VersionDuplicates.swift:13)
- `let albumTitle: String` (Core/Albums/VersionDuplicates.swift:14)

### VersionDuplicates.Entry (struct)

Declared: `Core/Albums/VersionDuplicates.swift:4`

Used by: not traced (another type has the same name).

Uses: SameRecordings

- `let albumID: String` (Core/Albums/VersionDuplicates.swift:5)
- `let albumTitle: String` (Core/Albums/VersionDuplicates.swift:6)
- `let trackID: String` (Core/Albums/VersionDuplicates.swift:7)
- `let key: String` (Core/Albums/VersionDuplicates.swift:8)
- `var path: String?` (Core/Albums/VersionDuplicates.swift:9)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:52`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:57`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumTitle (8 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- AlbumStats: `Core/Stats/PlayStats.swift:69`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### candidates (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:25`
- LyricsService: `Backend/Lyrics/LyricsService.swift:154`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:69`

### copies (4 types)

- LibraryState: `Backend/State/LibraryState.swift:815`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:88`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:24`

### groups (8 types)

- AlbumSection: `Backend/Models/Models.swift:147`
- AlbumVersions: `Backend/Albums/AlbumVersions.swift:5`
- ArtistAppleReleases: `Views/Library/LocalArtistCatalogView.swift:39`
- ArtistCredit: `Core/Search/ArtistCredit.swift:60`
- ArtistCustomGroups: `Views/Library/LocalArtistCatalogView.swift:77`
- DuplicateFinder: `Core/Duplicates/DuplicateFinder.swift:57`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:16`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:87`

### largestBytes (2 types)

- AvatarPhoto: `Backend/Create/OwnAvatar.swift:6`
- SoundMatchLimits: `Core/Albums/SoundMatchLimits.swift:5`

### longestSeconds (2 types)

- PlayShare: `Core/Models/PlayShare.swift:13`
- SoundMatchLimits: `Core/Albums/SoundMatchLimits.swift:4`

### none (4 types)

- PagerArrows: `Core/Album/AlbumShelf.swift:24`
- PlaylistDiff: `Backend/History/PlaylistDiff.swift:9`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:90`
- SongCover.Shown: `Core/Artwork/SongCover.swift:14`

### path (11 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- GlassRimRing: `Views/Shared/ArtworkView.swift:159`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:13`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- RoadPack: `Core/History/RoadPack.swift:16`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:71`
- SongKey.Place: `Core/Library/SongKey.swift:37`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:417`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### plan (9 types)

- CleanMapJoin: `Core/Clean/CleanPlan.swift:37`
- CleanPlanner: `Core/Clean/CleanPlan.swift:47`
- CleanPrune: `Core/Clean/CleanPlan.swift:151`
- DefaultModules: `Core/Modules/DefaultModules.swift:43`
- DeluxeFold: `Core/Albums/DeluxeFold.swift:10`
- Lantern.Offer: `Backend/Support/Lantern+Shop.swift:7`
- LanternHeld: `Core/Support/LanternOffer.swift:16`
- ScanDiff: `Core/Library/ScanDiff.swift:15`
- WeeklyRecapNotice: `Core/Stats/WeeklyRecapNotice.swift:16`

### recordings (4 types)

- CommentsService: `Backend/Comments/CommentsService.swift:58`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongCopies: `Backend/Duplicates/SongCopies.swift:5`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:43`

### sameRecordings (3 types)

- LibraryFiles: `Backend/State/LibraryFiles.swift:15`
- LibraryState: `Backend/State/LibraryState.swift:811`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:17`

### sourceID (3 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:66`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### trackID (7 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LockScreenSync.State: `Core/Playback/LockScreenSync.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:147`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`
