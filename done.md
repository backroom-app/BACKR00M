# Done

Finished items moved from TODO.md. Not loaded by any chat.

## Now Playing (port of Apple's code; state in docs/mcui-notes/HANDOFF-2026-11-23.md)
- [x] Go to Album / Go to Artist from the new player close it (Nov 25; owner to check on phone).
- [x] Add to Playlist from the new player opens half height (Nov 25; owner to check on phone).
- [x] Open player grabber and content sat one status bar too low (spacing squeezed); fixed.

## Library and album
- [x] Album open/close lags, needs two taps, can't reopen while closing. Owner: handle tapping immediately (during loading and animations) properly; don't just drop taps.
- [x] Album button wheel (Shuffle/Play/Download ↔ Artwork/Edit/Merge), see docs/HANDOFF-2026-11-24-album-wheel.md. Later maybe: free drag.
- [x] Song and its music video in one row with a TV button (owner checked, Nov 28).
- [x] Bully split into 5 Library albums (music videos and guest songs carried the guest in the album artist): fixed, owner checked Nov 28 (shows once, every song shows).
- [x] Album version swipe (Nov 29): one shared blur, songs under the bars, zoom-out, row delete wins only on rows with actions (owner approved the look, build 12:55am). Ends only stretch a little (ff4d99fa): owner to check.
- [x] Yellow duplicate warnings come only from the sound check (88be5d8f); same rule as the Duplicate Finder.
- [x] Files Play/Shuffle use the album view row.
- [x] Now Playing 3-dot showed a filled star on "Favorite"; every favorite star now comes from FavoriteSymbol (test + gate).
- [x] Sharing a song or album says "Title: Artist" (was a dash).
- [x] Stats, Song Info and artist page swipes: a quick flick changes the page (log shows refused swipes).
- [x] Go to Artist / Album from Now Playing close Now Playing and open the page in Library (owner, Nov 24).
- [x] Go to Album keeps the plain slide in (owner, Nov 24: zoom from the tile undone).
- [x] Page swipes do nothing on a screen with one page.
- [x] Placeholder artist pages show fake albums and songs like a real page.
- [x] Stats, Song Info and artist pages share one page swipe (PageSwipeDrag); artist pages now catch a page mid-slide too.
- [x] Every sideways page swipe can be swung back and forth in one touch and cancelled by moving back before letting go (tested; gate blocks hand-made sideways swipes). Tour uses the same rule.
- [x] Stats swipes are smooth (all four pages stay built), leave at the flick's speed, softer haptic (owner, Nov 28).
- [x] Library: pencil next to Recently Added turns into a checkmark while you drag albums into your own order; a sort button picks Recently Added, Title, Artist, Year or Custom (saved).
- [x] Dragging an album near the top or bottom of the screen scrolls the Library (owner to check on phone).
- [x] Favorites are saved in Favorites.json in the Music folder: a plain list of song paths (streamed songs by id).
- [x] When an album's folder becomes empty, the app asks whether to delete it (EmptiedFolderPrompt).
- [x] Toolbar buttons are system (owner, Nov 24).
- [x] Reorder drag follows the finger and glides into place (albums and the 5 rows); page dots follow swipes and the music bar; Zoom Lab removed (owner checked, Nov 28).
- [x] Dots glass stays pill-sized while turning; Import audio starts full width and the pill pushes it narrower (owner checked, Nov 29).
- [x] Library artist list 3-dot → Open Artist Page opens the real artist page, instant the second time; music bar shrinks on that list (owner checked, Nov 29).

## Lyrics
- [x] Lyrics load slowly.

## Search
- [x] Search glass is one tested rule (SearchGlassModel): bar, loading circle, small results (keyboard up) or full results (keyboard down); drag bar and scrolling only when there is more to show.
- [x] Lyrics tab searches lyrics saved for library songs (owner: a). Later: Genius through the Backroom server for all songs (b), library first then Genius (c).
- [x] YouTube Music Direct installed from the personal GitHub moves to the Backroom account on launch (ModuleMoves), so Modules no longer says "Get" for it.
- [x] Custom search tried and dropped (owner, Nov 24): back on the system search bar. Results glass: no dividers, rounder, shows 5 rows; drag bar pulls it to full screen. Colored genre tiles removed.
- [x] Artist page shows deluxe and regular together (934241a7; owner checked on Ye's page, Nov 29).

## Settings
- [x] Customization lives under General.
- [x] Sheets use the system toolbar look (Nov 24).
- [x] Release builds keep an empty Modules list (owner, Nov 28): users add modules by link.
- [x] Preview divider removed, system chevron, delete option fine (owner, Nov 28).
- [x] "Album artwork" page.
- [x] Delete All Permanently is the bottom button; Regenerate Database replaces Manage Missing Songs.
- [x] Files, Album Artwork, Merge, Deleted Songs and Regenerate Database moved from Settings to the Queue tab; Queue shows app storage (music, artwork, lyrics, caches, saved data, other) and has the Stats look. Owner to check on phone.

## Modules and repos
- [x] Web Catalog and Trackers moved to the Backroom account; installed copies switch address on launch (needs a phone build).

## Onboarding (owner, Nov 26)
- [x] Cover study still picture: `brand/onboarding/`.

## Website (owner, Nov 25)
- [x] Toolbar links always shown; no menu button.
- [x] No banner peeking above the floating toolbar while scrolling.
- [x] Line icons instead of emoji (gate).
- [x] Dark like the app; system font (SF on Apple devices); glass toolbar shaped like the app's search bar.
- [x] Download (App Store blue) and Join Discord buttons at Play/Shuffle size; floating support button removed.
- [x] Join Discord opens the server invite.
- [x] New site published Nov 26; it no longer shows unstyled to people who visited before.
- [x] Carousel instead of "App preview coming soon" (3 phone test screenshots for now).

## Tooling
- [x] Hand-off reminder at 80% full (handoff-when-full.py).
- [x] After each install Claude sends the build time, latest change and a check list (not shown in the app).

## Cache
- [x] Phone log (Nov 24 night): the library reloads every 1-2 s while nothing changes ("state apply albums" + albumIndexChanged, "album build skipped unchanged"). Find what keeps triggering it. Closed Nov 29: owner says fixed; 11:52pm log shows reloads only in a few bursts over 6 minutes.
- [x] Album header file info is cached (shared store, ready on first frame).

## Buttons
- [x] Standalone text buttons are universal; gate blocks plain ones (text-button-universal.py).
- [x] No Done buttons; gate blocks them (no-done-button.sh).
- [x] Song Info editing: Save only, no Cancel (owner, Nov 24).
- [x] Album artwork listed 16*29 twice: stale artist-variant entries; now only albums with songs in the library show.
