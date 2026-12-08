# Handoff 2026-11-28 (2): Search close, downloads, music videos

Goal: Search feels like Library album pages (opens out of the "Library" title over a live Library, closes by left-edge swipe or long swipe down), plus owner fixes found while testing.

## On the phone (build 14:29, 3d2d8fcf + c97dbb57), owner checking
- Search is presented over Library (ZoomCoverHost + ZoomCoverGrow in AlbumZoomPush.swift: own grow/shrink from the title, no system zoom, so Library doesn't shrink). No back arrow.
- Swipe down: short = show/hide keyboard (owner: "feels great"), long (200pt) = close. Left-edge swipe follows the finger and closes. Rules in SearchSwipeModel (pullOutcome, edgeCloses) + scripts/tests/search-swipe.
- Recent Searches: pencil/checkmark (HeaderTrailingIcon) instead of Clear, ✕ per row, no swipe; kept per tab (3 keys in RecentSearches).
- Search rows line up with the search bar edge (SearchView.rowInsets on the list Group).
- Modules glass grows open (modulesGrown).
- No loading circle when returning to a finished search (SearchGlassModel.nextStep newQuery).
- No swipe-to-delete on album songs unless playlist or library album (deleteSwipeAction(enabled:)).

## Committed, NOT installed yet (install next, after owner replies to the 14:29 build)
- bff3c07a: album download check waits for every song (no 90 s give-up; AlbumDownloadSummary.shown).
- 1e448299: albums from Search that are in the library open as LocalAlbumView (button wheel works).
- 5956a3e9: downloaded music videos show the TV icon and are not duplicates (DownloadedVideos in AlbumDownloadSummary.swift, OfflineDownloadManager.downloadedMusicVideoIDs, MediaItem.listsAsMusicVideo). Note: the "music video" Evil Jordan download is only a 30 s preview clip (1.3 MB m4a); ask owner whether album downloads should skip music videos.

## Next
- Install, send check list for the 3 items above.
- Phone touch log: devicectl copy truncates at 10 MB; I replaced it with an empty file, but the app keeps writing to the old one until relaunch (the install relaunches it).
- Stats chat (applemusicreplica-f8) shares the repo and phone; tell it when you install. Its uncommitted pbxproj changes are not ours.
- Later (TODO): combine song + music video into one row with an audio switch.

## Owner feedback after handoff
- Left-edge swipe works, but the animation isn't like before (before = the system zoom close from cba42f6e: page follows finger and shrinks back into the Library title interactively). Ours just slides sideways, then fades/shrinks on release. Make the edge swipe drive an interactive shrink into the title (UIPercentDrivenInteractiveTransition on ZoomCoverGrow, or scale+move with the finger).
