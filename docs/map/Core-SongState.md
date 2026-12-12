# Core-SongState

Folder `Backroom/Core/SongState`: 1 files, 7 types, 27 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Albums (1), Core-Downloads (1), Core-Library (1), Core-Models (1).

Its types are used from: Views-Album (3), Views-Artist (2), Views-NowPlaying (2), Backend-State (1), Views-Library (1), Views-Search (1), Views-Shared (1).

## Files

- `Core/SongState/SongState.swift`: SongShown, SongShown.Copy, SongShown.NowPlaying, SongShown.Place, SongShown.Playback, SongShown.Rating, SongShown.State

## Types

### SongShown (struct)

Declared: `Core/SongState/SongState.swift:3`

Used by 11 files: `Backend/State/LibraryStateShown.swift` 4, `Views/Album/AlbumDetailView.swift` 5, `Views/Album/AlbumRowDownloads.swift` 2, `Views/Album/AlbumSongRow.swift` 1, `Views/Artist/AppleSeeAllViews.swift` 1, `Views/Artist/OnlineArtistView.swift` 1, `Views/Library/LibraryHome.swift` 1, `Views/NowPlaying/LNPopupSkipInstaller.swift` 1, `Views/NowPlaying/NowPlayingView.swift` 1, `Views/Search/SearchView.swift` 4, `Views/Shared/ExplicitBadge.swift` 2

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

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:726`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:321`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:353`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:412`
- LibraryState: `Backend/State/LibraryState.swift:301`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:253`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:314`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:254`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:317`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### albumArtist (3 types)

- ScrobbleItem: `Core/Models/MusicModels.swift:184`
- SearchLead: `Core/Search/SearchLead.swift:52`
- SongShown: `Core/SongState/SongState.swift:35`

### artist (22 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:58`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:97`
- AppleSearchRanking: `Backend/Search/AppleSearchRanking.swift:251`
- ArtistCatalogView: `Views/Trackers/ArtistCatalogView.swift:13`
- ArtworkGridTile: `Views/Shared/StatsLook.swift:241`
- ImportedSong: `Core/Import/LibraryImportFile.swift:5`
- LibraryFirstScreen.Tile: `Backend/Library/LibraryFirstScreen.swift:9`
- OnlineArtistView: `Views/Artist/OnlineArtistView.swift:17`
- PlaySessions.Key: `Core/History/PlaySessions.swift:27`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:273`
- ScrobbleItem: `Core/Models/MusicModels.swift:181`
- SearchLead.ShelfAlbum: `Core/Search/SearchLead.swift:7`
- SessionFilters: `Views/History/SessionsHeader.swift:4`
- SocialFriends.Listen: `Backend/Create/SocialFriends.swift:85`
- SocialFriends.Song: `Backend/Create/SocialFriends.swift:6`
- SocialListenersPage: `Views/Social/SocialProfile.swift:815`
- SocialSchoolArtistRow: `Views/Social/SocialProfile.swift:742`
- SocialSong: `Views/Social/SocialSample.swift:20`
- SongShown: `Core/SongState/SongState.swift:33`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:44`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:126`

### copies (3 types)

- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:68`
- SongShown.State: `Core/SongState/SongState.swift:25`
- VersionDuplicates: `Core/Albums/VersionDuplicates.swift:17`

### copy (3 types)

- FavoriteMove: `Core/Library/FavoriteMove.swift:29`
- SocialLinkBar: `Views/Social/SocialProfileCode.swift:184`
- SongShown: `Core/SongState/SongState.swift:46`

### cover (6 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- SocialReactionRow: `Views/Social/SocialInbox.swift:172`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### disc (4 types)

- ArtworkStore.ArtworkDiscRecord: `Backend/Artwork/ArtworkStore.swift:24`
- ArtworkStore.DiscArtworkOptions: `Backend/Artwork/ArtworkStore.swift:390`
- DiscBackdropLayer: `Views/Album/AlbumBackdrop.swift:10`
- SongShown: `Core/SongState/SongState.swift:38`

### download (4 types)

- AlbumDownloads: `Backend/Downloads/Downloads.swift:59`
- OfflineDownloadManager: `Backend/Library/OfflineDownloadManager.swift:484`
- RangedDownload: `Backend/Playback/RangedDownload.swift:72`
- SongShown: `Core/SongState/SongState.swift:43`

### favorites (5 types)

- LibraryHomeShelves: `Core/Library/LibraryPinList.swift:105`
- LibraryState: `Backend/State/LibraryState.swift:269`
- SocialFriends.Person: `Backend/Create/SocialFriends.swift:13`
- SocialProfile: `Views/Social/SocialSample.swift:115`
- SongShown.State: `Core/SongState/SongState.swift:23`

### isFavorite (2 types)

- LibraryState: `Backend/State/LibraryState.swift:325`
- SongShown: `Core/SongState/SongState.swift:44`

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

### length (4 types)

- CleanPrint: `Core/Clean/CleanPrint.swift:9`
- PageSwipeShift: `Views/Shared/SwipePager.swift:257`
- SocialGhost: `Views/Social/SocialProfile.swift:286`
- SongShown: `Core/SongState/SongState.swift:36`

### library (3 types)

- OnlineArtist: `Views/Artist/ArtistShelves.swift:41`
- PageTitleSwipe: `Views/Shared/SwipePager.swift:402`
- SongShown.State: `Core/SongState/SongState.swift:22`

### list (6 types)

- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:44`, `Views/Shared/ExplicitBadge.swift:48`
- ListBoxFrame: `Views/Shared/UniversalButton.swift:101`
- RecentSearches: `Backend/Search/RecentSearches.swift:9`
- SheetFit.Fitter: `Core/Shared/SheetFit.swift:74`
- SocialFriends.People: `Backend/Create/SocialFriends.swift:26`
- SongShown: `Core/SongState/SongState.swift:72`

### make (6 types)

- CleanPrint: `Backend/Clean/CleanAudio.swift:332`
- LibraryArtistLookup: `Views/Artist/LocalArtistSections.swift:154`
- NativeBackdrop: `Views/NowPlaying/NativeBackdrop.swift:41`
- NowPlayingAnimatedArtwork: `Backend/Artwork/NowPlayingArtwork.swift:64`
- SongShown: `Core/SongState/SongState.swift:48`
- TrackDownloadStatus: `Core/Downloads/AlbumDownloadSummary.swift:26`

### nowPlaying (10 types)

- ArtworkGridTile: `Views/Shared/StatsLook.swift:242`
- ExplicitBadge: `Views/Shared/ExplicitBadge.swift:58`, `Views/Shared/ExplicitBadge.swift:62`
- FrameVideoSource: `Views/Shared/AnimatedCover.swift:207`
- FrameVideoView: `Views/Shared/AnimatedCover.swift:305`
- GridTile: `Views/Shared/StatsLook.swift:158`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:416`
- LibraryArtistTile: `Views/Library/LibraryHome.swift:476`
- LibraryPlaylistTile: `Views/Library/LibraryHome.swift:443`
- LibraryState: `Backend/State/LibraryState.swift:352`
- SongShown.State: `Core/SongState/SongState.swift:26`

### number (3 types)

- CatalogRow: `Core/Search/CatalogRow.swift:9`
- Song: `Backend/Models/Models.swift:8`
- SongShown: `Core/SongState/SongState.swift:37`

### place (9 types)

- ArtistMenu.From: `Views/Library/LibraryPins.swift:163`
- PictureBoxRow: `Views/Shared/ArtworkView.swift:20`
- SessionCalendar: `Core/History/ListeningSession.swift:231`
- SessionRecorder: `Backend/History/SessionRecorder.swift:93`
- SessionTracker: `Core/History/ListeningSession.swift:170`
- SettingsArtRow: `Views/Settings/SettingRow.swift:55`
- SettingsSongRow: `Views/Settings/SettingRow.swift:24`
- SongShown: `Core/SongState/SongState.swift:42`
- Toast: `Views/Shared/Toast.swift:63`

### showsPlaying (2 types)

- PlaybackRules: `Core/Playback/PlaybackRules.swift:90`
- SongShown.NowPlaying: `Core/SongState/SongState.swift:18`
