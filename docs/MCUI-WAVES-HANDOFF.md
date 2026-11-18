# MCUI micro-agent waves: handoff (Nov 16 2026)

Read first: `~/.claude/tasks/ab/main-task.md` (task G + Stage 1) and memory `offload-reading-to-haiku`, `quiet-agent-returns`, `commit-per-fix`.
Repo: `/Users/ab/Projects/AppleMusicReplica`, branch `create-backend`. Never run git in `/Users/ab`.

## Goal (Stage 1)
MCUI mini bar visually testable on the phone: port Apple MediaCoreUI (iOS 27.0.1, dsc 24A446) mini bar code literally,
then put MCUI files in the target behind a debug flag and run `scripts/sign-install.sh`.

## The loop (owner-approved)
1. Lead (Opus) picks up to 10 functions, breadth-first: top-level UNREADs in Stage 1 files
   (`Views/MCUI/MCUINowPlayingView+MiniPlayerContent.swift`, `MCUINowPlayingViewController.swift`, `MCUINowPlayingViewModel.swift`,
   `MCUIMiniBarParts.swift`, `MCUIMiniBarModifiers.swift`, `MCUINowPlayingView.swift`). Go deeper only if it changes behavior.
   Skip runtime plumbing (metadata accessors, retain/release, loggers).
2. Lead pre-dumps asm, resolving forwarders/thunks first (functions that just `b`/tail-call: dump the target instead):
   `S=<scratchpad>; $S/venv/bin/python reverse/dsc-tools/funcdis.py MediaCoreUI <hex> > $S/d-<hex>.s`
   (venv: `python3 -m venv $S/venv && $S/venv/bin/pip install capstone`). Group tiny related functions into one file.
   **Split functions > ~300 lines into address ranges** (900-1000-line ones came back mostly UNREAD at medium).
3. Agents: `model: haiku`, `effort: medium`, background, max 3 tool calls: read the .s, write `$S/port-<id>.swift`
   (code + bare `// 0x<addr>` comments only, hook-enforced) and `$S/notes-<id>.md` (every finding in words), reply ≤3 lines.
   Lead copies the notes into `docs/mcui-notes/waveN.md` in the wave's commit (notes = progress; never drop them). Prompt gives field offsets/context in one paragraph. Cost ≈ $0.01 per agent.
4. Lead stays silent per returning agent ("n/N" at most); one summary at wave end.
5. Lead appends ports gated (`#if MCUI_UNREAD` ... `#endif // wave N`, one `// ---- <addr>: <one-line finding>` header each)
   to the owning file via a python splice, inside `git stash` / `git stash pop` so other uncommitted edits stay out.
   **Stage files by name** (a folder add once swept in untracked `MCUICAPackageView.swift`). ONE commit per wave.
6. Cost check: sum `usage` from `$S/../tasks/<agentId>.output` (Haiku $0.10 in / $0.50 out, cache write $0.125, read $0.01 per M).

Tools: `reverse/dsc-tools/` (untracked, local). `dscdis.py annotate()` stop rule now: continues past an early `ret` while a
forward branch targets beyond it; stops at `ret` past all targets, at a tail `b`, or at `pacibsp` right after a terminator.
`scripts/kfilter.py "<question>" "<cmd>"` (committed): Kios (deepseek-v4-flash-free, key in `~/.dsh/agent/creds.env`, needs
User-Agent) returns line numbers, script prints those lines verbatim. Agents rarely needed it.

## Commits so far
44189a7 VolumeControl init · d84f8be kfilter · 450d1af HostedContent init · 3328740 wave 3 · 031de61 wave 4 ·
dab3326 wave 5 · 8e63cc6 wave 6 · 27fc8c4 wave 7. Agent cost waves 1-7 ≈ $0.56.

## Behavior found (Apple's real logic)
- Tap mini bar -> `transition(to:animated: true)` unless tap is inside the 2 excluded tap areas (buttons). 0x1ce1852a4.
- Swipe: DragGesture(minimumDistance 50).onEnded: `translation.height < 0` -> transition(case 1, animated). 0x1ce185930.
- Width breakpoints: <594 pt -> 0, <640 -> 1, else 2 (0x1cdeef3ec); stored in a LazyState on change (0x1ce1522b8).
- Accessibility: trailing view priority 1.0 if an entry named "Center" (0x1cdff6670).
- HostedContent: init reads UserDefaults `nowPlayingSelectedContentID` (fallback `nowPlayingSelectedFooterButton`) -> selected,
  `nowPlayingLastSelectedContentID` -> default; withObservationTracking(.didSet) on a WindowProperties mode byte:
  mode 0x300 + default + nothing selected -> select(default, .layoutDependent); leaving it clears a layoutDependent selection.
  select() (0x1cdff8f38): early return if unchanged; if .explicit persists both keys + default; tail 0x1cdff9874 UNREAD.
  0x1cdeeeb38 = Optional ID **!=** (1 = changed). The wave-6 select port assumed `==`: recheck its withMutation polarity.
- LongPressManager (0x1ce037de8 / 0x1ce038a64): "press began" -> flag + MainActor Task (0x1ce1ff9b0, holds the delay);
  "press ended" -> cancel, send 2 on subject.
- viewWillTransitionToSize: model update only in coordinator completion. Player style 4 = `brk #1` (unreachable).
- MiniPlayerContentView init takes no args. Marquee logs "Marquee did appear as RegularContent".

## Next
- Wave 8 candidates: 0x1cdff9874 (select tail: displayed/subject), 0x1ce1ff9b0 (long-press task: delay), 0x1cdee8944
  (accessory ID lookup/sizing), 0x1cdebd834 (appear/disappear register), 0x1ce14305c, 0x1cdf79e04 (find real start),
  data @0x1e0169448 (initial content IDs), ranges of 0x1cded4854 (VC init, 1058 lines) and 0x1ce1b4094 (900 lines).
- Then: convert gated pseudo-Swift into real compilable code for the mini bar (inactive `#if` blocks must still parse
  once files join the target), wire our player -> NPVM, add MCUI files behind a debug flag, sign-install, owner compares.
