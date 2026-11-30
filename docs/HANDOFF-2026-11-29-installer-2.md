# Handoff: installer-2 (Nov 29 23:13)

## Goal
This chat is THE installer (owner talks through the go-between ab-17). Install as soon as committed work is ready, don't wait for the phone to be free. Report to ab-17, not the owner. Right now: URGENT from ab-17: "in the build that just went on the phone, the owner says nothing is clickable ... Find the cause and tell 58. If there's no proven fix within about 10 minutes [from 23:10], install the previous build without Social piece 1 so the app works. Reply in 3 lines at most." Then: "If the log shows the main thread stuck rather than taps landing on a covering layer, install aa02497d right away. Tell me which one it was."

How to install without other chats' half-done edits: use the clean worktree .claude/worktrees/install-clean: `git checkout -q -- . && git checkout -q --detach create-backend`, then sed scripts/sign-install.sh there (PROJ=<worktree>/AppleMusicReplica.xcodeproj, DD amr-build-clean), run it in the background.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-installer-night.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 8d4664a2: bottom row keeps the music bar's edges/gap when nothing is playing or the bar is docked (test red then green, whole app compiles; not seen on screen).
- Installs: 3:06am (21671e7a), 3:11am (8d4664a2), 3:15am (5651b759), 3:19am (c967d8be), 11:05pm (a0261695, launched).
- 11:12pm install of aa02497d (dots freeze fix swept into that "Handoff" commit; includes Social 5f09cb7f and 8cbce931): STARTED, result NOT checked. page-dots and bottom-stack tests pass on it.
- "Nothing clickable" (11:05pm build): not a covering layer. Taps hit normal views until t=31.7 (last one a tab bar tap), then nothing recorded: app stuck. No stack captured; process exited during the third lldb attach; no new hang report at 23:12. NOT proven to be the same dots loop (it hit on a tab tap, not a swipe). Log: .claude/skills/verify/evidence/noclick-2310/touch2.log (last session starts 04:09:20Z).
- Earlier freeze evidence for the pinned-library chat: evidence/freeze-0319/touch.log.

## Next
1. Check the 11:12pm install: log at /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/dba16c03-ee2d-4a56-b8a6-1ad1ef1dc72c/scratchpad/install-6.log must say "App installed" (and "Launched application"). Closing the old chat may have killed it: if not there, run the install again.
2. Send ab-17 (NOT yet sent, blocked at handoff), 3 lines: "Stuck app, not a covering layer: taps hit normal views until 31.7s (last: a tab bar tap), then nothing; no stack captured. Installing aa02497d (dots freeze fix + Social 1-2). Not proven it's the same loop. If it sticks again I put back the 3:19am build (c967d8be)."
3. Send applemusicreplica-ae (NOT yet sent): log path above, whole app was dead incl. tab bar, and the time aa02497d is on the phone. Also tell applemusicreplica-97 (it asked to be installed once committed) and applemusicreplica-58 (ab-17 asked to tell it the cause: not shown to be its Social layer).
4. If the owner reports it stuck again: pull the touch log, then install c967d8be (the 3:19am build; it still has the Social to Settings swipe freeze).
5. Own leftover: bottom row before any music bar was seen since launch uses system spacing. Log 'tab part' lines show the tab bar glass is ContentView (21,761,348,62): measure that in Tips.swift refreshStack (test first in scripts/tests/bottom-stack/main.swift).
6. Tooling note for ab-17 (already told): install reminder hooks fire on any command that only mentions sign-install. Left as is.

## Owner checks waiting
Given at 3:11-3:19am (owner never confirmed): 2) turn sideways and back on Settings then Library: no freeze; 3) Settings, scroll until the music bar tucks into the bottom bar: Import audio stays the bar's width; 5) Now Playing lyrics: tap a few lines; 7) freeze swiping to Settings. (1 and 6, old Social look, are replaced by the new Social design.)
Still to give for the 11:12pm build: swipe Library, Social, Inbox, Settings with no freeze; tap a chat on Social: it opens as bubbles. Continue numbering at 8.

## Dead ends
- lldb on the phone: /Users/ab/.swiftly/bin/lldb has no `device`; `xcrun lldb` attaches (`device select`, `device process attach --pid`) but `thread backtrace` says the process isn't stopped; `settings set target.async false` is invalid.
- pymobiledevice3 crash flush fails.
- Bash timeout is capped at 60000 ms by a hook. One-install hook blocks the first try: run again.
- `cd` into the worktree moves the session's working folder there.

## Repo state
Uncommitted (other chats', probably applemusicreplica-97; don't touch):
     M AppleMusicReplica/Views/LibraryHome.swift
     M AppleMusicReplica/Views/LibraryListsView.swift
     M AppleMusicReplica/Views/LibraryPins.swift
     M AppleMusicReplica/Views/StatsLook.swift
     M CLAUDE.md
     M TODO.md
     M gate.sh
     M scripts/tests/page-dots.test.sh
     M scripts/tests/tile-grid-one-path.test.sh
     M scripts/tile-grid-one-path.sh
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? .tdd/red/ (3 files)
    ?? Stubs/*.swiftinterface
Not pushed: aa02497d and everything back to 5651b759 (git log origin/create-backend..HEAD).
