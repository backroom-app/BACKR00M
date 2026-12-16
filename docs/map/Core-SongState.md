# Core-SongState

Folder `Backroom/Core/SongState`: 1 files, 7 types, 27 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Albums (1), Core-Downloads (1), Core-Library (1), Core-Models (1).

Its types are used from: Views-Album (6), Views-Artist (2), Views-NowPlaying (2), Views-Search (2), Backend-State (1), Views-Library (1), Views-Shared (1).

## Files

- `Core/SongState/SongState.swift`: SongShown, SongShown.Copy, SongShown.NowPlaying, SongShown.Place, SongShown.Playback, SongShown.Rating, SongShown.State

## Types

### SongShown (struct)

Declared: `Core/SongState/SongState.swift:3`

Used by 15 files: `Backend/State/LibraryStateShown.swift` 4, `Views/Album/AlbumDetailView+LightPage.swift` 1, `Views/Album/AlbumDetailView+Popular.swift` 1, `Views/Album/AlbumDetailView+Row.swift` 2, `Views/Album/AlbumDetailView+Sections.swift` 1, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/AlbumSongRow.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView+TopSongs.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/NowPlaying/LNPopupSkipInstaller.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Search/SearchView+FeatureRow.swift` 3, `Views/Search/SearchView+Rows.swift` 1, `Views/Shared/ExplicitBadge.swift` 2

Uses: MediaItem, SongKey, TrackDownloadStatus, VersionDuplicates

- `let id: String` (Core/SongState/SongState.swift:30)
- `let key: String` (Core/SongState/SongState.swift:31)
- `let title: String` (Core/SongState/SongState.swift:32)
- `let artist: String` (Core/SongState/SongState.swift:33)
- `let album: String?` (Core/SongState/SongState.swift:34)
- `let albumArtist: String?` (Core/SongState/SongState.swift:35)
- `let length: TimeInterval?` (Core/SongState/SongState.swift:36)
- `let number: Int?` (Core/SongState/SongState.swift:37)
- `let disc: Int?` (Core/SongState/SongState.swift:38)
- `let cover: URL?` (Core/SongState/SongState.swift:39)
- `let rating: Rating` (Core/SongState/SongState.swift:40)
- `let isVideo: Bool` (Core/SongState/SongState.swift:41)
- `let place: Place` (Core/SongState/SongState.swift:42)
- `let download: TrackDownloadStatus` (Core/SongState/SongState.swift:43)
- `let isFavorite: Bool` (Core/SongState/SongState.swift:44)
- `let playback: Playback` (Core/SongState/SongState.swift:45)
- `let copy: Copy` (Core/SongState/SongState.swift:46)
- `static func make(_ item: MediaItem, download: TrackDownloadStatus, audioGone: Bool = false, in state: State) -> SongShown` (Core/SongState/SongState.swift:48)
- `static func list(_ items: [MediaItem], download: (MediaItem) -> TrackDownloadStatus, audioGone: (MediaItem) -> Bool, inLibrary: (String) -> Bool, isFavorite: (String) -> Bool, playsClean: (String) -> Bool, copies: [String: [VersionDuplicates.Copy]], nowPlaying: NowPlaying?, loadingID: String?) -> [SongShown]` (Core/SongState/SongState.swift:72)

### SongShown.Copy (enum)

Declared: `Core/SongState/SongState.swift:10`

Used by: not traced (another type has the same name).

Uses: MediaItem, SongKey, SongShown.Playback, SongShown.Rating, TrackDownloadStatus, VersionDuplicates

Cases: single, sameAlbum, otherAlbums

### SongShown.NowPlaying (struct)

Declared: `Core/SongState/SongState.swift:16`

Used by: not traced (another type has the same name).

Uses: MediaItem, SongKey, SongShown.Playback, SongShown.Rating, TrackDownloadStatus, VersionDuplicates

- `var id: String` (Core/SongState/SongState.swift:17)
- `var showsPlaying: Bool` (Core/SongState/SongState.swift:18)

### SongShown.Place (enum)

Declared: `Core/SongState/SongState.swift:6`

Used by: not traced (another type has the same name).

Uses: MediaItem, SongKey, SongShown.Playback, SongShown.Rating, TrackDownloadStatus, VersionDuplicates

Cases: onPhone, gone, historyOnly, online

### SongShown.Playback (enum)

Declared: `Core/SongState/SongState.swift:8`

Used by: no other file.

Uses: MediaItem, SongKey, SongShown.Rating, TrackDownloadStatus, VersionDuplicates

Cases: idle, loading, playing, paused

### SongShown.Rating (enum)

Declared: `Core/SongState/SongState.swift:4`

Used by: no other file.

Uses: MediaItem, SongKey, SongShown.Playback, TrackDownloadStatus, VersionDuplicates

Cases: plain, explicit, cleaned

### SongShown.State (struct)

Declared: `Core/SongState/SongState.swift:21`

Used by: not traced (another type has the same name).

Uses: MediaItem, SongKey, SongShown.Playback, SongShown.Rating, TrackDownloadStatus, VersionDuplicates

- `var library: Set<String>` (Core/SongState/SongState.swift:22)
- `var favorites: Set<String>` (Core/SongState/SongState.swift:23)
- `var playsClean: Set<String>` (Core/SongState/SongState.swift:24)
- `var copies: [String: [VersionDuplicates.Copy]]` (Core/SongState/SongState.swift:25)
- `var nowPlaying: NowPlaying?` (Core/SongState/SongState.swift:26)
- `var loadingID: String?` (Core/SongState/SongState.swift:27)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### albumArtist (3 types)

- ScrobbleItem: `Core/Models/MusicModels.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:52`
- SongShown: `Core/SongState/SongState.swift:35`

### copies (4 types)

- LibraryState: `Backend/State/LibraryState.swift:815`
- SameRecordings: `Core/Albums/VersionDuplicates.swift:88`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:24`

### copy (3 types)

- FavoriteMove: `Core/Library/FavoriteMove.swift:29`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:184`
- SongShown: `Core/SongState/SongState.swift:46`

### cover (8 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:6`
- PlaySessions: `Core/History/PlaySessions.swift:108`
- SocialReactionRow: `Views/Social/SocialInbox.swift:262`
- SongCodeCard: `Views/Social/SongShareSheet.swift:219`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### disc (5 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:404`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`
- DiscCover.Track: `Core/Artwork/DiscCover.swift:5`
- SongShown: `Core/SongState/SongState.swift:38`

### download (6 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- ExportifyWebView.Catcher: `Views/Settings/ExportifyImportView.swift:271`, `Views/Settings/ExportifyImportView.swift:290`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:318`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- RoadPacks: `Backend/History/RoadPacks.swift:96`
- SongShown: `Core/SongState/SongState.swift:43`

### favorites (7 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:240`
- OfflineDownloadManager.PendingBatch: `Backend/Library/OfflineDownloadManager.swift:550`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:138`
- SongShown.State: `Core/SongState/SongState.swift:23`
- TidalLibrary: `Core/Import/WebSession/TidalLibrary.swift:57`

### isFavorite (2 types)

- LibraryState: `Backend/State/LibraryState.swift:301`
- SongShown: `Core/SongState/SongState.swift:44`

### length (5 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:289`
- SongComments: `Views/NowPlaying/SongComments.swift:428`
- SongShown: `Core/SongState/SongState.swift:36`

### library (4 types)

- OnlineArtist: `Views/Artist/ArtistShelves.swift:41`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:62`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:402`
- SongShown.State: `Core/SongState/SongState.swift:22`

### list (8 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- ListPlayOrigin: `Core/Playback/ListBackdrop.swift:4`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialChats: `Views/Social/SocialChats.swift:15`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### loadingID (2 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:245`
- SongShown.State: `Core/SongState/SongState.swift:27`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Backend/State/LibraryArtistIndex.swift:71`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:20`

### nowPlaying (10 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:244`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:58`, `Views/Shared/ExplicitBadge.swift:62`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:206`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:304`
- GridTile: `Views/Shared/StatsLook.swift:160`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:414`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:474`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:441`
- LibraryState: `Backend/State/LibraryState.swift:323`
- SongShown.State: `Core/SongState/SongState.swift:26`

### number (3 types)

- CatalogRow: `Core/Search/CatalogRow.swift:9`
- Song: `Backend/Models/Models.swift:8`
- SongShown: `Core/SongState/SongState.swift:37`

### place (14 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- HomeScrollFade: `Views/Library/LibraryView.swift:113`
- MapBubble: `Core/History/MapBubble.swift:33`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SchoolPlace: `Core/Models/SchoolSearch.swift:5`
- SchoolSearch: `Core/Models/SchoolSearch.swift:19`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:106`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`
- TrailStore: `Backend/History/TrailStore.swift:7`

### showsPlaying (3 types)

- ListBackdrop: `Core/Playback/ListBackdrop.swift:9`
- PlaybackRules: `Core/Playback/PlaybackRules.swift:90`
- SongShown.NowPlaying: `Core/SongState/SongState.swift:18`
