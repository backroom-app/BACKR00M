# Views-Lyrics

Folder `Backroom/Views/Lyrics`: 3 files, 6 types, 20 members (not private). Written from the code by `python3 scripts/code-map.py --write`; the check fails when it is out of date. Paths are under `Backroom/`.

Uses types from: Core-Shared (11), Views-Shared (9), Backend-Lyrics (6), Views-Onboarding (5), Backend-Create (3), Core-Models (3), Debug (2), Views-NowPlaying (2), Backend-Playback (1), Backend-Search (1), Core-Search (1), Views-Album (1).

Its types are used from: Views-MCUIHost (1), Views-NowPlaying (1).

## Files

- `Views/Lyrics/AttachLyricsSheet.swift`: AttachLyricsSheet
- `Views/Lyrics/LyricsPane.swift`: LyricsPane
- `Views/Lyrics/LyricsPopovers.swift`: GeniusButton, LyricOffsetPopoverView, MeaningContent, MeaningSheet

## Types

### AttachLyricsSheet (struct)

Declared: `Views/Lyrics/AttachLyricsSheet.swift:8`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Design, Design.Space, Design.TextSize, ListActionSection, LyricsService, MediaItem, Notice, RecordingPick.Result, SearchService.Section, SocialFriends.State, TrailingSwipeMarker.View

- `let track: MediaItem` (Views/Lyrics/AttachLyricsSheet.swift:9)
- `let onAttached: (Lyrics) -> Void` (Views/Lyrics/AttachLyricsSheet.swift:10)
- `init(track: MediaItem, onAttached: (Lyrics) -> Void)` (Views/Lyrics/AttachLyricsSheet.swift:21)
- `var body: some View` (Views/Lyrics/AttachLyricsSheet.swift:28)

### GeniusButton (struct)

Declared: `Views/Lyrics/LyricsPopovers.swift:89`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Design, Design.Page, Design.Space, Design.TextSize, ListFadeMask, LyricOffsetPopoverView, LyricsService, MeaningContent, MeaningSheet, PagerProgress, PopoverStepButtonStyle, SheetBottomStack, SocialFriends.State, SwipePager, TrailingSwipeMarker.View

- `let url: URL` (Views/Lyrics/LyricsPopovers.swift:90)
- `var body: some View` (Views/Lyrics/LyricsPopovers.swift:93)

### LyricOffsetPopoverView (struct)

Declared: `Views/Lyrics/LyricsPopovers.swift:102`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Design, Design.Page, Design.Space, Design.TextSize, GeniusButton, ListFadeMask, LyricsService, MeaningContent, MeaningSheet, PagerProgress, PopoverStepButtonStyle, SheetBottomStack, SocialFriends.State, SwipePager, TrailingSwipeMarker.View

- `let trackID: String` (Views/Lyrics/LyricsPopovers.swift:103)
- `var offset: TimeInterval` (Views/Lyrics/LyricsPopovers.swift:104)
- `var body: some View` (Views/Lyrics/LyricsPopovers.swift:106)

### LyricsPane (struct)

Declared: `Views/Lyrics/LyricsPane.swift:26`

Used by 2 files: `Views/MCUIHost/BackroomAccessories.swift` 1, `Views/NowPlaying/QueueListView.swift` 1

Uses: AttachLyricsSheet, Design, Design.Space, Design.TextSize, GeniusButton, LastTouch, ListFadeMask, LyricLine, LyricMeaningTip, LyricOffsetPopoverView, LyricOutcome, LyricTurn, LyricsAttachTip, LyricsOffsetTip, LyricsReloadTip, LyricsService, LyricsService.GeniusMeanings, LyricsStarTip, MeaningContent, MeaningPages, MeaningSheet, MediaItem, PlaybackClock, SocialFriends.State, TopBarButton, TouchLog, TrailingSwipeMarker.View

- `let track: MediaItem?` (Views/Lyrics/LyricsPane.swift:27)
- `let clock: PlaybackClock` (Views/Lyrics/LyricsPane.swift:34)
- `let onSeek: (TimeInterval) -> Void` (Views/Lyrics/LyricsPane.swift:35)
- `let onEdges: (Bool, Bool) -> Void` (Views/Lyrics/LyricsPane.swift:37)
- `var body: some View` (Views/Lyrics/LyricsPane.swift:85)

### MeaningContent (struct)

Declared: `Views/Lyrics/LyricsPopovers.swift:78`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Design, Design.Page, Design.Space, Design.TextSize, GeniusButton, ListFadeMask, LyricOffsetPopoverView, LyricsService, MeaningSheet, PagerProgress, PopoverStepButtonStyle, SheetBottomStack, SocialFriends.State, SwipePager, TrailingSwipeMarker.View

- `let meaning: String` (Views/Lyrics/LyricsPopovers.swift:79)
- `var body: some View` (Views/Lyrics/LyricsPopovers.swift:81)

### MeaningSheet (struct)

Declared: `Views/Lyrics/LyricsPopovers.swift:3`

Used by 1 files: `Views/Lyrics/LyricsPane.swift` 1

Uses: Design, Design.Page, Design.Space, Design.TextSize, GeniusButton, ListFadeMask, LyricOffsetPopoverView, LyricsService, MeaningContent, PagerProgress, PopoverStepButtonStyle, SheetBottomStack, SocialFriends.State, SwipePager, TrailingSwipeMarker.View

- `let texts: [String]` (Views/Lyrics/LyricsPopovers.swift:4)
- `let geniusURL: URL?` (Views/Lyrics/LyricsPopovers.swift:5)
- `var page: Int` (Views/Lyrics/LyricsPopovers.swift:6)
- `var body: some View` (Views/Lyrics/LyricsPopovers.swift:49)

## Same name in several places

Names declared here that other types declare too. Check whether one of them already does what you need.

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

### meaning (3 types)

- LyricLine: `Core/Models/MusicModels.swift:167`
- LyricsService.GeniusMeanings.Referent: `Backend/Lyrics/LyricsService.swift:527`
- MeaningContent: `Views/Lyrics/LyricsPopovers.swift:79`

### offset (6 types)

- CleanCandidate: `Backend/Clean/CleanPipeline.swift:37`
- CleanPrintCompare: `Core/Clean/CleanPrint.swift:67`
- CleanPrintMatch: `Core/Clean/CleanPrint.swift:53`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:104`
- PageSlide: `Views/Shared/PageSwipeLanding.swift:12`
- PanacheField: `Views/NowPlaying/PanacheDirect.swift:44`

### onEdges (2 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:37`
- UpNextList: `Views/NowPlaying/UpNextList.swift:6`

### onSeek (6 types)

- LyricsPane: `Views/Lyrics/LyricsPane.swift:35`
- QueueHeaderOverlay: `Views/NowPlaying/QueueListView.swift:70`
- SongCommentRow: `Views/NowPlaying/SongCommentsViews.swift:403`
- SongCommentsPane: `Views/NowPlaying/SongCommentsViews.swift:150`
- VitrineFullscreenPlayer: `Vitrine/VitrineFullscreenPlayer.swift:133`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:77`

### page (11 types)

- AlbumPageDestination: `Views/Album/AlbumPageLink.swift:56`
- LibraryJump: `Views/Library/LibraryJump.swift:6`
- MeaningPages: `Views/Shared/PageSwipeLanding.swift:190`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:6`
- SearchService.ArtistContent: `Backend/Search/SearchService.swift:347`
- SlidingTopBarButtons: `Views/Shared/SwipePager.swift:479`
- SocialPage: `Views/Social/SocialView.swift:66`
- SocialPageHost: `Views/Social/SocialView.swift:133`
- SocialRoute: `Views/Social/SocialView.swift:117`
- SwipePager: `Views/Shared/SwipePager.swift:20`
- TrackDestination: `Views/NowPlaying/TrackDestination.swift:23`

### texts (2 types)

- LyricFileRead: `Backend/Lyrics/LyricFileRead.swift:22`
- MeaningSheet: `Views/Lyrics/LyricsPopovers.swift:4`

### track (15 types)

- ArtistCatalogView.CatalogRow: `Views/Trackers/ArtistCatalogView.swift:74`
- AttachLyricsSheet: `Views/Lyrics/AttachLyricsSheet.swift:9`
- CleanSongSheet: `Views/NowPlaying/CleanSongSheet.swift:4`
- DotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:65`
- DotMenuButton.Coordinator: `Views/NowPlaying/PlaybackMenuContent.swift:115`
- LibraryScanner: `Backend/Library/LibraryScanner.swift:379`
- LyricIndexEntry: `Backend/Lyrics/LyricsService.swift:5`
- LyricsPane: `Views/Lyrics/LyricsPane.swift:27`
- MCUIFrame: `Views/MCUIHost/MCUIFrame.swift:51`, `Views/MCUIHost/MCUIFrame.swift:58`
- PlayHistoryStore.SongStats: `Backend/Library/PlayHistoryStore.swift:192`
- PlayerDotMenuButton: `Views/NowPlaying/PlaybackMenuContent.swift:206`
- ReportSheet: `Views/Create/ReportSheet.swift:5`
- SavedPlaybackSession: `Backend/Playback/PlaybackSessionStore.swift:4`
- ScrobbleItem: `Core/Models/MusicModels.swift:182`
- VitrineNowPlayingHost: `Vitrine/VitrineNowPlayingAdapter.swift:74`

### trackID (6 types)

- DuplicateFinder.Copy: `Core/Duplicates/DuplicateFinder.swift:5`
- LyricOffsetPopoverView: `Views/Lyrics/LyricsPopovers.swift:103`
- MCUIArtworkTile: `Views/MCUIHost/BackroomController.swift:121`
- ModuleStreamLinks.Source: `Core/Modules/ModuleMoves.swift:144`
- SongLoudness: `Backend/Playback/SongLoudness.swift:38`
- VersionDuplicates.Entry: `Core/Albums/VersionDuplicates.swift:7`
