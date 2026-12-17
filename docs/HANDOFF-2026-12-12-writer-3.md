# Hand-off: third writer, Dec 12 evening (session_017c3W6sKFEyx7gdgLpJfRiZ)

Newer: docs/HANDOFF-2026-12-12-writer-4.md (the fourth writer).

Landed: both pending series were applied in the fourth writer's first push and the pending folder deleted; the patch text is in git history (the commit before that push).

Read with it: docs/HANDOFF-2026-12-12-maintainability-state.md (green bar, deletion rule, tools), then docs/maintainability-map/queue.md (the order; this commit adds R13, the Z2 conditions and R14 to R23 at its end). This file says only what this writer left.

## Pushed and green
- 6d38717a (head before this hand-off): R7 bfe68178, R3 09e7da25, harness static library fad63e97, R4 ee64640f, R2a/R2c (shelf)/R2d da07cdc5, R9 6d38717a. Green to the end: Gate 48993420515, IPA 48993420514 (Build, Package, Mac list 18 steps), Release 48993420493. Mutations not due. Screens 48993420476 red outside the bar (macos-26 leg: Z13's three port errors; macos-15 leg cancelled, no runner).

## Not pushed: two patch series in docs/maintainability-map/pending/
Both were checked to apply with `git am` on 6d38717a and to give exactly the trees this writer built. Apply, then delete the folder in the same push.

stack/ (20 commits, in this order): R13 (shelf hands out watch callbacks, no publisher; symbol-graph check that no member mentions Published; the apply sequence recorded at the parent and kept as a check), V1 move, V1+Y7 fix (scripts/tdd-check-green.sh: newest green ancestor, its whole scripts/ folder, AMR_TDD_ROOT set, fails on no range line; this is also R21 and most of R22), Y1 records, Z1 (one-state multiset, baseline 7), U6, U5 first part (-warnings-as-errors), U10, U2 checks, U4, U3, U9, Z2 step one (.downloadTagged, baseline 6), SongKey into Core (U2 move), X2, X5, X3, R1's leftover (AMR_GATE_LOGS, IPA uploads mac-gate-logs), the per-field observation check, R2b (LibraryFields).
Each commit's message says what was proven and how; every plant named there was run.

What to redo before pushing them (the main chat's 16:31 order changed push 2):
1. Push 2 now starts with R18 a and b (stand-in Combine publishes before it stores, like Apple's willSet; @Published sends the enclosing objectWillChange), then R13, R14, R15's records. So R13's sequence proof must be rerun on the corrected stand-in, with back-to-back sets of both favorites shelves. R13's LatestPair keeps the last value each shelf sent and never reads the shelves, as the main chat asked. The downloader's hop is DispatchQueue.main.async + MainActor.assumeIsolated; the main chat says use Work if one-work requires it.
2. Red proofs record their parent's tree. Inserting commits before a commit that carries a proof makes that proof stale: rerun scripts/tdd-red.sh for its test on the new parent (the replay script pattern: check out the commit's test, tdd-red, cherry-pick, copy the new proof in, amend). Proof-carrying commits in the series: R13, V1 fix, Z1, R1's leftover (gate-runner), R2b. The R1 and R2b proofs in the series are already stale (made on the old stack's parents); redo them in any case.
3. R22 also asks to run the check from every nearest green ancestor after a merge (there can be two); the V1 fix runs one. Add that.
4. Run the full gate in both modes before each push (the series touches gate.sh, a step list and tdd-check-green).

screens/ (7 commits, C0 to C6 of docs/maintainability-map/screens-brief.md), built by a subagent on 6d38717a; its full gate passed there (354 steps, 0 failed). Departures it reported: FirstLaunchView.shouldShow keeps the old expression in a private `needsShowing` (a lint baseline line would have changed); fail-reason details the brief left open are written in its commit messages; the one-second minimum of take.py's final wait is checked by nothing; the app code and screens.yml are compiled only by the Mac jobs; CLAUDE.md and TODO.md were not touched (a row for screen-marks.test.sh and a TODO line for the first Screens run are due). It lands as its own push when green (the main chat wants the first picture run's id, and which leg it came from).

## Decisions and findings for the main chat
- Z2 step one: .downloadTagged changes no shown state; the song arrives with the next reload's .albums, as before.
- R13 (e) (Apple Combine model program in the Mac list) not built.
- pstack install was refused by this session's permission check; decisions.tsv rows were kept by hand (in the series).
