# Hand-off: eighth writer, downloads and threads (Dec 14, session_017c3W6rDZ9z88Kz7Dpgsw8Q)

Read with: docs/HANDOFF-2026-12-12-writer-7-threads-downloads.md, docs/API.md (Downloads), docs/maintainability-map/pending/README-downloads-helpers.md.

## Done (this batch)
- Held downloads-screens patches landed without their stale revert of the archive-through-the-library change (its first patch carried it). Reviewer's five conditions met; reviewer OK'd (Dec 14). DownloadJobSnapshot = progress, done, one Failure (kind, words). Only AlbumDownloads.mirror applies .downloads/.downloadLine (one-state.sh holds it). Offline wait at launch leaves the line nil (accepted, no look change).
- AlbumDownloads.forget(ids:moved:) for LibraryState.remove (tell the screens writer session_017c3W6sPzywV95nXNbH79xD the name once pushed).
- Fixed waits: volume read on return follows the outputVolume observation (.initial); three cover retries on Work.retry (covers writer OK'd); 7 baseline entries gone, 56 left; kinds in pending/fixed-waits.tsv (6 timing-bug left: lyric renderers' writer poll, ArtworkView 6 s cover wait, ContentView menu backstops, PopupTransition sweep, Tour landing).

## Next
1. door-answers patches + reviewer ruling (pending README). 2. single-song patches (test-first). 3. Threads: the 22 map loose ends are all `Locked`, the one shared lock (a door type in all but file; propose listing it under "Not counted" in API.md / the map, the map is the covers writer's). Real threads work left: late answers not on Newest, Task { @MainActor } hops (not surveyed yet). 4. private/fileprivate pass in Backend/Downloads and Backend/Work; mac-owed lines. 5. DownloadNames (title matching) belongs to library/search, not downloads: ask the main chat.

## Gotchas
- A new Core suite for a new type cannot be red first: name it in Test-edit (tdd-check otherwise asks for a proof).
- gate.sh's tdd-check needs AMR_GATE_LISTS when run alone. design-map and code-map go stale on any Swift line move: rerun both --write before the gate.
- Helper worktrees can start on an old commit: tell them to reset to the current head.
