# Backroom

Commit right away; `./gate.sh` runs in the background after each reply, and a failure comes back to fix. Build and install only with `scripts/sign-install.sh`.

## Rules and what enforces them

| Rule | Enforced by |
|---|---|
| Action buttons use `.buttonStyle(.universal)` or `.universalCompact` | swiftlint `one_action_button` |
| Settings rows use the default chevron (`RowChevron` or `NavigationLink`) | swiftlint `no_custom_row_chevron` |
| A setting and its description sit in `SettingRow` | swiftlint `one_setting_row` |
| No "leak" wording in app text | swiftlint `no_leak_wording` |
| No waiting a fixed time to cover timing bugs | swiftlint `no_delayed_call`, `no_timer`, `no_task_sleep` (existing sleeps in `.swiftlint-baseline.json`; Chroma and Apple Now Playing ports exempt; the Apple port also keeps its force tries and casts) |
| A player's volume (full when the phone's volume slider is found, else the app volume) comes from `SystemVolume.playerVolume(for:)` | swiftlint `one_player_volume` |
| Byte-range requests are built with `URLRequest(url:bytes:)` (closed ranges only; one piece size `URLRequest.rangePiece`) | swiftlint `one_range_header` |
| Debug hooks (launch arguments, env, Documents flag files) are read only in Debug builds | `scripts/amr-env-debug-only.sh` + `scripts/tests/amr-env-debug-only.test.sh` (gate) |
| No hiding glitches with alpha 0 | swiftlint `no_hide_by_invisibility` |
| Colors come from the shared app colors | swiftlint `no_raw_color` |
| Accent color only for toggles, selection and the universal button fill: no accent text, no tinted toolbars or popups (existing cases in `scripts/toolbar-no-tint.baseline`; the literal Apple Now Playing port in Views/MCUI is exempt) | `scripts/toolbar-no-tint.sh` + `scripts/tests/toolbar-no-tint.test.sh` (gate) |
| Text buttons outside toolbars, menus and popups use `.universal` / `.universalCompact` | `scripts/text-button-universal.py` + test (gate) |
| Caches go through the shared `Store` (Backend/Store/, see docs/STORE.md): no new `NSCache`, `LRUCache` or JSON files in Caches (existing cases in `scripts/one-store.baseline`) | `scripts/one-store.sh` + `scripts/tests/one-store.test.sh` (gate) |
| Padding, spacing, corner radius, font size and frame size numbers live in `Design.swift` (Views/Shared, one section per screen; every use listed by screen and view in docs/DESIGN-MAP.md): views use `Design.<Screen>.<name>` or a shared value, never a raw number (existing cases in `scripts/one-design-file.baseline`; the Now Playing port and Chroma are exempt) | `scripts/one-design-file.sh`, `scripts/design-map.sh` + `scripts/tests/one-design-file.test.sh`, `scripts/tests/design-map.test.sh` (gate) |
| Saved user data in Documents (library extras, playlists, history, favorites, settings) goes through `SavedFile` (Backend/Store/, see docs/STORE.md; many small files in one folder, like saved lyrics or deleted-song details, go through `SavedFolder`, which keeps no backup): no new JSON encoding next to a Documents write (existing cases in `scripts/one-file-store.baseline`) | `scripts/one-file-store.sh` + `scripts/tests/one-file-store.test.sh` (gate) |
| Background work goes through `Work.background` / `Work.later` (Backend/Support/Work.swift): no new `Task.detached`, `DispatchQueue(label:)`, `DispatchQueue.global`, `OperationQueue`, `Thread.detachNewThread`, `NSLock()`, `os_unfair_lock`, `OSAllocatedUnfairLock`, `NSRecursiveLock`, `NSCondition`, `pthread_mutex` or `Mutex` outside Backend/Store/ (use `Locked`) (existing cases in `scripts/one-work.baseline`; the literal Apple Now Playing port in Views/MCUI is exempt) | `scripts/one-work.sh` + `scripts/tests/one-work.test.sh` (gate) |
| Library data (albums, songs, favorites, playlists, downloads, queue) changes only through `LibraryState.apply` (Backend/State/, see docs/STATE.md): no new library-change notifications, `albumIndexDidChange` listeners, or tag/merge/playlist/favorite writes outside it (existing cases in `scripts/one-state.baseline`) | `scripts/one-state.sh` + `scripts/tests/one-state.test.sh` (gate) |
| Song ids for files come only from `DatabaseStore.localID(url)` (one spelling of the folder, so scans and saved data agree) | `scripts/one-local-id.sh` + `scripts/tests/one-local-id.test.sh` (gate) |
| TODO.md states how many old-style cache, save, thread and state places are left (sum of the four baselines) | `scripts/shared-pieces-left.sh` + `scripts/tests/shared-pieces-left.test.sh` (gate) |
| Play / Shuffle start only through `StartPlayback.album` | `scripts/one-start-playback.sh` + test (gate) |
| Shuffle is the queue order (shuffled once, played top to bottom): shuffled orders come only from `PlaybackRules.queueOrder` / `PlaybackRules.shuffleUpNext` | swiftlint `one_shuffle_order` |
| Artist pages use `ArtistSectionHeader`, `EraActionRow` and `ArtistPlayButton` | `scripts/artist-header-one-path.sh`, `scripts/artist-play-one-path.sh` + tests (gate) |
| Artist pictures come only from `ArtistPhotoView` (Apple's artist photo, album art only when there is none): no round `ArtworkView`, no own album-art lookup for an artist | `scripts/artist-photo-one-path.sh` + `scripts/tests/artist-photo-one-path.test.sh`, `scripts/tests/artist-photo.test.sh` (gate) |
| Favorite stars (menus and star buttons) come only from `FavoriteSymbol` | `scripts/favorite-symbol-one-path.sh` + `scripts/tests/favorite-symbol*.test.sh` (gate) |
| Sideways pages of song rows (artist Top Songs, Library Songs) come only from `SongPages` | `scripts/song-pages-one-path.sh` + `scripts/tests/song-pages.test.sh` (gate) |
| Library pins (max 8, albums, playlists and artists, never songs) follow `LibraryPinList`; menus pin only through `PinMenuItem`, which re-reads the pin state after Pin / Unpin | `scripts/tests/library-pins.test.sh`, `scripts/tests/pin-menu.test.sh` (gate) |
| The explicit badge sits right after the title in Library song rows (`FittedMarquee(hugs: true)`) | `scripts/tests/song-row-badge.test.sh` (gate) |
| Top-bar buttons all look the same: iOS draws them, so nothing in a `ToolbarItem` sets its own font, weight, padding, size, style or color (existing cases in `scripts/toolbar-button-plain.baseline`) | `scripts/toolbar-button-plain.sh` + `scripts/tests/toolbar-button-plain.test.sh` (gate) |
| Top-bar buttons are `TopBarButton` / `TopBarMenu` (system-sized, like Stats): no hand-sized glass (`HeaderTrailingIcon`, `HeaderTrailingGlyph`, `circularEllipsisChrome`; existing cases in `scripts/top-bar-one-button.baseline`); except the home pages' buttons, which are `SlidingTopBarButtons` (`TopBarLook.sliding`) in one fixed `HomePage.topBarSlots` item so they slide with the title | `scripts/top-bar-one-button.sh` + `scripts/tests/top-bar-one-button.test.sh` (gate) |
| Library and Stats grids go through `TileGridView` / `TileGrid.side` (sized from the screen, never from a width the grid measures itself); tile names are `TileLabel`: they never scroll and never end in dots, long ones fade out at the art's edge (the shared `TrailingFade`) | `scripts/tile-grid-one-path.sh` + `scripts/tests/tile-grid-one-path.test.sh` (gate) |
| The Library refreshes by itself while the app is open when songs or album folders are added, moved or removed in the music folder (`MusicFolderWatch`; which changes count lives in `MusicFolderChange`): no reload button | `scripts/tests/music-folder-change.test.sh` (gate) |
| Favorites live in `Favorites.json` (Music folder), a plain list of song paths; read and written only by `FavoritesFile` | `scripts/tests/favorites-file.test.sh` (gate) |
| Shared text is "Title: Artist" from `ShareText.card` / `ShareText.album` | `scripts/share-text-one-path.sh` + `scripts/tests/share-text*.test.sh` (gate) |
| Sideways swipes that switch things (Stats, Song Info, artist pages, search scopes, album wheel, lyrics, tour) go through the shared `PageSwipeDrag`; the Now Playing skip swipe is Apple's own `MCUIMiniSwipe` (exempt by name) / `PageSwipeLanding.target`: where they land depends only on where the finger is and which way it moves when let go, so they can be swung back and forth and cancelled, and a page mid-slide can be caught | `scripts/page-swipe-one-path.sh` + `scripts/tests/page-swipe*.test.sh` (gate) |
| Go to Album / Go to Artist close Now Playing and open the page in Library (`LibraryJump`) | `scripts/library-jump-one-path.sh` + `scripts/tests/library-jump.test.sh` (gate) |
| No touch-down drag running alongside other gestures (it holds the finger, so Now Playing can't be swiped closed); read the touch point from `LastTouch` |  `scripts/np-no-touch-trackers.sh` + test (gate) |
| Now Playing's close swipe never waits on screen-wide (window) touch watchers | `scripts/tests/np-close-window-watchers.test.sh` (gate) |
| Lyric lines sharing one meaning show one page in the meaning sheet (`MeaningPages`) | `scripts/tests/meaning-pages.test.sh` (gate) |
| Finding the scroll view a view sits in goes through `UIView.enclosingScrollView` | `scripts/one-enclosing-scroll.sh` + test (gate) |
| Big page titles (Library, Stats, Trackers) come from `PageTitleText`; titles that slide with a page swipe go through `SlidingPageTitle` / `PageTitleSwipe`; no page inside the home pager sets the shared bar's title or items | `scripts/one-sliding-title.sh` + test (gate) |
| Floating bottom rows (Import audio + page dots) line up with the music bar's edges and sit one music-bar-to-tab-bar gap above it on every phone: placement comes only from `BottomStack` (measured music bar and tab bar), no hand-set insets or gaps; they line up with the shown music bar's edges, the small bar's when it shrinks | `scripts/floating-row-one-layout.sh` + `scripts/tests/floating-row-one-layout.test.sh`, `scripts/tests/bottom-stack.test.sh` (gate) |
| Library and Social are the only home pages, picked by name through `HomePage.shown`, never by page number; Settings opens as a sheet from Library's gear (with Import Audio); tapping the Library tab again opens Search on Library and Inbox on Social (`AppRouter.select` / `HomePage.tapAgain`) | `scripts/home-page-by-name.sh` + `scripts/tests/home-page-by-name.test.sh` (gate) |
| No bottom-right circle and no bell: Favorites is a star (`FavoriteSymbol`) next to the gear in Library's top bar; Inbox opens by pulling down on Social or tapping the Library tab on Social; the Library tab shows the notification count (`HomeUnread`, `HomePage.badgeText`) | `scripts/tests/floating-circle.test.sh` (gate) |
| The page dots and the music bar never feed each other back: the dots' place comes from the measured lane alone (`PageDotsPlacement.center`); MiniBarFrame follows the bar with one system-eased move (`BottomStack.followsBar`), never a snap; the dots fade as Now Playing opens and hold their place (`PageDotsPlacement.shade` / `.lane`) | `scripts/tests/swipe-no-chase.test.sh` (gate) |
| Pages that swipe between scrolling lists let the music bar shrink on scroll through `tabBarFollowsShownPage` | `scripts/tests/tab-bar-follows-page.test.sh` (gate) |
| Library custom-order drag scrolls the page near the top or bottom edge (`AlbumOrder.edgeScrollSpeed`, `DragEdgeScroller`) | `scripts/tests/album-order.test.sh` (gate) |
| "Did the list change" memos use `VersionedMemo` keyed on `LibraryState.contentVersion`: no count + first id + last id keys | `scripts/one-memo.sh` + `scripts/tests/one-memo.test.sh`, `scripts/tests/versioned-memo.test.sh` (gate) |
| Song lengths and play times are written only by `SongLength.text` / `SongLength.clock` (Views/Shared/SongLength.swift; the Now Playing port and Chroma are exempt) | `scripts/one-song-length.sh` + `scripts/tests/one-song-length.test.sh` (gate) |
| Download arrow / progress / check comes from `AlbumDownloadSummary` | `scripts/tests/download-phase.test.sh` (gate) |
| Whether a song is downloaded or downloading comes only from `AlbumDownloads` (it also checks the saved downloads) | `scripts/download-status-one-path.sh` + `scripts/tests/download-status-one-path.test.sh` (gate) |
| Album page see-through text, icons and dividers (they take on the album color like Apple Music) use `.seeThrough(color)`; song names stay white | `scripts/see-through-one-path.sh` + `scripts/tests/see-through-one-path.test.sh` (gate) |
| The explicit badge (E, or C for a cleaned song) comes only from `ExplicitBadge.song` / `.list` / `.nowPlaying` (Views/Shared/ExplicitBadge.swift; the Apple Now Playing port is exempt) | `scripts/one-explicit-badge.sh` + `scripts/tests/one-explicit-badge.test.sh` (gate) |
| Download progress is the shared `DownloadRing`, never a bar or slider | `scripts/download-ring-only.sh` + `scripts/tests/download-ring-only.test.sh` (gate) |
| Album artwork list holds only albums that have songs in the library | `scripts/tests/registry-prune.test.sh` (gate) |
| Artwork, ImageStore and `ArtistLogo` code calls no session but `ArtworkDownload`; it reads with `contentsOf:` only right after `AddressCheck.isFile` on the same variable (ImageStore's disk cache excepted), and opens an image source or an AVFoundation asset, item or player only after that check or from `URL(fileURLWithPath:)`; lyric covers decode only through `ImageStore` | `scripts/artwork-download-one-path.sh` + tests (gate) |
| An album opened from an artist-page section swipes through that section (`ShelfPager` / `AlbumShelf`, arrows from `PagerArrows`); a deluxe is its own entry in release order (`OnlineAlbum.releases`); Library and Search swipe regular ↔ deluxe only | `scripts/tests/album-shelf.test.sh` (gate) |
| Song list rows get distinct ids (`Song.rows`); pager pages are clamped through `PagerPages` | `scripts/tests/album-open-safety.test.sh` (gate) |
| A music video row keeps its number; the tv icon follows the title like the explicit badge; the album description is see-through | `scripts/tests/video-row-number.test.sh`, `scripts/tests/album-description-see-through.test.sh` (gate) |
| Docking album buttons morph the glass from pill to circle with the label clipped inside (`AlbumDockPath.glass` / `labelShare`) | `scripts/tests/album-dock-morph.test.sh` (gate) |
| Play/Shuffle rows inside a list sit in `ListActionSection` (no extra padding) | `scripts/list-action-row.sh` + test (gate) |
| Arrow popovers never get universal/accent buttons; steps use `PopoverStepButtonStyle` | `scripts/popover-no-universal.py` + test (gate) |
| Sheets and popovers (see-through backgrounds) never get accent buttons; use `.glassPill` / `.glassPillCompact` | `scripts/sheet-no-accent.py` + test (gate) |
| A section holding only one button uses `ListActionSection` (no box around a lone button) | `scripts/lone-button-section.py` + test (gate) |
| A sheet's bottom buttons sit in `SheetBottomStack` (one bottom spacing) | swiftlint `one_sheet_footer` |
| The success buzz comes from `Haptics.success()` | swiftlint `one_success_haptic` |
| Action buttons never sit inside a list box: they go in a `ListActionSection` above or below it; red buttons are the system `DestructiveButton` | `scripts/button-outside-box.py` + test (gate) |
| No Done buttons: name the action (Save) or let the sheet close by swiping down | `scripts/no-done-button.sh` + test (gate) |
| Swipe actions show the icon only and go through `deleteSwipeAction` / `iconSwipeAction` (ToolbarChrome.swift): no direct `swipeActions`, `onDelete` or `swipeToDelete` | `scripts/delete-swipe-one-way.sh` + `scripts/tests/delete-swipe.test.sh` (gate) |
| Glass buttons keep the system liquid glass press (swell); never shrink a button on press (Now Playing transport glyphs exempt) | `scripts/no-press-shrink.sh` + `scripts/tests/no-press-shrink.test.sh` (gate) |
| Sheet heights only through `.sheetHeights(...)` or `.fittedSheetHeights()` (half, growing to full with the drag bar only when the content doesn't fit); every `.sheet`, `HostedSheet.present` and arrowless `.popover` says how tall it opens; UIKit sheets go through FittedSheet / HostedSheet; no new `.fullScreenCover` and no black sheet backgrounds (existing cases in `scripts/sheet-heights.baseline`) | `scripts/sheet-heights.sh` + `scripts/tests/sheet-heights.test.sh`, `scripts/tests/sheet-fit.test.sh` (gate) |
| Red (dangerous) buttons are `DestructiveButton`: liquid glass, red text, warning triangle; no other styled red button | `scripts/one-destructive-button.py` + test (gate) |
| `.glassPill` / `.glassPillCompact` are the system glass of the top-bar buttons | `scripts/tests/sheet-button-glass.test.sh` (gate) |
| Top bars: no close X (sheets close by swiping down), no hand-drawn image placed straight in a top bar (it draws blank), every top-bar symbol has a hand-drawn copy, confirm checkmarks are `TopBarCheckmark` (existing cases in `scripts/top-bar-icons.baseline`) | `scripts/top-bar-icons.py` + test (gate) |
| A new playlist is made only through the Add to Playlist sheet (`AddToPlaylist.presentNew()`): + in its top bar, name typed in the same sheet, no alert | `scripts/tests/new-playlist-one-sheet.test.sh` (gate) |
| Every menu item has an icon; top-bar menus use `menuIcon:`; plain Text lines in menus are caught too | `scripts/menu-icons.py` + test (gate) |
| Legal documents set their own white text; only the Effective date is gray | `scripts/tests/legal-text.test.sh` (gate) |
| Attach Lyrics: From File, Paste (just Paste / Save), Manual Online Search last | `scripts/tests/attach-lyrics-sheet.test.sh` (gate) |
| Now Playing's four queue buttons, comment bar time button and add-comment bar use `playerGlass(in:on:)`; its star, ••• and comment button are plain glyphs (`playerGlyph(in:)`), no glass; comment picture, name and heart share one top edge; Now Playing keeps the screen's height | `scripts/tests/np-glass-buttons.test.sh`, `scripts/tests/comment-row-top.test.sh`, `scripts/tests/np-fits-screen.test.sh` (gate) |
| Now Playing's swipe-to-skip layer lets taps through measured button rects (`LNPopupSkipGate.tapRects`: artist, badge, comment/star/•••) | `scripts/tests/np-title-actions-tap.test.sh` (gate) |
| Now Playing's queue / lyrics / comments overlay ends above the measured scrubber (`NowPlayingPlacement.paneBottom`; pane lists cap their heights, never fixed); the art flies into the header from its measured resting frame (`NowPlayingPlacement.queueArtShift`); header names are `TileLabel` | `scripts/tests/np-placement.test.sh`, `scripts/tests/np-queue-header.test.sh` (gate) |
| Holding the music bar opens `MiniBarMenu` | `scripts/tests/mini-bar-menu.test.sh` (gate) |
| The music bar's loading look is the shared `DotRingLoader`, shown from `PlaybackCoordinator.loadingTrackID`; no other spinner | `scripts/tests/dot-ring.test.sh` (gate) |
| Playing bars and the Now Playing waveform read real loudness only from `SongLoudness`, no made-up motion | `scripts/tests/real-playing-bars.test.sh` (gate) |
| One scrubber, `ProgressBarView`; the waveform is only its track's shape | `scripts/tests/one-scrubber.test.sh` (gate) |
| Music videos open full screen through `MusicVideoScreen` (AVPlayerViewController); the Now Playing bar seeks live on videos | `scripts/tests/music-video-player.test.sh` (gate) |
| Notices (errors, warnings, undo offers) are the shared glass toast under the top bar (`Toast.show` / `.toast($message)`, Views/Shared/Toast.swift; a screen with its own top bar marks it with `.toastTopBar()`): no warning-colored inline text, no bottom notice row (existing cases in `scripts/one-toast.baseline`) | `scripts/one-toast.sh` + `scripts/tests/one-toast.test.sh` (gate) |
| A play counts from 10 seconds (`PlayCount`); History lists every play and marks the short ones; totals, charts and Most Listened use counted plays only | `scripts/tests/play-history.test.sh` (gate) |
| Session places are opt-in (Name Sessions by Place, off by default), named on the phone from `Resources/PlaceNames.tsv` (`PlaceNames`), one fix at a time while the app is open; no `CLGeocoder` or MapKit lookups | `scripts/tests/session-places.test.sh` (gate) |
| Session page: "Left in Queue", the four-number row (`StatNumberRow`), art following the box corner (`ArtworkView.corner(_:inBox:)`) | `scripts/tests/session-page.test.sh` (gate) |
| Icons are drawn only through HandIcons (`Image(icon:)`, `Image(barIcon:)`, `Label/Button/Menu(_:icon:)`, `UIImage.icon(systemName:)`): no `Image(systemName:)`, `UIImage(systemName:)` or `systemImage:` outside Views/Shared/HandIcons.swift (existing cases in `scripts/hand-icons-one-path.baseline`); hand-drawn pictures are looked up and drawn only in HandIcons.swift (`HandIcons.drawn`); the back arrow is the hand-drawn one (`HandIcons.drawBackArrow()` in BackroomApp) | `scripts/hand-icons-one-path.sh` + test (gate) |
| Hand-drawn icons all come from one rule in `scripts/handdrawn/make-symbolsets.py`, drawn from `scripts/handdrawn/outlines.json`: lines keep an even weight, neighboring lines stay apart, lines never get thin, no lumps when drawn big; no per-icon settings | `scripts/tests/hand-icons-even.test.sh` (gate) |
| Tips show only through `.anchoredTip` (`TipRule`: target fully on screen, its action works there) | `scripts/tip-anchor-one-path.sh` + test, `scripts/tests/tip-rule.test.sh` (gate) |
| Every artist opens one page, `ArtistPageView`; See All opens the library artist view on that section; section order comes from `ArtistSectionOrder` (Edit Sections) | `scripts/tests/artist-section-order.test.sh` (gate) |
| One artist hold menu, `ArtistMenu`, in Library, Search and Trackers | `scripts/tests/artist-hold-menu.test.sh` (gate) |
| Debug builds save every main-thread freeze over a second to Documents/amr-freezes.log (stack, touch log, screen) plus iOS hang reports; Settings › Debug shares them | `scripts/tests/freeze-log.test.sh` (gate) |
| Social screens: names fade (`TileLabel`), never end in dots; friend states are `FriendSymbol` icons, never words; Social sheets open half height first (`.socialSheet()`); no hard-coded black page backgrounds (existing cases in `scripts/social-look.baseline`) | `scripts/social-look.sh` + `scripts/tests/social-look.test.sh` (gate) |
| Holding a song shows the shared `.songMenu` (Views/Shared/SongMenu.swift) | `scripts/song-menu-one-path.sh` + `scripts/tests/song-menu-one-path.test.sh` (gate) |
| File pickers open only through `FilePicker` (copies, no security scope): no new `.fileImporter` (existing ones in `scripts/one-file-picker.baseline`); drop uploads go through `DropUpload.send` | `scripts/one-file-picker.sh` + `scripts/tests/drop-upload.test.sh` (gate) |
| Social pages (profiles, Messages, school, Top 50, Top Artists, listeners, profile links) are pushed through `SocialPage` / `SocialPageHost`, never sheets, with no `navigationSubtitle`; your own drop's wheel opens on its edit side (Upload, Edit) | `scripts/tests/social-look.test.sh`, `scripts/tests/create-drop-wheel.test.sh` (gate) |
| Menu pickers use `.tint(.white)` (a nil tint brings back the accent) | `scripts/toolbar-no-tint.sh` + test (gate) |
| Vertical pager pages bounce only when their content is taller than the screen (`.basedOnSize`), so a short Inbox swipes back to Social | `scripts/tests/social-inbox-swipe.test.sh` (gate) |
| Initial-letter pictures come only from `InitialCircle` (the letter keeps one share of the circle) | `scripts/tests/initial-letter.test.sh` (gate) |
| Library home section headers come from `LibrarySectionHeader`: the title and › open the list, + when there is nothing to see; the home shows each thing once (`LibraryHomeShelves`) | `scripts/tests/library-pins.test.sh` (gate) |
| Library home shows Artists and Songs only from 10 Recently Added (`LibraryHomeShelves.home`); Artists are photos only, 6 across, through `TileGridView` | `scripts/tests/library-pins.test.sh` (gate) |
| Artist pictures follow photos found anywhere (`ArtistPhotos.finds(of:)`) | `scripts/tests/artist-photo.test.sh` (gate) |
| The music bar is measured by its glass capsule (`BottomStack.barGlass`); a sheet's floating button sits one sheet gap above the bottom, as wide as the list boxes (`BottomStack.sheetInsets`, `ListBoxProbe`) | `scripts/tests/bottom-stack.test.sh` (gate) |
| The active page dot follows the swipe (`PageDotsPlacement.activeDot`) | `scripts/tests/page-dots.test.sh` (gate) |
| Website pages load styles, script and icons with the current version tag, so saved browser copies never break a new publish (`scripts/website-asset-version.sh website --stamp`) | `scripts/website-asset-version.sh` + `scripts/tests/website-asset-version.test.sh` (gate) |
| A phone install is refused unless the built app carries its commit and build time (`AMRCommit`, `AMRBuiltAt`) | `scripts/sign-install.sh` + `scripts/tests/install-stamp.test.sh` (gate) |
| The gate stops on any failing step, lint included | every `gate.sh` line ends in `\|\| exit 1` |
| Now Playing port passes the phone build's Swift 6 data-race check (a plain typecheck misses it) and names fields with Apple's names, never `f_0x` | `scripts/mcui-strict-check.sh`, `scripts/mcui-no-placeholder-fields.sh` + test (gate) |
| The project file lists only Swift files that are in git (a clean copy builds) | `scripts/project-files-in-git.sh` + `scripts/tests/project-files-in-git.test.sh` (gate) |
| The whole app compiles before any commit (existing Now Playing errors are warnings only) | `scripts/app-typecheck.sh` (run by `gate.sh`) |
| The key window comes from `UIApplication.shared.appKeyWindow`; the Documents folder from `DatabaseStore.folder`; free space from `DiskSpace.free()` (Backend Search, Modules, Create, Support so far) | swiftlint `one_key_window`, `one_documents_folder`, `one_free_space_read` |
| Timeouts go through `Work.deadline` (Backend Search, Modules, Create, Support so far) | swiftlint `one_timeout_race` |
| Search addresses escape the plus sign: build them with `plusSafeURL` / `plusSafeQuery` (Backend Search, Modules, Create, Support) | swiftlint `one_search_address` |
| Modules are searched through `ModuleRegistry.shared.search` / `.tracks`, never the engine directly (Backend Search, Create, Support) | swiftlint `module_search_through_registry` |
| Provider lists come from `SearchProviderID.allCases`; timing logs go through `amrTimingLog` (Backend Search, Modules, Create, Support) | swiftlint `no_hand_provider_list`, `one_timing_log` |
| iTunes search and lookup requests go through `ITunesProvider.results` (Backend Search, Modules, Create, Support) | swiftlint `one_itunes_api` |
| Apple artwork templates are filled only by `SearchHTTP.filled` (Backend Search, Modules, Create, Support) | swiftlint `one_artwork_template` |
| Search's same-recording rules live in the Foundation-only `CatalogIdentity.swift` | `scripts/tests/catalog-identity.test.sh` (gate) |
| Database rules (`supabase/tests`) pass on a throwaway local Postgres with every migration applied; a backend fix lands with a rule test there (skipped when the machine has no Postgres) | `scripts/supabase-rules.sh` + `scripts/tests/supabase-rules.test.sh` (gate) |
| Edge Functions type-check and their Deno tests pass (skipped when the machine has no Deno; `npm i -g deno` or the Deno installer adds it) | `scripts/tests/edge-functions.test.sh` (gate) |
| Tests never touch the real Create sign-in: they build `CreateService(keychainPrefix:)` with a test prefix | `scripts/tests-no-live-signin.sh` (gate) |
| Module text values are read with `JSValue.text` / `.property` (Backend/Modules/JSValueReading.swift), never `objectForKeyedSubscript(...).toString()` | swiftlint `one_js_text_read` |
| Lists from modules are read with `ModuleEngine.rows(_:)`, so one bad entry is skipped instead of dropping the list | swiftlint `one_module_rows` |
| A cancelled request is not a failure: check it with `error.isCancellation` (Backend Search, Modules, Create, Support) | swiftlint `one_cancellation_check` |
| A module's quality is picked only by `ModuleEngine.quality` (saved choice, then the module's default, then its last option) | swiftlint `one_module_quality` |
| The cut lead-artist name (`CatalogMerge.leadingArtist`, `MediaItem.primaryArtistName`) is only for matching; screens show the full artist credit | swiftlint `cut_artist_only_for_matching` |
| Waiting for a task with a time limit goes through `Work.value(of:within:)` (it gives up at the limit even when the task cannot be cancelled); no sleep-polling loops (Backend Search, Modules, Create, Support) | swiftlint `no_sleep_poll` |
| Search results reach the screen only through `SearchService.paint` (saved copy, first paint, early paint and both publishes); gaps are filled from the saved search by `SearchSnapshot.filling(from:)` | `scripts/one-search-paint.sh` + `scripts/tests/one-search-paint.test.sh` (gate) |
| Words that mark another version of a song (remix, live, unplugged, ...) live only in `CatalogMerge.otherVersionWords` (CatalogIdentity.swift); callers add extras with `.union` (Backend Search, Modules, Create, Support) | swiftlint `one_version_words` |
| Web text scraped from pages is cleaned only by `HTMLText` (Backend Search, Modules, Create, Support) | swiftlint `one_html_text` |
| No new code comments | pre-write hook; swiftlint `no_comments_in_cleaned_files` for the Backend files already cleaned (Create, Support, most of Search and Modules) |
| Phone builds and tests queue on their own lock (`/tmp/amr-phone.lockfile` in `sign-install.sh` / `unit-tests.sh`): never wait with a `while pgrep` loop (the loops match each other and wait forever) | `scripts/no-build-wait-loops.sh` + test (gate) |
| Tests build in their own temp folder each run (`tmpdir=$(mktemp -d)`), never a fixed temp path, so two gate runs at once don't collide | `scripts/tests-own-temp.sh` + test (gate) |
| Usually one phone install per batch: a second install before the owner replies is stopped once, then allowed | `scripts/hooks/one-install-per-batch.py` + `scripts/tests/workflow-hooks.test.sh` (gate) |
| After a phone install, the owner gets "Build <time> is on your phone (latest change: ...)" plus a numbered check list | `scripts/hooks/after-install.py` + same test (gate) |
| At about 80% context, one reminder to write `docs/HANDOFF-<date>-<topic>.md` (skip if the owner said to stay in this chat) | `scripts/hooks/handoff-when-full.py` + same test (gate) |
| Settings are saved in settings.json through `FileDefaults.shared` or `@FileStorage`: no new `UserDefaults.standard` or `@AppStorage` (existing cases in `.swiftlint-baseline.json`) | swiftlint `settings_in_settings_file` |
| Secrets (keys, tokens, passwords, cookies, module secret settings and storage) never go in settings.json, UserDefaults or Documents: Keychain and sealing calls live only in `KeychainStore` (sealed file in Application Support/Sealed); secret module settings use a `SecureField` | `scripts/one-keychain.sh`, `scripts/no-secret-in-settings.sh`, `scripts/sealed-store-not-in-documents.sh` + their tests, `scripts/tests/sealed-place.test.sh`, `scripts/tests/module-secret-field.test.sh` (gate) |
| Create and Social requests use CreateService's own session (no shared cache or cookies) | `scripts/create-own-session.sh` + `scripts/tests/create-own-session.test.sh` (gate) |
| Logs never show personal data in public: titles, artists, addresses, paths and messages are `.private`; errors log `SafeLog.error(error)` (domain and code only); no `NSLog` outside `#if DEBUG` (existing cases in `scripts/release-nslog.baseline`) | swiftlint `no_public_personal_log`; `scripts/release-nslog.sh` + test, `scripts/tests/safe-log.test.sh`, `scripts/tests/no-public-personal-log.test.sh` (gate) |
| Settings preview cards read app settings from `FileDefaults` | `SettingsPreviewTests` (needs device test signing; not run yet) |
| Views/Settings/Chroma is a literal port of Chroma's compiled settings code | judgment: port from the disassembly, don't redesign |
| Notes have one start point (the 'Start here' file below), no old bundle id, and no links to missing notes; every build script mounts the Metal tools first | `scripts/notes-check.sh` (run by `gate.sh`) |
| Bug fixes land with a test proven red first (`scripts/tdd-red.sh <test>` before the fix; `Closes-bug: <words of the report>` or `No-test: <why>` on the fix commit) | `scripts/tdd-check.sh` + `scripts/tests/tdd-*.test.sh` (gate), `scripts/hooks/tdd-open-bugs.py` |
| Finish every item of a multi-item request before reporting | judgment: checklist with every ask, report only when all are done |

Start here: `docs/mcui-notes/HANDOFF-2026-11-23.md`
Buttons/favorites/swipe work: `docs/HANDOFF-2026-11-24-night.md`

@TODO.md

## Owner notes

- Project Proton email: backr00m@proton.me
- Naming note from the owner (Dec 8, not a password): "x5" is written lowercase on GitHub and uppercase (X5) on Proton.
