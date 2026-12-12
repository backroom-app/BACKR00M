# Hand-off: maintainability work, state on Dec 12, 03:05 UTC

The plan, the order of work and every unit's record live in `docs/HANDOFF-2026-12-11-maintainability.md`; this note is where the work stood when this chat filled up. Branch `claude/back-room-history-versioning-2phpu7`, single writer, reporting to the main chat (session_017c3W6qyRrRaqpP6wzEsRrJ) with send_message when a unit is green, when blocked, or when a decision is the owner's.

## Done
- Units 8 (Mac list), 0c, 8b (swift-crypto on Linux, head 1cc0efd2) and 0d (review of 0c) are written. 0d and the private-symbols evidence commit were pushed at 03:03 (head dc88b1b2); its Gate, Mutations and IPA runs were running.
- 4a95881f: `timed()` counts the test thread's CPU time (8b's Gate failed on a busy runner). Its own Gate failed at the test-first check (a tests-only commit under the old rule); 0d's rule clears it (local tdd-check on the 0d stack passes).

## Waiting to push (local, after dc88b1b2 is green)
- 6e178058: SessionArtists ties sorted A to Z, red proof 63f961b4.
- b531f550: Spotify playlist links only from spotify.com and its subdomains, red proof 4e9ce597.
- Push them together, Gate and IPA (interim bar) green, then report.

## Next, in order (main chat, Dec 12)
1. Report 0d to the main chat: the private-symbols lines the Mac printed on dc88b1b2 (first instructions of `__UIRectEdgeFromDirectionalRectEdge`, "exists in / gone in" lines and the "landscape" strings for `__UIEnhancedLandscapeEnabled`). Watch the 900 s limit: the step took 806 s before the evidence was added.
2. ItemDelta answer (already worked out): removal offsets come from `CollectionDifference` and point into the original list, unique; a repeat is corrupt input, so it gets defined behavior and a test (main chat decides).
3. Gate time unit: swift-crypto is compiled in core-package, core-package.test.sh, history-core, apple-store-lookup, store-restore, lantern and trackerkit. Target: once per gate run, Gate under about 8 minutes (it was 12 min 52 s on 1cc0efd2, 7 min 45 s on 4a95881f, 4 to 6 before 8b). Idea: gate.sh builds one shared Crypto library in a per-run folder and hands it to the steps.
4. Port `_UIRectEdgeFromDirectionalRectEdge` from the printed instructions (own unit, app code); the `_UIEnhancedLandscapeEnabled` decision is the main chat's.
5. 9c step a (generator + one full sweep, numbers only), 9b, the burn-down list from the 0d review, 9, 10F, 10A, 10B, 11, 12, 13.

## Notes
- The pstack skills (cursor/plugins) are copied into `~/.claude/skills` of this container only.
- Linux tools: prefix commands with the Swift 6.2.4 PATH from the main hand-off.
