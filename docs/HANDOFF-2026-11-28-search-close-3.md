# Handoff 2026-11-28 (3): Search swipes, close look, keyboard

Goal: Search feels like Library album pages. It opens and closes "from thin air", the left-edge swipe shrinks it into the Library title, and swipes and taps work everywhere.

## Done and pushed (owner confirmed)
- Tab swipes work on the bar, the results and Modules (pageSwipe also attached to the search field, the results List and the Modules list in SearchView).
- Close by left-edge swipe "feels great" (ZoomCoverHost.follow/release in AlbumZoomPush.swift).
- Taps after scrolling: the LastTouch watcher is now installed at the app root (BackroomApp.swift). It used to be installed only once the lyrics pane opened.

## Committed, NOT installed yet (install first)
- c6b73734: the left-edge swipe was "super laggy". The keyboard drop during the swipe re-laid out the glass, so the glass is now held still (edgeHeldGlass) during the swipe. The page fades out with SwiftUI `dissolving` instead of `view.alpha = 0` (the gate bans alpha 0).
- Earlier today, on phone but owner hasn't reported back: open/close dissolve (blur + scale 1.25 + fade, like 93055cf5); pull down never closes (SearchSwipeModel, test in scripts/tests/search-swipe); keyboard hides when the edge swipe starts and comes back only if it was up and the swipe is cancelled (keyboardAfterEdgeSwipe, tested); switching tabs shrinks the glass to the bar, then grows it (switchScope in SearchView); the album back-swipe from Search follows the finger (SearchView onAppear no longer refocuses the field on return).
- ab-e8 chat committed 6ea6eab3 (header icon glass option: none in Library and Now Playing, blue pencil in Search, reload hides with the other buttons). Keep it. The uncommitted LibraryAlbumOrdering, LibraryView, BackendSettingsView and SwipePager edits belong to other chats; don't commit them.

## Next
- Install (scripts/sign-install.sh), then send the check list: left-swipe smoothness, header buttons.
- If the left swipe is still laggy, pull the touch log (`xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination touch.log`) and suspect the per-frame SwiftUI `pullChanged` path or the `.blur(radius: 0)` on the overlay.
- Keyboard pull (show/hide) "less smooth" than before: unresolved.
- Owner questions still open: should album downloads skip music videos (one was a 30 s preview)? Should an in-library album opened from Search show your edited copy (it matches by song id)? Does "glass doesn't animate expanding" happen when tapping a recent search or when returning to Search?
- Peers: the Stats chat (applemusicreplica-f8) and ab-e8 share the repo and the phone; message them before installing.
- When the owner says "fixed", push at once without running the gate (memory: fixed-means-push-now).
