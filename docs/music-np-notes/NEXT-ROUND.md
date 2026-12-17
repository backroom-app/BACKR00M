# Next round: cheap and high quality

What this round cost: about 35 helpers at 110-230k tokens each, roughly 5-6M tokens. Most of each helper's tokens went into re-reading the brief, the plan, the notes and the class dump, then guessing the names other units would use. The result is about 40 files that pass a syntax check but have never met a compiler, joined by about 30 hand-made `...Source` protocols.

The rule for the next round: the compiler finds the problems, not the helpers.

1. Wire it up (me, no helpers, about 20k tokens). Apply WIRING.md. Give each `...Source` protocol a default implementation, so nothing traps. Point the IPA workflow at this branch (on workflow_dispatch, or by adding the branch to its list).
2. Compile on GitHub Actions (free in tokens). The IPA job's log is the error list.
3. Fix by error cluster (one Sonnet helper per cluster of about 20 errors in one or two files, given only the errors and those files, about 40k each). Repeat 2-3 until it builds; expect 3-5 rounds.
4. Only then do the work that needs judgment, one Opus helper each:
   - P2: the open/close sheet. It needs the UIKitCore read, and the Ghidra analysis is running.
   - The values the binary hides (DAT_ tables), dumped once by a Ghidra script I write (no helper).
5. Readers: Haiku only for raw decompile reading, at most 2000 lines each. No reader is needed for code that is already ported.

No new porting units until the app builds.

Blocker (manager, Dec 16): GitHub Actions on backroom-app/BACKR00M is stopped by billing, so step 2 cannot run there. The only build being set up is gliddd4/backroom-build, which waits on the owner. Until a compiler is reachable, only step 1 (wiring, done by hand) can go ahead; the fix rounds wait.
