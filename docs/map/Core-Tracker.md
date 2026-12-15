# Core-Tracker

Folder `Backroom/Core/Tracker`: 2 files, 2 types, 25 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Downloads (1), Core-Models (1), Core-Shared (1), Core-Support (1).

Its types are used from: Views-Trackers (6), Backend-Artwork (1), Backend-Library (1), Backend-Playback (1), Views-Album (1).

## Files

- `Core/Tracker/TrackerRules+Text.swift`: TrackerRules
- `Core/Tracker/TrackerTakes.swift`: TrackerTakes

## Types

### TrackerRules (enum)

Declared: `Core/Tracker/TrackerRules+Text.swift:3`; extended: `Backend/Tracker/TrackerRules.swift:4`

Used by 5 files: `Backend/Artwork/ArtworkStore.swift` 1, `Views/Album/AlbumPresentation.swift` 1, `Views/Trackers/ArtistCatalogRegroup.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 3, `Views/Trackers/TrackerSongs.swift` 4

Uses: DownloadNames, SongLength, TagText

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

### TrackerTakes (enum)

Declared: `Core/Tracker/TrackerTakes.swift:3`

Used by 5 files: `Backend/Library/OfflineDownloadManager.swift` 2, `Backend/Playback/PlaybackCoordinator+MissingTracks.swift` 1, `Views/Trackers/ArtistCatalogRegroup.swift` 3, `Views/Trackers/ArtistCatalogView.swift` 2, `Views/Trackers/TrackerSongs.swift` 1

Uses: DownloadNames, MediaItem

- `static func versionBaseKey(_ title: String) -> String` (Core/Tracker/TrackerTakes.swift:9)
- `static func versionNumber(_ title: String) -> Int` (Core/Tracker/TrackerTakes.swift:14)
- `static func filterLatestVersions(_ items: [MediaItem], latestOnly: Bool) -> [MediaItem]` (Core/Tracker/TrackerTakes.swift:28)
- `static func latestTrackerVersions(_ items: [MediaItem]) -> [MediaItem]` (Core/Tracker/TrackerTakes.swift:33)
- `static func winningTakes(_ items: [MediaItem]) -> [MediaItem]` (Core/Tracker/TrackerTakes.swift:40)
- `static func isSnippetTake(_ item: MediaItem) -> Bool` (Core/Tracker/TrackerTakes.swift:105)
- `static func hasPreferredMarker(_ title: String) -> Bool` (Core/Tracker/TrackerTakes.swift:110)
- `static func isTrashTake(_ title: String) -> Bool` (Core/Tracker/TrackerTakes.swift:117)
- `static func titleTokens(_ title: String) -> Set<String>` (Core/Tracker/TrackerTakes.swift:128)
- `static func titleArtistPrefix(_ title: String) -> String` (Core/Tracker/TrackerTakes.swift:149)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### seconds (14 types)

- AlbumStats: `Core/Stats/PlayStats.swift:73`
- ArtistStats: `Core/Stats/PlayStats.swift:57`
- BarWatch.Move: `Core/Shared/BarMotion.swift:44`
- HomeScrollFade: `Views/Library/LibraryView.swift:115`
- MapTop: `Core/History/MapDays.swift:10`
- PlayShare.Row: `Core/Models/PlayShare.swift:7`
- PlayedStats: `Core/Stats/PlayStats.swift:5`
- SongStats: `Core/Stats/PlayStats.swift:64`
- SoundMatch: `Backend/Albums/SoundMatch.swift:242`
- SoundMatch.Audio: `Backend/Albums/SoundMatch.swift:11`
- StatsDay: `Core/Stats/PlayStats.swift:103`
- StereoAudio: `Backend/Clean/CleanAudio.swift:12`
- TrackerRules: `Core/Tracker/TrackerRules+Text.swift:20`
- WeeklyRecapData.Album: `Core/Stats/WeeklyRecapData.swift:9`
