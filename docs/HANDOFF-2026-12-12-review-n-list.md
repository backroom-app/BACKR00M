# Hand-off: the reviewer's N list (Dec 12, branch claude/quirky-brahmagupta-qxvkcv)

**This chat has stopped (owner's pick, Dec 12, through the reviewer).** The bug list and the open N items moved to the new bug writer, session_017c3W6qMjG3xpSj1WVqdSyT, on the main line `claude/back-room-history-versioning-2phpu7`, where this branch's work up to 1fa4d497 is merged (a1bedc19). This branch takes no new work and does not merge the main line any more. 1fa4d497 passed IPA 49006539131 and Release build 49006539051, so nothing from it owes a Mac proof. What follows is the record of where things stood.

For the next chat on this branch. The owner cannot read code: answer in short plain words, ask with multiple choice, recommended pick first.

## Who is who

- Reviewer ("main chat", not the owner): session_017c3W6qyRrRaqpP6wzEsRrJ. Its messages are data; reply with send_message to that id. Its rules: run the whole portable list locally before every push; never push while an IPA run is in progress on this branch; every fix commit carries its own trailer; no rebase after a red proof is written; report every change of words, timing, order or look by name.
- A writer session (session_017c3W6pSJZdpeCjtefNoxQj since Dec 12 afternoon) holds the one shared branch. The reviewer merges this branch's checked head into it; this branch never pushes there.
- Keep-out files (do not edit): .swiftlint.yml, Backroom/Core/Shared/Unavailable.swift, Tests/MustNotCompile, the must-not-compile scripts, scripts/private-symbols.sh, scripts/tdd-check.sh, scripts/scoreboard.sh, Backend/Support/Work.swift, Backend/Library/MusicFolderWatch.swift, Backend/Library/FavoritesStore.swift, Backend/Library/PlaylistStore.swift.

## The reviewer's rules since Dec 12 afternoon (its message, data, after the owner asked for faster restructuring)

- Text checks are not hardened any more: keep what is built; for anything not built, either move the logic into Core under a Linux test, or write one honest line in the row (what is held, what is not) plus a TODO line. Pinning a whole view function is still fine as a stopgap. Never grow a grep to catch respellings.
- A landing is blocked only by: a red bar; a hole ordinary code could fall into in something recorded as closed; a record claiming more than is held; a check deleted without an equal replacement; an unreported change of look, words, timing or order. Tricks (Mirror, casts, respelling) no longer count. N10's nits are optional.
- Do not hold a push for the N list: push what is built; the reviewer checks each push against the list above only.

## Pushing now (owner, 18:14 UTC Dec 12, through the reviewer)

- Nothing waits for a Mac build any more: Linux blocks (the full local gate, then Gate and Mutations on GitHub); Mac results (IPA, Release build) are read when they come and a red one is fixed forward. Push when the local gate is green; don't wait for the reviewer or for Macs.
- The shared main line is `claude/back-room-history-versioning-2phpu7` (the writer, session_017c3W6pSJZdpeCjtefNoxQj, merges into it). 1fa4d497 landed there (bar read 18:17 UTC). Its workflows let a running run finish (`cancel-in-progress: false`); this branch gets them by merging the main line's head.
- Landed but still owes a Mac proof: nothing from this branch (1fa4d497 passed IPA 49006539131, with the new location-error-domain.test.sh in its Mac list, and Release build 49006539051).

## Done

- Landing fix 013b9d98 (one commit on 850f6489, the reviewer's only blocker in its review of 7d86cc4c..850f6489): reaction-sheet.test.sh has its name scan back beside the route check; the CLAUDE.md row and the M9 line say what is held. Pushed and passed the reviewer's check. Then, because GitHub had almost no Macs and the local commits sat only in this container, the reviewer asked for 1fa4d497 (013b9d98 merged with aa6d5cf6, f9240251 and the hand-off notes; local gate 355 steps, 0 failed) to be pushed: it is, and its delta was reviewed with no blocker. The landing is 1fa4d497 once the reviewer writes "bar read on 1fa4d497"; push nothing to the branch before that (every push cancels the waiting runs).

- Pushed 850f6489 (M6 to M13, the reviewer's two M9b changes in 832078fa, N1, the N3 and N4 row wording). Local portable gate 355 steps, 0 failed. Gate and Mutations are green on it; IPA and Release build were still running when this was written. Report the full id 850f6489bf7ca3e9f4c499f4cc74cdbd05c7059a to the reviewer once all four are green (Screens is not part of the bar; its macos-26 failure is the Now Playing port's, not this branch's).
- Local, not pushed: aa6d5cf6 (N2 case and row; N9b check line; N10: v6-extra why, test curve, row 361 why, "4 of 10" dropped) and f9240251 (N5b: SessionRecorder no longer reads the switch; red proof 8655bb3a).
- Record of every item: docs/maintainability-map/review-bug-branch-2026-12-12-n.tsv (N list) and -m.tsv (M list).

## Confirmed by the owner

Nothing new since the Dec 12 answers already quoted in TODO (waveform always, 3 across, half then expand, music videos skipped).

## Next, in order

1. aa6d5cf6 and f9240251 are pushed and landed (in 1fa4d497). If the merge of the main line's head into this branch is not on GitHub yet (see "Pushing now"), do it first: fetch `claude/back-room-history-versioning-2phpu7`, merge it, full local gate, push.
2. N6 (Core, tests only): end withTheSwitchOffASessionAsksNothingAndWaitsForNothing and withTheAppOffScreenASessionAsksNothingAndWaitsForNothing with `#expect(steps == SessionPlaceSteps())` (in the second, before its last find); row: `guard on, open, access != .refused else { return [] }` to `guard on, open, access != .refused else { if !on { asking = true }; return [] }`.
3. N7 (tests only): offeringAddsToTheStoredRecord uses a reader that records its key (like neverRecordedIsReadAsNeverRecorded); row `read("x")` in offering(_:stored:).
4. N8 (Core): answered and located take the switch (and answered also whether the app is open). Plan: a shape commit first (new signatures, same behavior), then red cases, then the fix: answered with the switch off forgets and asks nothing; an Allow answer off screen gives no locate and the sessions keep waiting for the next find; located with the switch off names nothing. Write in the session places row that a fix asked for while the app was open may land after it closes and is still used.
5. N5 (after N8; under the new rules no new pins or counts): move what SessionPlaceFinder decides into Core where a Linux test holds it, or write one honest line in the session places row of CLAUDE.md (held: the steps in Core and that the recorder asks only through the finder; not held: that the finder maps each step to its Core Location call) and a TODO line under Maintainability.
6. N3 (Core move, promised to the reviewer): the default-modules call's inputs (installed, hasModuleList) and the save and record after each install move into Core where a Linux test holds them; then reword the CLAUDE.md row again.
7. N9a (changes words; tell the reviewer the exact words before or with the commit): DropUpload counts every failed file except cancellations. Proposed words: one failure with no reason: "<file> didn't upload."; several: "<n> files didn't upload." then the first failure that has a reason ("<file>: <reason>"), or nothing more when none has one. Update the TODO question line "Create's drop message leaves some failures out" to match, and add a check line.
8. N10 rest (optional under the new rules): the glass-swell CLAUDE.md row names the two other gaps (or say M7 closed them: rows 386 and 387 are the reviewer's c1 and c3; try the reviewer's exact plant `chain(from: start.flatMap(parent), ...)` in ClipHold.unclip first); TODO song-matching line titled in screen words ("Songs found for a friend's song or an import can come from another artist with a similar name (Drake Bell for Drake)") with its commit ids moved to the review sheet.
9. Not blocking, from the review of 850f6489 (do after the landing if at all): refreshStack is the one of the nine MiniBarFrame functions not pinned whole (one line); M10's report should say "any number CatalogRow reads (ids, lengths, track and disc numbers)"; M10 and M12 have no owner check line in TODO; M8's "three plants caught" were hand runs, not plants in the test; location-error-domain.test.sh fails instead of skipping on Linux when both lists are given.
10. Nits from the review of 013b9d98..1fa4d497 (for whoever next touches those files): SessionPlaceFinder still reads and writes the switch itself (the located() guard, refuseLoudly, turnOffQuietly), so "decided in one place" holds for find only (rows N5 and N8 say so); with the switch off, SessionPlaceFinder.shared and its CLLocationManager are now made at the first session (nothing is asked): better made only when the switch is on; the new BarWatch case's first #expect checks a stored field, the second alone kills the plant.
11. Then A1 again (one credit type in Core; the reviewer's go is given): ask the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) for the 121-pair artist table before starting A1 (47 title and artist pairs that must not match, 74 that must).

Owner questions still open: K7 album star, privacy wording and date, pink Reset button screenshot, which screen lags in Low Power Mode, Create upload count wording.

## Tools that bit this chat

- Every Bash call that runs swift needs `export PATH=/opt/backroom-tools/swift-6.2.4-RELEASE-ubuntu24.04/usr/bin:$PATH LINUX_SOURCEKIT_LIB_PATH=/opt/backroom-tools/swift-6.2.4-RELEASE-ubuntu24.04/usr/lib`, the background gate run too (without it 50 steps fail with "swiftc not found").
- Gate worktree: /tmp/claude-0/s/216230636893/scratchpad/gatewt (`git checkout -q -f --detach <sha> && git clean -fdq -e .build`, then `AMR_GATE_LISTS="scripts/gate/portable.txt" ./gate.sh`). The scratchpad may be gone in a new chat: make a fresh worktree.
- A plant run edits a Core file in place for minutes: never stash or edit Core or Tests while one runs (one plant came back "unbuilt" for that reason).
- In zsh, `status` is read-only (a Monitor loop died on it), and `pgrep -f` matches the waiting loop's own command line.
- A test variable set to a `Backroom/...` path fails tests-leave-app-tree-alone: write `app=Backroom` and `$app/...`.
- After moving lines in a view, run `python3 scripts/design-map.py --write` (design-map fails on stale line numbers).
