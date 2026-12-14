# Session B: "threads and downloads (4)"

Session: session_017c3W6rDZ9z88Kz7Dpgsw8Q. Repo backroom-app/BACKR00M, branch claude/back-room-history-versioning-2phpu7.
Reconstructed from list_events (assistant + result events, 8 pages, the oldest page reached). Helper subagents ran in their own worktrees; this file records what each helper was asked and what this session did with its output.

## State at the end of the transcript (read first)

- The session ended at its weekly usage limit: "You've hit your weekly limit · resets Dec 15, 3pm (UTC)". The last status line before that was "Core build and the library-apply test next".
- Nothing from this session was pushed in the transcript. Commits were held until a full local gate (gate.sh, ~355-365 steps) ended with 0 failed. That gate run was started in the background (log: /tmp/claude-0/s/511233173357/scratchpad/logs/gate1.log, marker line "gate rc=") and its result is not in the transcript.
- Other agents: the threads/downloads writer took over from session_017c3W6rdzq8eyWyxCVKbWZP (the previous writer, whose in-flight patches were in docs/maintainability-map/pending/downloads-screens/*.patch and a held branch dl-screens-a581).
- Uncommitted edits in the main worktree when the transcript ends (see Unit 9): DownloadPlan real implementations, previewOnly removal, MusicBackend warmUp change, ContentView startAtLaunch, QueueTabView jobRows, AlbumRowDownloads trace removal.

## Commit / branch map

| Ref | Subject (as committed) | Notes |
|---|---|---|
| c6b9a6a7 | Screens stop observing the downloader: one job value, the door feeds LibraryState | merged piece of the held dl-screens work; a local commit, gate pending |
| 12000b91 | Playback: read the system volume from its observation on return, not after 0.3 s | helper-fixed-waits; touches PlaybackCoordinator |
| 4fd7dfda | Artwork: cover download retries go through Work.retry | helper-fixed-waits; ArtworkStore, ArtworkView, one-path test |
| da7eb354 | Maintainability: list every pinned fixed wait with its kind | helper-fixed-waits; docs/maintainability-map/pending/fixed-waits.tsv |
| 15d0b5d6 | Downloads door forgets a removed album's download records: AlbumDownloads.forget(ids:moved:) | local, gate pending |
| (unnamed) | Downloads door answers: plan for the album control, job rows and launch start | a plan note only (docs/maintainability-map/pending/door-answers.md) |

The commit list is taken from the transcript; ids other than those above are not shown. The task brief's ids (12000b91, 4fd7dfda, da7eb354) match.

## Change units

### Unit 1. Screens stop observing the downloader (commit c6b9a6a7, merged from the held branch)

Source: the previous writer's held patches in docs/maintainability-map/pending/downloads-screens/*.patch (branch dl-screens-a581, based on an older commit 7ade8c87). The first patch carried a stale revert of "archive through the library door" work, so the merge took only the real parts. Per the transcript: "without the stale revert of the archive-through-the-library change its first patch carried, plus the reviewer's conditions".

Behaviour and shape (from the commit message):
- DownloadJobSnapshot (Core) holds progress, done and one failure (kind and words). No file URL; `savedFile(for:)` stays the one file answer. DownloadJobRows orders the Queue job log.
- Only the downloads door applies `.downloads` and `.downloadLine`: `AlbumDownloads.mirror(_:)` in Backroom/Backend/Downloads/Downloads.swift. (Earlier: LibraryMirrors.watch fed both.) LibraryMirrors.watch removed; OfflineDownloadManager calls `AlbumDownloads.mirror(self)`.
- LibraryState gets `case downloads([String: DownloadJobSnapshot])` and `case downloadLine(String?)`, with fields `downloads` and `downloadLine`; both listed in the change-kind set with `.addedToLibrary, .downloads, .downloadLine, .refreshed`.
- A batch's line clears in the same main turn as `.downloadBatchFinished` (after the rescan).
- DownloadAccessoryIDs moved behind the door (Backroom/Backend/Downloads/Downloads.swift). Eight screens drop `@ObservedObject` on the downloader.
- Tests: Tests/BackroomCoreTests/SongShownTests.swift and DownloadPhaseTests.swift build the job with one failure field instead of an error string. scripts/tests/one-state.test.sh gains door probes.
- Trailer: `Claude-Session: https://claude.ai/code/session_017c3W6rDZ9z88Kz7Dpgsw8Q`.

Shape of the final snapshot type (from the edit sequence in the transcript):
```
struct DownloadJobSnapshot: Equatable, Sendable {
    struct Failure: Equatable, Sendable {
        var kind: DownloadFailure
        var words: String
    }
    var progress: Double
    var isCompleted: Bool = false
    var failure: Failure?
}
```
Earlier versions had `error: String?` and `fileURL: URL?`; both were removed. `AlbumDownloadSummary.phase` now maps `if let failure = job.failure { return .failed(failure.words) }`.

Door wiring in Downloads.swift (as edited):
```
jobs.mapValues { job in
    DownloadJobSnapshot(progress: job.progress, isCompleted: job.isCompleted,
                        failure: job.error.map { .init(kind: job.failure ?? .notFound, words: $0) })
}
```
(The transcript shows this as a fix of an earlier broken mapping.)

one-state guard (scripts/one-state.sh) was changed: download jobs and the batch line may reach LibraryState only from `AlbumDownloads.mirror` (Backend/Downloads/Downloads.swift). The guard greps every Swift file except the door for `\.(downloads|downloadLine)\(` and fails with the message "Download jobs and the batch line reach LibraryState only from the downloads door". The `favorites|playlists|downloads|queue` apply-list in that script's comment was narrowed to `favorites|playlists|queue`.

docs/API.md (Downloads section) line replaced: "Job log: `jobs` (`DownloadJobSnapshot`, Core: progress, done, one `failure` with its kind and words; no file, `savedFile(for:)` is the one file answer; `DownloadJobRows.shown` orders the log), `batchLine`, `waitingBatches()` ...". Also docs/STATE.md: `LibraryMirrors` copies `FavoritesStore`, `PlaylistStore` and the player queue (download jobs and the batch line come from the downloads door, `AlbumDownloads.mirror`).

### Unit 2. Downloads door forgets a removed album's records (commit 15d0b5d6)

Added in Backroom/Backend/Downloads/Downloads.swift:
```
@discardableResult
nonisolated static func forget(ids: [String], moved: [URL]) -> [MediaItem] {
    let paths = moved.map(\.path)
    let all = ids + paths.flatMap(OfflineDownloadManager.remoteIDs(forLocalPath:))
    for id in all { OfflineDownloadManager.forgetDownload(remoteID: id) }
    for path in paths { OfflineDownloadManager.forgetDownload(localPath: path) }
    return OfflineDownloadManager.takeRetiredStreamRows(matching: all)
}
```
Purpose (from the commit message): "For LibraryState.remove (the library screens writer moves its direct downloader calls onto it). Remote ids are read from the moved files only, so a file the library did not move keeps its download." Trailer: No-test: same downloader calls the old OwnCopies.deleteAlbum made, gathered behind the door.

Request from the library-screens writer (session_017c3W6sPzywV95nXNbH79xD) that this session serves: `AlbumDownloads.forget(ids: [String], moved: [URL])`, called only from LibraryState.remove. This session said it would tell that writer the name once pushed. The library-screens writer confirmed "no file overlap" and that it pushes first or second; the name is in this session's commit, not yet pushed in the transcript. docs/API.md line added in this commit: "Forgetting a removed album's download records: `forget(ids:moved:)` (the album's song ids and the files the library moved; it forgets their remote ids, saved matches and retired stream rows, and returns those rows), called only from `LibraryState.remove`."

Note: the library writer's own API.md line (session A) says the call is "owed". Session A's remove(_:as:) still calls OfflineDownloadManager directly until this door lands.

### Unit 3. Door answers for album download screens (helper-door-answers; plan note committed)

Helper scope (from its brief in the transcript): make screens ask the Downloads door for an answer instead of working Core rules; a count must fall only when callers ask the door for a job done, not when the door forwards a Core function one to one. Loose ends named: AlbumRowDownloads.swift (AlbumDownloadHost and siblings), AlbumDetailView.swift (AlbumDownloadSummary: shown, fraction, phase, started, tap).

Plan written to docs/maintainability-map/pending/door-answers.md (commit "Downloads door answers: plan for the album control, job rows and launch start"):
1. `static func control(_ items: [MediaItem], started: AlbumDownloadPhase?) -> AlbumDownloadAnswer` (renamed from AlbumDownloadControlState by sed). One Core value in Core/Downloads/AlbumDownloadSummary.swift with `shown` phase, `fraction`, real `phase`, `tap` (start, cancel or confirm remove) and `settles(from:to:)`. Callers: AlbumDownloadHost, DockedDownloadButton, DockedDownloadGlyph (AlbumRowDownloads.swift) and AlbumDetailView's menu and both tap switches. Taps stay in the view (start and cancel also move the view's own started phase, for animation).
2. `static func jobRows(title: (String) -> String) -> [DownloadJobRows.Row]`, caller QueueTabView's Downloads section.
3. `static func startAtLaunch()` replaces `resumeAtLaunch() async`. Caller: ContentView's launch task, right after `MusicBackend.warmUp()` (which no longer starts AutoLibraryDownloader).
4. AlbumPresentation's `DownloadPlan.isPreviewOnly(track)`: `Song.previewOnly` is written and never read, so the field and both writes go.

Core value (uncommitted when the transcript ends, added in AlbumDownloadSummary.swift):
```
struct AlbumDownloadAnswer: Equatable {
    let started: AlbumDownloadPhase?
    let phase: AlbumDownloadPhase
    let shown: AlbumDownloadPhase
    let fraction: Double
    init(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) { ... }
}
```
Tests: Tests/BackroomCoreTests/AlbumDownloadAnswerTests.swift, four `@Test` functions: `nothingStartedShowsTheRealPhase`, `startedLookHoldsUntilDone`, `idleAlbumStarts`, `settlesOnlyWhenAStartedDownloadStops`. Examples of their expectations:
- a running song makes the album `.downloading`; with nothing started, `tap == .cancel`; `fraction == 0.75` for statuses `[.offline, .downloading(0.5)]`.
- a tapped album with `.estimating` keeps the spinning ring; a tap during it cancels; a started download that finished shows the check and `tap == .confirmRemove`.
- an album with nothing saved offers the arrow; `tap == .start`; skipped songs do not fill the ring.
- a started download that ends or fails settles; a download that just began does not.

Helper outcome: not in the transcript (its final report arrived as a user event that this session did not fetch). The UI wiring in the transcript shows AlbumDetailView edits (`{ tap in switch tap {`, `AlbumDownloads.control(songs.compactMap(\.item), started: downloadPhase).shown == .idle`) and removal of `downloadStatuses` and `AlbumRowDownload.statuses`.

### Unit 4. Single-song download through downloadBatch (helper-single-song; result not recovered)

Helper brief (from the Agent call): a single song download (`OfflineDownloadManager.downloadSong`) must go through `downloadBatch` instead of calling `download(...)`/`transfer` itself. Points the helper had to handle: destination (.favorites vs .library), `resolvedStreamURL`, the returned URL (`AlbumDownloads.file(for:)` needs it), the "not fresh / no songs" early fallback, and whether a single song refreshes and toasts like a batch. Put behaviour decisions in Foundation-only Core code with a swift-testing test written first.

What is visible in this session's own work: Core file Backroom/Core/Downloads/DownloadPlan.swift gained real rules replacing stubs (see Unit 9). Test file Tests/BackroomCoreTests/SingleSongBatchTests.swift (written with a `cat >` heredoc) with `catalog(_:host:)` helper and tests such as:
- `aLoneVideoSaysWhy`: one music video asked alone gives `DownloadPlan.loneRefusal([video], automatic: false) == DownloadPlan.previewText` ("only Apple's 30-second preview").
- `aVideoInABatchStaysQuiet`: a video inside a batch, two videos, a video in automatic mode, and a single song all give nil.
Red run: with stubs (`loneRefusal` returns nil, `tellsMissed` returns false) the tests were run to see failures (red.log); green run then used the real code.

### Unit 5. Helper "helper-fixed-waits" (commits 12000b91, 4fd7dfda, da7eb354)

Brief: CLAUDE.md forbids waiting a fixed time to cover timing bugs. Fixed waits are pinned in .swiftlint-baseline.json under no_delayed_call, no_timer, no_task_sleep (Chroma and Views/MCUI exempt). Task: (1) list every baseline entry into docs/maintainability-map/pending/fixed-waits.tsv with kind visual, debug, timing-bug or other; (2) replace timing-bug waits in files outside that list with real signals. Helper's final report (text in the transcript):
- The list: all 63 entries for the three rules. Counts: visual 9, debug 31, other 13, timing-bug 7, gone 3. (Counts after a later edit: the tsv was rewritten with line numbers in a column.)
- Commit 12000b91 (Playback): PlaybackCoordinator no longer waits 0.3 s before reading the system volume after becoming active. Edit as committed: the `try? await Task.sleep(nanoseconds: 300_000_000)` and `syncVolumeFromSystem()` line removed; `observe(\.outputVolume, options: [.new])` became `[.initial, .new]`; `self?.stopVolumeWatch()` added before `self?.startVolumeWatch()`. Commit: "Playback: read the system volume from its observation on return, not after 0.3 s ... No-test: the volume observation is AVAudioSession KVO, which only runs on an iPhone". Baseline entry PlaybackCoordinator.swift 197 drops.
- Commit 4fd7dfda (Artwork): three cover-download retry loops moved onto `Work.retry` with the same tries and waits: ArtworkStore.fetchRemoteArtwork (waits 400 ms, 400 ms), ArtworkLoader.uiImage and ArtworkView's remote retry (500 ms, 1000 ms, 1500 ms). The only behaviour change: a cancelled task stops between tries. Edit shape:
  ```
  _ = await Work.retry(waits: [.milliseconds(400), .milliseconds(400)]) { ... }
  ```
  Two text pins in scripts/tests/artwork-download.test.sh updated: `need "$art" 'return !outcome.isWorthRetrying'` and `need "$art" 'fetched = data.isEmpty ? nil : ImageStore.savableCover(data)'`.
- Commit da7eb354 (docs): docs/maintainability-map/pending/fixed-waits.tsv lists the 63 entries with kind, line text and current line numbers (the script filled column 4 from the file text). Timing-bug entries left (6): LyricClipRenderer and LyricVideoRenderer frame-poll loops (5 ms poll; rewrite needed), ArtworkView 6 s cover-file wait, ContentView 2 s and 6 s menu-heal backstops, PopupTransition 250 ms orphan sweep, Tour 0.55 s landing wait. Baseline entries to drop after the fix (7): NowPlayingProgressBars.swift 1912, Tips.swift 214 and 219, ArtworkStore.swift 193, PlaybackCoordinator.swift 197, ArtworkView.swift 204 and 260.
- Checks reported: each touched file passes parse; swiftlint with baseline clean on them; 23 of 25 related test scripts pass plus one-work.sh and artwork-download-one-path.sh; dead-link and saved-match fail only for lack of AVFoundation/Crypto on Linux.
- Phone checks listed: change volume with buttons while in another app, come back, the bar matches; covers that load on a slow connection still fill in.

Coordination: this session sent two messages (to session_017c3W6rdzq8eyWyxCVKbWZP-era threads writer and to the library-screens and covers writers) asking permission before landing PlaybackCoordinator (library-screens writer's file) and ArtworkStore/ArtworkView (covers writer's files). Replies: library-screens writer "cleared the volume change, so the helper's commit 12000b91 can land"; covers writer had not answered about the three cover-retry commits, which were to wait.

### Unit 6. Album-row download accessories and AlbumRowDownload cleanup (uncommitted, in progress)

- Removed `enum AlbumRowDownload { static func statuses(_ songs: [Song]) -> [TrackDownloadStatus] { LibraryState.shared.shown(songs.compactMap(\.item)).map(\.download) } }` from Views/Album/AlbumRowDownloads.swift. Call site became `let statuses = LibraryState.shared.shown(songs.compactMap(\.item)).map(\.download)`.
- Downloads.swift: `import Combine` and `import Observation` added after the first line; AlbumRowDownloads' `import Combine` removed.
- A debug trace helper `private static func trace(phase:shown:songs:)` in AlbumDownloadHost was simplified to compute `statuses` inside.

### Unit 7. QueueTab and Models cleanup (uncommitted)

- QueueTabView.swift: removed `private var downloadRows: [DownloadJobRows.Row] { DownloadJobRows.shown(AlbumDownloads.jobs, title: title) }`; the Downloads section now uses `let rows = AlbumDownloads.jobRows(title: title)`.
- AlbumPresentation.swift: `previewOnly: DownloadPlan.isPreviewOnly(track),` lines removed (two places).
- Backroom/Backend/Models/Models.swift: `var previewOnly: Bool = false` removed (Song). Verified no reads: grep for `.previewOnly` returned none.

### Unit 8. Launch start (uncommitted)

- MusicBackend.swift: `AutoLibraryDownloader.shared.start()` removed from `warmUp()` (which keeps `player.warmPreloads()`).
- ContentView.swift: `Task { await AlbumDownloads.resumeAtLaunch() }` replaced with `AlbumDownloads.startAtLaunch()`.
- Downloads.swift (door):
  ```
  static func startAtLaunch() {
      AutoLibraryDownloader.shared.start()
      Task { await OfflineDownloadManager.shared.resumePendingBatches() }
  }
  ```
  Also added in the door: `static func control(_ items: [MediaItem], started: AlbumDownloadPhase?) -> AlbumDownloadAnswer { AlbumDownloadAnswer(started: started, LibraryState.shared.shown(items).map(\.download)) }` before `cancel(_:)`.

### Unit 9. DownloadPlan real rules (uncommitted; replaces stubs used for the red run)

Stubs used in the red run (Core, Backroom/Core/Downloads/DownloadPlan.swift): `loneRefusal(_:automatic:) -> Notice? { nil }` and `tellsMissed(automatic:favorites:) -> Bool { false }`. Real implementations as committed in the working tree:
```
static func loneRefusal(_ asked: [MediaItem], automatic: Bool) -> Notice? {
    guard !automatic, asked.count == 1, let item = asked.first else { return nil }
    return refusal(item)
}

static func tellsMissed(automatic: Bool, favorites: Bool) -> Bool {
    !automatic && !favorites
}
```
The existing `refusal(_:)` helper and `Notice` type are in the same file. Tests: SingleSongBatchTests (Unit 4).

### Unit 10. Test and mutation edits (partly uncommitted)

- scripts/mutations.tsv: a row added for DownloadJobRowsTests: `Backroom/Core/Downloads/DownloadJobSnapshot.swift`, a planted line `return job.isCompleted ? 2 : 0` replaced with `return job.isCompleted ? 0 : 2`, test `DownloadJobRowsTests`, description "downloads: the job log lists running, then failed, then finished songs". Later replaced by a sort-order mutation on `($0.rank, $0.title, $0.id) < ($1.rank, $1.title, $1.id)` vs `($0.title, $0.rank, $0.id) < ($1.title, $1.rank, $1.id)`, checked by planting and running DownloadJobRowsTests.
- docs/maintainability-map/pending/downloads-screens directory removed with `git rm -rq` (the patches were applied as Unit 1).
- Tests/BackroomCoreTests/DownloadJobRowsTests.swift: pins moved to `failure?.kind == .notFound`, a finished-row check `rows.last?.job == done`; fixtures use `failure: .init(kind: .notFound, words: "gone")`.
- scripts/tests/one-state.test.sh: planted probes for the new one-state rule (snippet with `LibraryState.shared.apply(.downlo...` in a probe file).

### Unit 11. Hand-off and checks (not completed)

- The hand-off file docs/HANDOFF-2026-12-12-writer-7-threads-downloads.md existed on the branch (read at start); its new content was not written in the transcript.
- Checks run in the transcript: swift-parse, swiftlint with baseline (on changed files), `scripts/core-package.sh` (Core build), library-apply, library-write, library-commit, download-status-one-path, one-state.test.sh, code-map regenerate (Downloads loose ends: "Before: 11"), mutations-rows. Results in the transcript: library-apply and library-write invoked; their final pass/fail not shown in the text kept here.
- Environment setup (not a code change): the session installed the Swift 6.2.4 toolchain into /opt/swift via `scripts/ci-tools.sh` and a download from download.swift.org (run in background, log logs/tools.log), and ran `dpkg --configure -a --force-confold`. Record it so a redo knows the Linux toolchain comes from there.

## Other messages this session sent (for a redo's coordination)

- To the library-screens writer (session_017c3W6sPzywV95nXNbH79xD): forget door name and that it removes its own direct downloader calls once pushed; no file overlap confirmed by that writer.
- To the threads/downloads writer's previous session (session_017c3W6rdzq8eyWyxCVKbWZP) and to the covers writer: two asks before landing volume and cover-retry commits.
- Heads-up that download answers move behind the door in AlbumRowDownloads.swift, AlbumDetailView.swift (AlbumDownloadSummary lines), AlbumPresentation.swift (DownloadPlan.isPreviewOnly), QueueTabView.swift (job log); "I am not touching deleteAlbum".

## Reviewer rulings received (API reviewer session_017c3W6sGdEjFEVopgTnGmhW)

This session's transcript refers to "the reviewer's five conditions" for the download-screens merge and "the reviewer's conditions" in the commit message of c6b9a6a7 (one failure field; the feed moves into the door; one-state guard; batch line timing; DownloadAccessoryIDs behind the door). The reviewer's own messages are not in this session's assistant events (they arrive as user turns), so their exact wording is not recovered here. The conditions as this session applied them:
1. One failure field in the job value (done: `failure: Failure?` with kind and words).
2. The download feed moves into the door; one-state guard holds it (done).
3. Batch line clears after the rescan in the same main turn as `.downloadBatchFinished` (done).
4. DownloadAccessoryIDs moves behind the door (done).
5. The album control answer is one door call, not a forward (plan; the helper's final result not recovered).

## Not recovered in this transcript

- Final reports of helper-door-answers, helper-single-song (its result and any commit) and the gate1 result.
- Exact text of the reviewer's rulings (see above).
- The full text of docs/HANDOFF-2026-12-12-writer-7-threads-downloads.md (only its existence was seen).
- The final list of uncommitted files and their diffs at the moment the usage limit hit. Units 6 to 10 are reconstructed from edit commands; they may not all have been applied (the last test run's result is missing).
