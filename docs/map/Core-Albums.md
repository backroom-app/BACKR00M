# Core-Albums

Folder `Backroom/Core/Albums`: 2 files, 4 types, 19 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Its types are used from: Backend-Library (3), Backend-Albums (2), Backend-State (2), Backend-Clean (1), Core-SongState (1).

## Files

- `Core/Albums/SoundMatchLimits.swift`: SoundMatchLimits
- `Core/Albums/VersionDuplicates.swift`: VersionDuplicates, VersionDuplicates.Copy, VersionDuplicates.Entry

## Types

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

Used by 5 files: `Backend/Library/LibraryAlbumIndex.swift` 16, `Backend/Library/MediaLibrary.swift` 11, `Backend/State/LibraryState.swift` 4, `Backend/State/LibraryStateShown.swift` 1, `Core/SongState/SongState.swift` 2

- `static func copies(_ entries: [Entry], release: [String: Int], titleBefore: (String, String) -> Bool, same: (String, String) -> Bool) -> [String: [Copy]]` (Core/Albums/VersionDuplicates.swift:17)
- `static func recordings(_ entries: [Entry], release: [String: Int], same: (String, String) -> Bool) -> [[String]]` (Core/Albums/VersionDuplicates.swift:34)
- `static func candidates(_ entries: [Entry]) -> [[Entry]]` (Core/Albums/VersionDuplicates.swift:60)
- `static func sameRecording(_ a: Entry, _ b: Entry, release: [String: Int], same: (String, String) -> Bool) -> Bool` (Core/Albums/VersionDuplicates.swift:66)

### VersionDuplicates.Copy (struct)

Declared: `Core/Albums/VersionDuplicates.swift:12`

Used by: not traced (another type has the same name).

- `let sourceID: String` (Core/Albums/VersionDuplicates.swift:13)
- `let albumTitle: String` (Core/Albums/VersionDuplicates.swift:14)

### VersionDuplicates.Entry (struct)

Declared: `Core/Albums/VersionDuplicates.swift:4`

Used by: not traced (another type has the same name).

- `let albumID: String` (Core/Albums/VersionDuplicates.swift:5)
- `let albumTitle: String` (Core/Albums/VersionDuplicates.swift:6)
- `let trackID: String` (Core/Albums/VersionDuplicates.swift:7)
- `let key: String` (Core/Albums/VersionDuplicates.swift:8)
- `var path: String?` (Core/Albums/VersionDuplicates.swift:9)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albumID (5 types)

- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:65`
- ArtworkLimits.MotionShown: `Core/Artwork/ArtworkLimits.swift:49`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:12`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:5`

### albumTitle (9 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:67`
- DatabaseStore.TagOverride: `Backend/Library/DatabaseStore.swift:25`
- FileTags: `Core/Library/FileTags.swift:6`
- MediaItem: `Core/Models/MusicModels.swift:26`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:666`
- ModuleTrack: `Backend/Modules/ModuleModels.swift:7`
- PlayHistoryStore.AlbumStats: `Backend/Library/PlayHistoryStore.swift:199`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:14`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:6`

### candidates (3 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:25`
- LyricsService: `Backend/Lyrics/LyricsService.swift:154`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:60`

### copies (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:17`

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

### largestBytes (2 types)

- AvatarPhoto: `Backend/Create/OwnAvatar.swift:6`
- SoundMatchLimits: `Core/Albums/SoundMatchLimits.swift:5`

### path (9 types)

- AvatarImage: `Views/Shared/AvatarImage.swift:4`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:21`
- PictureCardShape: `Views/Shared/ArtworkView.swift:38`
- SidesOnlyClip: `Views/Shared/SwipePager.swift:315`
- SongCommentTail: `Views/NowPlaying/SongCommentsViews.swift:70`
- SongKey.Place: `Core/Library/SongKey.swift:37`
- TiltedCapsule: `Views/Album/AlbumActionRow.swift:418`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:9`
- ZIPDirectory.Entry: `Core/Library/ZIPDirectory.swift:5`

### recordings (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:77`
- SongCopies: `Backend/Duplicates/SongCopies.swift:5`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:34`

### sourceID (4 types)

- AlbumDetailView.SongDuplicate: `Views/Album/AlbumDetailView.swift:66`
- MediaLibrary.DuplicateCopy: `Backend/Library/MediaLibrary.swift:665`
- Song: `Backend/Models/Models.swift:16`
- VersionDuplicates.Copy: `Core/Albums/VersionDuplicates.swift:13`

### trackID (6 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:144`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`
