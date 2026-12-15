# Hand-off: round 3, Security audit and Pro (Dec 15, branch claude/r3-security)

## Done (each with a test proven red first, or a red-checked SQL rule test)
- Lantern (Pro offline pass): an all-zero boot id counts as none; a boot id on only one side is a restart; a clock change within 30 s of the last ask is asked about at the next check after the gap; failed asks back off 30 s to 15 min, and the network-path notice asks again at once; the Debug boot line says whether the id matched the saved one. `scripts/tests/lantern.test.sh`.
- Lantern guard: answers kept in closures inside an allows block, and names set right after `guard Lantern.allows(..) else {..}`, are caught. `scripts/tests/lantern-one-path.test.sh`.
- Artwork guard: AVFoundation opens with `url:` on a later line, `AVFragmentedAsset`, fetches below a bare `/regex/`. `scripts/tests/artwork-download-one-path.test.sh`.
- Still covers end 90 s after the request in all (`ArtworkLimits.coverTotal`, `BoundedIntake(within:from:)`). `ArtworkDownloadTests.slowDrip` + 2 mutation rows.
- A Library cover saved for planting is held from the cleanup until planted (`ArtworkStore.hold` / `letGo`). `scripts/tests/artwork-download.test.sh`.
- Migrations (repo only, not applied): 20261215160100 (a refund after end_grant takes back the kept days), 20261215160200 (R2 deletion queue for taken-down tracks, with the new `purge-removed` Edge Function and the Sunday Worker calling it), 20261215160300 (the server takes the 🚫 and 🤯 reactions). `supabase/tests/lantern_grants.sql`, `takedowns.sql`, `social_messages.sql`, `purge-removed/handler.test.ts`, Worker test.

## Confirmed by owner
- Nothing yet. The manager has the report.

## Next
- Owner OK: apply the three migrations after the 44 pending ones (docs/SUPABASE-LIVE-STATE.md), deploy purge-removed (verify_jwt off), set PURGE_SECRET on it and on the weekly-recap Worker.
- Phone checks: docs/maintainability-map/mac-owed.md (Lantern asks, cover downloads).
- Left open: a memory copy of Lantern's 3 Keychain reads per `allows`; the plain paywall gate stays refused on purpose; moving covers for local Blue/Green albums and the Now Playing / album page pick (needs NowPlayingView / AlbumDetailView).
- The gate's 3 failures (module-song-length, tests-leave-app-tree-alone and its test) came with build-dec14, from other writers.

## Setup for a new chat
Swift 6.2.4 in /opt/swift (export PATH=/opt/swift/usr/bin:$PATH LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib), tools from scripts/ci-tools.sh. Commit the test, its proof and the fix together, or tdd-check says the fix has no test.
