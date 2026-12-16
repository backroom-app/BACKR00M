# Handoff: History, versioning and listening sessions (Dec 10)

Branch `claude/back-room-history-versioning-2phpu7`. How it works: `docs/HISTORY.md`. Mockup canvas (owner comments there): https://claude.ai/artifact/YRuf7fSRq4wzSjbJiW7bxo

## Done
- Backend (`Backend/History/`): playlist revisions (deltas plus a full copy every 32), undo and restore as new changes, three-way undo merge, listening sessions with exact resume, all saved in `Documents/History/`. `scripts/tests/history-core.test.sh` passes 86/86 on Linux with a CryptoKit stand-in.
- Screens (`Views/History/`): Stats › History (Sessions: list, calendar, graph; Library Changes), session page, change page, Playlist History, Move to Playlist, undo bar, queue › History › Sessions.
- Owner's mockup comments, all applied to the app and the mockup (commits c28658bc to 2b7d743f):
  - Filters: All Artists, Most Recent and the List / Calendar / Graph switch are three equal-width buttons, switch last.
  - Session rows: no play button (Resume is on the session page and in the row's hold menu).
  - A resumed session shows a third line "↻ Resumed from Dec 7" in the same gray text as the row (no tag) (the old session's name too when it differs); the session page says "Resumed from …" / "Resumed Later".
  - Playlist version rows have no bare number on the right: the line ends with the song count in words ("Dec 7 · 2:02 PM · 31 songs").
  - Playlist version rows, Change detail and Session detail song rows: the icon or art sits 8 points from the box edge on top, left and bottom (owner: it was the padding, not the corners; corners stay 6).
  - An undone change says what happened ("Songs put back", "Moved back"), and the undo row itself reads "Put back 2 songs".
  - Library Changes rows have no +N/−N at the right (the action line already says the number); the badge on the cover is green when songs were only added, red when only removed.
  - Change detail: the gaps between boxes (and around the Undo button) use the shared 10-point list gap (`listBoxGap`).
  - Calendar and Graph views: the filters and the month (or the graph) stay at the top; under them every day with sessions scrolls (newest first). Tapping a day or a bar jumps the list there (an empty day goes to the closest earlier one); scrolling moves the calendar day, the month and the graph bar to the top day shown.
  - Calendar month arrows: Liquid Glass circles.
  - Library Changes: playlist cover with a small action badge, playlist name, short action line, time, green + / red − counts; Recently Deleted cards show the playlist's own cover, no badge.
  - Change page: songs under "Added to …" / "Removed from …" headers with the count; Playlist History moved to the ••• menu.
  - Playlist History: square album-art-sized tiles, green when songs were added, red when removed, the change under the song count.
  - Undo bar: Liquid Glass capsule one gap above the music bar, placed by the shared floating-row code (`floatingNoticeRow`).
  - Version page: opens on what Restore would change compared with the playlist now (Comes Back with green +, Goes Away with red −, order and name), Restore under it with a line saying what it does; Play This Version is in the ••• menu (owner: "Really? The selling feature is this button?").
  - Mockup screens are phone-sized and scroll inside their frame (owner: "Mockup is tall instead of contained").
- Speed pass (owner, Dec 10: "good thread, cache and background handling"): no history file is read on the main thread (`HistoryChunks`); session lists, library change groups, version comparisons and resume's file checks are worked out in the background and cached per screen; per-playlist revision lookups are indexed; a change hashes the new playlist once and saves song details only for songs it adds or removes. Also fixed `addSnapshot`, which did not compile (its `revision` parameter hid the store's counter). The history-core test's "recorded in ... ms" line is dominated by the Linux CryptoKit stand-in (a naive SHA-256, about 80 ms per 5,000 songs); the diff itself takes about 0.25 ms.
- 6146a0fd is on main; later commits are on the branch only.

## Confirmed by owner
- Nothing checked on a phone yet. Nothing on this branch has been compiled for iOS (Linux session, no Xcode): SwiftUI views were only parse-checked and linted.
- The owner does not want the manager session choosing for them ("Tell manager to fuck off", Dec 10). This chat stopped acting on the manager's picks and stopped sending it updates.

## Next
- Compile with the IPA job on GitHub Actions (blocked by billing) and fix what it reports.
- Owner's idea, not built: a Tree view of sessions (branches for continued sessions, zoom, finger along branches, blurred noisy glowing background). Sketch is on the canvas ("Sessions · Tree (idea)").
- Owner's question, not decided: naming sessions by activity ("Evening Drive"). Options were given in the canvas thread; the owner has not picked. A partial Motion & Fitness version is in `git stash` on this chat's machine only, so it is lost with the machine; rebuild from the canvas thread if wanted.

## Structure pass (Dec 10, later)
Seven fixes, one commit each (a72567e6 to 23bd529f), plus two gate fixes (40274579 list gaps, b577f81b). history-core passes 167/167 on Linux; nothing compiled for iOS.
- A damaged history month is set aside as `.unreadable`, never written over; a file from a newer app is left alone.
- `PlaylistDiff` is the one playlist comparison (a song listed twice counts once); gate `scripts/one-playlist-diff.sh`.
- `HistorySongSection` is the one song list on the version, change and session pages (Show All is now in the section's footer).
- Library history is split by month (`Library Heads.json` at launch, older months read when needed). The first launch moves `Library.json` into months and deletes it.
- Playlist heads move through one path; history-core checks that a ledger read back, rebuilt or migrated answers like the live one (random runs).
- Sessions: the calendar and graph follow the top day shown (`onScrollVisibilityChange`); the pinned header is `SessionsPinnedHeader`, redrawn only when what it shows changes. It now sits above the list instead of over it.
- `HistoryView.swift` split: `SessionListing`, `SessionArtists`, `HistoryText` in Backend/History (tested by history-core), `HistoryMonthView` and `HistoryActivityGraph` in their own files.

Watch for:
- SwiftUI never compiled: `onScrollVisibilityChange` on List rows, `.equatable()` with a `nonisolated static ==`, `.task(id:)` on an array.
- A build from before 59d216b9 installed after this one finds no `Library.json` and starts Library Changes empty; what it records is not merged back later.
- If a month cannot be read, Library Changes keeps its loading row at the bottom and erasing a playlist's history does nothing.
