# Vitrine

Folder `Backroom/Vitrine`: 3 files, 6 types, 47 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Views-Shared (4), Core-Models (2), Backend-Artwork (1), Backend-Lyrics (1), Backend-Playback (1), Backend-Work (1), Core-Shared (1).

Its types are used from: Views-NowPlaying (1).

## Files

- `Vitrine/VitrineFullscreenPlayer.swift`: VitrineFullscreenPlayer, VitrineLyricLine, VitrineMotionLoader
- `Vitrine/VitrineNowPlayingAdapter.swift`: VitrineNowPlayingAdapter, VitrineNowPlayingHost
- `Vitrine/VitrineWordTiming.swift`: VitrineWordTiming

## Types

### VitrineFullscreenPlayer (struct)

Declared: `Vitrine/VitrineFullscreenPlayer.swift:125`

Used by 1 files: `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: LoopingVideoView, TrailingSwipeMarker.View, VitrineLyricLine, VitrineMotionLoader, VitrineWordTiming, Work

- `let artist: String` (Vitrine/VitrineFullscreenPlayer.swift:126)
- `let album: String` (Vitrine/VitrineFullscreenPlayer.swift:127)
- `let cover: UIImage?` (Vitrine/VitrineFullscreenPlayer.swift:128)
- `let lines: [VitrineLyricLine]` (Vitrine/VitrineFullscreenPlayer.swift:129)
- `let currentTimeMs: Int` (Vitrine/VitrineFullscreenPlayer.swift:130)
- `var lyricDelayMs: Int` (Vitrine/VitrineFullscreenPlayer.swift:131)
- `var lyricsReady` (Vitrine/VitrineFullscreenPlayer.swift:132)
- `var onSeek: ((Int) -> Void)?` (Vitrine/VitrineFullscreenPlayer.swift:133)
- `var onClose: (() -> Void)?` (Vitrine/VitrineFullscreenPlayer.swift:134)
- `var body: some View` (Vitrine/VitrineFullscreenPlayer.swift:142)

### VitrineLyricLine (struct)

Declared: `Vitrine/VitrineFullscreenPlayer.swift:24`

Used by 1 files: `Vitrine/VitrineNowPlayingAdapter.swift` 3

Uses: LoopingVideoView, TrailingSwipeMarker.View, VitrineFullscreenPlayer, VitrineMotionLoader, VitrineWordTiming, Work

- `let id` (Vitrine/VitrineFullscreenPlayer.swift:25)
- `let startMs: Int` (Vitrine/VitrineFullscreenPlayer.swift:26)
- `let endMs: Int` (Vitrine/VitrineFullscreenPlayer.swift:27)
- `let text: String` (Vitrine/VitrineFullscreenPlayer.swift:28)
- `let wordTimes: [(start: Int, end: Int, text: String)]?` (Vitrine/VitrineFullscreenPlayer.swift:30)
- `func hash(into hasher: inout Hasher)` (Vitrine/VitrineFullscreenPlayer.swift:32)
- `static func == (l: VitrineLyricLine, r: VitrineLyricLine) -> Bool` (Vitrine/VitrineFullscreenPlayer.swift:33)

### VitrineMotionLoader (class)

Declared: `Vitrine/VitrineFullscreenPlayer.swift:46`

Used by 1 files: `Vitrine/VitrineNowPlayingAdapter.swift` 1

Uses: LoopingVideoView, TrailingSwipeMarker.View, VitrineFullscreenPlayer, VitrineLyricLine, VitrineWordTiming, Work

- `var videoURL: URL?` (Vitrine/VitrineFullscreenPlayer.swift:47)
- `var isLoading` (Vitrine/VitrineFullscreenPlayer.swift:48)
- `func load(artist: String, album: String)` (Vitrine/VitrineFullscreenPlayer.swift:56)
- `func use(_ cover: UIImage?)` (Vitrine/VitrineFullscreenPlayer.swift:79)
- `func prefetch(artist: String, album: String)` (Vitrine/VitrineFullscreenPlayer.swift:112)

### VitrineNowPlayingAdapter (class)

Declared: `Vitrine/VitrineNowPlayingAdapter.swift:14`

Used by: no other file.

Uses: ArtworkLoader, Covers, LyricLine, LyricsService, MediaItem, PlaybackClock, SongLength, TrailingSwipeMarker.View, VitrineFullscreenPlayer, VitrineLyricLine, VitrineMotionLoader, VitrineNowPlayingHost

- `var cover: UIImage?` (Vitrine/VitrineNowPlayingAdapter.swift:15)
- `var lines: [VitrineLyricLine]` (Vitrine/VitrineNowPlayingAdapter.swift:16)
- `var ready` (Vitrine/VitrineNowPlayingAdapter.swift:17)
- `private(set) var key` (Vitrine/VitrineNowPlayingAdapter.swift:18)
- `func load(track: MediaItem) async` (Vitrine/VitrineNowPlayingAdapter.swift:20)
- `static func vitrineLines(from lyrics: Lyrics?, durationMs: Int) -> [VitrineLyricLine]` (Vitrine/VitrineNowPlayingAdapter.swift:35)

### VitrineNowPlayingHost (struct)

Declared: `Vitrine/VitrineNowPlayingAdapter.swift:72`

Used by 1 files: `Views/NowPlaying/NowPlayingView.swift` 1

Uses: ArtworkLoader, Covers, LyricLine, LyricsService, MediaItem, PlaybackClock, SongLength, TrailingSwipeMarker.View, VitrineFullscreenPlayer, VitrineLyricLine, VitrineMotionLoader, VitrineNowPlayingAdapter

- `let track: MediaItem` (Vitrine/VitrineNowPlayingAdapter.swift:74)
- `var clock: PlaybackClock` (Vitrine/VitrineNowPlayingAdapter.swift:75)
- `var lyricDelayMs: Int` (Vitrine/VitrineNowPlayingAdapter.swift:76)
- `let onSeek: (TimeInterval) -> Void` (Vitrine/VitrineNowPlayingAdapter.swift:77)
- `let onClose: () -> Void` (Vitrine/VitrineNowPlayingAdapter.swift:78)
- `var prefetchNext: MediaItem?` (Vitrine/VitrineNowPlayingAdapter.swift:81)
- `var body: some View` (Vitrine/VitrineNowPlayingAdapter.swift:85)

### VitrineWordTiming (enum)

Declared: `Vitrine/VitrineWordTiming.swift:15`

Used by 1 files: `Vitrine/VitrineFullscreenPlayer.swift` 2

- `static let lineBaseMs` (Vitrine/VitrineWordTiming.swift:16)
- `static let msPerLetter` (Vitrine/VitrineWordTiming.swift:17)
- `static let minGapShare` (Vitrine/VitrineWordTiming.swift:18)
- `static let maxStretch` (Vitrine/VitrineWordTiming.swift:19)
- `static let wordWeight` (Vitrine/VitrineWordTiming.swift:20)
- `static let syllableLetters` (Vitrine/VitrineWordTiming.swift:21)
- `static func estimateWords(line text: String, startMs: Int, gapMs: Int) -> [(start: Int, end: Int)]` (Vitrine/VitrineWordTiming.swift:25)
- `static func isUnspaced(_ s: String) -> Bool` (Vitrine/VitrineWordTiming.swift:61)
- `static func isUnspacedScalar(_ v: UInt32) -> Bool` (Vitrine/VitrineWordTiming.swift:65)
- `static func isDictionaryScalar(_ v: UInt32) -> Bool` (Vitrine/VitrineWordTiming.swift:76)
- `static func lettersIn(_ text: String) -> Int` (Vitrine/VitrineWordTiming.swift:85)
- `static func piecesOf(_ line: String) -> [String]` (Vitrine/VitrineWordTiming.swift:95)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

### album (25 types)

- ActivityScan: `Backend/Support/WorkActivity.swift:54`
- AlbumDetailView: `Views/Album/AlbumDetailView.swift:15`
- AlbumVersionsPage: `Views/Album/LocalAlbumView.swift:728`
- ArtistAlbumIndex: `Backend/Search/ArtistAlbumIndex.swift:33`
- CatalogMerge: `Backend/Search/CatalogMerge.swift:54`
- ImportedSong: `Core/Import/LibraryImportFile.swift:6`
- LibraryAlbumCell: `Views/Library/LibraryListsView.swift:321`
- LibraryAlbumIndex: `Backend/Library/LibraryAlbumIndex.swift:40`
- LibraryAlbumLabels: `Views/Library/LibraryListsView.swift:353`
- LibraryAlbumTile: `Views/Library/LibraryHome.swift:407`
- LibraryState: `Backend/State/LibraryState.swift:269`
- LibraryTwin.Song: `Core/Search/CatalogIdentity.swift:216`
- LocalAlbumMenu: `Views/Album/AlbumActionMenu.swift:348`
- LocalAlbumPageModel: `Views/Album/LocalAlbumView.swift:35`
- LocalAlbumView: `Views/Album/LocalAlbumView.swift:267`
- OnlineAlbumMenu: `Views/Album/AlbumActionMenu.swift:409`
- OnlineAlbumVersionsPage: `Views/Album/OnlineAlbumView.swift:253`
- RecordingPick.Song: `Core/Search/CatalogIdentity.swift:274`
- ScrobbleItem: `Core/Models/MusicModels.swift:183`
- SearchService: `Backend/Search/SearchService.swift:317`
- ShareText: `Core/Shared/ShareText.swift:6`
- SongShown: `Core/SongState/SongState.swift:34`
- StartPlayback: `Backend/Playback/StartPlayback.swift:6`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:32`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:127`

### artist (22 types)

- AlbumEditDraft.Fields: `Views/Album/AlbumEditPanel.swift:58`
- AlbumSortKeys: `Core/Library/AlbumOrder.swift:115`
- AppleCardsSeeAllView: `Views/Artist/AppleSeeAllViews.swift:95`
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

### clock (10 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:34`
- NowPlayingView: `Views/NowPlaying/NowPlayingView.swift:51`
- PlaybackBarRow: `Views/NowPlaying/NowPlayingProgressBars.swift:180`
- PlaybackCoordinator: `Backend/Playback/PlaybackCoordinator.swift:28`
- PopupBarProgressSink: `Views/NowPlaying/PopupBar.swift:128`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:68`
- SongCommentTimeButton: `Views/NowPlaying/SongCommentsViews.swift:368`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:149`
- SongLength: `Core/Shared/SongLength.swift:20`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:75`

### cover (6 types)

- AlbumZoomGrid: `Views/Album/AlbumZoomPush.swift:184`
- SocialReactionRow: `Views/Social/SocialInbox.swift:172`
- SongCodeCard: `Views/Social/SongShareSheet.swift:218`
- SongShown: `Core/SongState/SongState.swift:39`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:128`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:15`

### isLoading (3 types)

- ImageStore: `Backend/Artwork/ImageStore.swift:205`
- Store: `Backend/Store/Cache.swift:108`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:48`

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

### lines (7 types)

- HistorySongSection: `Views/History/HistorySongSection.swift:32`
- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:4`, `Backend/Lyrics/LyricFileRead.swift:18`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:6`
- Lyrics: `Core/Models/MusicModels.swift:172`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:183`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:129`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:16`

### load (15 types)

- AlbumBackdropBlur: `Views/Album/AlbumBackdrop.swift:154`
- AudioEnvelope: `Backend/Playback/AudioEnvelope.swift:29`
- AvatarPicture: `Views/Shared/AvatarImage.swift:57`
- Covers: `Backend/Artwork/Covers.swift:44`
- HistoryChunks: `Backend/History/HistoryChunks.swift:18`, `Backend/History/HistoryChunks.swift:34`
- ImageStore: `Backend/Artwork/ImageStore.swift:242`
- ImportAppIcons: `Backend/Import/ImportAppIcons.swift:10`
- LocalArtistSectionsCache: `Views/Artist/LocalArtistSections.swift:200`
- PlaybackSessionStore: `Backend/Playback/PlaybackSessionStore.swift:65`
- SavedFolder: `Backend/SavedData/SavedFolder.swift:70`
- SearchGenres: `Views/Search/SearchGenres.swift:16`
- SongComments: `Views/NowPlaying/SongComments.swift:119`
- SoundMatch: `Backend/Albums/SoundMatch.swift:247`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:56`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:20`

### lyricDelayMs (2 types)

- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:131`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:76`

### onClose (4 types)

- CoverEditButtons: `Views/Album/AlbumEditPieces.swift:32`
- TipCard: `Views/Onboarding/Tips.swift:184`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:134`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:78`

### onSeek (6 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:35`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:70`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:403`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:150`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:133`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:77`

### prefetch (4 types)

- ArtworkCache: `Backend/Artwork/ArtworkCache.swift:72`
- Covers: `Backend/Artwork/Covers.swift:53`
- LyricsService: `Backend/Lyrics/LyricsService.swift:91`
- VitrineMotionLoader: `Vitrine/VitrineFullscreenPlayer.swift:112`

### ready (5 types)

- CatalogRegroup.Output: `Views/Trackers/ArtistCatalogRegroup.swift:29`
- MediaLibrary: `Backend/Library/MediaLibrary.swift:122`
- SocialSongFind: `Core/Create/SocialSongFind.swift:36`, `Core/Create/SocialSongFind.swift:67`
- SocialSongFinder: `Backend/Create/SocialSongFinder.swift:14`
- VitrineNowPlayingAdapter: `Vitrine/VitrineNowPlayingAdapter.swift:17`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:370`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:192`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`
