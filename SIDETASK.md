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
