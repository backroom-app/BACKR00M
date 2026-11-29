# Handoff: lyrics-tap (Nov 29 03:12)

## Goal
Overnight bug (docs/briefs/lyrics-tap.md, read it): on build 2:51am the owner tapped one spot 11 times in Now Playing lyrics and nothing happened; in Apple Music a tap on a lyric line jumps playback there. Prove from the phone log, test first if testable, commit each fix, never install (ask applemusicreplica-5c), report to relay ab-17 with SendMessage (owner asleep). Don't touch Library, Social, artist photos, downloads. You are now the Lyrics Tap chat.

## Owner's last 10 messages (word for word)
> Read docs/briefs/lyrics-tap.md first, then do the task it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
Only this file is committed. Proven from the phone log (pulled 3:06am, copy: /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/6b589201-9dc9-4aa2-bd4d-a090f02e1c04/scratchpad/phone/amr-touch.log):
- Build 2:51, session "07:51:12Z", t=181.5-195.2: 11 taps at about (320,485) hit the lyrics scroll content (PlatformGroupContainer in HostingScrollView, new player). No seek: song time kept running naturally (29.0s at t=200.8). Song "Better By Myself", 54 timed lines.
- A tap at (318,206) t=200.7, 0.5s after a header-button tap, did seek (to 26.48, a real line time). So the seek wiring works.
- All new-player lyric taps in the log (script /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/6b589201-9dc9-4aa2-bd4d-a090f02e1c04/scratchpad/tap2.py <log>): most do nothing. Successes: a 2nd tap 0.15-0.3s after a failed one (session 07:34:31Z: 426.81, 437.79, 536.54, 543.97, 638.74), right after a song change before meanings arrived (641.30, 645.08), plus 633.75 and 200.74.
- Not proven: why. The pane logs nothing, so we can't tell whether the tap handler ran.

## Next
1. Uncommitted, written by this chat: debug-only logging in AppleMusicReplica/Views/LyricsPane.swift (tap, hold, press began/ended, scroll phase, active line, pane frame, sheet/meanings) and Views/TouchLog.swift (each touch-down also logs the scroll view's state and presented screens). Passed scripts/app-typecheck.sh, swiftlint on both files, np-no-touch-trackers, one-enclosing-scroll. Run /verify (the context hook blocked it in the old chat), then commit those two files only, plain message saying what changed. Other dirty files belong to other chats.
2. Ask applemusicreplica-5c to install it; send ab-17 a short status (nothing sent yet): cause not found yet, logging build; owner to open lyrics while a song plays and tap about 5 lines in the middle, one tap each, a few seconds apart.
3. Pull the log (command in docs/HANDOFF-2026-11-29-installer-night.md). "lyrics press ... pressing=true" without "lyrics tap" = the gesture saw the finger and was cancelled; no press line = the touch never reached the line; presented=[...] or scroll animating/decelerating at touch-down shows a blocker.
4. Fix the proven cause; red test first if it can be tested in code (scripts/tdd-red.sh); Closes-bug trailer.

## Owner checks waiting
None given yet.

## Dead ends
- Not a wiring bug: onSeek -> player.seek works (seek at t=200.7).
- Not unsynced lyrics (all 54 lines timed).
- UIKit hit test lands on the lyrics scroll content, so no UIKit view or popover window sits on top at those points.
- Grep of the new player's folders found no extra tap gesture over the lyrics (only artwork tap, video tap, mini bar, scrubber marker, sideways skip pan).
- A follow-scroll in progress doesn't explain the 07:51 taps (over 4s after the last line change).
- Unproven guesses only: a TipKit popover tip on the first meaning line swallowing the first tap; gesture position offset by the player's matched geometry (weak: some low taps work). Don't fix on a guess.
- Simulator is banned by a hook; phone only.

## Repo state
Uncommitted:
     M .claude/skills/verify/launch.sh
     M AppleMusicReplica/LaunchHooks.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/LyricsPane.swift   (this chat)
     M AppleMusicReplica/Views/TouchLog.swift   (this chat)
     M docs/DEBUG-HOOKS.md
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? Stubs/*/arm64-apple-ios-simulator*.swiftinterface (6 files)
    ?? TIPS.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/
Not pushed: everything from d2221c67 up to 8d4664a2, plus this handoff.
