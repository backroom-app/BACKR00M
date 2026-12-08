# To do

One list for every chat. When a commit finishes or finds something here, update this file in that commit.
Built Nov 24 2026 from the Nov 23-24 chats. "(?)" means the owner hasn't confirmed or answered.

- [ ] (?) Build label says "unknown" in the app (Nov 30, build e9992ded): fixed in code (75a30976). Builds now write the commit and time after the app's info file is made, and `sign-install.sh` refuses an install without them. Owner to check the label after the next install.

## Bug sweep (Dec 6, branch claude/weekly-usage-cleanup-5jsojs; docs/HANDOFF-2026-12-06-bug-sweep.md)
- [ ] Compile on the Mac first: nothing on this branch was built for iOS (Linux session: Swift parse, SwiftLint and the Linux gate steps only). Run `./gate.sh`, fix any compile error, then `scripts/sign-install.sh`.
- [ ] (?) Owner to check on phone: Stats keep their totals after Clear History; Search album menu shows Share and Download once; Pause works while a song loads and headphone Play no longer pauses; Silence Trim keeps the original in Archive and moves lyric timing; Pin Album on the album page shows up in Library pins; feedback mail goes to support@joinbackroom.app.
- [ ] (?) Five new Supabase migrations (20261206220100 to 20261206220500: server time for limits, play bounds and daily cap, school chart hides blocked users, school rankings removed on account delete, Stripe refunds per charge) were tested on a local database only. Apply to the live backend only with the owner's OK.
- [ ] (?) Terms of service: the legal pages now list Paid plans and the support address; bump the terms version at release (owner).

## Security audit (Dec 7, same branch; docs/HANDOFF-2026-12-07-security-audit.md)
- [ ] Compile on the Mac first (same as the bug sweep: nothing was built for iOS). About 60 fix commits touch sign-in, Social, Keychain, modules, import, search, artwork and downloads.
- [ ] (?) Fourteen more Supabase migrations (20261207120000 to 20261207121300; the last two are the profile card and Pro), seven Edge Functions (sign-upload, delete-account, stripe-webhook (now refuses unsigned and over-1-MB calls before reading them), sign-play, lantern, lantern-claim, apple-notifications) and the weekly-recap Worker were tested locally only. Apply after the five Dec 6 migrations, only with the owner's OK. apple-notifications is deployed with JWT checking off.
- [ ] (?) Migration 20261207121400 (free 1 GB only for confirmed, non-anonymous accounts) and the new sign-upload and finish-upload (refuse those accounts with 403 before any work) were tested locally only. Apply after 20261207121300, only with the owner's OK. It matters once "Confirm email" is on: while it is off, every account is confirmed at sign-up.
- [ ] (?) Email codes can be 6 to 10 digits: Supabase Auth's email code length can now go above 6 (owner's choice). Raise it only after this build is on phones: older builds cut the code to 6 and would always fail. Owner to check on phone: a 6-digit code typed by hand waits for Verify; the code offered above the keyboard signs in at once.
- [ ] (?) Stripe dashboard: add checkout.session.async_payment_succeeded to the webhook's events.
- [ ] (?) Supabase settings: own email sender (custom SMTP) so anyone's sign-ups can't use up the shared email quota (a CAPTCHA needs the app to send a token first); keep the spend cap on or set usage alerts (sign-play and stripe-webhook answer anyone, no rate limit); "Confirm email" on (anyone can now pre-register someone else's address with a password and later share that account); check the redirect allowlist; keep social_private out of the exposed schemas (signed-in users can no longer call its helpers by name either way); plan email links with PKCE (tokens now arrive in the backroom:// link).
- [ ] (?) Supabase MCP in .mcp.json can write and deploy on the live project while agents read rows any user writes: make it read-only except when applying migrations?
- [ ] (?) When reactions go to the server, the "no" stamp needs a value in the server's reaction list (20261207120300); the seven emoji stamps are there.
- [ ] (?) Share links: sign-play gives a one-hour play address and never checks allow_download. Shorter address for no-download links?
- [ ] (?) School charts: one person's plays can put any song at the top. Per-person cap or a minimum number of listeners?
- [ ] Taken-down tracks keep their audio file in R2.
- [ ] (?) Ask before a module with the same id from another address replaces an installed one (it now starts with empty settings and storage). Also pick limits for a module's storage, fetch size and script load time (none today).
- [ ] (?) Debug builds sign test accounts in with a fixed password on the live project; the Haiku relay sends helper requests to a third-party model; no deno.lock pins the Edge Functions' packages.
- [ ] (?) Owner to check on phone (artwork limits): Lockscreen lyrics on a song with an embedded cover, on a catalog song and on a song with a wide (16:9) cover (the still and the lyric clips show the cover sharp, cached small); animated covers still load (motion downloads stop at 100 MB and 2400 pixels a side, playlists at 1 MB); album art in Library, Search, Now Playing, the lock screen and the Debug Now Playing player still shows (covers over 50 megapixels or 12,000 pixels a side, or downloads over 20 MB, now show no art); artist logos still show on artist pages; adding a big album or playlist from a module saves its covers (four downloads at a time, shown in groups of four as they finish) and a Library scan no longer waits on cover addresses; an imported song whose embedded cover is over 20 MB or 50 megapixels imports with no cover; motion covers saved before this build are checked once at the first launch, then kept as checked (only during that first check may a cover show still); a YouTube-gated song download too big for the free space stops after its first piece (as out of space) instead of filling the phone.
- [ ] Still open from the artwork and download limits: a cover address that sends a byte every few seconds can hold a Library cover download (the 20 s limit is per pause, not in total); a cover the Library cleanup deletes twice between its save and its plant stays on its web address; a pasted picture the pasteboard holds with no file data (a picture object only) is encoded whole once before it is scaled down.
- [ ] (?) Owner to check on phone (artwork, Dec 7 round 4): covers in song rows, grids, Now Playing and the album header stay sharp and show at once when a copy up to twice their size was already shown (they now decode at 192, 384, 512, 768, 1024 or 1400 pixels); the playing song's row and an album's tile after its page was opened look sharp, not jagged; Choose Photo and Paste Image (album edit Artwork mode, tag editor) still save and show the cover, and a camera photo is saved scaled down to 2048 pixels; Paste Image works with a picture copied from Photos, from Safari and from a screenshot (it now saves the copied file's data, not a re-encoded picture); a YouTube-gated song still downloads in full (each piece now stops at 512 KB; a host that ignores the range and sends the whole song gets it through the plain download, with its byte limit and free-space check); adding a big album from a module while the Library rescans still ends with every cover saved.
- [ ] (?) Owner to check on phone: email-link sign-in, sign out, Find Friends, Social settings switches, ghost mode, installing a module and changing its settings (they now move into the sealed Credentials.json at the first launch; check a module with a saved key still works), ZIP and folder import, Silence Trim, a lyric video with a moving cover (motion frames changed), artist logos, Open in Apple Music, song downloads.
- [ ] (?) Owner to check on phone (moving covers, Dec 7 round 4): a moving cover now downloads at most 50 MB in all (its playlists and pieces together; this replaces the 100 MB above), only from https addresses and from at most 64 playlist entries, and is refused when its known length runs over a minute (a cover that reports no length is kept and cut at a minute); older moving covers are cleared, after that check, to keep their folder within 200 MB, never the one on the lock screen. A cover refused for those reasons is not tried again for a week (installing or removing the artwork module clears that); a download that times out, is cancelled or gets an error page is tried again after 15 minutes. A hung module or host gives up after 20 s (module) or 3 minutes (download). Check: moving covers still show on the lock screen, in Now Playing (tall) and on album pages (a new one still saves, so its length reads right); the lock-screen cover keeps playing, with no restart, from one song to the next of the same album, also with Lockscreen lyrics on (the next song's lyric clips are moving from its first line); with "Only preload on Wi-Fi" on, no new moving cover downloads on cellular (saved ones still play), and none downloads in Low Data Mode; with animated covers off, Now Playing shows the still cover; uninstalling the artwork module removes its moving covers and the lock screen falls back to the still cover, and uninstalling another module (a lyrics one) keeps them. Still open: the 3-minute download limit is a total, not a pause limit, so a big moving cover on a link slower than about 2.3 Mbps is cut off and read again every 15 minutes (with Only preload on Wi-Fi off, on cellular too).

## Pro and privacy (Dec 7, same branch; "Pro" and "Privacy on the phone" in docs/HANDOFF-2026-12-07-security-audit.md)
- [ ] (?) Pro setup, once the paid Apple account exists: run `scripts/lantern-key.sh` once (needs openssl@3 and the supabase CLI), deploy lantern and lantern-claim; create backroom.lantern.month, .year and .keep for backroom.backroom.backroom; point App Store Server Notifications V2 at /functions/v1/apple-notifications.
- [ ] Later (owner, Dec 7): which offline features Pro unlocks (only `Lantern.allows(.extras)` exists). (?) The paywall design and the App Store privacy answers (purchases: yes).
- [ ] (?) TestFlight purchases give at most 7 days of Pro; give real testers an operator grant. Debug builds use another app id, so buying can only be tried in TestFlight or sandbox builds.
- [ ] (?) Upload caps: 600 new tracks an hour, 2,000 in total free, 50,000 paid. Tune?
- [ ] The app keeps the school on the phone only; send it with `set_school` when school charts go live (the server ignores direct school edits now).
- [ ] (?) Owner to check on phone: module settings and storage after the first launch (moved into Application Support/Sealed), Last.fm still signed in, Create sign-in and uploads, a long-titled song imports fine.

## Speed (Dec 7, same branch; "Speed" in docs/HANDOFF-2026-12-07-security-audit.md)
- [ ] Compile on the Mac first: about 70 speed commits in library loading, scans, playback, launch, Search, artist pages and album screens were checked on Linux only. Run `./gate.sh`, then `scripts/unit-tests.sh LocalArtistSectionsTests` (its test was changed for the new artist index), then `scripts/sign-install.sh`.
- [ ] (?) Try `AMR_OPTIMIZE=1 scripts/sign-install.sh` (Debug built with -O in its own build folder): every install so far was unoptimized, so album and artist page timings looked slower than real users see. Say if launch, album and artist pages feel faster.
- [ ] (?) Owner to check on phone (library): with caches cleared or on a fresh install, Library fills in without freezing and "No music yet" shows only with no music; one downloaded song shows its title, album and cover and its stream row is gone; starring a streamed song makes a Favorites copy; Reload Library and a big import fill in smoothly; tag edits on moved or renamed files still show; Undo on the launch "Are you sure?" prompt for the library files sticks.
- [ ] (?) Owner to check on phone (launch): songs added in Files while the app is in the background show up on return; pulling down Control Center no longer starts a rescan; album notes and Apple covers still show after the first launch (they moved from settings.json into Album Facts.json); downloaded songs still show as downloaded.
- [ ] (?) Owner to check on phone (playback): a streamed song started and paused at once plays fine, and next songs still preload; Up Next with a long queue (quick skips, a song queued twice keeps both rows, drag reorder); lyrics follow the song and stay still while paused; the waveform scrubber draws after being turned on mid-song; the sleep timer menu shows the time left; a gated module stream starts, seeks and renews a dead link.
- [ ] (?) Low Data Mode now always stops song preloads, whatever "Only preload on Wi-Fi" says (owner, Dec 7). Owner to check on phone: with Low Data Mode on, the next song does not start loading early. Still your call: preloading the songs behind the current one, and Wi-Fi only by default.
- [ ] (?) Owner to check on phone (Search and artists): a repeated query within 5 minutes shows at once; an extra module's section fills once per query; Lyrics scope finds lyrics kept only in file tags; an online album opens instantly the second time; artist Top Songs open their album; artists with no Apple bio still get one (it can now arrive just after the page); artist photos still show; a user module that reads replies with arrayBuffer() or bytes() still works.
- [ ] (?) Owner to check on phone (screens): a regular+deluxe album opens on one page and still swipes to the other version; resting a finger on a tile while the list flings no longer stutters; scrolling past Disc 2 is smooth; playlist and Favorites play marks follow play, pause and skips; artist pages show the same songs and albums; Albums See All sorts give the same order; the Now Playing backdrop draws at once on open and the phone stays cooler with it closed; Duplicate Finder finds the same duplicates.
- [ ] (?) Owner to check on phone (history): Play History now loads in the background. Stats right after launch shows real numbers, Most Listened is right on first open, and a song finished right after launch is counted.
- [ ] (?) Owner to check on phone (follow-ups): Now Playing's history shows past plays right after launch; the Queue tab's missing songs, Deleted Songs and Album Artwork counts update after a scan that only changes covers or the Archive folder. `AMR_OPTIMIZE=1` with install-commit.sh now builds in its own amr-build-clean-opt folder.
- [ ] Play History's smaller file (each song stored once, 3-5 times smaller, kept on branch `speed-history-format`, commit 83d0cc81) is held back: a build from a branch without it would show an empty history and set the file aside. Merge it once no older branch will be installed.
- [ ] (?) Album facts moved out of settings.json: a build from a branch without that change would find no facts and could delete their covers at its next scan (they come back from the web). Avoid installing older branches, or say so and the old settings copy can be kept for a while.
- [ ] (?) Three more Supabase migrations (20261207130000 foreign-key indexes, 20261207130100 weekly recap in one pass, 20261207130200 friends_listening, find_people and pg_trgm) were tested on a local database only. Apply after the Dec 7 ones, only with the owner's OK. Before 20261207130200, check on the live project (read-only) that pg_trgm is not installed in another schema. The plain index builds lock writes on drops, share_links and reports for a moment, so apply while they are small.
- [ ] (?) Edge Functions sign-play, delete-account, sign-upload and finish-upload changed for speed. Deploy only with the owner's OK, and deploy sign-upload only after migrations 20261207120400 and 20261207121300 are live (it now relies on their insert-time quota check). Owner to check on phone: a Create upload shows its song length, a full account still says storage is full, a Create song plays, Delete Account works.
- [ ] (?) Migration 20261208100000 (my_storage: a signed-in user reads only their own used bytes and limit, for the Settings account card) was tested on a local database only. Apply after 20261207130200, only with the owner's OK; until then the card shows no storage line.
- [ ] (?) Migration 20261208110000 (profile photos: public `avatars` bucket, 1 MB JPEG only, each user writes only `<their id>/<random>.jpg`; `profiles.avatar_path`) and the delete-account Edge Function (now also removes the avatar objects) were tested locally only. Apply and deploy after 20261208100000, only with the owner's OK. Until it is live, the app skips photos (it retries profile reads without the photo column and hides Choose / Remove Photo).
- [ ] Compile on the Mac first: profile photos (OwnAvatar, AvatarImage, the Settings card, Create's Account menu Choose Photo / Remove Photo, Social pictures) were written on Linux with no Swift compiler. Run `./gate.sh`, fix compile errors, then `scripts/sign-install.sh`.
- [ ] (?) Owner to check on phone (profile photos, needs the migration live): Create tab Account menu > Choose Photo picks a picture and the Settings account card, the Social top-bar picture, your profile, Find Friends rows and friends' profiles show it (a friend with a photo shows it, one without keeps the initial); Remove Photo brings back the initial; a blocked person's photo disappears with their profile; deleting an account removes the photo.
- [ ] Apply live once the Supabase connector is signed in to the session (it isn't now): owner OK'd 20261208100000 (my_storage) and 20261208110000 (profile photos, with the delete-account function) on Dec 8. They go after the Dec 6-7 migrations above; owner was asked whether that OK covers those too and hasn't said.
- [ ] Social: once 20261207130200 is live, switch the notes row to rpc/friends_listening (one call instead of two) and Find Friends to rpc/find_people. find_people needs 3 letters (owner OK, Dec 7): someone whose display name is 1-2 letters is found only by their handle.

## Personality (Dec 8, branch claude/backroom-personality-ich3us; docs/BACKROOM-PERSONALITY-PLAN.md)
- [ ] (?) Owner to check on phone (IPA from the IPA GitHub Actions job, sideloaded): hand-drawn SF Symbols everywhere but Now Playing and Chroma; Settings > General > Icons switches Apple / pencil / marker (reopen the app). Say which places look bad and they go back to Apple's symbols.
- [ ] Titles in IBM Plex Mono and a dot in every zero: not in the app yet.

## UI library (Dec 7-8, branch claude/ui-library-design-variants-lhs27u; docs/ui-library/README.md)
- [ ] Compile on the Mac first: the UI library changes were written by helpers on Linux (no Swift compiler). Run `./gate.sh`, fix compile errors, then `scripts/sign-install.sh`.
- [ ] (?) Owner to check on phone: Search shows Your Genres cards (3 across, from your library's genres) before typing; the Library artist page opens on All with tabs, newest-first years and a year index on the right; an empty Library shows only the message and two red buttons (Import Audio opens Files, New Playlist asks for a name); a pin plays on the first tap (playing bars before its name) and opens on the next; holding a pin shows Edit Pins and Pin History; the album page's Shuffle, Edit and Download appear in the top-bar pill once the buttons scroll under it, and the regular/deluxe swipe works only near the top; the Stats chart button shows a graph on every page and holding the bars shows that day's card; playlist rows show the cover, "artist · album" and the length by the download ring; Settings starts with an account card (initial circle or person, name, @username, "0.4 GB of 1 GB used", chevron; hidden storage line while signed out, unknown or with no storage).
- [ ] (?) Stats graph now replaces only the totals (Overview keeps Recently Played; ranked pages keep the layout/period row and their list) and the hold card has covers (round artist photos) and measures its own height; written on Linux, not compiled; owner to check on phone.
- [ ] Album page buttons fly from the wheel into the pill and "+" docks too (built Dec 8, written on Linux, flight unseen; owner to check, including a reversal mid-flight).

## Backroom rename (Dec 8, branch claude/backroom-rename-access-22gzul; docs/HANDOFF-2026-12-08-backroom-rename.md)
Done: BACKD00R is Backroom again (home-screen name BACKROOM, README, legal pages, website, onboarding title, the `Backroom*` Now Playing types), and the AppleMusicReplica project is now Backroom (`Backroom/` folder, `Backroom.xcodeproj`, `Backroom` / `BackroomTests` targets and scheme). Code comments no longer say Apple. Written on Linux, so nothing was built.
- [ ] Other chats' branches started before the rename. After merging one, run `python3 scripts/rename-to-backroom.py` and commit the result. It moves files that landed in the old `AppleMusicReplica/` folder and fixes old paths. A trial merge of claude/backroom-everyone-rated-songs-1txh49 had no conflicts; the script then moved its 13 new files.
- [ ] Compile on the Mac first: `xcodegen generate` (now writes `Backroom.xcodeproj`), `./gate.sh`, then `scripts/sign-install.sh`. Delete any old `AppleMusicReplica.xcodeproj` left in the Mac folder so Xcode doesn't open it. Test scripts that need Xcode tools were not run here. The Debug app is now `Backroom.app` and the bundle id is unchanged, so the phone keeps its library.
- [ ] Rename the Mac folder `/Users/ab/Projects/AppleMusicReplica` to `/Users/ab/Projects/Backroom` once no chat is running in it, then update the paths that name it (`.claude/skills/verify/doctor.sh`, `backend-probe.sh`, `REMOTE-DEV-LOOP.md`). Not done here: no access to the Mac, and other chats work in that folder.
- [ ] The weekly-recap Worker is still deployed as `backd00r-weekly-recap` (`supabase/workers/weekly-recap/wrangler.toml`). Renaming it only in the file makes the next deploy add a second Worker while the old one keeps sending recaps. Deploy under the new name, then delete the old Worker in Cloudflare. Needs the Cloudflare account.
- [ ] OTA link: `ota/manifest.plist` still points at `AppleMusicReplica-search.ipa`, the file on the Mac's server; only its title says Backroom. Name the next IPA `Backroom-NN.ipa` and point the manifest at it.
- [ ] (?) The GitHub repo is `backroom-app/BACKR00M` (zeros). Rename it in GitHub settings if it should read Backroom. This chat can push to it but not rename it.
- [ ] (?) Debug and test bundle ids still say musicreplica (`com.thirdparty.musicreplica`, `.tests`, `.menulabtests`). Changing them needs new App IDs on the owner's team, and the phone gets a new, empty app. Release is already `backroom.backroom.backroom`.
- [ ] App Store Connect: check the name Backroom is free and reserve it when the app record is made (with the App Store items below).
- Kept on purpose: the dated handoffs, the Dec 7 security audit and the social stills archive still say BACKD00R, as records of that time; `AMR` settings keys, env vars and log names keep their prefix, because renaming the keys would reset saved settings.

## Profile links and QR codes (Dec 8, branch claude/social-profile-links-qr-abhw74)
- Standing rule (owner via the manager chat, Dec 8): at the end of every turn, this branch's chat sends a 2-4 line update to the manager session session_017c3W6tBcPbPrnZug41sr8X with send_message, ending in "NEXT (me): ..." and "NEED (user): ..." lines, even when nothing changed.
- [ ] Profile links are `https://joinbackroom.app/u/<code>`, the code being the account id in 22 web-safe letters (`BackroomLink`, test `scripts/tests/backroom-link.test.sh`).
- [ ] (?) Web page for profile links: `website/u.html` with "Open in Backroom" (`backroom://u/<code>`) and "Get the app"; a broken code says so. `website/_redirects` sends every `/u/<code>` to it, which works on Cloudflare Pages (the plan; owner, Dec 8: "Idk cloudflare", so hosting is not confirmed). Another host needs its own rewrite rule. No name or photo on the page or in the link preview until Supabase has a public profile card (later, with the owner's OK).
- [ ] Later, with the paid Apple account: universal links (Associated Domains plus `apple-app-site-association` on the site), so joinbackroom.app links open the app directly; the app already reads them (`BackroomLink.profileID`).
- [x] Builds: the GitHub Actions IPA job (the Mac was wiped; owner, Dec 8) built this branch's Debug app with the QR card and link opening (run 48101024047, Dec 8); its Backroom IPA is the run's artifact.
- [ ] (?) Owner to check on phone (signed in on Create): the QR button at the top right of your profile and of someone's profile opens a white card with the QR code (your picture or initial in the middle), your name and "Scan to add me on Backroom", the short link under it, and Copy Link, Save Image (asks once to add photos) and More (the system share sheet). The phone's Camera app reads the code. Opening `backroom://u/<code>` (Notes or Safari) closes Now Playing and shows that profile with Add Friend; signed out, it asks you to sign in. A link opened while another sheet is up does not show yet.
- [ ] (?) Sharing Draft round 2 (owner's notes on round 1, Dec 8; https://claude.ai/artifact/9B5Ut2syN8afGjsThGpFqP, notes in its database, page `sharing2`): owner picked the big-cover song preview in Messages, and the profile preview in Messages as it is. Waiting on round 2 picks, then build in the app and site: the profile code full screen with a bigger code, the whole link (no "…" cut) and either Copy Link / Save to Photos / Other Apps or one Share button; no drag bar on share sheets and buttons that say what they do; no Undo after sending; the web page (`website/u.html`) as the real website with the profile on top, Get the App as big as Open in Backroom and no floating label; no player on upload pages; bringing two iPhones together shares what's open (AirDrop; reported to work only from full-screen pages; needs two iPhones to test).
- [ ] GitHub Actions is blocked by billing (owner, Dec 8): no new IPA builds until it is fixed.

## Now Playing (port of Apple's code; state in docs/mcui-notes/HANDOFF-2026-11-23.md)
- [ ] Finish the big unported pieces: scrubber seek/jump, header title, footer, video watcher, main view, mini player content, controller.
- [ ] Scrubber glow (part of the Apple port).
- [ ] Mini bar on the phone (owner hasn't seen it yet): buttons, expand, appear/disappear, center view.
- [ ] Phone launch test to find which unported pieces crash the animation (needs the phone free).
- [ ] Open/close Apple-exact: no black flash, art flies, single glass, correct sizing.
- [ ] (?) Allow the fixed 0.6 s wait in the view model's flagged branch, or keep it unported?
- [ ] (?) Private lineHeightMultiple call: add to the private stubs, or keep the stand-in?
- [ ] Apple's real queue and lyrics in the player (owner, Nov 25): queue pieces ported; lyrics view and the queue's 4 buttons / history swipe come from the Music app (being fetched). Our 4 lyrics header buttons go away for now.
- [ ] Playback bar grow/shrink not as smooth as the volume bar (paused: Apple Music's own scrubber replaces this one).

## Library and album
- [ ] (?) Album page scrolled (UI library round 5): Shuffle, Edit and Download move into the top-bar pill when the wheel slides under the bar and back on the way up; version swipe only within 40 pt of the top. Written on Linux, not compiled; the buttons now fly from the wheel into the pill and back (overlay flight, spring; Edit grows out of the Play pill; the wheel's copies are hidden while docked; the third button docks as Download or as + with the same add action). Flight not yet seen on the phone. Owner to check on phone.
- [ ] (?) Multi-disc album background (owner, Dec 1, afcf1734): from each later Disc header down, the background blur switches to that disc's cover with a soft blend. Album view only for now. Owner to open a multi-disc album with different disc covers and scroll past Disc 2.
- [x] Crash when the music bar grows back on Settings or Social (owner, Nov 30): likely cause fixed in c8897f95, not seen on the phone yet. The lists there changed their bottom space with every shrink/grow of the music bar, which moved the list, which flipped the bar again (a loop). Now the space holds steady. Test builds also save any crash to amr-crash.txt (Files). Owner to check after the next install. Then: music bar shrink on scroll in every screen (one shared piece).
- [x] Freeze in the dots/button animation when switching Library pages (owner, Dec 1, 27d28d30): the button no longer waits on the dots, and both follow the tab bar's height change in one smooth move. Owner to swipe Library, Social, Settings back and forth, also while the music bar shrinks.
- [x] Freeze swiping Social to Settings, page dots stuck half tilted (owner, Nov 29): the dots now follow the swipe itself. Owner checked on the 11:28pm build.
- [x] Explicit "E" badge sits right after the song title in Library song rows (owner, Nov 29). Owner checked on the 11:28pm build.
- [ ] (?) Grid names (Library, See All, Stats share them): no scrolling and no "...", long ones fade out at the art's edge (owner, Nov 29, after the 11:28pm build). Owner to check on phone.
- [x] After unpinning, the menu offers Pin again (owner, Nov 29). Owner checked on the 11:28pm build.
- [ ] (?) Album sort (Nov 29): tap the picked option again to flip it (chevron), Most Listened, Color (black, gray, white, rainbow). Owner to check on phone.
- [ ] A Queen song from Stats history won't play. Needs the play history from the phone (with the combined build).
- [ ] (?) Freeze after turning the phone to landscape on Library and back (1:57am hang, build 1:39am): likely fixed, not confirmed on the phone. The bottom row no longer takes the music bar position left over from the other orientation (the log shows it right at the freeze; the test covers the placement, not the freeze itself). Owner to rotate on Settings and Library after the next install.
- [ ] Yellow warnings and "deleted" songs after a fresh install.
- [ ] (?) Disc album title shows the disc folder name: your library data has the right titles (checked Nov 24); which screen shows it?
- [ ] (?) Album edit draft (Nov 24): owner to review the Edit panel (half/full/dot, Album Info + Trim tabs, reorder, move songs, undo/redo, Save) and the Artwork cover mode (blur + Choose Photo / Paste Image). Not yet: per-disc artwork.
- [ ] Later: Merge albums moves to Library (owner, Nov 24); the edit panel's merge button and the wheel's Merge go away then.
- [ ] Social backend (owner approved Nov 30): build in pieces, each rule tested with a throwaway user before the live backend changes; plan in docs/social-decisions.md. Piece 1 is live (profiles, friend requests, settings, listening, plays, blocks; rules test in supabase/tests). The app uses it for Find Friends, profiles and live listening so far. Piece 4 written (0ddb6ba5), not live: Sunday recap job on Cloudflare plus school charts; waits for the owner OK with piece 2. The app still needs to send each play's local hour (for Night Owl / Early Bird) and your school.
- [ ] Social (owner, Nov 29): every decision is in docs/social-decisions.md; read it first. Stills: https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z. Debug builds have Social (notes, chats, reply sheet, long-press menu, chat bubbles) and Inbox behind the bell (2cb04b68); owner to check on phone. Profiles built (your own with Ghost mode 1 h/24 h/48 h/until off; someone else's with Add Friend or Message, profile song, Favorites, shared friends; school page, Top 50, artist listeners); the Social top bar has a search button and your picture. Settings › Social built. Recap reveal built (cover hidden until tapped, lands with confetti, then top 3 tracks, then the medal podium of top 5 artists with your sign). Find Friends is live (Nov 30): the search button in the Social top bar finds real people by name, sends, cancels and accepts friend requests and lists your friends; needs a Create sign-in. Real people's profiles open from Find Friends (name, username, profile song, Favorites, Add Friend / Requested / Accept / Message); your profile song and favorite four go to the backend when you change them. Live listening: your current song is shared with friends (never during ghost mode; turning ghost on removes it) and, when signed in, the Social notes row shows friends' real songs instead of the samples. Not built yet: search chats; setting your name and username (still on the stills link, waiting for the owner's OK).
- [ ] (?) Song comments (owner, Dec 8): plan in docs/song-comments/SPEC.md, decisions in docs/song-comments/README.md (final design page https://claude.ai/artifact/93fxhKikQJi47gz4vH3iQh). Built in Now Playing for Debug builds only, with sample comments and no backend (branch claude/song-comments-now-playing-wbhvbr; what's in it is under "In the app" in the README). Owner to check on phone: count button by the star, taller waveform, the bubble under it at a moment (tap opens the comment), comments open in place of the cover with volume and bottom buttons hidden, chips, sort, like, reply, post with a time. Next: the backend (SPEC), only with the owner's OK.
- [ ] Social song taps: when plans exist, free users hear Search's 30-second preview for songs not in their library (Debug treats everyone as paid and plays the full song).
- [ ] Regular + deluxe as one album everywhere (owner, Nov 28): album page swipes between versions; the deluxe page shows only songs whose sound differs (sound checker built: SoundMatch); clean/explicit switch at the bottom next to the description. Search and artist pages: done (regular kept, one row with every version, shared AlbumEditions; owner to check BULLY and eternal sunshine on phone). Tuning waits on Bully and an Ariana deluxe pair being downloadable. Library shows each regular + deluxe as one tile (Search and Library share AlbumEditions.group). Album page swipes between versions: the page shrinks to a card while swiping and grows back on landing (owner to judge on phone); deluxe page shows only songs that sound different.
- [ ] (?) Download fixes (Nov 29, d8f9e963 9bbecb0b 94938f18): Bully songs already on the phone (deluxe) failed with "HTTP -1", now copied; tapping the circle while downloading cancels; circle goes back to the arrow if every song fails; Library tiles show a ring, never a slider. Owner checked Nov 29: Bully regular downloads; cancel and ring checks skipped for now.
- [ ] (?) Bully regular and deluxe played the same audio (Nov 29): fixed in code, owner to re-download both and then run the sound check. Songs are now matched by album and length too, and old saved matches are dropped. The source has separate audio only for I CAN'T WAIT and LAST BREATH; the other 16 shared songs have one upload, marked ONLY ONE AUDIO in the touch log (version audio lines). The source reports no song lengths, so the album name decides.
- [ ] (?) Album download circle (owner, Nov 28, Bully deluxe): the album page now shows saved songs as downloaded (80bca4f7); not proven to be the reported cause. Owner to check a fresh download and again after reopening the app.
- [ ] Ye's artist page: Donda 2 opened with Bully deluxe's title and cover but its own songs (owner, Nov 28). Cause not found; build 11:49pm pins the album a page opened with and logs "online album tracks landed". Owner to retry.
- [x] Album view icons too opaque (shuffle, check, download, explicit, 3-dot, plus): they now brighten the album color like Apple Music (7ee66538).
- [ ] (?) Tag edits, merges and covers only refresh after restart: many fixes landed Nov 26 (instant regroup, cover shows at once). Owner to check on phone.
- [ ] (?) Tighter audio rows in Files: now the album view's row pitch (60.67, was 63). Owner to say if it needs to be tighter still (smaller covers?).
- [ ] Debug builds add 2 placeholder pages to every artist page for testing the swipe (ArtistPagePlaceholders); remove when done.
- [ ] (?) Now Playing artwork / mini bar skip swipe has its own rule (Now Playing chat owns it).
- [ ] After the next install (rides with the other chats' build): pull the phone touch log, rerun the Stats swipe replay, and look for "page swipe lost" lines (sideways swipes that never started).
- [ ] (?) Confirm on phone: double songs in album view, duplicate favorites, animated covers too bright, swipe-delete still white.
- [ ] (?) Artist with no solo songs shows as one combined row: what should it show?
- [ ] (?) Album download circle on your own albums: hide it, or go straight to delete?
- [x] Toolbar spacing differs by screen: every top bar uses the shared top-bar buttons with system spacing; gate stops hand-spaced rows (7ee66538).
- [ ] (?) Library -> Settings swipe (owner to check on phone): title slides from "Library" to "Settings" like Stats, with page dots.
- [x] Bottom stack (owner, Nov 29, 1b4506f6): Import audio + dots line up with the music bar's edges and sit the same gap above it as the music bar above the tab bar, every phone size (shared BottomStack, gate). Owner checked Nov 29 ("looks great").
- [ ] (?) Bottom row with nothing playing or the music bar docked: it keeps the music bar's last edges and gap instead of stretching edge to edge. The music bar's edges and gap are now remembered after the app is reopened (57b4e812); only a brand-new install uses the plain system spacing until a music bar has shown once. Owner to check on phone.
- [ ] (?) Bottom-right circle (owner, Nov 30, 47fd8b57): Settings to Social swipe turns into the bell, not the star; bell outline with no notifications, filled with the count when there are; Library star filled with the favorites count only with favorites; the Library tab shows the notification count. Owner to check on phone.
- [ ] (?) Pinned Library (owner, Nov 29): Library page is now fixed sections (Pinned 4x2, Playlists, Recently Added, Artists, Songs in sideways pages of 4), each with See All; pencil turns into a checkmark and lets you drag albums, playlists and artists into Pinned; Pin/Unpin in album, playlist and artist menus; blue Favorites circle bottom right; sort only in Albums See All; "Regenerate Database" is now "Reload Library"; the circle turns into the Import audio pill on Settings. Batch 2 (bcfa822f): grids are the Stats grids, pinned items title only with no heading, one dashed drop box that lights up, top-bar buttons sized like Stats, pencil fades with the swipe, Songs See All uses the Library song row. Download circle on Library album tiles and song lengths in song rows are back (5c1a3cfc). Owner to check on phone.
- [ ] (?) Duplicate Finder (owner via ab-17, Nov 29): built (04c113fc): launch half sheet (Review / Keep Best), swipe review cards. Since then: no more false "No duplicates" right after launch; fade above the sheet's buttons, bottom spacing like Lyric Meanings, sheet stays half height, cards follow the finger any direction, success buzz; the Queue › Duplicates page is the same design full screen; a copy swiped right stays safe from Keep Best and is remembered after the app is closed (chosen by the go-between chat ab-17 for the owner; sample songs forget on relaunch). Sample songs are switched on on the owner's phone. Owner to check on phone; the Keep/Archive badge on the card is a placeholder until the owner shows a storage cleaner app's look.

- [ ] (?) Dead stream link (Nov 30): a song whose link dies gets one fresh link from the same source and carries on; owner to check on phone.
- [ ] (?) Broken saved song match (Nov 30, 77b4cce1): a catalog song whose saved match stops working is searched again and replaced; owner to check on phone.

## Lyrics
- [ ] (?) Late lyrics (Nov 30): refresh or unpin finishing after a song change no longer puts the old song's lyrics on the new one; owner to check on phone.
- [ ] (?) Lyrics retry (Nov 30): 'Couldn't load lyrics' retries next open; add-on waits for owner OK to publish.
- [ ] (?) Wrong lyrics (Nov 30): automatic pick throws out lyrics whose song name or artist doesn't match; refresh still offers them. Needs the online lyrics add-on published (waiting on owner OK), then owner checks.
- [ ] Tapping a lyric line in Now Playing usually does nothing (owner's phone, Nov 29 2:51am build); it should jump there. Cause not found; debug logging is on the phone (build 3:15am, a0c88255), needs about 5 single taps on lyric lines, then a log pull (docs/HANDOFF-2026-11-29-lyrics-tap.md).
- [ ] (?) Owner to check on phone: Now Playing swipes closed (also with the album-page touch watcher on the window); meaning sheet has no repeated meanings and its text reaches the Genius button.
- [ ] Lyric meanings missing (Genius blocks the app): make them work.
- [ ] (?) Meaning popover and button gap should sit like Settings; "Open in Genius" blue or white?
- [ ] (?) Artist pictures use Apple's real artist photo everywhere (Library, See All, Stats, search, artist pages, album artists list), album art only when there is none (owner, Nov 29). Owner to check on phone.

## Search
- [ ] (?) Owner to check on phone (Nov 28): Library shows behind Search (no shrink), no back arrow, left-edge swipe closes, pencil edits recent searches (per tab), rows line up with the bar, Modules glass grows, no loading circle on a search already done, no swipe-delete on albums not in the library.
- [ ] (?) Owner to check on phone (Nov 28, 2nd build): album download check waits for every song; in-library albums from Search open as the library page (button wheel); music videos show the TV icon; left-edge swipe shrinks Search into the Library title with the finger.
- [ ] (?) Should album downloads skip music videos (one was only a 30 s preview)?
- [ ] (?) Album opened from Search: left swipe back now follows the finger (the keyboard no longer pops up on the way back). Owner to check.
- [ ] (?) Search glass doesn't animate growing when going back to a finished search: which moment exactly?
- [ ] (?) Owner to check (Nov 28, next build): open/close fade from a blur, pull down never closes, glass shrinks then grows when switching tabs, swipe on the search bar switches tabs, keyboard pull smoothness.
- [ ] (?) Owner to check (Nov 28, 3rd build): taps and tab swipes work after scrolling, edge-swipe shrink smoother, 2x row padding, glass header buttons, Modules glass grows smoothly.
- [ ] (?) Owner: "we shouldn't even have modules for that" (Audius / torrent search as search sources). Ask: block such modules, or drop module search sections from Search entirely?
- [ ] Owner to check on phone: switcher in glass, rounder results glass, drag bar full screen, source titles no longer pinned bars.
- [ ] (?) Modules button location (not beside the field); keyboard opens by default.
- [ ] (?) Owner to check (Nov 28, 4th build): Library title fades out as Search opens; reopening Search on a finished search shows its results with no lag (no new search).

- [ ] (?) Owner to check (Nov 28, f0156a4f): selected tab text white, swipe on the switcher (bubble follows the finger's direction), slower shrink/grow that turns back smoothly.
- [ ] (?) Search left close swipe: smooth except one 46-76 ms freeze at the start when the keyboard is up (owner: basically gone with it hidden; picked B, keep the drop and make it lighter). Tried: the tab switcher and list stay put while the keyboard drops. Needs a phone install, then 3-4 swipes with the keyboard up and a log pull; undo it if the freeze is not clearly shorter.

## Settings
- [ ] Swiping up from Social into Inbox, you can't swipe back down (owner, Dec 1).
- [ ] Tapping your picture in the Social top bar opens your profile as a half sheet, not full screen; same for the Social search button (Find Friends) (owner, Dec 1).
- [ ] The close X on the album-of-the-week recap is hand-made; use the shared top-bar button (owner, Dec 1).
- [ ] Bully regular shows no download check though its songs are saved; deluxe shows it (owner, Dec 1). Cause not proven; needs the phone's saved-song data (handoff Dec 1).
- [ ] (?) Top bar never shows a background anywhere; the Settings switch is gone (owner to check on phone).
- [ ] (?) Social to Settings swipe: the Settings title slides in at its normal place (owner to check on phone).
- [ ] (?) Social phone bugs fixed (Nov 30, 49260ace + e6536dc1), owner to check: notes row scrolls sideways (the page swipe used to take it); no black strips behind the top bar and tab bar; swiping up past the bottom of Inbox goes back to Social; profile ↔ Message no longer piles pages up.
- [ ] (?) Social and chat top-bar pictures match the glass buttons; the reaction page uses the normal top bar (owner to check on phone).
- [ ] (?) Metadata layout: option a or b?
- [ ] (?) Changelog: delete, or just clean up?

## Modules and repos
- [ ] Move built-in sources into 4 modules; users add trackers by link (waiting on your go).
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
- [ ] Lyric meanings from Backroom itself; lock-screen lyrics; karaoke + vocal removal (paid).
- [ ] Stats: Last.fm, stats.fm, scrobbling.
- [ ] Module marketplace; YouTube Music as the default module.
- [ ] Animated launch screen.
- [ ] Cloud backup and restore of the library.
- [ ] Listener-side report and block on shared links.
- [ ] (?) Ideas only: CarPlay, Dynamic Island, Live Activities, Shortcuts; import from Files / iCloud / Share Sheet; duplicate finder; auto-match song details and covers; bulk edit; undo for edits; swappable looks (AI-made, shared).
- [ ] (?) Prices discussed, not final: Free 1 GB; Local Pro ~$2.50/mo; Pro $4.99/mo or $39/yr, 50 GB; Student ~$24/yr; Lifetime $80, 75 GB. 500-song free limit may be outdated.

## Onboarding (owner, Nov 26)
- [ ] First launch video, plays by itself with Skip, silent for now (owner may make audio later). Real look, GTA 5 style Florida. Shots: from the passenger seat of a low black sports car on a highway at sunset; the look locks onto a Backroom interstate sign; the car takes the exit and starts floating; you phase out through the car into the sky; through the clouds into night to the ladder; the back door opens and grows into "Welcome to Backroom". Nothing in the app yet.
- [ ] Owner chose the cover study ladder (not 1:1; told about the copying risk). Owner refines after seeing a video.
- [x] App name: back to Backroom (Dec 8; the owner likes it more than BACKD00R). What's left is under "Backroom rename" above.
- [ ] (?) The video's door shot ("the back door opens") was a play on BACKD00R. Keep the door, or change the shot to fit Backroom?

## Website (owner, Nov 25)
- [ ] (?) Where Download points before release.
- [ ] Replace the "Keep your music close" feature tabs.
- [ ] Swap carousel screens for the owner's recordings (album art in them is real releases).
- [ ] More sections, fuller like the reference.

## App Store (paid Apple account: do last)
- [ ] Sign in with Apple, submit, privacy link.
- [x] Release does not ship the crash capture: amrInstallCrashHandler is empty outside Debug (checked Dec 7). Remove the Debug capture before release if it is no longer wanted.
- [ ] {{EFFECTIVE_DATE}} in the legal files, at release.
- [ ] (?) Mature-content answers for the age rating.
- [ ] Social phone alerts (reactions, friend requests, recap) through Apple push; the bell count is in-app only until then (owner, Nov 30).

## Tooling
- [ ] Cold-read test of each handoff by a fresh Haiku.
- [ ] Spot stuck helpers (no progress for several minutes).
- [ ] Review last week's chats for where helpers, hand-offs and commits went wrong (Haiku helpers).
- [ ] Merge the `side` branch into create-backend.
- [x] Folder tidy-up (Nov 30): the app's files now sit in folders by feature; list in docs/folder-plan.md.
- [x] Two safety checks already failed before the folder move: the Social chat page didn't shrink the music bar on scroll, and the Inbox pop-up and the Social reaction cover were missing the no-tint setting. Fixed in 0c2ff764 (Dec 6); the page-dots test is executable again too.
- [ ] (?) Saved web traffic (Nov 30): deleted from this branch, but old copies are still on the private GitHub (other branches and history), including a Spotify sign-in reply and the web-proxy private key. Owner: change the Spotify password and sign out everywhere, remove the proxy certificate from the phone and Mac, owner keeps history (private repo, no wipe; Nov 30). Sensitive data stays off the backend.

## Cache
- [ ] Shared cache, saves, threads and state: 1 old-style places left
- [ ] Album page: the full page takes 30-150 ms of main-thread work to build (proven Nov 24: a light first frame during the zoom made open "clean"). Find each piece of that work, move it off the main thread or cache it, so even the full page is instant (owner: "thread/cache is fucked up").
- [ ] Artist pages take forever to load: cache them.
- [ ] Review the whole app cache, including the user tapping immediately before data is ready: what is cached, how long, what happens on edge cases (owner: "the cache system is bad").

## Buttons
- [ ] (?) The 6 balloon popovers: turn into bottom sheets, or keep as balloons with white buttons?
- [ ] Create tab: no button style yet (owner to design; likely black background, no album art). Its accent colors stay until then.
