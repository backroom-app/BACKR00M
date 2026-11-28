# Handoff 2026-11-28: Search open/close (BACKD00R)

Goal: Search feels like Library album pages. It opens out of the "Library" title, and the left-edge swipe or drag-down closes it, following the finger and shrinking back into the title. Library shows live behind Search, as before. Pull-down on Library is Spotlight-style: the keyboard peeks partway and holds, dragging back up cancels, and letting go opens Search.

## Done (committed on create-backend, not pushed)
- 698fc1dd / d79a4eec: renamed to BACKD00R in visible text and internal type names. Kept: bundle ID, URL schemes, log subsystems, module name `Backroom`, file names. Discord bot: commits d710d62 and 80069b3 in ~/Projects/backroom-discord.
- 5735d917: Search albums open with the Library zoom.
- e2c18164: drag bar removed from Search.
- 978530f9: the artist name on online albums opens the artist page.
- 8ba639d8 / 1a314d0a / 38aec7cc: tab swipes are classified fresh each time (SearchSwipeModel), artist and playlist pages are built only on tap, and a touch that moved never presses (SearchTapGuard).
- 3236879c / 7fcc541b / 4e5587df: keyboard peek in PullDownToOpen.swift (KeyboardPeek, a hidden field). Closing Search no longer refocuses it. The host lookup now waits for the keyboard events. NOT yet seen working on the phone: the log only ever showed "keyboard peek: no host".
- cba42f6e: Search is pushed through AlbumPageNavigator with a zoom from the Library title (installed 13:35).

## Owner feedback on the cba42f6e build (all open)
1. The background is black. The old fullScreenCover used `.presentationBackground(.clear)`, so Library showed through behind it.
2. A back arrow shows at the top. The owner doesn't want it.
3. Swiping down inside Search to bring up the keyboard now closes Search instead. Drag-down close conflicts with pull-to-focus, so decide with the owner which one wins.
4. Phone screenshot: /private/tmp/claude-503/-Users-ab/7676f60d-5432-4ed8-80f1-398e3a8b5d5b/scratchpad/now.png

## In flight
- An Opus helper of the old chat (a860c9a7278235868) was asked to present Search modally over Library: clear background plus a custom interactive edge and drag-down transition into the title. Check `git log` for "Search shows Library behind it again…". If it isn't there, redo it. Also cover items 2 and 3.

## Next
- Check the phone log (Documents/amr-touch.log, devicectl copy) for "keyboard peek host found" after the next install.
- Another chat (applemusicreplica-f5, stats swipes) shares this repo. This chat does the single install and tells it when.
- Opus helpers this chat: 2 used (a419b73df772476cc, a860c9a7278235868).

Files: AppleMusicReplica/Views/{LibraryView,SearchView,AlbumZoomPush,SearchSwipeModel,PullDownToOpen}.swift
