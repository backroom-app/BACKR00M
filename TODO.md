# To do

Next ID: T27

## Rules

- Keep each item to a line or two; progress notes go in commit messages. Ticked items move to `docs/TODO-done.md`; full older notes are in `docs/TODO-history.md`.

- Port literally from the Music binary, never patch or tweak by eye.
- Only `// 0x<addr>` and `// guess` comments in ported code.
- Owner, Dec 18: use Apple's code for everything first (port the binary's logic and data flow whole), then plug Backroom's data in only at the edges where Apple reads its own stores; never replace an Apple path with a Backroom shortcut.
- Owner, Dec 17: no new `// guess` lines; read the real value or call from the 27.0.1 binary (79 guesses left in MusicNP, one helper clearing them to about 40).
- Helpers run on Sonnet; Haiku for bulk lookups; Opus only coordinates.
- Don't merge into claude/build-dec14; the manager does.
- Never stage .claude/* or .mcp.json; never rewrite pushed history.
- Manager, Dec 17: before every push, merge origin/claude/build-dec14 and build for generic/platform=iOS too, not only the simulator (457379799 broke the device build).
- MCUI stays private, never open-sourced.
- Owner, Dec 17: report in plain words (what changed on screen, what is being worked on, what is not started), not addresses and commit lists.
- Build and test against iOS 27.0.1 (24A446), not 27.3; port names must exist in the 27.0.1 shared cache (private-symbols.sh).
- A commit adding a PrivateSymbol name adds it to scripts/tests/private-symbols/exports.txt with a Test-edit trailer.
- Before cherry-picking a helper commit, check `git show --stat <id> -- .claude .mcp.json` is empty (4e37dbe98 deleted .claude/settings.json and the manager had to restore it in 3efe45390); if not, cherry-pick with -n and unstage those paths.
- Helper briefs: stage only named paths (`git add <files>`, never -A, . or commit -a) and check `git diff --cached --name-only` lists nothing under .claude/ or .mcp.json (the sandbox leaves .claude/settings.json unchecked-out in helper worktrees; e528a6fed carried its deletion, fixed before push). Cherry-pick helper commits with -n and check the staged list before committing.

## You

- [ ] T1 Check Now Playing port on phone
  files: Views/MusicNP (Music.app Now Playing port, Debug › Music.app Now Playing)
  check: art not blank
  check: lyrics background draws
  check: lyric lines light up and animate
  check: instrumental dots
  check: queue drag works
  note: "when actually done"
- [ ] T14 Phone checks from Dec 17 list
  check: lyric tap seeks
  check: scrub glides
  check: paused fill rests between letters
  check: glow whole
  check: volume bar hides with lyrics
  check: one small glass ring
  check: Now Playing background is Apple's blurred art
  check: Dock rim look on album art
  check: native Spotify sign-in: one button, Spotify login, then playlists
  check: Spotify takes the exportify.app redirect
  check: Use Strong Password
  check: empty Library
  check: playlist Rename/Delete
  check: chat field
  check: profile menu
  check: Equalizer lock
  check: title slide
  check: one spinner
  check: album dock slide both ways
  check: Search left-edge close swipe smooth
  check: page dots never under the bar when a song starts
  check: tapping a paused album row resumes from the spot
  check: active lyric line lights up fully
  check: Inbox badge count while signed in
  check: school and Top Artists names sharp (else a screen picture)
  check: school page drop after slide (bug 60)
- [ ] T15 Post one comment, try email code
  check: post a comment on any song
  check: signed out, Use Email Code Instead and type the code
- [ ] T16 Owner calls waiting on you
  check: keep or delete Backroom's own Spotify reader
  check: Social re-tap share prompt
  check: keyboard teardown look
  check: Plans tile flash before Unlocked
  check: UnlockSheet Lantern.allows scope
  check: start or drop the two proposed workers (Settings Perf And Artwork, Lyrics And Social Queue)
  check: archive local_1c4ab7ce and local_77090ddd
  check: reword the CLAUDE.md tab-bar rule for zoom pushes
  check: which moment the Search glass fails to grow
  check: Equalizer lock badge or none
  check: Inbox badge counts notifications or grouped rows
- [ ] T17 Now Playing port owner calls
  check: mini bar shuffle and repeat colour (blue or plain)
  check: keep the instrumental-break dot space or not
  check: load Apple's real MusicCoreUI views or keep porting (mostly superseded)
- [ ] T18 Paid Apple account and server steps
  check: paid developer account (TestFlight, push, Pro)
  check: Associated Domains webcredentials plus AASA on joinbackroom.app
  check: redeploy sign-upload, finish-upload, sign-play, lantern, lantern-claim at Pro setup
  check: SubQ key for Jev
  check: sudo xcode-select -s /Applications/Xcode.app
- [ ] T19 Send logs if hangs recur
  check: amr-freezes.log or amr-touch.log with the "settings redraw storm caller:" line after the next Settings storm
  check: sandbox blocks .claude/skills writes in the dock worker's worktree (allow, or keep its separate clone)

## Agent

- [ ] T4 Queue screen guesses
  files: MusicNPNowPlayingQueueViewController.swift, MusicNPNowPlayingQueueCompositionalLayout.swift, MusicNPNowPlayingQueueEmptyState.swift, QueueCell.swift, QueueHeaders.swift, QueueFooter.swift, MusicNPQueueCellBackroom.swift, MusicNPSourcesQueue.swift
  left: Queue screen: only the guessed move-target handling (limitedDisplayIndexPath, clamps to Up Next) remains.
  done: History reads the playback-history playlist like Apple (9b34549a9, MusicNPHistoryRequestController.swift); not ported: history row swipe-delete (0x1002e3aa0/0x1002e3dbc), MPModelPlaylistEntry property set; isDeviceRoute is an AVAudioSession stand-in; empty History not tried
  left: queue opens at Continue Playing, History by pulling down, rows have the left margin. Scrolling moves the titles but not the small art (its superview is the controls view, so updateTopViewsTransform 0x1001b4994 skips it): titles slide into the status bar and the buttons slide under the art; fix by moving the art into the container in queue mode (MusicNPControlsModeAnimation / NPVC). List needs a bottom fade at the scrubber (presentQueue). Auto Play and Transitions buttons are off (configureControls 0x1002def48: no autoplay source, crossfade only in Settings). External-drop destination (0x1002d82bc) not ported.
- [ ] T5 Motion artwork with real data
  files: MusicNPArtworkSmartTransition.swift, MusicNPArtworkSmartTransition.metal, MusicNPMotionArtwork.swift, MusicNPMotionArtworkManager.swift, MusicNPPlayingItemChange.swift, MusicNPLayerPropertyAnimator.swift, Morphing* files
  rule: feed Backroom's real moving covers in (owner wants real data)
  left: Motion artwork: finish play/pause via motionCollection, async snapshot, and the feature-0xd motion-data path; two cherry-picks are local only, not pushed; test moving-cover changes on phone for crashes.
  left: manager now wired (setOpen assigns it, sinks ported 0x1006a0e8c/0x1006a17cc/0x1006a1cc8); never run; the Published write at 0x1006a0e8c and defaultSource.adopt are guesses. Owner phone check: a moving-cover album animates, stops on a still song, resumes, survives queue/lyrics and pause.
  found (old): the cover never moved because MusicNPNowPlayingViewController.motionArtworkManager is never set (Apple's init copies it at 0x10085d6ec, observers 0x1006a0e8c, sinks 0x1006a1714 / 0x1006a21f4); feature 0xd is off on phones, so false is right; the simulator reports no animated artwork keys (MPNowPlayingInfoCenter.supportedAnimatedArtworkKeys), so test on a phone.
- [ ] T6 Menu, favorite and hold-to-scan guesses
  rule: owner, Dec 17: Apple's real ••• menu has Add, Favorite, Share Song, Add to Playlist, Create Station, Go to Album, Go to Artist, View Credits, Share Lyrics, Suggest Less; round 2 (only Create Playlist… and Go to Artist) was wrong
  rule: owner, Dec 17: no Create Station and no Suggest Less in the ••• menu
  files: MusicNPAudioBadge.swift, MusicNPNowPlayingAttributionView.swift, MusicNPNowPlayingRouteSharePlayTogetherControl.swift, MusicNPNowPlayingTransitionsButton.swift, MusicNPPalettePresentation.swift, MusicNPFavoriteButton.swift, MusicNPNowPlayingMenu.swift, MusicNPSourcesControls.swift
  left: Menu, favorite and hold-to-scan: scan rate 8 is still a guess; other behaviours (haptics, route label, favorite checks, nav order) are unverified guesses.
- [ ] T8 Lyrics glow and builder wiring
  files: MusicNPSyncedLyrics*.swift, LineLayer and PartialRunLayer files
  left: SetLyrics helper (b32af8d72, merged on top of 3a732d10d, build pending): relayoutLineViews, tap-to-seek, bottom tap (uses DidRequestControlsShown slot, same 0x100097174), instrumental update ported; 5 guesses left in SetLyrics (alignment slot +0x30, didBegin 0x100eddc74, didRemoveFirst 0x100ee0824, didFinish 0x100ee052c, didClear 0x100edfc8c); long-press share recogniser (shareGestureHandler:) not added in createLineViews
  left: Lyrics glow: check the layout diff for stale line layers, translation label branches, and transliteration/language fields (passed nil); check on device.
  left: sung line lights up and scrolls, bottom fade and line blur work; the lit line sits under the art and title header at the top (presentLyrics 0x1006ad080 places the pane at controls top + 80).
- [ ] T9 Lyrics text container builder
  files: MusicNPLyricsTextKitManager.swift, MusicNPSyncedLyricsTextContainer.swift, MusicNPSyncedLyricsWordBuilder.swift
  left: Lyrics text container: the line-break heuristic is still a stub being ported; translation label and transliteration pass are left.
  held: helper branch worktree-agent-a2b9e04068d4bc793 (297efb6d3, 35a5a97a2, 633ba167c, 4b99a3615) not merged until the owner tries the freeze fix (f230c5e20)
  left: port the directions-match loop 0x100e7d3ac-0x100e8189c and the wide-line branch 0x100e7cb54-0x100e7d380 plus helper 0x100e888a8 as separate small units, then drop `.reset // guess`
  found: transliterationLanguage is written by the line layer update 0x100e9ec38 (0x100ea1c9c etc.), not the text layer; until ported it stays nil
  tried: one helper on the whole loop stopped twice (about 2,300 decompiled lines, too big for one pass)
  done (not merged): wide-line branch + helper 0x100e888a8 as finalAdjustment, 431b2f96a on worktree-agent-abe478fb4222f3033
  tried: splitting the directions-match loop into 3 pieces fails: loop state (bVar8, local_734, dVar75, prev word, +0x150) is set at the tail (0x100e7db98, 0x100e7dfc0); it must be read whole first; decompile in the session scratchpad t2/out/100e7b6b0.c
- [ ] T10 Lyrics translation and selection leftovers
  files: MusicNPSyncedLyrics*.swift, MusicNPLyricsTextKitManager.swift, MusicNPSyncedLyricsTextContainer.swift, MusicNPSyncedLyricsWordBuilder.swift
  left: Lyrics translation: translation helper is unmerged, translatedText is still nil everywhere, and the defaultColor layout is unverified.
- [ ] T12 Rebuild vphone music machine
  note: owner OK ("we can"); after the port, one creation at a time, check free disk first; old machine kernel-panics at boot (SEP sks)
- [ ] T20 Check MediaCoreUI still links
  files: none yet (read only: project.yml, Stubs/)
  left: device build passes; MediaCoreUI is not linked at all (found at run time through PrivateType by NativeBackdrop), so check on the phone that the Now Playing backdrop still draws.
- [ ] T21 Mini bar content is empty
  note: manager chat, Dec 17: mini bar Ghidra port still in progress
  left: dots and launch glow fixed (2dcbd9bc4); compact (tab bar collapsed) checked on sim Dec 18: no overlap, open/close fine; forward button hidden in compact not yet checked against 0x10005e764
  found: -AMR-openplayer opens with no art when a Playback Session is restored (Backroom/Debug/LaunchHooks.swift ~204-231, not the port)
  left: code-only helper on MusicNPBottomPlayerMenu + MusicNPBottomPlayerLifecycle guesses (14)
- [ ] T25 Halo after Now Playing closes
  files: MusicNPSession.swift, MusicNPMount.swift, MusicNP transition files
  left: tile blur after close fixed (DockGlassView re-applies the no-blur override when UIKit rebuilds the glass filter, KVO on filters; checked on iPhone 18 Pro Max sim). Heading halo already shows on a fresh launch, so it is a separate item, not from closing
- [ ] T23 Check and X buttons in pane
  files: ~/claude-mods/todo-flow-marketplace/plugins/todo-flow (outside the repo)
  rule: owner items are one check: line per sub-point so each can be ticked alone
  left: Click-test the check and X buttons in the todo-flow pane; they are built and validate but were never tested.
- [ ] T11 Merge, build, check and push helpers
  files: none of the above, only cherry-picks
  left: Cherry-pick the pending helper commits, build, run the five checks, push, then tell the owner.
  rule: manager, Dec 18: Mac overloaded. Only two sims booted (iPhone 18 Pro Max, iPhone 13, both iOS 27.0; never 27.3, never create Helper sims); at most two sim helpers at once (one per phone); other helpers code-only (no xcodebuild, no xcodegen); one xcodebuild at a time, run by the coordinator
  rule: owner, Dec 18: use Apple's code for everything first, Backroom data only at the edges
  rule: new MusicNP files need `xcodegen` before the device build
  left: guesses 55 (Dec 18). Running: halo (T25, iPhone 18 Pro Max), queue art tuck-away + move target (T4, iPhone 13), bottom player menu/lifecycle (code-only), controls/sources/artwork (code-only helper found none confirmable: its 17 guesses are Backroom stand-ins for Music types, e.g. MPModelSong, ArtworkLoader, isPlaying for state==2; ModeChange 35/41 need the MotionView type from MusicNPMotionArtwork)

One list for every chat. When a commit finishes or finds something here, update this file in that commit.
Built Nov 24 2026 from the Nov 23-24 chats. "(?)" means the owner hasn't confirmed or answered.

- [ ] (?) Build label says "unknown" in the app (Nov 30, build e9992ded): fixed in code (75a30976). Builds now write the commit and time after the app's info file is made, and `sign-install.sh` refuses an install without them. Owner to check the label after the next install.

## Owner to do (Dec 15; only the owner can do these)
- [ ] Send the phone logs: the touch log (Inbox/Social swipe lag, screen pictures, lyric-line tap, Search swipe lag) and `amr-freezes.log` from Files (Settings > Debug hang).
- [ ] Apple developer account: needed before send-push can be deployed (APNS_KEY, APNS_KEY_ID, APNS_TEAM_ID, SEND_PUSH_SECRET, optional APNS_TOPIC as Supabase function secrets, never in the repo) and before TestFlight.
- [ ] Install the next IPA on the phone and do the phone checks in docs/maintainability-map/mac-owed.md.
- [ ] Search: say when the Search glass fails to grow after going back to a finished search.
- [ ] Jev: get a SubQ key and store it as a server secret (never in the repo).
- [ ] Owner: connect roads.joinbackroom.app to R2 bucket backroom-roads, add the Cloudflare token and account id to GitHub, then run the Road packs workflow once.

- [ ] Owner: paste the private key from ~/Desktop/lantern-signing-key.txt into the Supabase secret LANTERN_SIGNING_KEY, delete the file, then redeploy the signing functions.
- [ ] Agent wheel icons (Dec 16): on the Mac, export the official dark macOS app icons for Claude, Codex, Antigravity, OpenCode, Pi, Devin and Cursor into Assets.xcassets as AgentIcon-<Name>. Pi and Devin need a source.
- [ ] Get the build-dec14 build past its Stubs/ compile failure under Xcode 27, then run the app on the phone.

## Next round: comments (owner approved Dec 15)
- [ ] (?) Migrations 20261215180000 (song_recordings, comment_song) and 20261215180100 (grouped comment notices) were tested on a local Postgres only. Apply after 20261215140000, only with the owner's OK; until then the app falls back to the Debug samples (versions V1-V3, sample notices).

## Next round after the Dec 15 fix build: split big files (owner, Dec 15)
- [ ] Split the eight listed Swift files over 1,000 lines (not Views/MCUI) into per-feature files as pure moves, one file per commit, after the fix branches merge.

## Friday Dec 18: connect agents to the real backend (owner, Dec 15)
- [ ] Jev (comment moderation and reward checks) runs on SubQ (owner, Dec 15). No SubQ key yet; when there is one, store it as a server secret (never in the repo) and wire the moderation_events queue to it. Ads: concept only, not decided. Shazam-style audio matching is for duplicate detection.
- [ ] Give cloud agents access to the live Supabase and Cloudflare accounts, then apply pending migrations in order with the owner's OK and check live state.

## Bug sweep (Dec 6, branch claude/weekly-usage-cleanup-5jsojs; docs/HANDOFF-2026-12-06-bug-sweep.md)
- [ ] Fix every iOS compile error the IPA job on GitHub Actions reports for this branch; nothing here was built for iOS before.
- [ ] Build with GitHub Actions first: nothing on this branch was built for iOS (Linux session: Swift parse, SwiftLint and the Linux gate steps only). Fix any compile error the IPA job lists.
- [ ] (?) Owner to check on phone: Stats totals after Clear History, album menu, Pause and headphone Play, Silence Trim, Pin Album, feedback mail address.
- [ ] (?) Apply the five Dec 6 Supabase migrations (20261206220100 to 20261206220500) to the live backend only with the owner's OK; tested locally only.
- [ ] (?) Terms of service: the legal pages now list Paid plans and the support address; bump the terms version at release (owner).

## Security audit (Dec 7, same branch; docs/HANDOFF-2026-12-07-security-audit.md)
- [ ] Compile for iOS with the IPA job on GitHub Actions (same as the bug sweep: nothing was built for iOS). About 60 fix commits touch sign-in, Social, Keychain, modules, import, search, artwork and downloads.
- [ ] The Linux-only checks and unit tests have never run on iOS; only the IPA build on GitHub Actions is verified.
- [ ] Compile on the Mac first (same as the bug sweep: nothing was built for iOS). About 60 fix commits touch sign-in, Social, Keychain, modules, import, search, artwork and downloads.
- [ ] Build with GitHub Actions first (same as the bug sweep: nothing was built for iOS). About 60 fix commits touch sign-in, Social, Keychain, modules, import, search, artwork and downloads.
- [ ] (?) Apply 14 Supabase migrations (20261207120000 to 20261207121300) after the Dec 6 ones, and deploy the seven Edge Functions and weekly-recap Worker; tested locally only, owner OK needed.
- [ ] (?) Apply migration 20261207121400, then deploy the new sign-upload and finish-upload functions, with the owner's OK; tested locally only.
- [ ] (?) Raise the Supabase email code length above 6 only after this build is on phones; then check that a typed 6-digit code waits for Verify.
- [ ] (?) Stripe dashboard: add checkout.session.async_payment_succeeded to the webhook's events.
- [ ] (?) Supabase settings to confirm: custom SMTP, spend cap or usage alerts, Confirm email on, redirect allowlist, social_private kept out of exposed schemas, PKCE for email links.
- [ ] (?) Supabase MCP in .mcp.json can write and deploy on the live project while agents read rows any user writes: make it read-only except when applying migrations?
- [ ] (?) Share links: sign-play gives a one-hour play address and never checks allow_download. Shorter address for no-download links?
- [ ] (?) School charts: one person's plays can put any song at the top. Per-person cap or a minimum number of listeners?
- [ ] (?) Ask before a module with the same id from another address replaces an installed one (it now starts with empty settings and storage). Also pick limits for a module's storage, fetch size and script load time (none today).
- [ ] (?) Debug builds sign test accounts in with a fixed password on the live project; the Haiku relay sends helper requests to a third-party model; no deno.lock pins the Edge Functions' packages.
- [ ] (?) Owner to check artwork limits on phone: lock-screen lyrics covers, animated covers, Library/Search/Now Playing art, artist logos, big album saves, imports, first-launch motion checks, YouTube-gated downloads.
- [ ] (?) Owner to check Dec 7 round 4 artwork on phone: sharp covers at decoded sizes, Choose Photo and Paste Image, YouTube-gated downloads, big album adds during a rescan.
- [ ] (?) Owner to check on phone: email-link sign-in, sign out, Find Friends, Social switches, ghost mode, module install and settings, ZIP and folder import, Silence Trim, lyric video, artist logos, downloads.
- [ ] (?) Owner to check moving covers on phone: lock screen, Now Playing, album pages, Wi-Fi and Low Data Mode limits, uninstall behaviour; slow links get cut off by the 3-minute total limit.
- [ ] (?) Owner to check on phone: Blue and Green self-titled albums each show their own moving cover, quick album skipping, Paste Image of SVG, module uninstall, Lockscreen lyrics with moving covers.
- [ ] Owner to check on the next build: disc 2 keeps the moving cover, module removal keeps other covers. Still open: the Blue/Green check covers catalog songs only; Now Playing tall and album pages pick covers by title and artist.

## Pro and privacy (Dec 7, same branch; "Pro" and "Privacy on the phone" in docs/HANDOFF-2026-12-07-security-audit.md)
- [ ] (?) Pro setup once the paid Apple account exists: run lantern-key.sh, deploy lantern and lantern-claim, create the three products, point App Store notifications at apple-notifications, then check with a test notice.
- [ ] (?) Apply Pro migrations 20261207121500 to 20261207122600 in order after 20261207121400, with the owner's OK; deploy functions with the Supabase CLI and redeploy lantern and lantern-claim.
- [ ] (?) Refunds reach the server only through Apple's notifications or the app's own claim. A daily job asking Apple's refund history (needs an In-App Purchase key) would catch missed ones: build it?
- [ ] (?) Decide: when a purchase made during a pro grant is refunded, keep the grant row or end the grant too?
- [ ] (?) Accounts that never paid keep playing every track they uploaded, also past 1 GB from the 10 GB days (Nov 9-24). Keep, or cap them after a 30-day notice?
- [ ] Grant changes: only through the set_grant and end_grant SQL helpers in the SQL editor; never edit or delete the row by hand.
- [ ] Later (owner, Dec 7): which offline features Pro unlocks (only `Lantern.allows(.extras)` exists). (?) The paywall design and the App Store privacy answers (purchases: yes).
- [ ] (?) Decide whether the server ties unclaimed App Store purchases (codes, Family Sharing, promoted) to the first account that claims them; the app must also handle PurchaseIntent.
- [ ] (?) Not checked on a phone yet: that the app can read the boot id, and that sleep and network-time changes leave the boot time alone; decide a cold-launch cap if the id cannot be read.
- [ ] (?) Deploy the server nonce change for lantern and lantern-claim together with the app, since the extras need the nonce after any restart or clock change; neither is live yet.
- [ ] Compile the Lantern changes on the Mac, then check on phone: offline extras, restart and clock-change behaviour, and the Debug boot check log over 3 days per network mode.
- [ ] (?) The Lantern guard cannot see every way an allowed answer is kept; paywall work should store each answer in a new local and ask again where it is used.
- [ ] (?) Review what reinstall, sign-out and Restore do to offline extras (marked as an open question).
- [ ] (?) Before the paywall ships: give real testers a grant, add a Restore button, and set APPLE_ACCEPT_SANDBOX=0 when TestFlight testing ends.
- [ ] Still open: each Lantern.allows reads the Keychain three times; whether iOS keeps the boot id across restarts needs Debug boot lines from the phone.
- [ ] (?) Upload caps: 600 new tracks an hour, 2,000 in total free, 50,000 paid. Tune?
- [ ] The app keeps the school on the phone only; send it with `set_school` when school charts go live (the server ignores direct school edits now).
- [ ] (?) Owner to check after the Pro server fixes deploy: paid pass, sixth-phone limit, refund month, never-paid uploads, TestFlight pass expiry, clock-set-ahead recovery.
- [ ] (?) Owner to check on phone: module settings and storage after the first launch (moved into Application Support/Sealed), Last.fm still signed in, Create sign-in and uploads, a long-titled song imports fine.

## Plans sheet (Dec 16, branch claude/r6-pro)
- [ ] (?) Check the plans sheet appears after sign-up and works; it was written on Linux and never compiled for iOS.
- Check if done: plans sheet deviations from the mockup are recorded (no Pro wording, system font, Student and Guest Passes left out).
- Owner to decide: should a plan the App Store holds unlock the phone by itself, without the server, giving up the restart and clock checks?
- [ ] Owner setup before the plans sheet works: App Store Connect subscription group and products, then Pro migrations, lantern-key script, function deploys, notification URL and secrets.

## Speed (Dec 7, same branch; "Speed" in docs/HANDOFF-2026-12-07-security-audit.md)
- [ ] Compile the speed work for iOS on the IPA job, and run LocalArtistSectionsTests on a unit-test job on Actions; neither has been done.
- [ ] (?) Owner to say whether launch, album and artist pages feel faster on the optimized IPA build.
- [ ] Build with GitHub Actions first: about 70 speed commits in library loading, scans, playback, launch, Search, artist pages and album screens were checked on Linux only. `LocalArtistSectionsTests` was changed for the new artist index and has not run (no Actions test job yet).
- [ ] (?) Owner to check on phone the library: fill-in without freezing, downloaded-song rows, Favorites copy, Reload Library, tag edits, Undo on the launch prompt.
- [ ] (?) Owner to check on phone launch: Files songs appear on return, Control Center pull does not rescan, album notes and Apple covers still show, downloaded songs still marked.
- [ ] (?) Owner to check on phone playback: streamed song start and pause, Up Next with long queue, lyrics follow and stay still when paused, waveform scrubber, sleep timer, module streams.
- [ ] (?) Low Data Mode now always stops song preloads, whatever "Only preload on Wi-Fi" says (owner, Dec 7). Owner to check on phone: with Low Data Mode on, the next song does not start loading early. Still your call: preloading the songs behind the current one, and Wi-Fi only by default.
- [ ] (?) Owner to check on phone Search and artists: repeated-query cache, module sections, Lyrics tag scope, album open speed, artist Top Songs, Apple bio, artist photos, module reads.
- [ ] (?) Owner to check on phone screens: regular and deluxe album swipe, tile stutter, Disc 2 scroll, play marks, artist pages, album sort order, Now Playing backdrop, Duplicate Finder.
- [ ] (?) Owner to check on phone (history): Play History now loads in the background. Stats right after launch shows real numbers, Most Listened is right on first open, and a song finished right after launch is counted.
- [ ] (?) Owner to check on phone (follow-ups): Now Playing's history shows past plays right after launch; the Queue tab's missing songs, Deleted Songs and Album Artwork counts update after a scan that only changes covers or the Archive folder.
- [ ] Play History's smaller file (each song stored once, 3-5 times smaller, kept on branch `speed-history-format`, commit 83d0cc81) is held back: a build from a branch without it would show an empty history and set the file aside. Merge it once no older branch will be installed.
- [ ] (?) Album facts moved out of settings.json: a build from a branch without that change would find no facts and could delete their covers at its next scan (they come back from the web). Avoid installing older branches, or say so and the old settings copy can be kept for a while.
- [ ] (?) Apply three Supabase migrations (20261207130000 to 20261207130200) after the Dec 7 ones with the owner's OK; first check pg_trgm is not in another schema on the live project.
- [ ] (?) Deploy the changed Edge Functions (sign-play, delete-account, sign-upload, finish-upload) only with the owner's OK; sign-upload only after its migrations are live; then owner phone checks.
- [ ] (?) Migration 20261208100000 (my_storage: a signed-in user reads only their own used bytes and limit, for the Settings account card) was tested on a local database only. Apply after 20261207130200, only with the owner's OK; until then the card shows no storage line.
- [ ] (?) Apply migration 20261208110000 (profile photos) and deploy delete-account after 20261208100000, only with the owner's OK; the app skips photos until then.
- [ ] Profile photos (OwnAvatar, AvatarImage, the Settings card, Create's Account menu Choose Photo / Remove Photo, Social pictures) were written on Linux; they compile through the branch's GitHub Actions build (see UI library).
- [ ] (?) Owner to check profile photos on phone (needs the migration live): choose, remove, blocked-user hiding, photo removed on account delete.
- [ ] Apply migrations 20261208100000 and 20261208110000 live once the Supabase connector is signed in; owner OK'd these two, and has not confirmed the earlier Dec 6-7 ones.
- [ ] Social: once 20261207130200 is live, switch the notes row to rpc/friends_listening (one call instead of two) and Find Friends to rpc/find_people. find_people needs 3 letters (owner OK, Dec 7): someone whose display name is 1-2 letters is found only by their handle.

## Personality (Dec 8, branch claude/backroom-personality-ich3us; docs/BACKROOM-PERSONALITY-PLAN.md)
- [ ] (?) Owner to check on phone the personality build: hand-drawn icons, One icon style, and top bars on Stats, Library, Social and Settings.
- At the end of every turn, send the manager session a 2-4 line update ending with NEXT (me) and NEED (user).

## UI library (Dec 7-8, branch claude/ui-library-design-variants-lhs27u; docs/ui-library/README.md)
- [ ] Build on GitHub Actions (the Mac was wiped, Dec 8): `.github/workflows/ipa.yml` builds this branch on every push and keeps the IPA for 14 days. Fix any compile error it reports, then install the IPA.
- [ ] Compile for iOS with the IPA job on GitHub Actions: the UI library changes were written by helpers on Linux (no Swift compiler). Fix every compile error it lists.
- [ ] Build with GitHub Actions first: the UI library changes were written by helpers on Linux (no Swift compiler). Fix any compile error the IPA job lists.
- [ ] (?) Owner to check on phone the UI library: Your Genres cards, artist page tabs, empty Library buttons, pins, album top bar, Stats chart button, playlist rows, Settings account card.
- [ ] (?) Stats graph now replaces only the totals (Overview keeps Recently Played; ranked pages keep the layout/period row and their list) and the hold card has covers (round artist photos) and measures its own height; written on Linux, not compiled; owner to check on phone.
- [ ] Album page buttons fly from the wheel into the pill and "+" docks too (built Dec 8, written on Linux, flight unseen; owner to check, including a reversal mid-flight).

## Backroom rename (Dec 8, branch claude/backroom-rename-access-22gzul; docs/HANDOFF-2026-12-08-backroom-rename.md)
Done: BACKD00R is Backroom again (home-screen name BACKROOM, README, legal pages, website, onboarding title, the `Backroom*` Now Playing types), and the AppleMusicReplica project is now Backroom (`Backroom/` folder, `Backroom.xcodeproj`, `Backroom` / `BackroomTests` targets and scheme). Code comments no longer say Apple. Written on Linux, so nothing was built.
- [ ] After merging any older chat branch, run python3 scripts/rename-to-backroom.py and commit the result.
- [ ] Fix Backroom build 3, which GitHub refused for billing or spending limit, then re-run the failed job; compile errors from builds 1-2 are already fixed.
- [ ] OTA link: `ota/manifest.plist` still points at `AppleMusicReplica-search.ipa` on the Mac's server, which went with the Mac. Point it at wherever the Actions IPA is hosted, or drop OTA.
- [ ] (?) The GitHub repo is `backroom-app/BACKR00M` (zeros). Rename it in GitHub settings if it should read Backroom. This chat can push to it but not rename it.
- [ ] (?) Debug and test bundle ids still say musicreplica (`com.thirdparty.musicreplica`, `.tests`, `.menulabtests`). Changing them needs new App IDs on the owner's team, and the phone gets a new, empty app. Release is already `backroom.backroom.backroom`.
- [ ] App Store Connect: check the name Backroom is free and reserve it when the app record is made (with the App Store items below).
- Kept on purpose: the dated handoffs, the Dec 7 security audit and the social stills archive still say BACKD00R, as records of that time; `AMR` settings keys, env vars and log names keep their prefix, because renaming the keys would reset saved settings.

## Profile links, song links and QR codes (Dec 8, branch claude/social-profile-links-qr-abhw74; on main since Dec 8)
- Standing rule (owner via the manager chat, Dec 8): at the end of every turn, this branch's chat sends a 2-4 line update to the manager session session_017c3W6tBcPbPrnZug41sr8X with send_message, ending in "NEXT (me): ..." and "NEED (user): ..." lines, even when nothing changed.
- [ ] Check if done: profile and song link formats are on main since Dec 8; profile links use the 22-letter account code, song links only for Apple catalog songs.
- [ ] (?) Confirm the profile web page is hosted on Cloudflare Pages; any other host needs its own rewrite rule for profile links.
- [ ] (?) Test the song link page and its Discord and Messages previews on real hosting; so far only a stand-in for Cloudflare's runtime was used.
- [ ] Later, with the paid Apple account: universal links (Associated Domains plus `apple-app-site-association` on the site), so joinbackroom.app links open the app directly; the app already reads them (`BackroomLink.profileID`, `BackroomLink.songID`).
- [ ] (?) Owner to check on phone the profile QR sheet, its link bar, Share, and that a backroom://u link opens the profile; needs a new build.
- [ ] (?) Owner to check on phone the song Share sheet, sending to friends, QR card and keyboard placement; needs a Debug build.
- [ ] (?) Owner to check on phone: opening `backroom://s/<number>` (from the song page's Open in Backroom, or Notes) plays that song; a number Apple doesn't have says "Couldn't find this song". It plays without opening Now Playing.
- [ ] (?) The song code card is white like the profile card; the draft had it in the album's color (there is no shared album-color picker yet).
- [ ] Not built yet: song links for uploads and bringing two iPhones together to share what's open (AirDrop; reported to work only from full-screen pages; needs two iPhones to test).
- [ ] (?) Owner to check real chats and song sends; migration 20261215210200 needs the owner's OK before it is applied. Live arrivals, push and unread counts not built.
- [ ] Link preview of the page when holding the profile link: needs the site hosted first (now the menu lifts the link bar itself).

## Clean songs (Dec 8, branch claude/backroom-everyone-rated-songs-1txh49; docs/CLEAN-SONGS-SPEC.md, docs/HANDOFF-2026-12-08-clean-songs.md)
- [ ] Rule (owner, Dec 8): at the end of every turn, send a 2-4 line update to the manager session (session_017c3W6tBcPbPrnZug41sr8X) with send_message, ending in `NEXT (me): ...` and `NEED (user): ...` (the one exact thing, with a recommended answer, or "nothing"). No exceptions.
- [ ] **Do next:** apply migration 20261208120000 (clean_maps) to the live backend: owner OK given Dec 8. Blocked only because the Supabase connector was not signed in; at the start of the next session with it signed in, apply it (it stands alone) and check `find_clean_maps` answers.
- [ ] Compile the clean-songs code for iOS on GitHub Actions; the Core ML, Accelerate, Speech and SwiftUI parts were only parse-checked; add a test job.
- [ ] (?) Owner to check on phone cleaning a saved explicit song, the [C] badge, Play Explicit and Clean versions; also whether speech permission appears and how long a 3-minute song takes.
- [ ] Tune `CleanPrintCompare` limits on real songs: the same file must match, a remaster or radio edit must not.
- [ ] Before clean songs leave Debug, Pro's server side must be live, or nobody can clean.
- [ ] (?) Vocal split is now Demucs (owner, Dec 8): 53 MB with 8-bit weights, checked into git. Owner to check on phone how long a 3-minute song takes (it was about 16 times slower than the old model on a computer) and whether the phone gets hot; if too slow, clean in pieces ahead of playback.
- [ ] (?) Owner to check on phone one clean across copies, the [C] badge in Search and artist pages, auto-clean of the next explicit song, background cleaning and Duplicate Finder archiving.
- [ ] Not built yet: cleaning in pieces ahead of where the song is playing, if a whole song turns out slow on the phone.

## History and versioning (Dec 10, branch claude/back-room-history-versioning-2phpu7; docs/HISTORY.md)
- [ ] Library history is now split by month (59d216b9): the first launch moves `Library.json` into month files and deletes it. Don't install a build from before that commit afterwards: it would start Library Changes empty, and what it records is not merged back.
- [ ] (?) Owner to check on phone Stats History and Library Changes, Resume, playlist delete Undo, moved-song undo and playlist History with Restore.
- [ ] Not built: moving more than one song at once (Move to Playlist takes several songs, but the playlist page has no way to pick several).

## Bug list (Dec 11, same branch; docs/BUGS-2026-12-11.md, check page https://claude.ai/artifact/LVVJyUzYg768kFw7dpoj9Y)
- [ ] (?) 81 owner reports fixed by six helpers (Home, Sheets, Now Playing, Social, History, Pages), each with a check in gate.sh or a No-test reason. Written on Linux; the IPA job compiles them. Owner to tick each item on the check page.
- [ ] Partly done: 60 (school page drop after the slide, cause not proven), 62 (only the spacing; song list styles left for the design pass), 71 (favorite four use Library's tile corner).
- [ ] (?) Owner to read the privacy policy's location paragraph for Name Sessions by Place; the bundled 4 MB town list is in the app.
- [ ] (?) Owner to confirm the session places privacy wording and the December 12, 2026 date on the website privacy page.
- [ ] Debug builds only, not for the policy: the session page's title (with the town) is written into the screen-picture index (amr-screens/index.txt) and the freeze log, which Settings › Debug can share.
- [ ] Module scripts run on the main thread (`@MainActor ModuleEngine`): a slow module freezes the app. The Debug freeze log (Settings › Debug) shows it if so.

## Bug list round 2 (Dec 11, same branch; docs/BUGS-2026-12-11-round2.md)
- [ ] 70 owner reports after build 4401a180, fixed by ten helpers (Pictures, Icons, Sheets, Home, Playback, Now Playing, Artist, Album, History, Social); 32 (Spotify import) is an idea only, not built.
- [ ] (?) Owner to check on phone Settings opens full screen from the gear without freezing, edge swipe goes back, Import Audio opens Files and the other Settings pages still open.
- [ ] (?) Owner to check on phone the Import Library buttons, each service page, a Spotify link, Music app import, a CSV, and a several-hundred-song import finishing without Continue; service sign-in not built.
- [ ] (?) Owner to time a 200-song import on the next build; the speed estimate comes from the code and was not measured.
- [ ] (?) Owner to try Import from Spotify on the next build; why the old Spotify page never came back is not proven.
- [ ] (?) Owner to try Import from Spotify on the phone; Spotify taking the exportify.app redirect is not yet checked live.
- [ ] (?) Owner to try Import from Spotify on the next build and report what the screen said; whether Spotify's web-player token still works is unknown.
- [ ] (?) Crash opening a Kanye Essentials album (50): owner to send amr-crash.txt (Files › On My iPhone › Backroom).
- [ ] (?) Defaults used until the owner says otherwise: dangerous buttons keep the warning triangle (13); disc selection is the album edit's disc picker (14); the not-counted History mark stays, smaller and gray, only on plays under 10 s (16); Library Artists 6 across (30).
- [ ] Release: tracker data as a song source and for artist photos needs a license check (39); Wikimedia Commons photos only with free licenses and a credit (31).
- [ ] (?) Reactions: the two word reactions became 🚫 (was NO) and 🤯 (was 🧠⚡); owner may pick others (4).
- [ ] (?) History: the List / Calendar / Graph switch and the calendar were dropped (the graph is behind Stats' chart button); say if the calendar should come back (19).
- [ ] (?) The not-counted mark showing on every song (16) had no cause in the History rows (only the session page used its own 30 s rule, now fixed); if it still shows on every play, the phone's history file is needed.
- [ ] (?) Kanye's artist banner still shows Apple's art as is (a black banner is not replaced by the Commons photo; only artist pictures are) (31).

## Owner bugs (Dec 12, branch claude/quirky-brahmagupta-qxvkcv; review work left: docs/HANDOFF-2026-12-12-review-n-list.md)
- Check if done: the owner's look answers (waveform always, Library 3 across, sheets half then expand) are recorded and settled; no open task.
- [ ] (?) Reset to File Tags in the album Edit panel looks pink (owner, Dec 12), though it is already `DestructiveButton` / `.solidRed`: cause not found, owner asked for a screenshot.
- [ ] (?) Low Power Mode is still not smooth; owner to turn Keep Screen Pictures off, name the screen, and share hitch numbers from the Debug log, or say it is smooth.
- [ ] (?) Social and Inbox swipe lag is open; owner to swipe a few times and share the touch log hitch numbers, or say it is smooth.
- [ ] (?) Lag opening an album from an artist page in search is open; needs album open hitch numbers from the touch log, or the owner saying it is smooth.
- [ ] (?) Search close swipe lag not measured on the phone; a 185 ms hitch as the keyboard hides is still open; owner to say if it feels smooth.
- [ ] (?) Pixelated names and play counts in Top Artists and school lists are open; needs a screen picture from the phone, or the owner saying they are sharp.
- [ ] (?) Songs cut off at 1 minute (owner, Dec 12): may be the wrong streaming module on top (fixed by `ModuleRank`); if it still happens, the phone's amr-touch.log is needed.
- [ ] (?) Owner to check on phone the reply sheet emoji grid, Now Playing comments and bars, artist menu from lyrics and queue, white menus, round icons, recap colors, favorite start and play-button wobble.
- [ ] (?) Owner to check the new glass loading ring on phone: centered on the art when a song is not on the phone, and smooth in Low Power Mode.
- [ ] (?) Owner to check on phone that floating dots and buttons keep the music bar's width and never overlap it while scrolling, opening Now Playing and starting songs.
- [ ] Glass swell clipping is open; needs the row unclip log line from the phone to fix the right view and remove the workaround.
- [ ] (?) Owner to check on phone that a note's reply and an Inbox reaction open the same sheet, with the message bar at the usual margins.
- [ ] (?) Picture edges (owner, Dec 14: "Remove glass edge effect everywhere"): `PictureEdge` is gone, no picture draws a glass edge (branch claude/bugs-chrome). Owner to check on phone that covers, artist photos and profile pictures show no glass rim.
- [ ] (?) Owner to check on phone the Dec 12 batch: fresh-install modules, Import Library sheet, album Edit panel, music bar buttons, Settings items, recap, sheet heights, profile photo and artist menu.
- [ ] (?) Owner to check on phone: a song tapped offline says "You're offline.", and a backroom://s/ link to a number Apple lacks says "Couldn't find this song."
- [ ] (?) Owner to check the Upload Tracks message on phone, naming the first failed song and its reason; say if the old wording should return.
- [ ] (?) Owner to decide whether failures with no words count and show as "Couldn't upload" (recommended); not changed yet.
- [ ] (?) Holding a music video on an artist page now shows Share… next to Play Video, and Share opens Backroom's own share sheet (Dec 12, review2-8). No message of the owner's asked for Share there; it stays until the owner says to take it out.
- [ ] (?) Music videos downloaded by builds before Dec 12 are only Apple's 30-second previews, and they stay as finished downloads (a copy already on the phone counts as downloaded before the preview refusal is checked; review2-9). Remove them, or keep them?
- [ ] (?) Album song rows got a favorite star on Dec 12 (a771ff67, from the owner's "favorite icon same size as the download icon in song list"); before that no album song row had a star. Owner asked which song list was meant; the star stays until the answer.

## Music bar slide on tap (Dec 16, branch claude/r6-bar-jump)
- [ ] (?) Owner to check on phone that the music bar slides for same-queue song taps (forward or back), not for other lists, also with shuffle.

## Rings and album dock (Dec 16, branch claude/rings-toolbar-slide-efbc48)
- [ ] (?) Owner to check on phone that one small glass ring shows in Debug Loading ring and on a loading song; the big outer ring should be gone.
- [ ] (?) Owner to check on phone that Shuffle and Download slide into the top bar and back on each album dock, after several scrolls.

## Download spinner (Dec 16, branch claude/r6-download-spinner)
- [ ] (?) Owner to check on phone that one ring shows, on the tapped row, when a song downloads from an album, Search or Library.
- [ ] (?) Owner to check on the next build that only one loading ring shows on the Trackers catalog; if two show, send the touch log claim lines.

## Downloads (Dec 16, branch claude/r6-downloads)
- [ ] (?) Owner to check on phone that the Queue tab Now shows Downloading and Recent shows Downloaded while an album downloads.
- [ ] (?) Owner to share the download timing lines from the Debug log after a big import; batch speed was only simulated, not measured on a phone.

## Deluxe as one album (Dec 16, branch claude/r6-deluxe)
- [ ] (?) Owner to check on phone that an album whose deluxe only adds songs opens as one page with a Deluxe header, from Search and from Library.

## Whole note loading ring (Dec 16, branch claude/r6-spinner-morph)
- [ ] (?) Owner to look at the morphing whole-note loading ring and say whether it replaces the ring; Debug only for now.

## Equalizer (Dec 16, branch claude/r6-eq; owner: an extremely customizable EQ for audiophiles)
- [ ] (?) Owner to check the Equalizer on phone: bass boost on local, downloaded and YouTube songs, dot dragging, AutoEQ, per-output presets; AirPlay and CPU use still unknown.
- [ ] Not built: loudness compensation (needs the real volume, known only when the volume slider is found), music videos and Apple's 30 s previews stay flat, no per-band solo.

## Empty Library, playlist menu, playing bars (Dec 16, branch claude/r6-empty-library-2)
- [ ] (?) Owner to check on phone that an empty Library shows only the import buttons and switches when songs or playlists are added or removed.
- [ ] (?) Holding a playlist in Library offers Rename (alert with the current name) and Delete Playlist (red, with the shared Undo toast); the playlist page's ••• Delete Playlist is now red text with a red trash (`PlaylistActions`, `DestructiveMenuLabel`; `playlist-menu-delete.test.sh`). Undo brings the playlist back but not its pin. Owner to check on phone.
- [ ] (?) Owner to say whether the playing bars that follow low, mid and high bands read right on the phone.

## Chrome (Dec 14, branch claude/bugs-chrome; phone checks in docs/maintainability-map/mac-owed.md)
- [ ] Commit bd0b346 (Trackers on Library's grid) changed one setup line of scripts/tests/tile-grid-one-path.test.sh with no `Test-edit:` trailer, so tdd-check fails on it; no force push (manager, Dec 14): fix it when the branches are merged.
- [ ] (?) Not done: the floating arrow (owner to say which screen) and the universal button's clipped press swell (needs the phone's "row unclip" log line).

## Chrome fix round (Dec 15, branch claude/fix-chrome)
- [ ] (?) Owner to check on phone the Chrome fix round: top bar titles, Trackers search pinned, Create layout and Edit Drop sheet, zoom transitions and plain icons.
- [ ] Waiting on other writers: Queue uses `.fadingTitleBar("Queue")` since 39f454ab1 (#30); the drop's Upload circle and docked Upload still use the share glyph `square.and.arrow.up` (AlbumDetailView; library).
- [ ] (?) #28 "Liquid glass restored": which screen lost its glass is not known; owner to name it.

## Floating buttons clear of the music bar (Dec 16, branch claude/floating-clear-bar)
- [ ] (?) Owner to check on phone that floating dots stay clear of the music bar when a song starts; a 0.7 s freeze after Play is not explained yet.

## Music bar on pushed pages (Dec 16, branch claude/floating-one-lane)
- [ ] (?) Owner to check pushed pages on phone; also reword the CLAUDE.md rule saying every push hides the tab bar, since album pushes keep it on purpose.

- [ ] (?) Owner to check on phone that Add to Playlist, Share, the file picker and Search hide the music bar, tab bar and dots, and bring them back on close.

- [ ] (?) Owner to check on phone that page dots sit at screen center on Stats and Library or Social, with a song playing and with nothing playing.

- [ ] (?) Owner to check on phone that dots fade in place and return to the same place on New Playlist, Add to Playlist, and Now Playing open and close.

- [ ] (?) Owner to check on phone that the Inbox Your Week Share button sits one gap above the music bar.

## Trackers catalog (owner, Dec 16, IPA 2d1ccb5ad)
- [ ] (?) Owner to check on phone that the Trackers catalog shows one ring and a failed load shows a message with Try Again; why the load ended is not proven.

## Song row swipes (Dec 14, branch claude/build-dec14)
- [ ] (?) Owner to check on phone the song row swipes on albums, playlists, Deleted Songs and Up Next; conflicts with page swipes are unchecked.

## Stats and Weekly Recap (Dec 14, branch claude/bugs-stats-recap; phone checks in docs/maintainability-map/mac-owed.md)

- [ ] (?) Owner to check on phone that tracker plays keep their own art in Stats, History and Recap; older plays with the swapped art cannot be repaired.

## Stats page controls (Dec 16, branch claude/r6-stats-controls)
- [ ] (?) Owner to check on phone that Stats List/Grid and period controls stay put while swiping Artists, Albums and Songs, and fade for Overview.

## Weekly recap (Dec 14, branch claude/bugs-stats-recap)
- [ ] (?) Owner to check on phone the recap permission prompt, the ready-day notice, and Past Recaps after opening a ready recap.

## Screen pictures (Dec 11, same branch)
- [ ] (?) Owner to check on phone for stutter after taps and scrolling, that the screen picture folder fills and the zip shares; backup exclusion is unproven.
- [ ] Pictures of named screens still need a Screens job run; report the first run's id, leg and picture location to the main chat.
- [ ] Measure on the phone how long one screen picture holds the main thread; owner to share the touch log after a minute of use.

## Corners (Dec 11, same branch)
- [ ] (?) Owner to check on phone the picture-card corners and padding in chips, chat cards, list rows, the account card and the recap.
- [ ] Settings Debug hang on the owner's phone is still unexplained; check the freeze log after the next hang, or the next "settings redraw storm" line, to name the cause.

## Maintainability (Dec 11, same branch; docs/HANDOFF-2026-12-11-maintainability.md)
- [ ] Check on the simulator that the bar accessories follow the music bar's in-flight position every frame; code reading and tests pass, the simulator test is still missing.
- [ ] Move Library's own credit reading (ArtistCredits) onto the shared ArtistCredit type; matching, RecordingPick and the lead artist already use it.
- [ ] Take screen pictures of any screen with a Mac driving the app, without the owner opening it; waits for the new Mac. Phone side not yet compiled for iOS.
- [ ] Check if done: the hand-off lists units 0 to 6 as done; check the plan for any unit after them.
- [ ] `Backroom/Core/Library/AlbumOrder.swift` keeps `#if canImport(CoreGraphics) import CoreGraphics`: Foundation already gives CGRect on iOS and Linux, but dropping the line waits for an iOS build to prove it.
- [ ] (?) One branch: `main` can be moved up to this branch without force (0 ahead, 286 behind); 21 of the 29 other branches hold nothing new. Waits for the owner's OK to move `main`, make it the default and delete the old branches.
- [ ] The owner's measure (Dec 11), checked in a month: how many times the owner had to say "we fixed this a week ago", "I thought cache/thread/state was fixed and unified" or "don't we have an existing thing for this". Target: zero.

## Design values (Dec 10, same branch; docs/DESIGN-MAP.md)
- [ ] (?) Owner: connect the dots on the design map page (values that should be the same); each link then becomes one value.
- [ ] Views/History's 60 numbers move into Design.swift once the History fixes land (they are in the baseline until then).

## Control room (Dec 16, branch claude/focused-clarke-76x3kc)
- [ ] (?) Owner to check list padding on the phone (written on Linux, not compiled); History sessions was left out because it has no list.
- [ ] Still to come: Font.swift, Color.swift and Exception.swift in the control room; SplitButton is not used yet.

## Control room (Dec 16, branch claude/focused-clarke-76x3kc)
- [ ] (?) Owner to check list padding on the phone (written on Linux, not compiled); the padding values live in Padding.swift and Design.swift.
- [ ] Still to come: Font.swift, Color.swift and Exception.swift in the control room; SplitButton is not used yet.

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
- [ ] (?) Owner to say if the swipe fade is the one meant, then check on the phone: swipe slowly both ways, cancel, and commit. Not compiled for iOS.
- [ ] (?) Owner to decide whether to start porting the Music app's own player; the repo has no plan for it yet.

## Library and album
- [ ] (?) Owner to check the header art toy on the phone, say if an instant flick is wanted, and check whether the list cell clips art that flies past the header.
- [ ] (?) Owner to check the Now Playing round on the phone: header art stays still, queue scroll anchor, sharp art, Go to Album and Artist, and the art change.
- [ ] (?) Owner to check the playlist page on the phone; the wheel's Edit side is not done, and playback origin still needs the playing song queued from that playlist.
- [ ] (?) Owner to pick whether starring or removing a song from a playlist shows a Recent line always or never; the quiet ones stay quiet until then.
- [ ] (?) Owner to check on the phone that every playlist and favorite change still looks and acts the same after the one-way change, using the listed flows.
- [ ] (?) Owner to check Favorites as a pinned playlist on the phone: Add to Playlist sheet, the Favorites tile, and Move to Playlist.
- [ ] (?) Owner to check on the phone that each listed screen opens Add to Playlist as a half sheet; Import Audio's delay still needs a check on the next build.
- [ ] (?) Owner to check the album page's header buttons flying into the top bar on the phone; the flight has not been seen yet.
- [ ] (?) Multi-disc album background (owner, Dec 1, afcf1734): from each later Disc header down, the background blur switches to that disc's cover with a soft blend. Album view only for now. Owner to open a multi-disc album with different disc covers and scroll past Disc 2.
- [ ] (?) Grid names (Library, See All, Stats share them): no scrolling and no "...", long ones fade out at the art's edge (owner, Nov 29, after the 11:28pm build). Owner to check on phone.
- [ ] (?) Album sort (Nov 29): tap the picked option again to flip it (chevron), Most Listened, Color (black, gray, white, rainbow). Owner to check on phone.
- [ ] A Queen song from Stats history won't play. Needs the play history from the phone (with the combined build).
- [ ] (?) Owner to rotate to landscape and back on Settings and Library after the next install, to confirm the freeze is gone.
- [ ] (?) Owner to check after the next build that doubled songs are gone; the "deleted" mark still needs a screen picture if it shows.
- [ ] (?) Disc album title shows the disc folder name: your library data has the right titles (checked Nov 24); which screen shows it?
- [ ] (?) Album edit draft (Nov 24): owner to review the Edit panel (half/full/dot, Album Info + Trim tabs, reorder, move songs, undo/redo, Save) and the Artwork cover mode (blur + Choose Photo / Paste Image). Not yet: per-disc artwork.
- [ ] Social backend: owner OK needed for piece 2 and the piece 4 migration; the school still has to be sent, and the privacy policy needs Social and plays before Social leaves Debug.
- [ ] Owner to check Social on the phone; still to build: search chats, and setting your name and username, which waits for the owner's OK.
- [ ] (?) Song comments (owner, Dec 8): plan in docs/song-comments/SPEC.md, decisions in docs/song-comments/README.md (final design page https://claude.ai/artifact/93fxhKikQJi47gz4vH3iQh). Built in Now Playing for Debug builds only, with sample comments and no backend (branch claude/song-comments-now-playing-wbhvbr; what's in it is under "In the app" in the README). Owner to check on phone: count button by the star, taller waveform, the bubble under it at a moment (tap opens the comment), comments open in place of the cover with volume and bottom buttons hidden, chips, sort, like, reply, post with a time. Next: the backend (SPEC), only with the owner's OK.
- [ ] Social song taps: when plans exist, free users hear Search's 30-second preview for songs not in their library (Debug treats everyone as paid and plays the full song).
- [ ] Owner to check BULLY and eternal sunshine on the phone; tuning waits until the Bully and Ariana deluxe pairs can be downloaded.
- [ ] (?) Owner to check the Bully download cancel and ring; those checks were skipped on Nov 29.
- [ ] (?) Owner to re-download Bully regular and deluxe, then run the sound check; the other 16 shared songs still have one upload.
- [ ] (?) Album download circle (owner, Nov 28, Bully deluxe): the album page now shows saved songs as downloaded (80bca4f7); not proven to be the reported cause. Owner to check a fresh download and again after reopening the app.
- [ ] Ye's artist page: Donda 2 opened with Bully deluxe's title and cover but its own songs (owner, Nov 28). Cause not found; build 11:49pm pins the album a page opened with and logs "online album tracks landed". Owner to retry.
- [ ] (?) Owner to check on the phone that tag edits, merges and covers now show at once without a restart.
- [ ] (?) Tighter audio rows in Files: now the album view's row pitch (60.67, was 63). Owner to say if it needs to be tighter still (smaller covers?).
- [ ] (?) Now Playing artwork / mini bar skip swipe has its own rule (Now Playing chat owns it).
- [ ] After the next install (rides with the other chats' build): pull the phone touch log, rerun the Stats swipe replay, and look for "page swipe lost" lines (sideways swipes that never started).
- [ ] (?) Owner to confirm on the phone: doubled songs, duplicate favorites, too-bright animated covers, and the white swipe-delete.
- [ ] (?) Artist with no solo songs shows as one combined row: what should it show?
- [ ] (?) Album download circle on your own albums: hide it, or go straight to delete?
- [ ] (?) Owner to check the top-right buttons on the phone while swiping Library, Social and Settings, both slowly and fast, also while pins are edited.
- [ ] (?) Owner to check on the phone that the star and page dots sit one gap above the tab bar or the music bar, as described.
- [ ] (?) Owner to check the pinned Library on the phone.
- [ ] (?) Owner to check Duplicate Finder on the phone; the Keep/Archive badge is a placeholder until the owner shows a storage cleaner's look.

- [ ] (?) Dead stream link (Nov 30): a song whose link dies gets one fresh link from the same source and carries on; owner to check on phone.
- [ ] (?) Broken saved song match (Nov 30, 77b4cce1): a catalog song whose saved match stops working is searched again and replaced; owner to check on phone.

## Lyrics
- [ ] (?) Late lyrics (Nov 30): refresh or unpin finishing after a song change no longer puts the old song's lyrics on the new one; owner to check on phone.
- [ ] (?) Lyrics retry (Nov 30): 'Couldn't load lyrics' retries next open; add-on waits for owner OK to publish.
- [ ] (?) Wrong lyrics (Nov 30): automatic pick throws out lyrics whose song name or artist doesn't match; refresh still offers them. Needs the online lyrics add-on published (waiting on owner OK), then owner checks.
- [ ] Tapping a lyric line in Now Playing usually does nothing (owner's phone, Nov 29 2:51am build); it should jump there. Cause not found; debug logging is on the phone (build 3:15am, a0c88255), needs about 5 single taps on lyric lines, then a log pull (docs/HANDOFF-2026-11-29-lyrics-tap.md).
- [ ] (?) Owner to check on phone: Now Playing swipes closed (also with the album-page touch watcher on the window); meaning sheet has no repeated meanings and its text reaches the Genius button.
- [ ] (?) Meaning popover and button gap should sit like Settings; "Open in Genius" blue or white?
- [ ] (?) Artist pictures use Apple's real artist photo everywhere (Library, See All, Stats, search, artist pages, album artists list), album art only when there is none (owner, Nov 29). Owner to check on phone.

- [ ] (?) Owner to check the Chroma-style lyrics on the phone and judge the values picked without the spec; not compiled for iOS.

## Search
- [ ] (?) Owner to check on the phone that Kanye West and Eternal Atake show first, and say if albums like Eternal Atake 2 should also move above the songs.
- [ ] (?) Owner to check the Search screen on the phone: Library behind Search, back gesture, pencil edits, row alignment, and swipe-delete on albums.
- [ ] (?) Owner to check on phone (Nov 28, 2nd build): album download check waits for every song; in-library albums from Search open as the library page (button wheel); music videos show the TV icon; left-edge swipe shrinks Search into the Library title with the finger.
- [ ] (?) Album opened from Search: left swipe back now follows the finger (the keyboard no longer pops up on the way back). Owner to check.
- [ ] (?) Search glass doesn't animate growing when going back to a finished search: which moment exactly?
- [ ] (?) Owner to check (Nov 28, next build): open/close fade from a blur, pull down never closes, glass shrinks then grows when switching tabs, swipe on the search bar switches tabs, keyboard pull smoothness.
- [ ] (?) Owner to check (Nov 28, 3rd build): taps and tab swipes work after scrolling, edge-swipe shrink smoother, 2x row padding, glass header buttons, Modules glass grows smoothly.
- [ ] (?) Owner: "we shouldn't even have modules for that" (Audius / torrent search as search sources). Ask: block such modules, or drop module search sections from Search entirely?
- [ ] Owner to check on phone: switcher in glass, rounder results glass, drag bar full screen, source titles no longer pinned bars.
- [ ] (?) Modules button location (not beside the field); keyboard opens by default.
- [ ] (?) Owner to check (Nov 28, 4th build): Library title fades out as Search opens; reopening Search on a finished search shows its results with no lag (no new search).

- [ ] (?) Owner to check (Nov 28, f0156a4f): selected tab text white, swipe on the switcher (bubble follows the finger's direction), slower shrink/grow that turns back smoothly.
- [ ] (?) Left-swipe freeze with the keyboard up still needs a Debug build check; a lighter fix (no suggestion bar, or keyboard staying up) is the owner's call.

## Settings
- [ ] (?) Owner to check the Social and Inbox up-down swipe on the phone, including quick flicks both ways and the bell.
- [ ] (?) Pulling down on an empty Library opens Search (owner, Dec 10: "I can't swipe down to open Search"; Dec 10 fix: the Search cover's presenter sat inside the Library sections, which an empty Library doesn't show). Owner to check on phone, with and without music.
- [ ] (?) Owner to play each Bully regular song once, then check on the next build that its album shows the download check.
- [ ] (?) Top bar never shows a background anywhere; the Settings switch is gone (owner to check on phone).
- [ ] (?) Social phone bugs fixed (Nov 30, 49260ace + e6536dc1), owner to check: notes row scrolls sideways (the page swipe used to take it); no black strips behind the top bar and tab bar; swiping up past the bottom of Inbox goes back to Social; profile ↔ Message no longer piles pages up.
- [ ] (?) Social and chat top-bar pictures match the glass buttons; the reaction page uses the normal top bar (owner to check on phone).
- [ ] (?) Metadata layout: option a or b?
- [ ] (?) Changelog: delete, or just clean up?

## Module security (owner, Dec 15; Stats scrobble mockup https://claude.ai/artifact/8x6BFD8qXSRgQhYm2XCR9P)
- Plan approved: each scrobble or import service becomes its own module, with Import Library and Import History buttons and marked imports in Stats. Build still to do.
- [ ] Decide whether module-returned stream, download and artwork addresses get a media-domain list, or stay unchecked.
- [ ] Recipe modules (sign-in, Import Library, Import History, scrobbling) and the two Import buttons; then each service as its own module (Last.fm, Libre.fm, ListenBrainz, stats.fm). (?) Remove the built-in Last.fm then (owner not answered).

## Modules and repos
- [ ] Left: the Backroom scrobble target once its server is live. The three module repos must be made public before phones can download them.
- [ ] (?) Owner to try YouTube playback with the VPN off or on another network; a blocked song should play from a second streaming module.
- [ ] (?) Before the next phone install, merge the module branches with hosts into main in streaming, web-catalog, trackers and lyrics, or those modules stop loading.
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
- [ ] Later (no Stripe: Apple in-app purchase only, owner Dec 16): guest pass (30 days Pro, 1 GB), cloud-sync toggle at half price, yearly-default paywall, pay-as-you-go storage, share links, karaoke mode.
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
- [ ] Make the first launch video per the Dec 15 change: silent, skippable, looping sky and clouds, with no ladder, door or text.
- [ ] No ladder or door in the sky (owner, Dec 15; replaces the Nov 26 cover-study ladder pick and the kept door shot): still to drop from v2, see docs/HANDOFF-2026-12-15-onboarding-video.md. The video ends on the sky and clouds, looping, with no text (owner, Dec 15).
- [ ] Video draft: change its sign to BACKD00R, remove the sky ladder and door, and revert the duplicate stills in brand/onboarding/stills.

## Website (owner, Nov 25)
- [ ] (?) Where Download points before release.
- [ ] Replace the "Keep your music close" feature tabs.
- [ ] Swap carousel screens for the owner's recordings (album art in them is real releases).
- [ ] More sections, fuller like the reference.

## App Store (paid Apple account: do last)
- [ ] (?) Default modules in Release: Debug builds install YouTube Music and the Web Catalog (trackers) on first launch; Release installs none and its module catalog is empty. Owner to decide before release whether Release installs them (the tracker source needs its license check first, see 39).
- [ ] Move the Clean songs vocal-split model (53 MB, `Resources/VocalSplit.mlpackage`) out of the app into Apple-hosted Background Assets, downloaded the first time Make Clean is used (owner, Dec 11). Only works for App Store / TestFlight installs, so do it at ship; the app drops to about 25 MB.
- [ ] Sign in with Apple, submit, privacy link.
- [ ] {{EFFECTIVE_DATE}} in the legal files, at release.
- [ ] (?) Mature-content answers for the age rating.
- [ ] Social phone alerts (reactions, friend requests, recap) through Apple push; the bell count is in-app only until then (owner, Nov 30).

## Tooling
- [ ] (?) Decide: add a pre-write hook that stops new code comments on Swift files, or keep only the lint rule.
- [ ] Standing rule (owner via the manager chat, Dec 8): at the end of every turn, every chat sends a 2-4 line update to the manager session (session_017c3W6tBcPbPrnZug41sr8X) ending in "NEXT (me): ..." and "NEED (user): ..."; builds run on GitHub Actions (the Mac was wiped).
- [ ] Ongoing rule: end each turn with a 2-4 line update to the manager session, ending in NEXT and NEED lines, even when nothing changed.
- [ ] Cold-read test of each handoff by a fresh Haiku.
- [ ] Spot stuck helpers (no progress for several minutes).
- [ ] Review last week's chats for where helpers, hand-offs and commits went wrong (Haiku helpers).
- [ ] Merge the `side` branch into create-backend.
- [ ] (?) Owner to change the Spotify password, sign out everywhere, and remove the proxy certificate from the phone; old copies stay in the private repo history.

## Cache
- [x] Shared cache, saves, threads and state: 0 old-style places left
- [ ] Left: move the same-recordings grouping off the main thread and stop the repeated work in the album page; needs a phone trace or the split file.
- [ ] Need the phone's artist first-paint and artist part timing lines to see which part of a first artist-page visit is slow, before more caching.

## Buttons
- [ ] (?) The 6 balloon popovers: turn into bottom sheets, or keep as balloons with white buttons?
- [ ] Create tab: no button style yet (owner to design; likely black background, no album art). Its accent colors stay until then.

## Profile pictures and messages (Dec 14, branch claude/bugs-profile-messages)
- [ ] (?) Owner to check on the phone the profile picture, zoom, menus, chat spacing and bubble colors; written on Linux, not compiled.
- [ ] Two commits on the branch (af8b67c3, 127872be) add Core tests (PictureNestTests, ChatGapTests) without a Test-edit trailer, so the test-first check flags them; left as they are (manager chat, Dec 14: no force push).
- [ ] (?) Owner to check on the phone the Now Playing menu's Add, the hidden Speed and Sleep settings, and the comment bar.

## Place names (Dec 14, branch claude/bugs-stats-recap)
- [ ] (?) Owner to check place names on the phone: one prompt on the second Stats open, and the Allow and Don't Allow results.

## Notifications sync (Dec 14, branch claude/bugs-stats-recap)
- [ ] (?) Owner OK needed to apply migration 20261214120000 for Past Recaps sync; until then the sync fails quietly.

## Comments cleanup (Dec 15, branch claude/comments-cleanup)
- [ ] (?) Owner OK needed to apply migrations 20261215150000 and 20261215151000 after 20261215140000; they are tested on a local Postgres only.

## Social fix round (Dec 15, branch claude/fix-social; written on Linux, the IPA job compiles it)
- [ ] (?) Owner to check many Social fixes on the phone: inbox arrow, profile pictures, requests and messages menus, school search, and settings search.
- [ ] (?) Check if done: reports went live on Supabase Dec 15 and the app sends them; nothing reviews them yet (the moderation step).

## Profile menu and chat bar (Dec 16, branch claude/r4-account)
- [ ] (?) Owner to check the chat bar and profile menu on the phone; written on Linux, not compiled.
- [ ] (?) Owner OK needed to apply migration 20261216160000 for Compare Taste after 20261216150000; then the owner checks the page on the phone.
- [ ] (?) Tap Phones needs two iPhones to check, one without UWB for the Bluetooth path; the simulator cannot run Nearby Interaction.
- [ ] (?) Owner OK needed to apply migration 20261216150000 for the Blocked list; blocks already reach the server.

## Weekly job in the database (Dec 15, branch claude/weekly-cron)
- [ ] Once the APNS key exists and send-push is deployed, add its call to run_weekly_job in a new migration; the owner has no Apple developer account yet.

## Song comments backend (Dec 15, branch claude/fix-backend)
- [ ] (?) Owner OK needed to apply migration 20261215120000 after 20261214120000; Debug builds show sample comments until then.
- [ ] Moderation: open rows in moderation_events have no reviewer yet; the owner must say what the Jev step is. Curators merge songs by SQL.
- [ ] Not built: notifications for replies, mentions and likes, realtime updates, the community match picker, timeline offsets, and the switch-recording prompt.
- [ ] Identical duplicate copies are archived after every scan that adds songs once LibraryScanner calls `DuplicateLibrary.shared.sweep()` (asked of the library writer, Dec 15).
- [ ] (?) Owner OK and secrets needed: apply migration 20261215130000, set the APNS and SEND_PUSH secrets, deploy send-push, and wire push registration and the recap tap in the app.

## Sign-up (Dec 16, branch claude/r6-signup)
- [ ] (?) Owner to check sign-up on the phone, VoiceOver included; written on Linux, not compiled for iOS.
- [ ] (?) Owner to set the Supabase email templates to show the code, allow the redirect, and set custom SMTP; then check forgot password on the phone.
- [ ] (?) With "Confirm email" turned on, a new account now asks for the email's code (or its link) instead of saying "Check your email"; with it off (live today) it signs in at once.

- [ ] (?) Owner to check the Create sign-in sheet on the phone: drag half to full and back, and tap Sign in with Email at half height.

## Account autofill (Dec 16, branch claude/fix-autofill)
- [ ] (?) Still needed for password fill: the Associated Domains capability on both App IDs and in the entitlements, the website live on joinbackroom.app, then a check on a team-signed build.
- [ ] (?) Owner steps: an Emailit account and key, DNS records on joinbackroom.app, Supabase SMTP settings, and the Apple Email Sources entry; keep Confirm email off until the sender works.

## App security (Dec 16, branch claude/r6-app-security; docs/security-review-2026-12-16-app.md)
- [ ] (?) Sign-in links: switch to PKCE (another app claiming backroom:// can catch the tokens today); needs a live check against Supabase Auth.
- [ ] (?) Pin the four default modules (commit or SHA-256) and protect main in the backroom-app repos: a push there reaches every new install.
- [ ] (?) Listening Map trail sits in Documents (Files app, backups): move to Application Support, or change the "stays on your iPhone" wording.
- [ ] Module error text goes to toasts as written by the module: show a fixed sentence; ask on any code change of an unverified module; run module calls off the main thread with a deadline.

## App Attest and server-checked Pro (Dec 16, branch claude/r6-attest-pro; live steps in supabase/README.md steps 5, 7 and 8)
- [ ] (?) Owner OK needed to apply the App Attest and server plan migrations in order, then deploy the listed functions; tested locally only.
- [ ] Once signing builds are on phones: set APP_ATTEST_MODE to log for a week, then enforce. Whether sideloaded IPAs can attest is still unknown.
- [ ] (?) Add the App Attest production entitlement to Release once the App IDs and profiles allow it; check signing first.
- [ ] Not covered by App Attest, by design: sign-up, sign-in, scrobbling and delete-account. The Swift code still needs the IPA job to compile it.
- [ ] For the paywall chat: use Lantern.Plan.shared, Lantern.buy and Lantern.restore; offline extras still go through Lantern.allows.
- [ ] Live check on the next IPA with a throwaway account: an email link signs in, the PKCE call shows in logs, and a typed code still works.
- [ ] (?) Owner: protect main (required review) in backroom-app/streaming, web-catalog, lyrics and trackers.
- [ ] Module calls still run on the main thread with no time limit (a hang is now skipped at the next launch): move JavaScriptCore to its own thread with a deadline, on a Mac where it compiles.
- [ ] Before moving a default module's pin: the default modules should list their media domains (googlevideo.com, mzstatic.com, ...) in `hosts`, so ModulePins.media can go.

## Backend security (Dec 16, branch claude/r6-backend-security; deploy steps in supabase/README.md)
- [ ] (?) Owner OK needed, in order: apply the backend hardening migration, redeploy the listed functions, delete the live r2-selftest and stripe-webhook functions, then set the dashboard auth settings.
- [ ] (?) Not built: a rate limit on sign-play's share-link path (no sign-in, three service-role reads per call; tokens are 128-bit, so the risk is cost, not guessing). Options: a Cloudflare rule in front of the functions host, or a per-token counter in the database.
- [ ] (?) Owner OK needed to apply the share_play migration and deploy sign-play together; the owner decides whether share links default to downloads off.

## Connect Your Agent (Dec 16, branch claude/r7-agents)
- [ ] (?) Agents page is written; check that it is served at /agents once the site deploys from git.
- [ ] (?) Add the seven AgentIcon assets to Assets.xcassets to replace the SF Symbol placeholders, then check the wheel on the phone; not compiled for iOS.
- [ ] (?) Check on the phone that Made by People lists public backroom-module repos and that Get installs through the review sheet; not compiled for iOS.
- [ ] Owner: supply the seven agent icons (each maker's own app icon, with their permission or under their brand rules).

## Crash reports (Dec 16, branch claude/r7-crash-reports)
- [ ] (?) Owner to check crash reports on the phone; written on Linux, not compiled for iOS.
- [ ] (?) Owner OK needed to apply the crash_reports migration after 20261216170000; until then sends fail and reports wait on the phone.
- [ ] (?) Set the LANTERN_SIGNING_KEY secret (the private key may be lost), or rotate the key with the script and commit the files; apply the hardening migration with owner OK.

## Music.app Now Playing port (Dec 17, branch claude/musicnp-build-87f05a; Debug › Music.app Now Playing)
- [ ] (?) Owner to check the Music.app Now Playing port on the phone: art, lyrics background, syllable highlight, line animation, and the queue pan. Never run on a device yet.
- [ ] Finish the lyrics text renderer: wire the new text builder into layoutText, add Word init, then the translation and layout pieces.
- [ ] Guesses left as Backroom glue (NowPlayingMenu, audio-route stand-in, queue details, and others) stay unless the owner wants otherwise.
- Rules for the port: add PrivateSymbol names to the exports list with a test-edit line, branch helpers from the pushed tip, and run xcodegen generate first.
- vphone "music" (iOS 27.3) kernel-panics at every boot (SEP sks); stopped. Rebuilding it is the owner's call. Re-enable SIP (`csrutil enable` in Recovery) when vphone work is done.
