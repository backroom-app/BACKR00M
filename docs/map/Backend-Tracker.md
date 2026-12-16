# Backend-Tracker

Folder `Backroom/Backend/Tracker`: 3 files, 3 types, 8 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Backend-Store (2), Core-Downloads (1), Core-Search (1), Core-Support (1).

Its types are used from: Views-Trackers (3).

## Files

- `Backend/Tracker/TrackerArtistMatch.swift`: TrackerArtistMatch
- `Backend/Tracker/TrackerLinks.swift`: TrackerLinks, TrackerLinks.Saved
- `Backend/Tracker/TrackerRules.swift`: TrackerRules (extension)

## Types

### TrackerArtistMatch (enum)

Declared: `Backend/Tracker/TrackerArtistMatch.swift:6`

Used by 1 files: `Views/Trackers/TrackerArtistPhotos.swift` 1

Uses: CatalogMerge

- `static func pick(_ name: String, in artists: [Artist]) -> Artist?` (Backend/Tracker/TrackerArtistMatch.swift:7)

### TrackerLinks (enum)

Declared: `Backend/Tracker/TrackerLinks.swift:4`

Used by 2 files: `Views/Trackers/ArtistCatalogView.swift` 3, `Views/Trackers/TrackerSongs.swift` 2

Uses: Store, StorePolicy

- `static func saved(for artistID: String) async -> Saved` (Backend/Tracker/TrackerLinks.swift:21)
- `static func keep(resolved: [String: URL], failed: Set<String>, for artistID: String) async` (Backend/Tracker/TrackerLinks.swift:26)
- `static func forget(_ artistID: String) async` (Backend/Tracker/TrackerLinks.swift:31)

### TrackerLinks.Saved (struct)

Declared: `Backend/Tracker/TrackerLinks.swift:5`

Used by: not traced (another type has the same name).

Uses: Store, StorePolicy

- `var resolved: [String: String]` (Backend/Tracker/TrackerLinks.swift:6)
- `var failed: [String]` (Backend/Tracker/TrackerLinks.swift:7)
- `var urls: [String: URL]` (Backend/Tracker/TrackerLinks.swift:9)
- `var failedIDs: Set<String>` (Backend/Tracker/TrackerLinks.swift:10)

## Extensions here of types from elsewhere

### TrackerRules (from Core-Tracker)

Extended in: `Backend/Tracker/TrackerRules.swift:4`

- `static func keeps(_ track: V3Track) -> Bool` (Backend/Tracker/TrackerRules.swift:11)
- `static func displayTokens(_ track: V3Track) -> [String]` (Backend/Tracker/TrackerRules.swift:15)
- `static func subtitle(_ track: V3Track) -> String` (Backend/Tracker/TrackerRules.swift:19)
- `static func eraArtworkURL(_ era: V3Era) -> URL?` (Backend/Tracker/TrackerRules.swift:23)
- `static func trackArtistName(_ track: V3Track, trackerArtist: String) -> String` (Backend/Tracker/TrackerRules.swift:33)
- `static func cleanTrackTitle(_ title: String) -> String` (Backend/Tracker/TrackerRules.swift:43)
- `static func trackYear(_ track: V3Track) -> Int?` (Backend/Tracker/TrackerRules.swift:47)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### failed (8 types)

- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:8`
- CleanBook: `Core/Clean/CleanRun.swift:79`
- LibraryImport: `Core/Library/LibraryArchive.swift:37`
- OwnAvatar: `Backend/Create/OwnAvatar.swift:15`
- PushDevices: `Backend/Support/PushDevices.swift:36`
- SchoolFinder: `Views/Social/SocialSchoolSearch.swift:8`
- SessionPlaceSteps: `Core/History/SessionPlaceSteps.swift:95`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:7`

### forget (9 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:157`
- AnimatedArtworkService: `Backend/Artwork/AnimatedArtworkService.swift:292`
- Lantern: `Backend/Support/Lantern+Device.swift:189`
- LibraryLedger: `Backend/History/LibraryLedger.swift:342`
- ModuleRoles: `Backend/Modules/ModuleRoles.swift:73`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:177`
- NewestAnswerByKey: `Core/Work/Newest.swift:53`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:53`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:31`

### keep (9 types)

- Covers: `Backend/Artwork/Covers.swift:184`, `Backend/Artwork/Covers.swift:192`
- DownloadHandoff: `Core/Downloads/DownloadHandoff.swift:8`
- DuplicateFinder.Group: `Core/Duplicates/DuplicateFinder.swift:42`
- DuplicateLibrary: `Backend/Duplicates/DuplicateLibrary.swift:167`
- ImportPlaylist: `Core/Import/ImportPlaylist.swift:14`
- Lantern: `Backend/Support/Lantern+Device.swift:161`
- ModuleStreamLinks: `Core/Modules/ModuleMoves.swift:164`
- SilenceScans: `Backend/AudioFiles/SilenceScans.swift:45`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:26`

### keeps (2 types)

- SessionTracker: `Core/History/ListeningSession.swift:117`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:11`

### pick (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:140`
- RecordingPick: `Core/Search/CatalogIdentity.swift:334`
- SocialSongFind: `Core/Create/SocialSongFind.swift:59`
- SongCover: `Core/Artwork/SongCover.swift:47`
- TrackerArtistMatch: `Backend/Tracker/TrackerArtistMatch.swift:7`

### resolved (4 types)

- AlbumFactsStore: `Backend/Search/AlbumFactsStore.swift:102`, `Backend/Search/AlbumFactsStore.swift:106`
- CatalogRegroup.Inputs: `Views/Trackers/ArtistCatalogRegroup.swift:9`
- PrivateSymbol: `Backend/Support/PrivateSymbol.swift:20`
- TrackerLinks.Saved: `Backend/Tracker/TrackerLinks.swift:6`

### saved (11 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:24`
- AlbumEditDraft: `Views/Album/AlbumEditPanel.swift:53`
- ArtistSectionOrder: `Core/Artist/ArtistSectionOrder.swift:44`
- FreezeLog: `Debug/FreezeLog.swift:66`
- Lantern.Mark: `Backend/Support/Lantern.swift:47`
- LibraryFirstScreen: `Backend/Library/LibraryFirstScreen.swift:70`
- LibraryLedger: `Backend/History/LibraryLedger.swift:53`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:5`
- SocialFavoriteFourPage: `Views/Social/SocialSettings.swift:165`
- SongLoudness: `Backend/Playback/SongLoudness.swift:59`
- TrackerLinks: `Backend/Tracker/TrackerLinks.swift:21`

### subtitle (19 types)

- AppleArtistPageFetch: `Backend/Search/CatalogProviders.swift:515`
- ApplePageCard: `Core/Search/ArtistPage.swift:5`
- AppleSearchRanking.CatalogItem: `Backend/Search/AppleSearchRanking.swift:86`
- ArtistGroupAlbumChoice: `Views/Library/LocalArtistCatalogView.swift:108`
- ArtistSectionHeader: `Views/Artist/ArtistSectionHeader.swift:16`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ContentView: `App/ContentView.swift:555`
- DownloadHandoff: `Core/Downloads/DownloadHandoff.swift:20`
- GridTile: `Views/Shared/StatsLook.swift:157`
- LocalArtistSection: `Views/Artist/LocalArtistSections.swift:8`
- MCUIFrame.Track: `Views/MCUIHost/MCUIFrame.swift:8`
- OnlineAlbum: `Backend/Search/SearchProvider.swift:72`
- OnlineArtist: `Backend/Search/SearchProvider.swift:101`
- OnlinePlaylist: `Backend/Search/ApplePlaylist.swift:8`
- PictureCardLook: `Views/Shared/PictureCardLooks.swift:9`
- SettingsArtRow: `Views/Settings/SettingRow.swift:54`
- SettingsSongRow: `Views/Settings/SettingRow.swift:23`
- SocialPageTitle: `Views/Social/SocialProfile.swift:691`
- TrackerRules: `Backend/Tracker/TrackerRules.swift:19`
