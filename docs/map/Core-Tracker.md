# Core-Tracker

Folder `Backroom/Core/Tracker`: 1 files, 1 types, 15 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (1), Core-Support (1).

Its types are used from: Views-Trackers (3), Backend-Artwork (1), Views-Album (1).

## Files

- `Core/Tracker/TrackerRules+Text.swift`: TrackerRules

## Types

### TrackerRules (enum)

Declared: `Core/Tracker/TrackerRules+Text.swift:3`; extended: `Backend/Tracker/TrackerRules.swift:4`

Used by 5 files: `Backend/Artwork/ArtworkStore.swift` 1, `Views/Album/AlbumPresentation.swift` 1, `Views/Trackers/ArtistCatalogRegroup.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 3, `Views/Trackers/TrackerSongs.swift` 4

Uses: OfflineDownloadManager, SongLength, TagText

- `static func keeps(_ track: V3Track) -> Bool` (Backend/Tracker/TrackerRules.swift:11)
- `static func displayTokens(_ track: V3Track) -> [String]` (Backend/Tracker/TrackerRules.swift:15)
- `static func subtitle(_ track: V3Track) -> String` (Backend/Tracker/TrackerRules.swift:19)
- `static func eraArtworkURL(_ era: V3Era) -> URL?` (Backend/Tracker/TrackerRules.swift:23)
- `static func trackArtistName(_ track: V3Track, trackerArtist: String) -> String` (Backend/Tracker/TrackerRules.swift:33)
- `static func cleanTrackTitle(_ title: String) -> String` (Backend/Tracker/TrackerRules.swift:43)
- `static func trackYear(_ track: V3Track) -> Int?` (Backend/Tracker/TrackerRules.swift:47)
- `static func seconds(_ length: String?) -> TimeInterval?` (Core/Tracker/TrackerRules+Text.swift:20)
- `static func isDeadMarking(_ value: String) -> Bool` (Core/Tracker/TrackerRules+Text.swift:27)
- `static func isLongEnough(_ length: String?) -> Bool` (Core/Tracker/TrackerRules+Text.swift:32)
- `static func isLowQuality(_ quality: String?) -> Bool` (Core/Tracker/TrackerRules+Text.swift:37)
- `static func splitArtistPrefix(_ title: String) -> (artist: String?, title: String)` (Core/Tracker/TrackerRules+Text.swift:44)
- `static func featuredArtists(in title: String, credits: [String] = []) -> String?` (Core/Tracker/TrackerRules+Text.swift:53)
- `static func splitTitleFeature(_ title: String) -> (title: String, featured: String?)` (Core/Tracker/TrackerRules+Text.swift:62)
- `static func trackerDate(_ s: String?) -> Date?` (Core/Tracker/TrackerRules+Text.swift:84)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### seconds (10 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- BarWatch.Move: `Core/Shared/BarMotion.swift:44`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
