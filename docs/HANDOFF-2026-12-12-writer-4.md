# Hand-off: fourth writer, Dec 12 evening (session_017c3W6pSJZdpeCjtefNoxQj)

Read with it: docs/HANDOFF-2026-12-12-maintainability-state.md, docs/maintainability-map/queue.md (end: the fourth writer's kickoff), docs/maintainability-map/mac-owed.md. This file says only what this writer left.

## Rules that changed today (main chat, owner)
- Nothing waits for a Mac: a push is held only by the local full gate, Gate and Mutations. IPA, Release build, pictures and app tests are read when they arrive; a red one is fixed forward first. mac-owed.md lists what still owes a Mac proof; add a line per landing that touches app code or a Mac list step.
- Two writers push to this branch. The Mac writer (session_017c3W6txyuBLMRdxiTsqUUg) owns .github/workflows, the Screens tools and the BackroomTests-to-Core moves it claims by message (first claim keeps a file). Fetch and merge before every push; keep both sides of appended lines.
- Up to five helpers at a time, each in its own worktree, on file-disjoint items; only the writer edits CLAUDE.md, TODO.md, scripts/gate/*.txt, scripts/mutations.tsv, .swiftlint.yml, queue.md, ledger.tsv and baselines.
- The repo's stop hook asks for a push at every turn end; the PreToolUse hook scripts/hooks/push-tdd-check.py (W00) refuses a push whose own commits fail tdd-check.

## Pushed by this writer (head d74425bb)
- First push: the pending stack and screens series, five proofs re-recorded, R22 (every nearest green ancestor), records; R15 records; R18 a+b; trick lint (replaced later); W0 (cancel-in-progress false); R6 (.mirrored); W00 (push hook); W8 (core-package steps first); Z7 a,c,d + X7; R20 (probe table test); R22 hash-order guard; six narrow lint rules; R16 + R17 a,b (symbol graph); Z5/Z6 (8 rows); the bug branch landing a1bedc19 (exactly 1fa4d497); mac-owed.md; the push hook's ci-last-green fix.
- dcec60b7 lacked a Test-edit; the main chat rewrote its message with the owner's OK (old a72d94f7, new 7bc4c46b). Never push anything descending from the old dcec60b7.
- Local full gates: 96ced55c, edcaa43d, a72d94f7 (= 7bc4c46b tree) and a1bedc19 all 0 failed.

## Not yet read on GitHub
- Gate, Mutations, IPA, Release on 7bc4c46b and later heads (runs were cancelled until W0; the Mac writer has since changed the workflows).

## Next (main chat's batch plan of 17:30, adjusted)
- R23 (Notice must-not-compile cases; the Notice type came with the bug landing). B3: Z3 with what is left of R6, then R19 (probe files as test paths), Z8. B4: R10, X1 + X9, Z10. Then lane L: T5 in two parts, Z2 in three steps, U5 rest, X8. Y3 widened (tdd-check.sh `*$f*` match and `--no-merges`). R5: record the number and the gap lines (decision 3 of 17:30).
- Open question for the main chat: no_writable_key_path_cast misses `as? Swift.ReferenceWritableKeyPath` (fix: `(Swift\s*\.\s*)?`).

## Tools in this container (gone with it)
- zsh, swiftlint (needs LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib), Swift 6.2.4 in /opt/swift (download.swift.org ubuntu24.04 tarball); scripts/ci-tools.sh needs `dpkg --configure -a --force-confold` first if zsh's config prompt stops it.
- The proof replay (cherry-pick a helper's commit, re-record every red proof it adds on the new parent) and the message rewrite tool were scratchpad scripts; rewrite them from this description if needed.
