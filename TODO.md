# To do

One list for every chat. When a commit finishes or finds something here, update this file in that commit.
Built Nov 24 2026 from the Nov 23-24 chats. "(?)" means the owner hasn't confirmed or answered.

## Now Playing (port of Apple's code; state in docs/mcui-notes/HANDOFF-2026-11-23.md)
- [ ] Finish the big unported pieces: scrubber seek/jump, header title, footer, video watcher, main view, mini player content, controller.
- [ ] Scrubber glow (part of the Apple port).
- [ ] Mini bar on the phone (owner hasn't seen it yet): buttons, expand, appear/disappear, center view.
- [ ] Phone launch test to find which unported pieces crash the animation (needs the phone free).
- [ ] Open/close Apple-exact: no black flash, art flies, single glass, correct sizing.
- [ ] (?) Allow the fixed 0.6 s wait in the view model's flagged branch, or keep it unported?
- [ ] (?) Private lineHeightMultiple call: add to the private stubs, or keep the stand-in?
- [ ] Apple's real queue and lyrics in the player (owner, Nov 25): queue pieces ported; lyrics view and the queue's 4 buttons / history swipe come from the Music app (being fetched). Our 4 lyrics header buttons go away for now.
- [x] Go to Album / Go to Artist from the new player close it (Nov 25; owner to check on phone).
- [x] Add to Playlist from the new player opens half height (Nov 25; owner to check on phone).
- [x] Open player grabber and content sat one status bar too low (spacing squeezed); fixed.
- [ ] Playback bar grow/shrink not as smooth as the volume bar (paused: Apple Music's own scrubber replaces this one).

## Library and album
- [ ] (?) Album sort (Nov 29): tap the picked option again to flip it (chevron), Most Listened, Color (black, gray, white, rainbow). Owner to check on phone.
- [x] Album open/close lags, needs two taps, can't reopen while closing. Owner: handle tapping immediately (during loading and animations) properly; don't just drop taps.
- [ ] A Queen song from Stats history won't play.
- [ ] Yellow warnings and "deleted" songs after a fresh install.
- [ ] (?) Disc album title shows the disc folder name: your library data has the right titles (checked Nov 24); which screen shows it?
- [x] Album button wheel (Shuffle/Play/Download ↔ Artwork/Edit/Merge), see docs/HANDOFF-2026-11-24-album-wheel.md. Later maybe: free drag.
- [ ] (?) Album edit draft (Nov 24): owner to review the Edit panel (half/full/dot, Album Info + Trim tabs, reorder, move songs, undo/redo, Save) and the Artwork cover mode (blur + Choose Photo / Paste Image). Not yet: per-disc artwork.
- [ ] Later: Merge albums moves to Library (owner, Nov 24); the edit panel's merge button and the wheel's Merge go away then.
- [x] Song and its music video in one row with a TV button (owner checked, Nov 28).
- [ ] Social (owner, Nov 29): its own page between Library and Settings, second release. Draft (front end only): https://claude.ai/artifact/UM8k5oxysUsGnt7KCtHD6v. Decided: live listening on + private session, follow requests, songs you don't have show details + preview, reactions + 100-character comments + chat, Block / Remove Friend / Report with reasons, sessions with no times, communities as rooms (seed + one per artist, trust by mutual friends). (?) Communities option A/B/C, Nearby (recommended: only people you follow, or drop), chat 1:1 or groups, message requests from strangers. Song comments wait on Now Playing.
- [ ] Regular + deluxe as one album everywhere (owner, Nov 28): album page swipes between versions; the deluxe page shows only songs whose sound differs (sound checker built: SoundMatch); clean/explicit switch at the bottom next to the description. Search and artist pages: done (regular kept, one row with every version, shared AlbumEditions; owner to check BULLY and eternal sunshine on phone). Tuning waits on Bully and an Ariana deluxe pair being downloadable. Library shows each regular + deluxe as one tile (Search and Library share AlbumEditions.group). Album page swipes between versions: the page shrinks to a card while swiping and grows back on landing (owner to judge on phone); deluxe page shows only songs that sound different.
- [x] Bully split into 5 Library albums (music videos and guest songs carried the guest in the album artist): fixed, owner checked Nov 28 (shows once, every song shows).
- [ ] (?) Download fixes (Nov 29, d8f9e963 9bbecb0b 94938f18): Bully songs already on the phone (deluxe) failed with "HTTP -1", now copied; tapping the circle while downloading cancels; circle goes back to the arrow if every song fails; Library tiles show a ring, never a slider. Owner checked Nov 29: Bully regular downloads; cancel and ring checks skipped for now.
- [x] Album version swipe (Nov 29): one shared blur, songs under the bars, zoom-out, row delete wins only on rows with actions (owner approved the look, build 12:55am). Ends only stretch a little (ff4d99fa): owner to check.
- [x] Yellow duplicate warnings come only from the sound check (88be5d8f); same rule as the Duplicate Finder.
- [ ] Downloading one version never copies the other version's file unless the sound check says same (7f792732). After install: owner removes the regular BULLY download and downloads it again, then run the Bully sound check.
- [ ] Album download circle stays on the arrow while the songs download (owner, Nov 28, Bully deluxe); check shows only after tapping again. Cause not found; build 11:49pm logs what the circle sees ("album download" lines in the touch log).
- [ ] Ye's artist page: Donda 2 opened with Bully deluxe's title and cover but its own songs (owner, Nov 28). Cause not found; build 11:49pm pins the album a page opened with and logs "online album tracks landed". Owner to retry.
- [ ] Album view icons too opaque (shuffle, check, download, explicit, 3-dot, plus).
- [ ] (?) Tag edits, merges and covers only refresh after restart: many fixes landed Nov 26 (instant regroup, cover shows at once). Owner to check on phone.
- [x] Files Play/Shuffle use the album view row.
- [ ] (?) Tighter audio rows in Files: now the album view's row pitch (60.67, was 63). Owner to say if it needs to be tighter still (smaller covers?).
- [x] Now Playing 3-dot showed a filled star on "Favorite"; every favorite star now comes from FavoriteSymbol (test + gate).
- [x] Sharing a song or album says "Title: Artist" (was a dash).
- [x] Stats, Song Info and artist page swipes: a quick flick changes the page (log shows refused swipes).
- [x] Go to Artist / Album from Now Playing close Now Playing and open the page in Library (owner, Nov 24).
- [x] Go to Album keeps the plain slide in (owner, Nov 24: zoom from the tile undone).
- [x] Page swipes do nothing on a screen with one page.
- [ ] Debug builds add 2 placeholder pages to every artist page for testing the swipe (ArtistPagePlaceholders); remove when done.
- [x] Placeholder artist pages show fake albums and songs like a real page.
- [x] Stats, Song Info and artist pages share one page swipe (PageSwipeDrag); artist pages now catch a page mid-slide too.
- [x] Every sideways page swipe can be swung back and forth in one touch and cancelled by moving back before letting go (tested; gate blocks hand-made sideways swipes). Tour uses the same rule.
- [ ] (?) Now Playing artwork / mini bar skip swipe has its own rule (Now Playing chat owns it).
- [x] Stats swipes are smooth (all four pages stay built), leave at the flick's speed, softer haptic (owner, Nov 28).
- [ ] After the next install (rides with the other chats' build): pull the phone touch log, rerun the Stats swipe replay, and look for "page swipe lost" lines (sideways swipes that never started).
- [x] Library: pencil next to Recently Added turns into a checkmark while you drag albums into your own order; a sort button picks Recently Added, Title, Artist, Year or Custom (saved).
- [x] Dragging an album near the top or bottom of the screen scrolls the Library (owner to check on phone).
- [x] Favorites are saved in Favorites.json in the Music folder: a plain list of song paths (streamed songs by id).
- [ ] (?) Confirm on phone: double songs in album view, duplicate favorites, animated covers too bright, swipe-delete still white.
- [ ] (?) Artist with no solo songs shows as one combined row: what should it show?
- [x] When an album's folder becomes empty, the app asks whether to delete it (EmptiedFolderPrompt).
- [ ] (?) Album download circle on your own albums: hide it, or go straight to delete?
- [x] Toolbar buttons are system (owner, Nov 24).
- [ ] Toolbar spacing differs by screen.
- [x] Reorder drag follows the finger and glides into place (albums and the 5 rows); page dots follow swipes and the music bar; Zoom Lab removed (owner checked, Nov 28).
- [ ] (?) Library -> Settings swipe (owner to check on phone): title slides from "Library" to "Settings" like Stats, with page dots; pencil drags the 5 rows.
- [x] Dots glass stays pill-sized while turning; Import audio starts full width and the pill pushes it narrower (owner checked, Nov 29).
- [x] Library artist list 3-dot → Open Artist Page opens the real artist page, instant the second time; music bar shrinks on that list (owner checked, Nov 29).
- [ ] (?) Bottom stack (owner, Nov 29, 1b4506f6): Import audio + dots line up with the music bar's edges and sit the same gap above it as the music bar above the tab bar, every phone size (shared BottomStack, gate). Owner to check on phone; check the "bottom stack" log lines against a screenshot (the tab bar view may be wider than its glass).
- [ ] (?) Duplicate Finder (owner via ab-17, Nov 29): built (04c113fc): Queue › Duplicates, launch half sheet (Review / Keep Best), swipe review cards. Owner to check on phone; the Keep/Archive badge on the card is a placeholder until the owner shows a storage cleaner app's look.

## Lyrics
- [ ] (?) Owner to check on phone: Now Playing swipes closed (also with the album-page touch watcher on the window); meaning sheet has no repeated meanings and its text reaches the Genius button.
- [x] Lyrics load slowly.
- [ ] Lyric meanings missing (Genius blocks the app): make them work.
- [ ] (?) Meaning popover and button gap should sit like Settings; "Open in Genius" blue or white?

## Search
- [ ] (?) Owner to check on phone (Nov 28): Library shows behind Search (no shrink), no back arrow, left-edge swipe closes, pencil edits recent searches (per tab), rows line up with the bar, Modules glass grows, no loading circle on a search already done, no swipe-delete on albums not in the library.
- [ ] (?) Owner to check on phone (Nov 28, 2nd build): album download check waits for every song; in-library albums from Search open as the library page (button wheel); music videos show the TV icon; left-edge swipe shrinks Search into the Library title with the finger.
- [ ] (?) Should album downloads skip music videos (one was only a 30 s preview)?
- [ ] (?) Album opened from Search: left swipe back now follows the finger (the keyboard no longer pops up on the way back). Owner to check.
- [ ] (?) Search glass doesn't animate growing when going back to a finished search: which moment exactly?
- [ ] (?) Owner to check (Nov 28, next build): open/close fade from a blur, pull down never closes, glass shrinks then grows when switching tabs, swipe on the search bar switches tabs, keyboard pull smoothness.
- [ ] (?) Owner to check (Nov 28, 3rd build): taps and tab swipes work after scrolling, edge-swipe shrink smoother, 2x row padding, glass header buttons, Modules glass grows smoothly.
- [x] Search glass is one tested rule (SearchGlassModel): bar, loading circle, small results (keyboard up) or full results (keyboard down); drag bar and scrolling only when there is more to show.
- [x] Lyrics tab searches lyrics saved for library songs (owner: a). Later: Genius through the Backroom server for all songs (b), library first then Genius (c).
- [x] YouTube Music Direct installed from the personal GitHub moves to the Backroom account on launch (ModuleMoves), so Modules no longer says "Get" for it.
- [ ] (?) Owner: "we shouldn't even have modules for that" (Audius / torrent search as search sources). Ask: block such modules, or drop module search sections from Search entirely?
- [ ] Owner to check on phone: switcher in glass, rounder results glass, drag bar full screen, source titles no longer pinned bars.
- [x] Custom search tried and dropped (owner, Nov 24): back on the system search bar. Results glass: no dividers, rounder, shows 5 rows; drag bar pulls it to full screen. Colored genre tiles removed.
- [ ] (?) Modules button location (not beside the field); keyboard opens by default.
- [ ] (?) Owner to check (Nov 28, 4th build): Library title fades out as Search opens; reopening Search on a finished search shows its results with no lag (no new search).

- [ ] (?) Owner to check (Nov 28, f0156a4f): selected tab text white, swipe on the switcher (bubble follows the finger's direction), slower shrink/grow that turns back smoothly.
- [ ] (?) Search left close swipe ran at ~19 fps (11:52pm log: every frame ~53 ms; the mini bar lookup walked the whole screen each frame). Fixed in efcaceb5: pull the log after the owner swipes to confirm.
- [x] Artist page shows deluxe and regular together (934241a7; owner checked on Ye's page, Nov 29).

## Settings
- [x] Customization lives under General.
- [x] Sheets use the system toolbar look (Nov 24).
- [x] Release builds keep an empty Modules list (owner, Nov 28): users add modules by link.
- [x] Preview divider removed, system chevron, delete option fine (owner, Nov 28).
- [x] "Album artwork" page.
- [x] Delete All Permanently is the bottom button; Regenerate Database replaces Manage Missing Songs.
- [ ] (?) Metadata layout: option a or b?
- [ ] (?) Changelog: delete, or just clean up?
- [x] Files, Album Artwork, Merge, Deleted Songs and Regenerate Database moved from Settings to the Queue tab; Queue shows app storage (music, artwork, lyrics, caches, saved data, other) and has the Stats look. Owner to check on phone.

## Modules and repos
- [ ] Move built-in sources into 4 modules; users add trackers by link (waiting on your go).
- [x] Web Catalog and Trackers moved to the Backroom account; installed copies switch address on launch (needs a phone build).
- [ ] (?) Which "geo"/"body" modules to remove; delete leftover Audius file?
- [ ] Remove the old Google key from git history.

## Create / backend / money
- [ ] Test sign-up, sign-in, password reset and account deletion with a throwaway user.
- [ ] Final upload lock: uploads finish through the server (waits on a phone build).
- [ ] Supabase "Confirm email" and Cloudflare email hiding.
- [ ] Emailit approval; credit top-up and auto-reload.
- [ ] 30-day file warning emails and cleanup.
- [ ] Unsubscribe link in marketing emails.
- [ ] Later: Stripe, guest pass (30 days Pro, 1 GB), cloud-sync toggle at half price, yearly-default paywall, pay-as-you-go storage, share links, karaoke mode.
- [ ] 7-day free trial, no card needed.
- [ ] (?) Founder discount; album cap growing with storage.

## From ChatGPT's feature list (Nov 28; not built yet)
- [ ] Lyric meanings from BACKD00R itself; lock-screen lyrics; karaoke + vocal removal (paid).
- [ ] Stats: Last.fm, stats.fm, scrobbling.
- [ ] Module marketplace; YouTube Music as the default module.
- [ ] Animated launch screen.
- [ ] Cloud backup and restore of the library.
- [ ] Listener-side report and block on shared links.
- [ ] (?) Ideas only: CarPlay, Dynamic Island, Live Activities, Shortcuts; import from Files / iCloud / Share Sheet; duplicate finder; auto-match song details and covers; bulk edit; undo for edits; swappable looks (AI-made, shared).
- [ ] (?) Prices discussed, not final: Free 1 GB; Local Pro ~$2.50/mo; Pro $4.99/mo or $39/yr, 50 GB; Student ~$24/yr; Lifetime $80, 75 GB. 500-song free limit may be outdated.

## Onboarding (owner, Nov 26)
- [ ] First launch video, plays by itself with Skip, silent for now (owner may make audio later). Real look, GTA 5 style Florida. Shots: from the passenger seat of a low black sports car on a highway at sunset; the look locks onto a BACKD00R interstate sign; the car takes the exit and starts floating; you phase out through the car into the sky; through the clouds into night to the ladder; the back door opens and grows into "Welcome to BACKD00R". Nothing in the app yet.
- [ ] Owner chose the cover study ladder (not 1:1; told about the copying risk). Owner refines after seeing a video.
- [ ] App rename to BACKD00R: owner's idea, separate from the onboarding video.
- [x] Cover study still picture: `brand/onboarding/`.

## Website (owner, Nov 25)
- [x] Toolbar links always shown; no menu button.
- [x] No banner peeking above the floating toolbar while scrolling.
- [x] Line icons instead of emoji (gate).
- [x] Dark like the app; system font (SF on Apple devices); glass toolbar shaped like the app's search bar.
- [x] Download (App Store blue) and Join Discord buttons at Play/Shuffle size; floating support button removed.
- [x] Join Discord opens the server invite.
- [x] New site published Nov 26; it no longer shows unstyled to people who visited before.
- [ ] (?) Where Download points before release.
- [ ] Replace the "Keep your music close" feature tabs.
- [x] Carousel instead of "App preview coming soon" (3 phone test screenshots for now).
- [ ] Swap carousel screens for the owner's recordings (album art in them is real releases).
- [ ] More sections, fuller like the reference.

## App Store (paid Apple account: do last)
- [ ] Sign in with Apple, submit, privacy link.
- [ ] Release still ships the temporary crash capture.
- [ ] {{EFFECTIVE_DATE}} in the legal files, at release.
- [ ] (?) Mature-content answers for the age rating.

## Tooling
- [x] Hand-off reminder at 80% full (handoff-when-full.py).
- [ ] Cold-read test of each handoff by a fresh Haiku.
- [x] After each install Claude sends the build time, latest change and a check list (not shown in the app).
- [ ] Spot stuck helpers (no progress for several minutes).
- [ ] Review last week's chats for where helpers, hand-offs and commits went wrong (Haiku helpers).
- [ ] Merge the `side` branch into create-backend.

## Cache
- [x] Phone log (Nov 24 night): the library reloads every 1-2 s while nothing changes ("state apply albums" + albumIndexChanged, "album build skipped unchanged"). Find what keeps triggering it. Closed Nov 29: owner says fixed; 11:52pm log shows reloads only in a few bursts over 6 minutes.
- [x] Shared cache, saves, threads and state: 0 old-style places left
- [ ] Album page: the full page takes 30-150 ms of main-thread work to build (proven Nov 24: a light first frame during the zoom made open "clean"). Find each piece of that work, move it off the main thread or cache it, so even the full page is instant (owner: "thread/cache is fucked up").
- [ ] Artist pages take forever to load: cache them.
- [x] Album header file info is cached (shared store, ready on first frame).
- [ ] Review the whole app cache, including the user tapping immediately before data is ready: what is cached, how long, what happens on edge cases (owner: "the cache system is bad").

## Buttons
- [x] Standalone text buttons are universal; gate blocks plain ones (text-button-universal.py).
- [ ] (?) The 6 balloon popovers: turn into bottom sheets, or keep as balloons with white buttons?
- [ ] Create tab: no button style yet (owner to design; likely black background, no album art). Its accent colors stay until then.
- [x] No Done buttons; gate blocks them (no-done-button.sh).
- [x] Song Info editing: Save only, no Cancel (owner, Nov 24).
- [x] Album artwork listed 16*29 twice: stale artist-variant entries; now only albums with songs in the library show.
