# Handoff: speed-cache (Nov 30 08:01)

## Goal
You are the Speed chat (docs/briefs/cache.md, read it). It is your only task. Owner update relayed by ab-13 this morning: the album page opening slowly is ALREADY FIXED ("album page opens fast"), so skip it. Focus on: 1) artist pages take forever to load: cache them; 2) review the app cache for edge cases, like the user tapping before data is ready. Measure before and after with real numbers from the phone log. Status and questions go to ab-13 with SendMessage, short and plain. Bug fixes: prove the cause from the log or code, red test first (scripts/tdd-red.sh), plain commit message. Never install: ask applemusicreplica-7d, then tell ab-13 what to check. Do not touch Views/Social/*, UniversalButton.swift, HomePage.swift, LibraryView.swift, TODO.md (send ab-13 the exact change). When the list is done, tell ab-13 and stop.

## Owner's last 10 messages (word for word)
> Read docs/briefs/cache.md first, then do the task it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the installer chat (applemusicreplica-7d) installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat ab-13, not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
No code changed. Only this handoff is committed. Findings:
- Artist "before" numbers, from saved Nov 29 phone logs (.claude/skills/verify/evidence/*/touch.log, grep -a "timing artist\|artist page fetch total\|artist init"): first paint (iTunes songs/albums/videos) 61-290 ms; the Apple page part (banner, shelves) lands at 1.2-4.3 s, typically about 3 s. "artist page fetch total" matches "artist part page", so the wait is inside AppleArtistPageFetch.fetch (Backend/Search/CatalogProviders.swift).
- Code reading: fetch returns only after the web page AND artist facts (born/from) are in, plus the module bio when Apple has none, so the parsed page can wait on the slower extras. Which part is slowest is NOT measured yet.
- The artist page is already on the shared Store (SearchService.artistPages: 30 in memory, fresh 30 min, stale shown while refreshing, disk 30 days). OnlineArtistView.init reads memory only, so after a relaunch the first frame is blank until the disk read in .task. ArtistPageLink.warm preloads from the Library artist list.
- Possible edge bug (code only, not proven on phone): fetchArtistContent throws when all three iTunes parts fail even if the Apple page landed, so that page is never saved.
- Log shows "artist init cached=false" about 25 times in one instant (Similar Artists builds every destination early); cheap, noted only.

## Next
1. Send ab-13 (the send was blocked by the 200k hook): "Speed chat: got it, dropping the album page; focusing on artist pages and the cache review. For the record, no changes made: old phone logs show two-version albums like Bully build twice as long as others (155 ms vs 76 ms typical) because the hidden second version is built during the open. Say if the owner wants that after all." ab-13's address: uds:/tmp/cc-socks/46983.sock (or the name ab-13).
2. Spawn one Sonnet read-only helper (use the subagent-brief skill) to review caches for edge cases: screen reads a cache before it fills and never updates; tap before data ready does nothing or opens the wrong thing; failed/cancelled/empty load saved or overwriting a good copy; clearly wrong keep times; two loads racing. Read docs/STORE.md; skip album open speed and the fenced files; at most 8 traced findings, 60 lines.
3. Add Debug timing lines (amrTimingLog) in AppleArtistPageFetch.fetch for web page, parse, facts, bio. Likely fix: publish the Apple page as soon as it is parsed, then fill facts and bio (testable: order of publishes). Commit, ask applemusicreplica-7d to install, pull the log, compare with the numbers above.
4. Fix the proven cache edge cases, red test first, one commit each.
5. TODO.md lines to update at the end (send to ab-13, don't edit): "Artist pages take forever to load: cache them" and "Review the whole app cache...".

## Owner checks waiting
None given yet.

## Dead ends
- Phone was unavailable at 7:57am (devicectl: tunnel failed), so no fresh log; use the saved logs above. Pull command is in docs/HANDOFF-2026-11-29-installer-night.md (use --device, destination in your scratchpad; Bash timeout max 60000).
- Album page speed: dropped by the owner. Don't restart it.
- zsh: quote --include='*.swift'.

## Repo state
Uncommitted (none from this chat; other chats own these):
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Views/HomePage.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/Social/SocialChatPage.swift
     M AppleMusicReplica/Views/Social/SocialInbox.swift
     M AppleMusicReplica/Views/Social/SocialSample.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M CLAUDE.md
     M TODO.md
     M gate.sh
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
    ?? AppleMusicReplica/Views/FloatingCircle.swift
    ?? Stubs/*/arm64-apple-ios-simulator*.swiftinterface (6 files)
    ?? TIPS.md, docs/MONETIZATION-PLAN.md, docs/briefs/, ota/*.bak, scripts/hooks/__pycache__/, scripts/tests/floating-circle*
Not pushed:
    ee0fd1bd and earlier Social / grid-name commits (not this chat's)
