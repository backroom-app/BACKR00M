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

## Library and album
- [ ] Album open/close lags, needs two taps, can't reopen while closing. Owner: handle tapping immediately (during loading and animations) properly; don't just drop taps.
- [ ] A Queen song from Stats history won't play.
- [ ] Yellow warnings and "deleted" songs after a fresh install.
- [ ] Disc album title shows the disc folder name.
- [ ] Album view icons too opaque (shuffle, check, download, explicit, 3-dot, plus).
- [ ] Tag edits, merges and covers only refresh after restart.
- [ ] Files play/shuffle should match the album view; tighter audio rows.
- [ ] (?) Confirm on phone: double songs in album view, duplicate favorites, animated covers too bright, swipe-delete still white.
- [ ] (?) Artist with no solo songs shows as one combined row: what should it show?
- [ ] When an album's folder becomes empty, ask the user whether to delete it.
- [ ] (?) Album download circle on your own albums: hide it, or go straight to delete?
- [ ] (?) Toolbar buttons system white instead of accent; spacing differs by screen.

## Lyrics
- [ ] Lyrics load slowly.
- [ ] Lyric meanings missing (Genius blocks the app): make them work.
- [ ] (?) Meaning popover and button gap should sit like Settings; "Open in Genius" blue or white?

## Search
- [ ] (?) Modules button location (not beside the field); keyboard opens by default.

## Settings
- [ ] Customization moves under General.
- [ ] Attach-lyrics and Settings sheets still have the old toolbar look.
- [ ] Release builds show an empty Modules list.
- [ ] Remove preview divider; system chevron; delete option red with trash icon.
- [ ] Rename "metadata" to "Album artwork", no extra tap.
- [ ] Delete All Permanently moves to the bottom; Manage Missing Songs becomes a Regenerate Database section.
- [ ] (?) Metadata layout: option a or b?
- [ ] (?) Changelog: delete, or just clean up?

## Modules and repos
- [ ] Move built-in sources into 4 modules; users add trackers by link (waiting on your go).
- [ ] Web Catalog link still points to the old personal GitHub.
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

## App Store (paid Apple account: do last)
- [ ] Sign in with Apple, submit, privacy link.
- [ ] Release still ships the temporary crash capture.
- [ ] {{EFFECTIVE_DATE}} in the legal files, at release.
- [ ] (?) Mature-content answers for the age rating.

## Tooling
- [ ] Hand-off check at 80% full, with a cold-read test by a fresh Haiku.
- [ ] Spot stuck helpers (no progress for several minutes).
- [ ] Review last week's chats for where helpers, hand-offs and commits went wrong (Haiku helpers).
- [ ] Merge the `side` branch into create-backend.

## Cache
- [ ] Artist pages take forever to load: cache them.
- [ ] Album header file info is not cached.
- [ ] Review the whole app cache, including the user tapping immediately before data is ready: what is cached, how long, what happens on edge cases (owner: "the cache system is bad").

## Buttons
- [ ] Switch most buttons to the universal style (15 of ~110 use it) and ban the plain style in gate.sh; list the ones that cannot be universal.
- [ ] (?) The 6 balloon popovers: turn into bottom sheets, or keep as balloons with white buttons?
- [ ] Create tab: no button style yet (owner to design; likely black background, no album art). Its accent colors stay until then.
- [ ] Album artwork (Settings) lists 16*29 twice: the second copy has no cover file (blank tile). Find where the stale album entry comes from.
