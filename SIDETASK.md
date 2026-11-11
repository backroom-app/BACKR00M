# Side tasks

Things to do outside the current focus. Tick them off as they land.

## Bugs

- [x] **Music bar is blank.** Fixed: the tip anchor sat inside the popup content and overwrote the bar's items. Moved onto the tab view.
- [x] **The + button doesn't animate.** Pressing + on an album should animate to a checkmark ("it's in your library"), then turn into the download button, so you can download it if you want.

- [x] **Stats: page swipe needed too much force.** It now commits at 15% of the width.
- [x] **Stats: a swipe made while the previous one was finishing was ignored.** You can now catch a sliding page and push it on or pull it back.
- [x] **Stats > Artists: the time-range button wasn't a pill.**
- [x] **Stats: the time-range arrows weren't the full accent color.** Now pure accent, no opacity.
- [x] **Stats (main tab): drop the "Song" label.** It only shows songs, so the label is redundant.
- [x] **Stats: Liquid Glass page dots.** Show which swipe page you're on. They sit above the music bar and dissolve when the bar collapses, to show more content.

- [x] **Home: the spacing above "All Artists"** doesn't match the spacing above Library's "Recently Added" heading.
- [x] **Home: "Links work" on every artist.** Now only "Links partial" shows, when something is wrong.
- [x] **BIG: Home takes forever to load.** Measured: the artists show 0.45-0.58s after launch (cache, 50-80ms), photos on the first frame. The waits were the app-wide ~1s main-thread stalls (download index rebuilt on every lookup), fixed.

- [x] **Search: recent searches.** Show your last 50 searches when Search opens (keyboard up). As soon as you start typing they go away and the results, or the "searching online" indicator, show instead.

- [x] **Waveform playback bar doesn't expand** like the regular bar does while dragging; it looks cropped inside a rounded pill (the regular bar's clip).

- [x] **Tall animated art blinks when tapped** (likely cause fixed, needs your eye: a rebuilt cover showed blank until its first decoded frame, because review PR #8 dropped cached frames; now the last 4 are kept) (sometimes). Taps shouldn't blink it; leave swipe-to-skip untouched.

- [x] **Now Playing ⋯ menu looks wrong while the queue or lyrics are open.** It was a reduced copy: no track (the Add/Favorite/Share strip shrank to a lone Favorite) and no Go to Album/Artist. Now the same menu. Needs your eye.

- [x] **Album row download ring sits too far left.** The progress ring should sit exactly where the downloaded indicator sits.

## Code review fixes (ultrareview)

- [x] **PR #7 findings** (playback, library, album view, downloads, modules): https://github.com/gliddd4/AppleMusicReplica/pull/7#issuecomment-6745965014
  Highlights:
  - [x] "Delete download" could permanently delete your own imported files. Fixed: fuzzy matches are kept apart from real downloads, and removal archives instead of deleting.
  - [x] A single-song download plus an album download of the same song could erase it. Fixed: retiring the stream row no longer marks the song as cancelled.
  - [x] Deadlock: the database save posted a notification while holding its lock. Fixed: it posts asynchronously.
  - [x] Auto Download problems: resumed when off, undid removals and deletes, checked free space only once, could download the same song twice. Fixed (own batches tagged and dropped when off; opt-outs; skips cancelled and in-flight songs; free space checked per batch).
  - [x] Partly downloaded albums hid their remaining songs. Fixed: the remaining songs fold into the downloaded tile.
  - (Already fixed: debrid API key moved to the Keychain.)
- [x] **PR #8 findings** (Now Playing, flight, backdrop, animated covers, library UI): https://github.com/gliddd4/AppleMusicReplica/pull/8#issuecomment-6746123866
  Highlights:
  - [x] The flight log wrote to a file every animation frame, even in Release builds. Now Debug-only.
  - [x] Animated cover players kept decoding while Now Playing was closed. They now pause until an open starts.
  - [x] The decoded-frame cache never shrank. A video's frame is now dropped when its player goes away.
  - [x] "Delete from Library" left an album's streaming rows behind. Now the whole album is removed, and its retired stream rows are actually discarded.
  - [x] A network blip turned off an album's animated cover until relaunch. Misses now expire after 15 minutes.
  - [x] The cache cleanup could delete covers in use. Cache hits now refresh the file's date.
  - [x] Covers stayed blurry after a grid resize. They re-decode when the size changes.
  - [x] A cover-slot leak stopped grid animation. The slot is now released when a tile changes album.
  - [x] The menu "heal" could cancel a gesture you were in the middle of. It now skips gestures with a finger down, and windows under a live sheet.

## Features

- [x] **Edit button in the Library toolbar** to reorder the five rows (Playlists, Artists, Albums, Songs, Favorites).
- [x] **Hold an underlined lyric for its meaning:** a glass popover with the meaning, an "Open in Genius" button, a height that adapts to the text, and previous/next buttons when there are more meanings. Then change the lyric tip's message to "Hold an underlined lyric to see what it means."

## Nov 10 2026 list

- [x] **Can't close Now Playing.** The tap relay's window watcher never failed, and LNPopup's dismiss drag waits for every other gesture to fail. Fixed (428e8df).
- [x] **Lyrics that aren't highlighted move up and down a tiny bit.** They should stay still.
- [x] **Opacity change when Now Playing opens is back.** Only on the UI elements that use it.
- [x] **Waveform bar: still cropped in a pill, and it snaps.** Never finished (the tick above was wrong).
- [x] **Time labels blink on the first open after launch.** Now Playing's background pre-build waited behind warm-up, so the first open built it mid-flight. Fixed (cc1c6f0), confirmed.
- [x] **Black flash when Now Playing opens.** The UI faded in on a u² curve, leaving the black box empty ~4 frames (Apple: ~2, hidden by the art). Straight fade, full by 30% (03465ac). Needs your eye.

### Popovers
- [ ] **One shared arrow-popover style** (same padding, same font sizes). Intended ones: album description, audio quality (album view).
- [x] **Audio quality popover text is gray**, should be white.
- [ ] **Hold an underlined lyric:** opens a popover at the bottom of the screen, not an arrow popover. Fix its padding; bigger buttons.
- [ ] **Lyric timing offset:** an arrow popover in the track info (toolbar) style, not full screen. That's a second shared style with a toolbar.
- [ ] **Attach lyrics:** half the screen by default, Liquid Glass.
- [ ] **Attach lyrics and Settings sheets** get the Settings-chosen toolbar treatment (iOS 26 fade or iOS 27 rectangle).

### Lyrics buttons
- [ ] **Say what the lyrics reload button does.**
- [ ] **A tip for each of the 4 lyrics buttons** (text from you).
- [ ] **Lyric offset and Attach lyrics only for downloaded/offline files.**
- [ ] **Lyrics favorite hidden while streaming.**
- [ ] **Settings toggle: fetch lyrics for offline tracks.**

### App data in the Files folder
- [ ] **All app data lives in the app's Files folder** (not audio, not tiny settings), so deleting it there really deletes it.
- [ ] **Backup of app data** (minus audio, cover art, lyrics).
- [ ] **On open, detect files changed while the app was closed** and ask with a general confirmation ("Did you mean to delete your local-only streaming history?"), offering a revert.
- [ ] **One registry of tracked files**, so new data joins the check automatically.
- [ ] **settings.json** backing the Settings view.
- [ ] **Cover art file names match the album name.** Today `A<album hash>_d<disc>_<content hash>.<ext>` (ArtworkStore.slotArtworkFile); becomes e.g. `Pink Tape - Disc 2 - 3f9a.jpg`. Keep a short content id (a disc can hold several covers for the per-disc picker). Existing files must be renamed through the `rebasedArtworkURL` funnel.
