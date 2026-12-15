# History: playlist versions, undo and listening sessions

Local only. Nothing here talks to a server.

## Where it lives

`Documents/History/` (backups next to the other saved files, named `History <file>`):

| File | What |
|---|---|
| `Library Heads.json` | The launch file, the only library history file read at launch: each playlist's newest version, its last version before it was deleted, named versions, which changes were undone. Small (about 500 bytes for 2,000 versions of one playlist). |
| `Changes YYYY-MM.json` | Every library change (operation) made that month. |
| `Versions YYYY-MM.json` | Playlist version headers of that month (each knows the month of the version before it). |
| `Revisions YYYY-MM.json` | Revision payloads: a full song list every 32 revisions of a playlist, deltas (removed offsets + inserted ids) between. |
| `Sessions.json` | Listening session headers. |
| `Sessions YYYY-MM.json` | Full sessions (queue, list order, shuffle, repeat, plays). |
| `Current Session.json` | The session being listened to now. |
| `Songs 0.json` ... `Songs 15.json` | Song details for ids that history points at, so removed or deleted songs still show a name. |

Revision ids are random UUIDs. Content hash (sorted song keys) and sequence hash (order) use song keys with the container path cut off (`local:<path after /Documents/>`), so hashes match across reinstalls and never carry a device path.

Older months are read only when a screen needs them. At launch the app reads `Library Heads.json` and the newest Changes and Versions months (a change written there after the launch file moves the heads on). Library Changes reads back 50 changes at a time as you scroll; Playlist History reads the months of that playlist's versions, newest first; undo, restore and opening a version read the month of that change or version, then the months of the versions before it. Erasing a playlist's history reads every month first and erases nothing if one cannot be read.

Builds before the month split kept changes and versions in one `Library.json`. The first launch splits it into months, writes `Library Heads.json` after them, then deletes `Library.json` and its backup. With no launch file but month files present, the launch file is rebuilt from the months (named versions are lost then).

Damaged files: a month file that does not decode is moved to `<name>.unreadable` (or the next free name) before anything is written there, and a file that could not be opened is never written over (its changes wait in memory). `Library Heads.json`, `Sessions.json` and `Current Session.json` are `SavedFile`s (backup copy, damaged file set aside). A launch file or `Sessions.json` written by a newer app (higher schema) is left alone, and nothing is recorded into it for that run.

## Code

- `Backend/History/`: `HistoryModels`, `HistoryHash`, `PlaylistDiff`, `PlaylistMerge` (three-way undo: only what that change did is taken back), `LibraryLedger` (records, rebuilds, verifies), `OperationText`, `ListeningSession` (tracker: 30 minutes idle ends a session; resuming an old session starts a new one linked to it), `HistoryChunks`, `HistoryStore`, `SessionRecorder`, and the Foundation-only screen logic `PlaySessions` (plays grouped into sessions: a play inside a saved session's time goes to it, other plays split at a 30-minute gap; order, artist filter, names, "Resumed from" lines; `SessionFolds`: sessions of this week start open, older ones closed), `SessionArtists` (time per artist) and `HistoryText` (dates and durations).
- `PlaylistDiff` is the one comparison of two song lists: added, removed, moved (fewest drags), a song listed twice counted once at its first place, a baseline adds nothing. The Library Changes counts, the change page, the version page, the version comparison and the undo merge all use it. `scripts/one-playlist-diff.sh` (gate) stops hand-made Set + `filter { !contains }` lists in History code.
- `LibraryLedger` moves a playlist's newest and last-live version through one path (`advance`). history-core checks that a ledger read back from the saved files, one rebuilt from the months alone and one migrated from `Library.json` answer every lookup like the live one, over random runs.
- Playlist writes still go through `PlaylistStore`; each one records one operation. A move between playlists is one change and one undo.
- Undo and restore never rewrite history: they add a new operation.
- Threads and caches: `HistoryStore` lives on the main thread but never reads a file there. Changes, versions, revision, session and song-detail files go through `HistoryChunks` (one per kind): a file is read in the background the first time it is needed, a change made before it has been read is written straight through on the disk lane and merged in when the read lands, and unchanged entries are not written again. Writes go through `SavedFolder` / `SavedFile` (encoded and written on `Work.io`, months before the launch file). Work that grows with the history (sorting and grouping sessions, grouping library changes, comparing a version with now, checking which song files still exist, choosing which song details to keep) runs in `Work.background` and is cached in the screen until `HistoryStore.revision` (or its inputs) change.
- Session places (Settings > Name Sessions by Place, off by default): `SessionPlaceFinder` takes one location fix (While Using, about a kilometer) when a session starts with the app open, and when music is paused or replaced with the app open (at most one every 2 minutes). `PlaceNames` (Foundation-only) names the fix after the nearest place within 50 km in `Resources/PlaceNames.tsv`, made by `scripts/place-names.py` from GeoNames' cities15000 list (CC BY 4.0), so the location never leaves the phone and only the place name is saved, on the session. With the switch on, a session is called after where it started, or "Start to End" when it ended somewhere else (an end place taken more than 15 minutes before the music stopped does not count); with it off, titles go back to the playlist, album or time of day. Turning the switch off keeps the saved names but stops showing and taking them. `scripts/tests/session-places.test.sh` covers the names, the list and the rules.
- A playlist version page compares the version with the playlist now (`VersionComparison`: songs that come back, songs that go away, order, name) and words Restore with that effect.
- Screens (`Views/History/`): the History tab's first page lists every play grouped into sessions (`HistorySessionPlays`, filters `SessionFilters`: All Artists in the shared arrow popover with artist photos, and the order), each with a collapse arrow, a page (`SessionDetailView`) and Resume / Delete in its menu; the top bar's clock button opens Library Changes (`LibraryChangesView`, which also clears library changes or saved sessions); playlist menu > History; Now Playing queue > History > Sessions opens the History tab. A change you can take back shows the shared glass toast (`Toast`, `Views/Shared/Toast.swift`) under the top bar with Undo for 8 seconds (`UndoToasts`, on the whole app); a failed undo shows a warning toast. Album edits offer the same toast (`LibraryState.editUndo`, words from `LibraryEditUndo.text`): a tag edit or Reset to File Tags takes each song back to its own earlier override (`LibraryEditUndo.reverting`), a new album cover is the same undo named Cover changed, and a merge is undone by unmerging only the merge record that merge made. These undos live in memory for the toast only: they are not written to Library Changes. Song lists on the version, change and session pages are one `HistorySongSection`.

## Tests

`scripts/tests/history-core.test.sh` (in the gate, every machine) builds the Foundation parts and runs `scripts/tests/history-core/main.swift`; hashing goes through `Hashing` (Core/Shared), which is CryptoKit on Apple systems and swift-crypto on Linux (`scripts/tests/lib/swift-crypto-build.sh`).
