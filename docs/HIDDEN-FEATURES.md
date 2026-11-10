# Hidden features inventory (for onboarding and TipKit hints)

Generated Nov 9 2026 by one Haiku agent per screen, read-only scans of the code. Line numbers are approximate. Rows marked debug-only are dev hooks and get no tip.

**File names changed on Nov 10 2026.** `MusicViews.swift` and `PlaceholderViews.swift` no longer exist, and parts of `ContentView.swift`, `QueueListView.swift` and `HomeExploreView.swift` moved. The rows below still cite the old files and line numbers; find the code by the symbol or string the row names. Where things went:

| Cited as | Now in |
|---|---|
| `PlaceholderViews.swift`: LibraryView, LibraryRow | `Views/LibraryView.swift` |
| `PlaceholderViews.swift`: RadioView, Stats toolbar, page swipe | `Views/RadioView.swift` |
| `PlaceholderViews.swift`: SearchView and the `snapshot*` / `dumpRows` hooks | `Views/SearchView.swift` |
| `PlaceholderViews.swift`: FavoritesView, ShareKit, NativeDotsMenu | `Views/FavoritesView.swift`, `Views/ShareKit.swift`, `Views/NativeDotsMenu.swift` |
| `MusicViews.swift`: LocalAlbumView, AlbumDownloadIcon | `Views/LocalAlbumView.swift` |
| `MusicViews.swift`: BackendSettingsView (Settings rows and toggles) | `Views/Settings/BackendSettingsView.swift` |
| `MusicViews.swift`: archive, trim, artwork manager, folder browser | `Views/Settings/` (one file each) |
| `MusicViews.swift`: TEMP DEBUG era staging | `Views/Settings/DebugEraStaging.swift` |
| `MusicViews.swift`: tag editor, album merger, track info | `Views/TagEditorPopoverView.swift`, `Views/AlbumMergerView.swift`, `Views/TrackInfoPopoverView.swift` |
| `MusicViews.swift`: MenuHealth (popup-bar long-press heal) | `Views/MenuHealth.swift` |
| `ContentView.swift`: `snapshotTab` and the `AMR_*` launch hooks | `LaunchHooks.swift` |
| `ContentView.swift`: mini bar buttons | `Views/PopupBar.swift` |
| `QueueListView.swift`: lyrics | `Views/LyricsPane.swift` |
| `HomeExploreView.swift`: ArtistCatalogView | `Views/ArtistCatalogView.swift` |

---

## Mini player bar: hidden and non-obvious features

Source: /Users/ab/Projects/AppleMusicReplica (read-only inventory). Line numbers are from the current files.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Open Now Playing from the bar | Tap the bar body, or drag it up (LNPopup default; `.drag` style, not overridden) | ContentView.swift:476-501 (`.popup`, `popupInteractionStyle(.drag)` at 497; tap-open haptic off at 501) | no | Tap the bar, or drag it up, to open Now Playing. |
| Skip by swiping the bar | Swipe the bar left for next, right for previous (bar pages the queue; LNPopup writes the new track id) | ContentView.swift:220-221 (`popupItems(selection: queueTrackID)`), 642-661 (setter calls `playAtQueueIndex` on neighbour) | no | Swipe the bar left or right to skip songs. |
| Swipe-back on the bar ignores the 3-second restart rule | Swipe right on the bar past 3s of playback; it changes track instead of restarting it | ContentView.swift:653-660 (setter, no `skipToPrevious` call); contrast PlaybackCoordinator.swift:1172-1180 | no | Swiping back on the bar always jumps to the previous track. |
| Forward button dims or disables when nothing is up next | Visible forward button; disabled when `canSkipNext()` is false | ContentView.swift:738-745; PlaybackCoordinator.swift:1426-1431 (`canSkipNext`, true under repeat-one even with no next card) | no | Forward is dimmed when nothing is up next. |
| Forward on the last track restarts and pauses | Tap forward on the last track with repeat off (no shuffle) | PlaybackCoordinator.swift:1152-1166 (`skipToNext`, `isLast` branch seeks to 0 and pauses) | no | Forward on the last song restarts it and pauses. |
| Bar docks into the tab bar on scroll-down | Scroll down on any tab; the bar minimizes inline with the collapsing tab bar | ContentView.swift:268 (`tabBarMinimizeBehavior(.onScrollDown)`), 505 (`popupBarInheritsBottomBarMetrics(true)`), 772-815 (`PopupBarMinimizationWatch`, trait callback plus 0.15s poll) | no | Scroll down to shrink the bar into the tab bar. |
| Forward button hides while the bar is docked | Automatic when the bar docks (width 0, opacity 0, disabled) | ContentView.swift:721-748 (`PopupBarButtons`; `minimized` at 730, frame at 745, disabled at 743) | no | Forward is hidden while the bar is docked. |
| Swipe down on Now Playing to close it | Drag the whole player down; releases close it | ContentView.swift:488-497 (comment and `popupInteractionStyle(.drag)`) | no | Drag Now Playing down to close it. |
| Swipe left or right over the art or title to skip (Now Playing) | Horizontal drag over the top band; arms at 60pt with haptic, reverse to cancel, release to commit. Title band only left of x=273; circles on the right stay tappable | LNPopupSkipInstaller.swift:21-30 (constants), 60-72 (`SkipAnchorView.hitTest`), 80-190 (`SkipDragRecognizer`); NowPlayingView.swift:1257-1268 (portrait overlay), 1072-1076 (landscape art anchor) | no | Swipe left or right over the artwork to skip songs. |
| Skip swipe disabled while the queue is open | Open the queue; horizontal swipes do nothing for skip | NowPlayingView.swift:1311-1319 (`skipGate.isEnabled = !shown`) | no | Skip swipes are off while the queue is open. |
| Tap the cover to open fullscreen artwork | Tap the cover in Now Playing (not while queue is open) | NowPlayingView.swift:975-980 (`onTapGesture`, sets `showVitrineFullscreen`) | no | Tap the cover to open fullscreen artwork. |
| Tap the artist name for a menu | Tap the artist line in Now Playing; the skip band lets this tap through | NowPlayingView.swift:740-748 (`TapMenuButton`, `artistTapRect`); LNPopupSkipInstaller.swift:65 | no | Tap the artist name for more options. |
| Force Now Playing open 5s after launch (flight freeze test) | Launch with env `AMR_FREEZEOPEN=1` | ContentView.swift:298-303 (inside `#if DEBUG` 298 to 321) | yes | None (debug hook). |
| Capture Now Playing unattended | Launch with env `AMR_NPCAPTURE="<album substring>"`; plays album muted and opens the player | ContentView.swift:305-320 (inside `#if DEBUG`) | yes | None (debug hook). |

Visible but confusing (no labels or hints):

- The play/pause and forward buttons are unlabeled icons, and the bar has no previous button. Previous exists only as swipe-back or inside Now Playing.
- The forward button dims at 35% opacity when nothing is up next, and vanishes when the bar docks, with no hint either way.
- The thin progress line on the bar is unlabeled and not interactive (`PopupBarProgressSink`, ContentView.swift:822-834, `allowsHitTesting(false)`).

Not included, checked:

- No long-press action on the bar was found in code. MusicViews.swift:3874 only heals a wedged LongPress on a PopupBar after transitions.
- Views/OwnSheet (MiniBarView and friends) was never referenced and has since been deleted.
- ContentView.swift:500 mentions `allowHapticFeedbackGenerationOnItemPaging`, but no code calls it.
- Framework-default behaviour (tap and drag to open, tap a docked bar to expand) is inferred from LNPopup configuration, not verified on device.
- Debug hooks `-AMR-autoalbum` and `AMR_AUTOALBUM` (ContentView.swift:326-346) open an album page, not the bar, so they are excluded.

Features found: 14 (12 user-facing, 2 debug-only).

---

## Now Playing: hidden and non-obvious features

Paths are under /Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/. "NP" = Views/NowPlayingView.swift, "PMC" = Views/PlaybackMenuContent.swift.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Skip track by horizontal swipe | Swipe left or right over the artwork or title, portrait only | NP:1256-1257 (overlay), NP:1392-1445 (drag and commit), Views/LNPopupSkipInstaller.swift:21-50 (gate, 60pt arm distance). Swipe is disabled while the queue is open (NP:1315-1318) and in landscape | no | Swipe left or right on the artwork to skip tracks. |
| Swipe-right late in a track goes back immediately | Swipe right after 3 seconds have elapsed | NP:1426-1430 (no preview card; calls onPrevious directly) | no | Swipe right after three seconds to go back. |
| Repeat-one swipe replays the song | Turn on repeat-one, then swipe left | NP:66 (repeatOne input), NP:1426 | no | With repeat one on, swiping forward replays this song. |
| Tap album art for full-screen animated cover and lyrics | Tap the artwork | NP:977-979 (onTapGesture), NP:1479-1490 (fullScreenCover, VitrineNowPlayingHost) | no | Tap the album art for full-screen cover and lyrics. |
| Tap artist name for Go to Album / Go to Artist | Tap the artist line under the title | NP:741-744 (TapMenuButton overlay), NP:378-395 (artistMenuRows) | no | Tap the artist name to open its album or artist. |
| Star toggles favorite (no label, no long-press) | Tap the star at top right of the title row | NP:621-636 (titleActions, Button) | no | Tap the star to favorite the song. |
| Three-dot menu | Tap the ellipsis at top right | NP:645-660 (DotMenuButton), PMC:147-260 (DotMenuButton, showsMenuAsPrimaryAction) | no | Tap the three dots for more song options. |
| Speed slider in the three-dot menu | Tap three dots, drag the Speed slider | PMC:335-365 (SliderMenuBuilder), PMC:366-470 (MenuSlidersView, speed slider 0.5-2.0x) | no | Drag the Speed slider in the three-dot menu. |
| Speed snaps to 0.25x steps on release | Lift finger off the Speed slider | PMC:470-475 (speedCommit) | no | Speed snaps to quarter steps when you let go. |
| Pitch follows speed (no separate pitch control) | Change speed; pitch moves with it | PMC:11-14 (comment), PMC:344-345 (comment), varispeed rate | no | Pitch changes with speed, like tape. No separate pitch control. |
| Sleep timer slider in the three-dot menu | Tap three dots, drag the Sleep slider; far left turns it off | PMC:477-487 (sleepChanged, rounds to 15-min steps, 0 = off) | no | Drag the Sleep slider in the three-dot menu to set a timer. |
| Track Info popover | Three-dot menu, Track Info | NP:665-668 (popover), PMC:218 (UIAction) | no | Track Info is in the three-dot menu. |
| Add, Favorite and Share strip | Three-dot menu, top icon strip; Add is disabled for local files | PMC:233-245 (strip build, palette) | no | The three-dot menu also has Add, Favorite and Share. |
| Add to Playlist | Three-dot menu, Add to Playlist | PMC:243-250 (approx.), NP:645-652 (onAddToPlaylist) | no | Add the song to a playlist from the three-dot menu. |
| Animated cover on/off | Three-dot menu, Turn Off / Turn On Animated Cover; default on | PMC:219-225 (UIAction toggle), Backend/ModSettings.swift:190 (default true) | no | Turn animated covers on or off in the three-dot menu. |
| Drag-to-scrub on the progress bar | Touch the progress bar anywhere and drag; bar grows while touched | NP:1623 (DragGesture minimumDistance 0, 44pt catcher), NP:1520-1660 (ProgressBarView) | no | Touch and drag the progress bar to scrub. |
| Scrub lands on whole seconds | Lift finger after scrubbing (also a tap without movement) | NP:1811-1816 (commitScrub, rounded()), NP:1650-1655 (onEnded commit) | no | Scrubbing lands on whole seconds. |
| Waveform scrubber (settings-gated) | Mod setting "Waveform playback bar in Now Playing"; default off | Views/MusicViews.swift:1133 (toggle), NP:1706-1712 (swap to WaveformScrubBarView), Backend/ModSettings.swift:203 | no | Turn on the waveform bar in Mod settings. |
| Volume bar drag (device volume) | Touch and drag the bar between the speaker icons; it grows while touched | NP:402-414 (volumeDragBinding, pushes at most every 0.05s), NP:416-470 (volumeRow) | no | Drag the bar between the speakers to change volume. |
| Drag down to dismiss | Drag the player down; the popup's own pan does it. Top handle pill fades with the drag | NP:601-612 (dragBar), NP:1468-1472 (comment: popup pan owns dismiss), NP:28 (onDismiss is declared but never called in this file) | no | Drag the player down to close it. |
| Music video in the artwork slot | Play a row that is a music video | NP:41-45 (videoPlayer input, letterboxed in art slot) | no | Music videos play right in the artwork space. |
| Repeat-one, queue-open and landscape gates | Behaviour notes for rows above; no separate trigger | NP:1315-1318, NP:1256 | no | (no tip; covered by swipe row) |
| Launch hook: AMR_FREEZEOPEN env opens NP 5s after launch | Set env var at launch (DEBUG build) | ContentView.swift:298-303 (inside #if DEBUG) | yes | None; debug-only hook. |
| Launch hook: AMR_NPCAPTURE env plays an album and captures NP | Set env var "<album substring>" | ContentView.swift:305-308 | yes | None; debug-only hook. |
| Launch hook: AMR_AUTOALBUM / -AMR-autoalbum probe | Env var or launch argument | ContentView.swift:329-336 | yes | None; debug-only hook. |
| Launch hook: -AMR-openplayer | Launch argument | ContentView.swift:355-362 | yes | None; debug-only hook. |
| Launch hook: -vitrinePlay="terms" remote autoplay | Launch argument (not inside #if DEBUG at lines 72-82 or 136-150) | AppleMusicReplicaApp.swift:104-109 | yes | None; debug-only hook. |
| Launch hook: -AMR-menu-lab shows SpeedPitchMenuContent lab | Launch argument | AppleMusicReplicaApp.swift:157; MenuLabView.swift:13 | yes | None; debug-only hook. |
| Backdrop gradient kill switch | UserDefaults key AMR-bdnogradient | Views/NativeBackdrop.swift:83 | yes | None; debug-only hook. |
| Animated cover and SKIP logging | amrCoverLog calls | Views/AnimatedCover.swift:121; NP:1191, 1194, 1330, 1436 | yes | None; debug-only logging. |

Total: 29 rows (21 user-facing, 8 debug-only). The "Repeat-one, queue-open and landscape gates" row is a note, not a separate feature.

Visible but confusing:
- The star and the three-dot icon have no labels. The star has no long-press menu, and there is no speed popover: the unused StarMenuButton, SpeedPitchPopoverView and SpeedPitchPopoverContent have since been deleted. Do not tip either.
- The volume bar and the progress bar show no value or label until touched, then grow. Only the time labels brighten when expanded.
- The SleepSlider doc comment says 5-minute steps (PMC:361-363), but sleepChanged rounds to 15-minute steps (PMC:477-480). Tips should follow the code.

---

## Queue and Lyrics: hidden feature inventory

Paths are under `/Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/`. `QueueListView.swift` is `Views/QueueListView.swift`.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Reorder Up Next by dragging | Press and drag the lines icon on the row's right edge; moves commit on release | Views/QueueListView.swift:1085-1097 (handle gesture), 485-545 (drag steps), 562 (`moveUpNext` commit) | No | Drag the lines icon to reorder upcoming songs. |
| Swipe left to reveal delete | Swipe a Up Next row left past 14pt; tap the red trash button | Views/QueueListView.swift:1108-1148 (swipe), 1034-1040 (reveal), 1045-1060 (trash), 731-736 (remove) | No | Swipe left on a song to reveal Remove. |
| Long swipe does not delete | Swipe far left past 100pt or half the reveal; it only opens the reveal, the trash tap deletes | Views/QueueListView.swift:1140-1146 | No | Long swipes don't delete; tap the red trash button. |
| Tap an Up Next row to jump to it | Tap any Up Next row (ignored for 0.35s after a drag or swipe) | Views/QueueListView.swift:726-729 (`onPlayUpNext`), 1065-1080 (tap and gesture echo guard) | No | Tap any upcoming song to jump straight to it. |
| Tap a History row to play it | Tap a row in History | Views/QueueListView.swift:805-807 | No | Tap a past song to play it again. |
| Clear history | Tap "Clear" with the trash icon in the History subhead | Views/QueueListView.swift:663-667 (`clearHistoryButton`), 665 (`onClearHistory`) | No | Tap Clear in History to erase your listening history. |
| Switch to History | Tap the clock icon on the Continue Playing subhead; tap again (chevron and "Up Next") to return | Views/QueueListView.swift:645-652 (`historyToggle`) | No | Tap the clock icon to see recently played songs. |
| Header collapses on scroll | Scroll the Up Next or History list down past 6pt; artwork, song text and subheads fold away and the list grows | Views/QueueListView.swift:760-765 and 824 (frame 264 to 413), 875-881 (`scrollCollapseDetector`); Views/NowPlayingView.swift:991-993 (art fold) | No | Scroll the queue to hide artwork and reveal more songs. |
| Lyrics always re-expand the header | Open Lyrics after scrolling the queue; the header is forced open, and the header stays open in the Lyrics pane | Views/QueueListView.swift:378-381 (`onChange(of: tab)`) | No | Lyrics always show the artwork, even after scrolling the queue. |
| Tap a synced lyric line to seek | Tap any lyric line that has a timestamp | Views/QueueListView.swift:1586-1595 (line button, `onSeek` at 1594); Views/NowPlayingView.swift:1298 (`onSeek: onScrub`) | No | Tap any lyric line to jump playback there. |
| Genius meaning replaces seek | Tap a dotted-underlined lyric line to open its annotation instead of seeking | Views/QueueListView.swift:1587-1593 (meaning branch), 1637-1653 (`lineText` underline) | No | Dotted-underlined lyrics open Genius meanings instead of seeking. |
| Close a meaning bubble | Tap empty space in the lyrics, tap the line again, or tap the x in the bubble | Views/QueueListView.swift:1531-1534 (tap-to-dismiss), 1793-1797 (x button) | No | Tap empty space or the x to close a meaning. |
| Per-song lyric timing offset | Tap the timer icon in the Lyrics subhead; step buttons are -0.5, -0.1, +0.1, +0.5, and Reset; range is plus or minus 5s | Views/QueueListView.swift:1456-1470 (`offsetButton`), 1369 (`lyricNow = clock.time + timingOffset`), 1807-1857 (popover); Backend/Lyrics/LyricsService.swift:502-510 (UserDefaults per track) | No | Tap the timer icon to nudge lyrics timing for this song. |
| Pin lyrics version with the star | Tap the star in the Lyrics subhead to always use the shown version; tap again to unpin | Views/QueueListView.swift:1413-1437 (`starButton`) | No | The star always uses this lyric version for this song. |
| Cycle lyric versions | Tap the arrow-clockwise icon in the Lyrics subhead | Views/QueueListView.swift:1377-1411 (`refreshButton`) | No | The circular arrow cycles through other lyric versions. |
| Attach your own lyrics | Tap the paperclip in the Lyrics subhead, or "Attach Lyrics..." when none exist; import a .lrc/.ttml/.txt file, paste text, or search LRCLIB and QQ Music | Views/QueueListView.swift:1440-1452 (paperclip), 1561-1572 (empty-state button), 1859-1960 (`AttachLyricsSheet`) | No | The paperclip attaches your own .lrc, .ttml, or pasted lyrics. |
| Lyrics auto-follow pauses during manual scroll | Drag the lyrics; auto-centering stops while the finger is down and resumes on the next line change | Views/QueueListView.swift:1346-1361 (`userScrolling`), 1540-1555 (follow `scrollTo`) | No | Scroll lyrics freely; they re-center at the next line. |
| Close the overlay from the bottom button | Tap the lyrics or queue button that is already active; the overlay closes | Views/NowPlayingView.swift:231-238 (`showPane`) | No | Tap the active bottom button again to close the panel. |
| Fullscreen synced lyrics from album art | Tap the album art while Now Playing is shown (queue closed) | Views/NowPlayingView.swift:976-978 (`onTapGesture` to `showVitrineFullscreen`) | No | Tap the album art for fullscreen synced lyrics. |
| Track menu behind the header three-dot | Tap the three-dot circle next to the header star; menu has Favorite, Add to Playlist, Track Info | Views/QueueListView.swift:218-229 (`PlayerDotMenuButton`); Views/PlaybackMenuContent.swift:302-330 and 218-237 (menu items) | No | The three-dot menu holds playlists and track info. |

Long-press: no long-press, `contextMenu`, or `swipeActions` exists on these screens. Settings gating: none of the features above is gated by `ModSettings`. The only ModSettings reads here are the pink star color (QueueListView.swift:1425) and the lock-screen lyrics toggle (Views/MusicViews.swift:1099), which affects the lock screen, not these screens. Debug hooks: none on these screens. The `AMR_` env hooks and `#if DEBUG` logging live in ContentView.swift, NativeMorphDriver.swift, BackdropEngine.swift and AnimatedCover.swift, not in these views.

Visible but confusing:

- The Lyrics subhead has four icon-only buttons (timer, paperclip, arrow.clockwise, star) with no text labels. The star pins a version, it does not favorite the song.
- The mode pills (shuffle, repeat all, repeat one, waveform) are icon-only, and the waveform pill is crossfade. They disappear in the Lyrics pane (QueueListView.swift:268-291 and 366-378 for the pane switch).
- The Lyrics pane has no way back to Up Next. `backButton()` (QueueListView.swift:1715) and the `onBack` parameter are never rendered, so the only exits are the bottom lyrics or queue buttons. Also, the overlay helpers `openArtistForCurrentTrack`, `openArtistGridForCurrentTrack`, `deleteCurrentFromLibrary`, and `currentAlbum` are never called, so "Go to Album" and "Delete from Library" are not reachable here and should get no tip.

---

## Home tab: hidden and non-obvious features

Scope: `HomeExploreView` (grid, search, toolbar) plus `ArtistCatalogView`, which is pushed from Home's artist cards and lives in the same file. Paths are relative to `/Users/ab/Projects/AppleMusicReplica/`.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Song row context menu: Play, Download Offline (version-stack rows) | Long-press an older take under a song | AppleMusicReplica/Views/HomeExploreView.swift:828-841 | no | Long-press any song to play or download it offline. |
| Song row context menu: Play, Download Offline (track rows) | Long-press a song row | AppleMusicReplica/Views/HomeExploreView.swift:1055-1068 | no | Long-press any song to play or download it offline. |
| Artist page ellipsis menu: Refresh links | Tap the icon-only ellipsis on an artist page | AppleMusicReplica/Views/HomeExploreView.swift:346-352 | no | Use the artist ellipsis to re-check song links. |
| Artist page ellipsis menu: Download era / Download all eras | Tap the artist ellipsis, then a "Download era:" or "Download all eras" item | AppleMusicReplica/Views/HomeExploreView.swift:354-363 | no | Use the artist ellipsis to stage whole eras at once. |
| Dead-link rows silently removed; footer "N unavailable tracks hidden" | Automatic during the link check; footer shows per era | AppleMusicReplica/Views/HomeExploreView.swift:595, 720-727 | no | Songs with dead links are hidden automatically. |
| Recording and quality filter: drops tracks under 20 s, low-bitrate and "Inaudible/Lost/N/A" rows | Automatic when the tracker loads | AppleMusicReplica/Views/HomeExploreView.swift:439-444, 1092-1144 (minimum at 1113) | no | Very short clips and low-quality rips are filtered out. |
| Older [v#] takes stacked under the newest version | Automatic; older takes render gray under the latest | AppleMusicReplica/Views/HomeExploreView.swift:655-672, 708-713 | no | Older versions of a song are stacked under the newest. |
| Persisted link cache: reopening an artist skips finished link checks | Automatic on reopen (saved on pass completion and on refresh) | AppleMusicReplica/Views/HomeExploreView.swift:550-554, 570, 577-585 | no | Artist link checks are saved, so reopening is faster. |
| Leaving mid-check pauses it; returning resumes it; playback never starts off-screen | Leave the artist page during "Checking links" and come back | AppleMusicReplica/Views/HomeExploreView.swift:399-418 | no | Leaving during a link check pauses it; returning resumes. |
| Tap a song to queue its whole era from the tapped song | Tap any playable row | AppleMusicReplica/Views/HomeExploreView.swift:1165-1183 (queue scope at 1168-1169) | no | Tapping a song queues the rest of its era. |
| Download Era, Select-mode Download, and Download all eras stage songs to Library with no files | Tap "Download Era", or Select songs then "Download (n)", or use the ellipsis menu | AppleMusicReplica/Views/HomeExploreView.swift:914-917, 954-960, 967-974 | no | Download Era adds songs to Library; files download separately. |
| Download Era confirm sheet: uncheck songs before staging | Tap "Download Era", then tap rows to uncheck, then Download (n) | AppleMusicReplica/Views/HomeExploreView.swift:1329-1415 (rows at 1417-1446) | no | Uncheck songs in the Download Era sheet before confirming. |
| "Go to Album" jump to an era (entered from a playing song, not from Home) | Use Go to Album on a song from an ArtistGrid stream; the Queue passes it too | AppleMusicReplica/Views/HomeExploreView.swift:220-223, 629-637; AppleMusicReplica/Views/QueueListView.swift:417 | no | Go to Album on a playing song jumps to its era. |
| Setting "Skip downloads for older track [v#] versions" (on by default); gates staging filter | Settings > Mod settings toggle | AppleMusicReplica/Backend/Local/DatabaseStore.swift:1060-1063; toggle at AppleMusicReplica/Views/MusicViews.swift:1137 | no | Older [v#] versions are skipped by default; change in Settings. |
| Setting "Disable colorful context menus" (tints row context menus white) | Settings > Mod settings toggle | AppleMusicReplica/Views/ToolbarChrome.swift:86-96; applied at AppleMusicReplica/Views/HomeExploreView.swift:842, 1069; toggle at AppleMusicReplica/Views/MusicViews.swift:1141 | no | Context menu colors can be changed in Settings. |
| Home top-right ellipsis opens Settings (Mod settings toggles live there) | Tap the icon-only ellipsis on Home | AppleMusicReplica/Views/HomeExploreView.swift:123-127, 137-139; AppleMusicReplica/Views/MusicViews.swift:910, 1094-1155 | no | Tap the ellipsis on Home to open Settings. |
| "DEBUG: Stage problem eras (offline)" button, reached from the Home Settings sheet | Home ellipsis > Settings > DEBUG section | AppleMusicReplica/Views/MusicViews.swift:926-955 (button at 943-944) | yes (marked "TEMP DEBUG, delete me") | Owner debug only; no user tip. |

No `AMR_` env hooks, `#if DEBUG` blocks, pull-to-refresh (`refreshable`), `swipeActions`, `DragGesture`, `simultaneousGesture`, or `onLongPressGesture` exist in HomeExploreView.swift. The only long-press menus are the two `.contextMenu` blocks above.

## Visible but confusing

- Home's top-right control is an icon-only "ellipsis" that opens Settings, not a menu (HomeExploreView.swift:123-127).
- "Download Era" (HomeExploreView.swift:891-905) and "Download (n)" do not download files; they stage songs to Library, and the files come later from the Library download button.
- The "Links work" / "Links partial" subtitle and the star on artist cards are never explained (HomeExploreView.swift:186-201).

---

## LIBRARY tab: hidden and non-obvious features

Source: /Users/ab/Projects/AppleMusicReplica (read-only). Files: `Views/PlaceholderViews.swift` (LibraryView, FavoritesView), `Views/LibraryListsView.swift`, `Views/PlaylistsView.swift`, `Views/MusicViews.swift` (settings and album-page hooks), `Views/AlbumDetailView.swift` (shared album/playlist/favorites screen), `Views/AlbumActionMenu.swift` (LocalAlbumMenu).

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Songs sort menu | Tap the sort icon (arrow.up.arrow.down), top right of Songs | LibraryListsView.swift:107-122 | No | Tap the sort icon to order songs by title, artist or album. |
| Sort choice persists and sets playback queue | Pick a sort; it is saved and next/previous follow it | LibraryListsView.swift:38, 40, 120-123, 135-139 | No | Your chosen sort order also sets what plays next. |
| Song row long-press menu | Long-press a song in Songs (Add to Playlist, Share) | LibraryListsView.swift:91-100 | No | Long-press any song for Add to Playlist and Share. |
| Artist page: tapping a song queues its album | Tap a track on an artist page; the rest of that section plays after it | LibraryListsView.swift:520-530 | No | Tapping a song plays the rest of its album after it. |
| Artist page: album play circle | Tap the play.circle icon beside an album heading | LibraryListsView.swift:492-500 | No | Tap the circle beside an album heading to play it. |
| Artist page: track ellipsis menu | Tap the ellipsis at the right of a track row (Favorite, Play Next, Add to Playlist, Share) | LibraryListsView.swift:559-590 | No | Tap the ellipsis on a song for Favorite and Play Next. |
| Album tile long-press menu (Albums grid and Library Recently Added) | Long-press an album tile | LibraryListsView.swift:303-311; PlaceholderViews.swift:355-361; AlbumActionMenu.swift:304-361 | No | Long-press an album for Play Next, Shuffle and more. |
| Download Offline / Delete download from album menu | Long-press an album tile, then Download Offline (or Delete download when files exist) | AlbumActionMenu.swift:318-336 | No | Long-press an album to download it for offline listening. |
| Delete from Library from album menu | Long-press an album tile, then Delete from Library (confirm alert; local files move to Archive) | AlbumActionMenu.swift:355-357, 369-405 | No | Long-press an album to remove it; files move to Archive. |
| Failed-download icon shows error and Retry | Tap the orange download icon on an album tile (only after a failure) | MusicViews.swift:431-455 (AlbumDownloadIcon) | No | Tap the orange download icon to see why it failed. |
| Album tile shows progress instead of names while downloading | Start a download from the album; the title and artist are replaced by a slider | LibraryListsView.swift:355-362 | No | Album names swap for a progress bar while downloading. |
| Album screen: download circle | Tap the download circle beside Play on an album screen | AlbumDetailView.swift:1017-1023; MusicViews.swift:178-182 | No | Tap the circle beside Play to save the album offline. |
| Album screen: downloaded checkmark | Tap the checkmark; dialog offers Only Remove Download or Delete from Library | AlbumDetailView.swift:1017-1060; MusicViews.swift:170-177 | No | Tap the checkmark to remove downloads or delete the album. |
| Quality label opens detail popover | Tap the quality line (e.g. Lossless) under the album header | AlbumDetailView.swift:969-988 | No | Tap the quality label to see audio details. |
| Duplicate-track badge menu | Tap the yellow badge on a track that exists in another album; choose Move to Archive | AlbumDetailView.swift:749-775, 1296; MusicViews.swift:155-157 | No | Tap the yellow badge to archive duplicate copies. |
| Track swipe-left (archive or remove) | Swipe a track row left, then confirm (library albums archive the file; playlists remove the entry) | AlbumDetailView.swift:1330-1332, 698-724; MusicViews.swift:148 | No | Swipe a song left to archive or remove it. |
| Track long-press menu and ellipsis (includes Edit Tags on local albums) | Long-press a track, or tap its dots | AlbumDetailView.swift:1280-1283, 1375-1381; MusicViews.swift:140-147 | No | Long-press or tap the ellipsis on a song for more. |
| Album header ellipsis menu | Tap the ellipsis in the album header | AlbumDetailView.swift:239-250 | No | Tap the ellipsis on an album for more options. |
| Playlist ellipsis: Rename / Delete Playlist | Tap the ellipsis on a playlist screen; alerts confirm both | PlaylistsView.swift:136-148, 164-180 | No | Tap the ellipsis on a playlist to rename or delete it. |
| Playlist reorder | Tap Edit (top left), then drag songs | AlbumDetailView.swift:456-461 (EditButton), 1164 (onMove); PlaylistsView.swift:136-160 | No | Tap Edit at top left, then drag songs to reorder. |
| Playlist swipe-to-remove | Swipe a playlist song left, then Remove | AlbumDetailView.swift:1330-1332, 698-724; PlaylistsView.swift:136-160 | No | Swipe a playlist song left to remove it. |
| Add to Playlist sheet (dedupe and checkmark) | Long-press or menu, Add to Playlist, then tap a playlist (or New Playlist…) | PlaylistsView.swift:272-345 (AddToPlaylistSheet; add at 338) | No | Tap a playlist to add songs; a checkmark means already added. |
| Favorites swipe-to-unfavorite | Swipe a favorite left, then Remove (it unfavorites) | PlaceholderViews.swift:2496-2545 (FavoritesView onDeleteSong, comment at 2541) | No | Swipe a favorite left to unfavorite it. |
| Top-right ellipsis opens Settings | Tap the unlabeled ellipsis at top right of Library | PlaceholderViews.swift:77-90, 209-213 | No | Tap the top-right ellipsis to open Settings. |
| Library grid column setting | Settings > Mod settings > Library grid (2, 3 or 4 columns) | MusicViews.swift:1146-1152; PlaceholderViews.swift:381-397 | No (Settings-gated) | Change album grid size in Settings, Mod settings. |
| Landscape doubles grid columns (cap 6) | Rotate the phone to landscape | PlaceholderViews.swift:395-397; LibraryListsView.swift:261-263 | No | Rotate to landscape for more albums per row. |
| Title and ellipsis fade on scroll | Scroll the Library down past about 4pt | PlaceholderViews.swift:200-203 | No | Scroll down and the title and ellipsis fade away. |
| Import by Files drop or Open in Music; rescan on foreground | Drop audio into Files > On My iPhone > Music, or open a file in Music; library rescans when app returns to foreground | PlaceholderViews.swift:156-170 (scenePhase, onOpenURL), 372-384 (empty-state hint) | No | Drop audio into Files, On My iPhone, Music folder. |
| Auto Download Library setting | Settings > Mod settings > Auto Download Library | MusicViews.swift:1289-1291 | No (Settings-gated) | Turn on Auto Download Library to save streamed songs automatically. |
| Skip older track versions setting | Settings > Mod settings > Skip downloads for older track [v#] versions | MusicViews.swift:1137-1138 | No (Settings-gated) | Skip older track versions when downloading, in Settings. |
| Disable colorful context menus setting | Settings > Mod settings > Disable colorful context menus (on by default) | MusicViews.swift:1141-1143; ToolbarChrome.swift:95-110 | No (Settings-gated) | Menus are white by default; change this in Settings. |
| Couldn't Play alert offers Download Album | Play a streamed album that fails; alert shows Download Album | MusicViews.swift:221-233 | No | If streamed songs fail to play, download the album. |
| Album art triple-tap or 0.8s long-press (snapshot rig) | Triple-tap or long-press the album artwork on the album screen | AlbumDetailView.swift:1124-1136 | Yes: snapshot hook. The action is #if DEBUG, but the gesture modifiers are attached in Release too and do nothing there | None (debug snapshot hook) |
| TEMP DEBUG "Stage problem eras (offline)" | Settings > section titled TEMP DEBUG | MusicViews.swift:938-956; extension at MusicViews.swift:3312-3330 | Yes: owner staging hook, labeled TEMP DEBUG and not #if DEBUG-gated, so it ships in Release | None (owner debug tool) |

## Visible but confusing

- The number at the right of each Artists row is an unlabeled song count (LibraryListsView.swift:209-217).
- The "Recently Added" header shows every album, newest first, with no See All and no limit (PlaceholderViews.swift:327, 343; Backend/Local/MediaLibrary.swift:53-62).
- The Favorites swipe-remove prompt reads "Remove ... from this playlist?" but the button unfavorites the song (AlbumDetailView.swift:698-706, because isPlaylist is `onDeleteSong != nil`; FavoritesView passes onDeleteSong).

## Notes

- LibraryView is in `Views/PlaceholderViews.swift`, not `MusicViews.swift`. LocalAlbumMenu is in `Views/AlbumActionMenu.swift`.
- `LibrarySongsView.artistFilter` (LibraryListsView.swift:20) has no caller in the app, so the artist drill-down into Songs is not reachable.
- Total: 34 features, 2 of them debug-only.

---

## Album page: hidden and non-obvious features

Source: `/Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/` (AlbumDetailView.swift, AlbumActionMenu.swift, AlbumPresentation.swift). Read-only inventory. Line numbers are from the current files.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Triple-tap artwork saves a window snapshot | Tap the cover three times quickly | AlbumDetailView.swift:1127-1131, body in snapArtwork at 1504-1508 (inside `#if DEBUG`) | yes | None: debug-only hook |
| Long-press artwork saves a window snapshot (0.8s) | Press and hold the cover | AlbumDetailView.swift:1132-1136, same snapArtwork | yes | None: debug-only hook |
| Quality label opens per-track file details | Tap the quality text after the genre line | AlbumDetailView.swift:985-991; QualityPopover at 2368 | no | Tap the quality label to see per-track file details. |
| Checkmark asks before removing download | Tap the filled checkmark circle (album is downloaded) | AlbumDetailView.swift:1026-1030 (sets flag), dialog 1042-1056 | no | Tap the checkmark to remove downloads or delete the album. |
| Download circle starts an offline download | Tap the arrow circle beside Play (icon only, no label) | AlbumDetailView.swift:1017-1034; beginAlbumDownload 670-690; AlbumDownloadControl at AlbumActionMenu.swift:27 | no | Tap the download arrow to save this album for offline listening. |
| Download circle states (arrow, spinning ring, ring with square, checkmark) | Watch the circle while downloading | AlbumActionMenu.swift:13-18 (phase enum), 27-146 (control) | no | A ring shows download progress; a check means it's saved. |
| Tapping the circle mid-download runs the download action again | Tap the ring while it is downloading | AlbumDetailView.swift:1031-1032 (calls beginAlbumDownload, which cancels the old task and calls `onDownloadAlbum` again) | no | Tap the download ring again to re-run the download. |
| Tap a track to play from it | Tap any track row (no button look) | AlbumDetailView.swift:1264-1272 | no | Tap any track to start playing from there. |
| Track long-press menu | Press and hold a track row | AlbumDetailView.swift:1280-1284 (`.contextMenu`), items in rowActions 1352-1425 | no | Long-press a track for favorites, tags, and archive options. |
| Track dots menu (same items as long-press) | Tap the ellipsis icon at the row's right edge | AlbumDetailView.swift:1304, dotsMenu 1592-1610 | no | Tap the dots beside a track for the same actions. |
| Duplicate-song warning opens archive choices | Tap the yellow triangle on a track that exists in another album | AlbumDetailView.swift:748-789 (duplicateBadge), shown only when `song.isDuplicate` | no | Yellow triangle: this song is in another album. Tap to choose. |
| Swipe a track left to delete or archive | Swipe a track row left, tap trash (full swipe also triggers the prompt) | AlbumDetailView.swift:1330-1332 (handler), swipeToDelete 1825-1850, prompt 473-490, confirmDelete 715-725, archiveRow 732-737 | no | Swipe a track left to remove or archive it. |
| Top-right ellipsis holds the album menu | Tap the ellipsis in the capsule beside Share (top right) | AlbumDetailView.swift:221-261 (toolbar pill), Menu at 243-247, contents 504-592 | no | Tap the ellipsis at top right for album options. |
| Menu Favorite marks every track | Top-right ellipsis > Favorite (in the top icon row) | AlbumDetailView.swift:513-526 | no | Favorite in the top menu marks every track at once. |
| Menu Pin Album | Top-right ellipsis > Pin Album | AlbumDetailView.swift:538-544; store in AlbumActionMenu.swift:262-281 (UserDefaults) | no | Pin this album from the top-right menu. |
| Menu Play Next / Play After | Top-right ellipsis > Play Next or Play After | AlbumDetailView.swift:561-574 | no | Use the top menu to queue this album next or last. |
| Menu Delete from Library (red, bottom) | Top-right ellipsis, scroll to the bottom item (library albums only) | AlbumDetailView.swift:584-591; wired by MusicViews.swift (deleteAlbumAction) | no | Delete from Library sits at the bottom of the top menu. |
| Full description and MORE | Tap the description text or MORE (catalog albums with long text only) | AlbumDetailView.swift:2205-2260 (AlbumDescription; tap at 2249, popover 2251-2258) | no | Tap the description or MORE to read the full text. |
| Row download indicators (disc or ring) | Look at the right of a track row (not tappable) | AlbumDetailView.swift:1288-1292; DownloadedTrackDisc at AlbumActionMenu.swift:174; RowDownloadRing at 148 | no | A filled disc beside a track means it's saved offline. |
| Motion (animated) cover | Artwork plays motion when Apple has one for this album (not tappable) | AlbumDetailView.swift:1116-1117 (`.animatedCover(... fetch: true)`); implementation in AnimatedCover.swift | no | None needed: passive visual, not interactive. |
| Edit button and drag-to-reorder | Tap Edit (top left), then drag tracks (playlist screens only) | AlbumDetailView.swift:457-462 (EditButton), 1164-1166 (onMove), prop at 51; passed only by PlaylistsView.swift:152 | no | Tap Edit to drag tracks into a new order. |
| Plain menus setting tints all menus white | Settings toggle `plainContextMenus` (affects every menu on this page) | AlbumDetailView.swift:1335; ToolbarChrome.swift:99-111 (PlainMenuTintModifier); ModSettings.swift:125 | no | None needed: cosmetic setting only. |

Feature count: 21 rows (2 are debug-only).

## Visible but confusing

- "Suggest Less" in the top menu (AlbumDetailView.swift:580-582) does nothing; it only closes the menu.
- One circle beside Play covers four states and opens a confirmation on tap once downloaded, with "Delete from Library" offered only on library albums.
- Swipe-delete on an album with no archive owner only hides the row (AlbumDetailView.swift:721-722). It comes back when the page is reopened. Playlists delete for real.

---

## Search tab: hidden and non-obvious features

Paths are relative to `/Users/ab/Projects/AppleMusicReplica/`. Main view: `AppleMusicReplica/Views/PlaceholderViews.swift` (`struct SearchView`, line 1441). Tab host: `AppleMusicReplica/ContentView.swift`.

No drag, swipe, double-tap, or long-press gesture exists on the Apple Music catalog rows. Long press opens a context menu only on Library and module-source rows.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Re-tap selected Search tab to focus the search field | Tap the Search tab while it is already selected | AppleMusicReplica/ContentView.swift:235 | no | Tap the Search tab again to jump into the field. |
| Scope switch: Apple Music vs Library | Segmented control floating above results | AppleMusicReplica/Views/PlaceholderViews.swift:1522 (enum 1441) | no | Use the top control to switch between Apple Music and your Library. |
| Interactive keyboard dismiss | Drag the results list | AppleMusicReplica/Views/PlaceholderViews.swift:1603 | no | Scroll results to dismiss the keyboard gradually, not all at once. |
| Tap a search suggestion to run the search | Tap a suggestion row above results | AppleMusicReplica/Views/PlaceholderViews.swift:1978 | no | Tap a suggestion to search it immediately. |
| Song row body plays and queues all songs in the list | Tap the artwork or title of a song row | AppleMusicReplica/Views/PlaceholderViews.swift:2022 (playableSongs), 2070-2080 | no | Tap a song to play it and queue the other results. |
| Song row menu: Add to Library (metadata only, plus.square icon) | Tap the ellipsis beside a song row, then Add to Library. Saves the row to your library database; no audio is stored | AppleMusicReplica/Views/PlaceholderViews.swift:1384 (NativeDotsMenu), 2085-2105 | no | Add to Library saves it; Download keeps the audio offline. |
| Song row menu: Download Offline (stores audio) | Tap the ellipsis beside a song row, then Download Offline (arrow.down.circle icon) | AppleMusicReplica/Views/PlaceholderViews.swift:1391 | no | Download Offline stores the audio so it plays without a connection. |
| Song row menu: Share | Tap the ellipsis beside a song row, then Share | AppleMusicReplica/Views/PlaceholderViews.swift:1398 | no | Share any song from its ellipsis menu. |
| Song row menu: Go to Album (conditional) | Tap the ellipsis on a song whose album is also in the results | AppleMusicReplica/Views/PlaceholderViews.swift:1407, 2250 (albumForSong) | no | Open a song's album from its ellipsis menu when it appears. |
| Album row menu: Add to Library, Download Offline, Share | Tap the ellipsis beside an album row. Both Add to Library and Download fetch the album's tracks first | AppleMusicReplica/Views/PlaceholderViews.swift:2033 (albumDotsMenu) | no | Album ellipsis menus save or download every track at once. |
| Library album long press: Add to Playlist, Share | Long press a Library album row | AppleMusicReplica/Views/PlaceholderViews.swift:2283 | no | Long press a Library album for playlist and share options. |
| Library song long press: Add to Playlist, Share | Long press a Library song row | AppleMusicReplica/Views/PlaceholderViews.swift:2313 | no | Long press a Library song for playlist and share options. |
| Module-source song long press: Add to Playlist, Share | Long press a song in a module source section | AppleMusicReplica/Views/PlaceholderViews.swift:2365 | no | Long press a module result for playlist and share options. |
| Module-source tap queues that source's full result page | Tap a song in a module source section | AppleMusicReplica/Views/PlaceholderViews.swift:1874 (playModule) | no | Tap a source result to queue its whole result page. |
| Music video row menu: Open in Apple Music | Tap the ellipsis on a music video row (no in-app playback) | AppleMusicReplica/Views/PlaceholderViews.swift:2203 (rowMenu 2259) | no | Tap the ellipsis to open music videos in Apple Music. |
| Merged-tab setting: toggles search tab style and field placement, relaunches app | Settings: "Hide iOS 27 merged tab bar" toggle; the app relaunches on change | AppleMusicReplica/Views/MusicViews.swift:1116; AppleMusicReplica/Backend/ModSettings.swift:78-84; AppleMusicReplica/Views/PlaceholderViews.swift:1476 | no | Changing the merged tab bar setting restarts the app. |
| DEBUG: `-snapshotTab search` opens Search at launch | Launch arg (DEBUG build only) | AppleMusicReplica/ContentView.swift:21, 63-68 | yes | None; debug-only, do not tip. |
| DEBUG: `snapshotQuery` types a query | UserDefaults `snapshotQuery` (DEBUG) | AppleMusicReplica/Views/PlaceholderViews.swift:1659-1663 | yes | None; debug-only, do not tip. |
| DEBUG: `snapshotSuggestions` poses suggestion rows | UserDefaults `snapshotSuggestions` (DEBUG) | AppleMusicReplica/Views/PlaceholderViews.swift:1665-1669 | yes | None; debug-only, do not tip. |
| DEBUG: `snapshotHideKinds` removes ranked kinds | UserDefaults `snapshotHideKinds` (DEBUG) | AppleMusicReplica/Views/PlaceholderViews.swift:1671-1677 | yes | None; debug-only, do not tip. |
| DEBUG: `snapshotRows` poses result rows | UserDefaults `snapshotRows` (DEBUG) | AppleMusicReplica/Views/PlaceholderViews.swift:1947, 1959 | yes | None; debug-only, do not tip. |
| DEBUG: `dumpRows` prints row kinds to stderr | UserDefaults `dumpRows` (DEBUG) | AppleMusicReplica/Views/PlaceholderViews.swift:1927 | yes | None; debug-only, do not tip. |

Features found: 22 total (16 user-facing, 6 debug-only).

## Visible but confusing

- Genre landing (empty query): 12 colored tiles with no labels and no tap action (AppleMusicReplica/Views/PlaceholderViews.swift:1819, 1841). They look tappable and do nothing.
- Song row spinner: the "resolving" indicator is `Color.clear` (AppleMusicReplica/Views/PlaceholderViews.swift:2079), so nothing visible appears while a catalog song matches a source. Tapping can look frozen.
- Ellipsis in the Search toolbar (AppleMusicReplica/Views/PlaceholderViews.swift:1647) is icon-only and opens the Sources sheet directly, with no label.

Gap (no tip should promise it): "Add to Playlist…" is wired on catalog song rows (AppleMusicReplica/Views/PlaceholderViews.swift:2090, 2101) but never shown, because `NativeDotsMenu.makeMenu` (AppleMusicReplica/Views/PlaceholderViews.swift:1374-1412) omits it for catalog rows.

---

## Online artist / album / playlist / see-all: hidden features

Paths are under `/Users/ab/Projects/AppleMusicReplica/AppleMusicReplica/Views/`.
`AlbumDetailView.swift` is shared by online albums and online playlists; its rows apply to both unless noted.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Add to Library (+ circle) | Tap the + circle right of Play. Shown until every track is in the library. | AlbumDetailView.swift:1057-1058; OnlineAlbumView.swift:129-131 | no | Tap the plus circle to save this album to your library. |
| Album download circle | Appears only after the album is in the library. Tap it to download the whole album. | AlbumDetailView.swift:1017-1041; OnlineAlbumView.swift:122-128 | no | Once added, the circle downloads the whole album offline. |
| Remove-download confirmation | Tap the checkmark on a downloaded album. Dialog offers "Only Remove Download" (plus "Delete from Library" only when the page supplies it, which online albums do not). | AlbumDetailView.swift:1023-1055 | no | Tap the checkmark to remove offline copies. You are asked first. |
| Album ellipsis menu | Top-right "..." in the glass pill. Holds Download, Favorite, Share, Pin Album, Add to Library, Download Offline, Share, Add to Playlist, Suggest Less. | AlbumDetailView.swift:221-260, 504-585; OnlineAlbumView.swift:83-111 | no | The ... menu at top right has playlist, pin and more. |
| Header share icon | Tap the share icon in the top-right pill, beside the ellipsis. Shares the vendor album URL. | AlbumDetailView.swift:226-236; OnlineAlbumView.swift:132-134, 198-216 | no | The share icon beside the ellipsis shares this album. |
| Favorite whole album | Ellipsis menu > Favorite. One tap favorites every track, or clears them all if all are already favorites. | AlbumDetailView.swift:505-530 | no | Favorite the whole album from the ... menu. |
| Pin Album | Ellipsis menu > Pin Album. Keyed by title and artist. | AlbumDetailView.swift:537-545 | no | Pin this album from the ... menu. |
| Track long-press menu | Long-press a track row. Favorite, Add to Playlist, Download Offline. | AlbumDetailView.swift:1280-1282, 1352-1372 | no | Long-press any track for playlist and download options. |
| Track dots menu | Tap the ellipsis at the right of a track row. Same actions as long-press. | AlbumDetailView.swift:1304, 1592-1612 | no | Tap the three dots on a track for more options. |
| Tap a track to play from it | Tap any track row. Playback starts there, with the album as the queue. | AlbumDetailView.swift:1260-1270; OnlineAlbumView.swift:82, 193-196 | no | Tap any track to start playing from that song. |
| Swipe-to-delete track | Swipe a track row left, tap trash, confirm "Delete Song". Removes the row for this visit only; nothing is removed from the library or catalog. | AlbumDetailView.swift:1330, 715-730 (confirmDelete), 1825-1837 | no | Swipe a track left to hide it during this visit. |
| Description MORE popover | Tap MORE under the description to read the full notes. Shows only when the text is cut off. | AlbumDetailView.swift:2205-2300; OnlineAlbumView.swift:59 | no | Tap MORE under the description to read the full notes. |
| Animated cover | Automatic, no gesture. Album art plays Apple's animated cover when one exists. | AlbumDetailView.swift:1116; AnimatedCover.swift:21 | no | Album covers with animated art play it automatically. |
| Playlist: Add to Library only in menu | Playlist pages have no + circle and no download circle. Add to Library is only in the ellipsis menu. | OnlinePlaylistView.swift:52-84 | no | Add playlists to your library from the ... menu. |
| Artist play button | Tap the red circular play button over the header banner. Plays the first top song, queued with the top songs. | OnlineArtistView.swift:205-216, 945-948 | no | Tap the red play button to start the artist's top songs. |
| Section title chevron (see all) | Tap "Top Songs", "Music Videos" or "Similar Artists" (title or chevron) to open the full list. | OnlineArtistView.swift:240-257, 303-305, 595-600, 710-715 | no | Tap a section title's chevron to see the full list. |
| Top Songs paging | Swipe Top Songs sideways. Top ten shown in pages of four. | OnlineArtistView.swift:306-346 | no | Swipe Top Songs sideways for the rest of the top ten. |
| Top Songs long-press menu | Long-press a top song. Add to Playlist, Share. | OnlineArtistView.swift:317-325 | no | Long-press a top song for playlist and share options. |
| Top Songs dots menu | Tap the dots on a top song. Play, Go to Album (only when that album is in the loaded list), Add to Playlist. | OnlineArtistView.swift:362-368; PlaceholderViews.swift:1350-1436 | no | Tap the dots on a top song for album and playlist options. |
| Latest Release tap | Tap the Latest Release row to open that album. | OnlineArtistView.swift:263-293 | no | Tap Latest Release to open that album. |
| Music video in-app play | Tap a music video thumbnail. Plays in the app's player, not Apple Music. Cards without a store id stay as plain art. | OnlineArtistView.swift:643-698; AppleSeeAllViews.swift:164-173; CatalogProviders.swift:291-304 | no | Tap a music video to play it right here. |
| See-all Top Songs long-press and dots | Long-press a song for Add to Playlist and Share. Dots menu has Play and Add to Playlist (no Go to Album on this screen). | AppleSeeAllViews.swift:17-87 (menu 31-38), 76-81 | no | Long-press any song here for playlist and share options. |
| Plain menus setting | Menus are monochrome by default. Stored as UserDefaults key AMRModPlainContextMenus, default on. No settings UI for it was found in the repo. | ModSettings.swift:26, 125, 146, 214-218; PlaybackMenuContent.swift:97-100; ToolbarChrome.swift:99 | no | Menus appear in plain white by default. |
| Artwork triple-tap / long-press snapshot | Triple-tap or long-press (0.8 s) the album art. Writes a debug screenshot. The gestures are attached in Release but their bodies are empty. | AlbumDetailView.swift:1127-1136, 1504-1508 | yes (DEBUG only) | none (do not ship a tip) |

Features found: 25

## Visible but confusing

- "Suggest Less" in the album ellipsis menu does nothing. Its action is an empty closure (AlbumDetailView.swift:579-581).
- Swipe-to-delete asks `Delete "<track>" from this album?` with a "Delete Song" button, but on online pages it only hides the row for this visit. Nothing is removed from the library or catalog (AlbumDetailView.swift:715-730).
- The download-removal dialog says "or delete it from your library?", but online albums never show the Delete from Library button, so only "Only Remove Download" and Cancel appear.

---

## STATS tab: hidden and non-obvious features

Screen: `RadioView` (ContentView.swift:242 `Tab("Stats", ... value: AppTab.radio)`), defined in `AppleMusicReplica/Views/PlaceholderViews.swift`. Toolbar: `StatsToolbar` / `StatsTitleItem` in the same file (lines 453-556). `ToolbarChrome.swift` supplies the background-hiding and plain-menu-tint helpers.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Swipe sideways between Overview, Artists, Albums and Songs | Horizontal drag on the page body. Commits past 25% of page width, with a haptic. Vertical drags scroll normally. | PlaceholderViews.swift:609-656 (swipeChanged/swipeEnded), 731 (gesture), 2590-2618 (HorizontalPageSwipe) | no | Swipe sideways to move between Overview, Artists, Albums and Songs. |
| Rubber-band resistance at the first and last page | Swipe past Overview (right) or Songs (left). The page moves a quarter as far. | PlaceholderViews.swift:614-615 | no | Same tip as the page swipe above. |
| Toolbar title follows the swipe | Drag horizontally. The current title moves with the finger and the neighbour title slides in from the edge. | PlaceholderViews.swift:480-525 (StatsTitleItem), 603-607 (syncTitle) | no | Page titles slide with your finger as you swipe. |
| Share and Settings icons, and the title, fade out on scroll | Scroll down past the top (offset > 4pt). They return when you scroll back to the top. Switching pages also restores them. | PlaceholderViews.swift:588-589, 654, 710-712 (onScrollGeometryChange), 515, 547, 551 | no | Share and settings icons hide while scrolling; scroll up to bring back. |
| Tap a song row to play the top 50 as a queue | Tap the song text or artwork in the Songs list (not the dots). | PlaceholderViews.swift:1139-1178 (songsList; Button at 1144-1171, queue at 1140) | no | Tap a song to play the top 50 as a queue. |
| Tap a song tile to play the top 60 as a queue | Tap a tile in the Songs grid. | PlaceholderViews.swift:1180-1207 (songsGrid; Button at 1186-1203, queue at 1182) | no | Tap any song tile to play from the top 60. |
| Tap a Recently Played row to play that track | Tap the title or artwork in the overview's Recently Played list (not the dots). Queue is that single track. | PlaceholderViews.swift:1218-1267 (recentRow; Button at 1240-1262) | no | Tap any recently played song to play it. |
| Tap an artist to open the artist page | Tap an artist tile (Artists grid) or row (Artists list). Uses NavigationLink(value:). | PlaceholderViews.swift:965-1017 (NavigationLink at 970, 994); destination at 753-755 | no | Tap an artist to open their catalog. |
| Tap an album to open it, only if it is in the library | Tap an album tile or row. Works only when a library album matches the title (case-insensitive). Unmatched albums do nothing on tap. The chevron appears only on matched list rows. | PlaceholderViews.swift:1038-1117 (albumsGrid 1043-1053; albumsList 1078-1090); matching at 862-867 (localAlbumTitled) | no | Tap an album to open it, if it is in your library. |
| Dots menu on song rows: Play, Go to Album, Add to Playlist | Tap the dots at the end of a Songs list row or a Recently Played row. Go to Album appears only when the album is in the library. Add to Playlist opens a sheet. | PlaceholderViews.swift:871-898 (trackDotsMenu, presentAddToPlaylist), 745-747 (sheet), 1172 and 1263 (call sites); NativeDotsMenu at 1350, legacy menu at 1378-1431 | no | Tap the dots on a song for playlist and album options. |
| Connect a stats.fm account to start collecting stats | Footer under the Overview shows until a stored Last.fm session exists. Connect it in the Settings sheet opened by the "..." toolbar icon. The footer disappears once connected. | PlaceholderViews.swift:900-919 (isStatsAccountLinked, footer), 756-758 (BackendSettingsView sheet) | no | Connect a stats.fm account to start collecting your stats. |
| Mod setting: "Disable colorful context menus" (default on) | Settings sheet, Mod section. On: the dots menu renders white. Off: the menu takes the tab tint. | ModSettings.swift:26 (key), 125 (plainContextMenus); PlaybackMenuContent.swift:97-100 (amrPlainMenusOn); PlaceholderViews.swift:1367 (NativeDotsMenu tint) | no | Turn plain menus on or off under Mod settings. |
| Mod setting: hide the toolbar background | Settings sheet, Mod section. Hides the toolbar background and scroll-edge blur on this screen. | ModSettings.swift:20 (key), 72 (hideToolbarBackground); ToolbarChrome.swift:104-143 (ToolbarBackgroundSettingModifier); PlaceholderViews.swift:744 (applied on RadioView) | no | Hide the toolbar background under Mod settings. |

Notes:
- No debug-only hooks were found on this screen. The `AMR_` environment variables (AMR_FREEZEOPEN, AMR_NPCAPTURE, AMR_AUTOALBUM) are in ContentView.swift (lines 299-335) and do not touch the Stats views. No snapshot rigs or logging were found in the Stats code.
- No long-press, pull-to-refresh, swipeActions, DragGesture or contextMenu exists in the Stats code (the contextMenu hits at PlaceholderViews.swift:355 and 2283-2365 belong to other screens).
- Tapping the Stats tab again does nothing special. The re-tap handler in ContentView.swift:235 covers only Search.
- The Share Stats toolbar button (PlaceholderViews.swift:544) is a labelled, visible button. It copies a text card of the top 5 artists and songs for the current period (1277-1296). It is not listed above because it is not hidden.

Visible but confusing:
- The period pill (PlaceholderViews.swift:765-788) shows abbreviations such as "1M" or "All" with chevrons and no label. The six ranges (7 Days to Overall) are only in its menu.
- Grid tiles for artists and albums show no chevron. Artist tiles always open a page, but album tiles open only when the album is in the library (lines 1043-1053).
- The Share and Settings icons vanish while you scroll, so the Settings route to the stats.fm connection disappears too. You get it back by scrolling to the top.

---

## Settings and Modules: hidden and non-obvious features

Scope: `Views/ModulesView.swift`, `Backend/ModSettings.swift`, `BackendSettingsView` in `Views/MusicViews.swift` (the Settings sheet), and the entry points in `Views/PlaceholderViews.swift`, `Views/HomeExploreView.swift`, `ContentView.swift`. Read-only; no project files changed.

| Feature | How to trigger | Where (file:line) | Debug-only? | Suggested tip |
|---|---|---|---|---|
| Remove an installed module | Swipe left on a module row in Modules | ModulesView.swift:23-30 | no | Swipe left on an installed module to remove it. |
| Install a module by pasted URL | Type an https link under Add by URL, press Go or Add Module | ModulesView.swift:44-52, 145-158; ModuleRegistry.swift:251-258 (non-https is rejected) | no | Paste an https module link under Add by URL. |
| Open a module's settings page | Tap an installed module row | ModulesView.swift:22 | no | Tap an installed module to change its settings. |
| Verify a debrid key | Debrid-type field, then Verify button | ModulesView.swift:262, 276-289 | no | Tap Verify to confirm your debrid key works. |
| Changing a module setting clears cached streams | Edit any module setting | ModulesView.swift:237-243 (`clearStreamCache()` at 242) | no | Changing a module setting clears cached streams. |
| Open the module's source page | Footer link on a module's settings page | ModulesView.swift:188 | no | Tap the footer link to see the module's source. |
| Open Modules directly from Search | Search tab top-right ellipsis (no menu, goes straight to Modules) | PlaceholderViews.swift:1640-1646; sheet at 1696 | no | The Search tab's ellipsis opens your module manager. |
| Open Settings from the ellipsis | Ellipsis button on Home and other tab headers | HomeExploreView.swift:123-139; PlaceholderViews.swift:212-223, 548, 741-757 | no | The ellipsis button opens Settings. |
| Spotify ranking locked until credentials | Settings > Spotify: Toggle is disabled until Client ID and Secret are entered | MusicViews.swift:1431-1441 | no | Spotify ranking needs your client ID and secret first. |
| Turn off animated covers (no Settings toggle exists) | Now Playing menu > Turn Off Animated Cover (flips to Turn On) | PlaybackMenuContent.swift:219-225; ModSettings.swift:30, 33-36 | no | Turn animated covers off from the Now Playing menu. |
| Crossfade toggle (not in Settings) | Queue screen pill: Enable / Disable crossfade | QueueListView.swift:285-289; PlaybackCoordinator.swift:1468-1475 | no | Crossfade lives in the Queue, not in Settings. |
| Pin one animated cover as wallpaper | Settings > "Use animated album art as wallpaper" > Use current song (needs a playing track); Clear removes it | MusicViews.swift:1125-1131, 1395-1424 | no | Use current song to keep one animated cover everywhere. |
| Lock-screen synced lyrics | Settings > Mod settings > Lockscreen lyrics | MusicViews.swift:1099-1102; LyricLockScreenService.swift:49 | no | Show synced lyrics on your lock screen while playing. |
| Waveform scrubber | Settings > Waveform playback bar in Now Playing | MusicViews.swift:1133-1135; NowPlayingView.swift:1706 | no | Replace Now Playing's bar with a waveform scrubber. |
| Skip older [v#] takes on download | Settings > Skip downloads for older track [v#] versions (default on) | MusicViews.swift:1137-1139; ModSettings.swift:96-101 | no | Downloads only the newest [v#] take of each song. |
| Plain (monochrome) context menus | Settings > Disable colorful context menus (default on) | MusicViews.swift:1141-1144; PlaybackMenuContent.swift:97-100 | no | Menus show plain white, not red or blue. |
| Library album grid density | Settings > Library grid: 2 / 3 / 4 columns | MusicViews.swift:1146-1152; LibraryListsView.swift:265 | no | Change how many album columns the Library shows. |
| Hide iOS 27 toolbar background | Settings > Hide iOS 27 toolbar background | MusicViews.swift:1112-1114; ModSettings.swift:65-71 | no | Remove the iOS 27 toolbar background for the iOS 26 look. |
| Merged tab bar switch quits the app | Settings > Hide iOS 27 merged tab bar: change it and the app exits after 0.4 s | MusicViews.swift:1116-1118; ModSettings.swift:75-84, 148-168 (`exit(0)` at 166) | no | Changing this closes the app. Reopen it to apply. |
| Redesign theme (red vs blue) | Settings > Hide iOS 27 redesign | MusicViews.swift:1120-1122; ModSettings.swift:85-90, 177-185 | no | Switch the red iOS 27 theme on or off. |
| Auto Download Library | Settings > Library Management > Auto Download Library (default off; uses cellular; pauses below 2 GB free) | MusicViews.swift:1289-1292; AutoLibraryDownloader.swift:27, 70, 85 | no | Auto Download saves streamed library songs on this device. |
| Songs to preload (Off/1/3/5/10) | Settings > Songs to preload (default 5) | MusicViews.swift:1294-1303; PlaybackCoordinator.swift:707, 836 | no | Preload nearby songs so skipping starts instantly. |
| Preload on Wi-Fi only | Settings > Only preload on Wi-Fi (default off) | MusicViews.swift:1305-1307; PlaybackCoordinator.swift:868 | no | Preload only on Wi-Fi, never cellular or hotspot. |
| Merge split albums row appears only with duplicates | Row shows only when fuzzy-title duplicate groups exist; shows "N potential" | MusicViews.swift:1205-1218, 1331-1338 | no | Merge split albums appears when duplicates are detected. |
| "Manage missing songs" rebuilds the whole database | Settings > Library Management > Manage missing songs > confirm Regenerate | MusicViews.swift:1247-1269; regenerate at 2309-2318 | no | This rebuilds the whole library database, not just missing songs. |
| Remove one missing song's entry | Trash icon on a missing-song row (icon-only, labelled for VoiceOver only) | MusicViews.swift:2276-2285 | no | Tap the trash icon to drop a missing song's entry. |
| Restore or delete archived songs | Settings > Archived Songs > restore arrow or trash icon per row (icon-only) | MusicViews.swift:1491-1511 | no | Restore or delete archived songs with their icons. |
| Swipe to remove or archive a song | Swipe left on a song row in an album or playlist, then confirm (albums archive the file; playlists remove the entry) | AlbumDetailView.swift:1330-1332, 702-720, 1825-1837 | no | Swipe left on a song to remove or archive it. |
| Long-press song row for actions | Long-press a song row (also its dots menu) | AlbumDetailView.swift:1280-1284, 1655-1659 | no | Long-press a song for more actions. |
| Long-press album cover for actions | Long-press an album in the Library grid or album lists | LibraryListsView.swift:303-310; PlaceholderViews.swift:356-359 | no | Long-press an album cover for quick actions. |
| Long-press search result for actions | Long-press a song in library/search lists (Add to Playlist, Share) | LibraryListsView.swift:91-96 | no | Long-press a search result to add it to a playlist. |
| Album menu: edit tags, merge albums | Album action menu: Edit Album Tags, Merge Into Another Album | MusicViews.swift:112-130 | no | Use the album menu to edit tags or merge albums. |
| Edit a song's tags | Song row menu: Edit Song Tags (onEditSongTags) | MusicViews.swift:139-143 | no | Open a song's menu to edit its tags. |
| Snapshot artwork (3-tap or long-press on art) | Triple-tap or long-press the album artwork | AlbumDetailView.swift:1127-1136 (gesture attached always; action is `#if DEBUG`) | yes | None (debug only). |
| TEMP DEBUG "Stage problem eras" button | Settings > "TEMP DEBUG — delete me" section (NOT `#if DEBUG`-gated, so it ships) | MusicViews.swift:943-955; stageDebugEras at 3370 | yes | None (remove before release). |
| Env and launch-arg test hooks | `AMR_FREEZEOPEN`, `AMR_NPCAPTURE`, `AMR_AUTOALBUM` (env or `-AMR-autoalbum`), `-AMR-openplayer`, `-AMR-cycle`, `-vitrineSelfTest=`, `-AMR-menu-lab`, `-AMR-stall`, `-AMR-crash`, `-AMR-capture`, `AMR_ZOOM_OPEN`, `AMR_BLEED_REFERENCE_FILL`, `AMR-bd*` defaults | ContentView.swift:298-400 (most `#if DEBUG`); AppleMusicReplicaApp.swift:87, 157, 173, 203; NativeMorphDriver.swift:156; BackdropEngine.swift:198; NativeBackdrop.swift:42-139; PopupTransition.swift:1044-1048 | yes | None (automation and debugging only). |
| `-dumpRows` list dump | Launch argument | PlaceholderViews.swift:1684-1694 (`#if DEBUG`) | yes | None (debug only). |

Visible-but-confusing controls:

- "Manage missing songs" (MusicViews.swift:1247-1269) reads like a per-song cleanup. It opens a "Regenerate Database?" alert and re-reads every file's tags. Only the trash icon on each row removes a single missing song.
- "Hide iOS 27 redesign" (MusicViews.swift:1120-1122) is inverted from its label. Switch ON and the red theme shows; switch OFF and accents go blue. The code (`themeRed` at ModSettings.swift:182 returns `.red` when `isRedesignHidden()` is true) is the reverse of the comment at ModSettings.swift:85-87, so check the current state on device before writing its tip.
- "Suggest a feature/change" (MusicViews.swift:1368) mails `developer@example.com`, a placeholder address that still ships.

Count: 37 features (33 user-facing, 4 debug-only: snapshot gesture, TEMP DEBUG button, env and launch-arg hooks, `-dumpRows`). Row count in the table is 37; the env/launch-arg row groups several hooks into one line.
