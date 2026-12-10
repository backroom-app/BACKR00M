# History: playlist versions, undo and listening sessions

Local only. Nothing here talks to a server.

## Where it lives

`Documents/History/` (backups next to the other saved files, named `History <file>`):

| File | What |
|---|---|
| `Library.json` | Every library change (operation), every playlist revision header, named versions. Small: headers only. |
| `Revisions YYYY-MM.json` | Revision payloads: a full song list every 32 revisions of a playlist, deltas (removed offsets + inserted ids) between. |
| `Sessions.json` | Listening session headers. |
| `Sessions YYYY-MM.json` | Full sessions (queue, list order, shuffle, repeat, plays). |
| `Current Session.json` | The session being listened to now. |
| `Songs 0.json` ... `Songs 15.json` | Song details for ids that history points at, so removed or deleted songs still show a name. |

Revision ids are random UUIDs. Content hash (sorted song keys) and sequence hash (order) use song keys with the container path cut off (`local:<path after /Documents/>`), so hashes match across reinstalls and never carry a device path.

## Code

- `Backend/History/`: `HistoryModels`, `HistoryHash`, `PlaylistMerge` (three-way undo: only what that change did is taken back), `LibraryLedger` (records, rebuilds, verifies), `OperationText`, `ListeningSession` (tracker: 30 minutes idle ends a session; resuming an old session starts a new one linked to it), `HistoryStore`, `SessionRecorder`.
- Playlist writes still go through `PlaylistStore`; each one records one operation. A move between playlists is one change and one undo.
- Undo and restore never rewrite history: they add a new operation.
- Screens: Stats top bar > History (Sessions, Library Changes), playlist menu > History, Now Playing queue > History > Sessions, the undo bar under playlists.

## Tests

`scripts/tests/history-core.test.sh` (in the gate) compiles the Foundation parts with `swiftc` and runs `scripts/tests/history-core/main.swift`. It needs CryptoKit, so on Linux set `HISTORY_TEST_FLAGS` to point at a CryptoKit stand-in.
