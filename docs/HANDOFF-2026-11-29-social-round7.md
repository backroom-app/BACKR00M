# Handoff: social-round7 (Nov 29 22:51)

## Goal
Read docs/social-decisions.md first. You are the Social chat only. Report to the go-between ab-17 (SendMessage), not the owner; first action: send ab-17 one line with your session name. Stills only until the owner approves Social + Inbox and picks the recap reveal; then build in Views/Social/ (Debug only, app's own look and liquid glass), ask installer chat applemusicreplica-5c to install. ONE link for all Social stills: https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z — each new round goes on top as 'Round N' with the Latest tag, older rounds below unchanged as iframe files (round6.html, round5.html, round4.html).

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-social-stills.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Round 5 checked in browser, fixed, sent (c02e29f6).
- Round 6 (two pages: Social = listening now + chats, Inbox = reactions + recaps; order Library, Social, Inbox, Settings; no school card) on the single link, checked in browser, sent (3dc76d2b).
- Round 7 published as version 4 of the link and checked in browser: status checklist on top (ab-17's wording), Social with Instagram-Notes row (small round pictures + song bubble) and chats with no unread dots, Inbox as a vertical list (recap card on top, rows: picture, 'X reacted to your listen', song, small cover with the stamp), podium A used + B as variant. NOT yet sent to ab-17.
- Build source: /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/84db84c5-26fc-47c4-8db6-25ea605b8143/scratchpad/build7.py (reads social-rounds/index-v6.html + social-round5.html + r7.js, writes social-rounds/index.html). round*.html in /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/84db84c5-26fc-47c4-8db6-25ea605b8143/scratchpad/social-rounds/.

## Next
1. A local tweak is built but NOT published: wider note bubbles (song names were cut to 'Birds of a...') and a 5th note so the row reads as swipeable. Publish /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/84db84c5-26fc-47c4-8db6-25ea605b8143/scratchpad/social-rounds/index.html with Artifact url https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z (read it first: new chat), check the Social phone in Chrome (zoom on the notes row), fix if still cramped.
2. Send ab-17 the same link: round 7 is up (Social notes + chats without dots, Inbox list, podium A used / B variant, checklist on top).
3. Wait for approval of Social + Inbox and the recap reveal pick (A cover spins in with confetti / B record out of sleeve). Then build.
4. If the scratchpad is gone: Artifact read the link (path index.html, round6.html, round5.html, round4.html) to recover sources.

## Owner checks waiting
None on the phone; the owner is judging stills only. The round 7 checklist on the page: Done = reactions, school page, profile idea (rough), Settings, podium; Redo = Social notes row, chats with no dots, Inbox list; To pick = recap reveal A/B.

## Dead ends
- Big album covers on Social (owner: never asked for them, never again). Three pages Social/Messages/Inbox (wrong: two pages). School card on Social (rejected). Unread dots on chats (rejected, twice). Inbox as a grid (rejected). Multiple artifact links (owner lost track: one link only).
- Building round pages by string-slicing at indexes computed before inserting CSS broke the page once; build7.py computes indexes after the CSS insert.

## Repo state
Uncommitted:
     M .tdd/red/ebe228f0ded80fcd61db772b5a2971a7a3e6f79dc87694f8b6b3cbf9ceb7cdb0.txt
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-dots/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-29-social-round7.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
    ?? scripts/hooks/__pycache__/
Not pushed:
    3dc76d2b Social: two pages (Social with chats, Inbox), all design rounds on one link
    c02e29f6 Handoff: Social round 5 checked, fixed and sent to ab-17
    37d13739 Handoff: Social stills round 5, check it in a browser and send to ab-17
    ba195335 TODO: Social design decisions from the owner's still-flow review
    1f270001 Handoff: add the two messages still to send
    24faf1e3 TODO: Social to Settings freeze and three Library bugs
    1083d46a Handoff: dots freeze cause found, test written, three Library bugs queued
    c967d8be TODO: Social reworked to look like Library
    cc281566 Social item pages use the Settings song row and stacked name-and-text rows for comments and messages; Social See All and item pages use Library's small title and toolbar look
    89456e73 TODO: lyric tap logging is on the phone
    5651b759 Debug builds can open the Library tab on Library, Social or Settings at launch (AMR_HOME_PAGE)
    e8d7f08e TODO: lyric tap logging committed
    a0c88255 Debug log records taps, holds, presses, scrolling and the shown screens in Now Playing lyrics
    09c7dadb TODO: tapping a lyric line usually does nothing
    727c6f76 Handoff: lyrics tap, phone log findings and uncommitted touch logging
    8d4664a2 The bottom row keeps the music bar's edges and spacing when nothing is playing or the bar is docked
    21671e7a The bottom row ignores a music bar position left over from before the phone was turned
    ed8a137e Handoff: installer night, bug sweep findings
    aa92a6c0 Handoff: Social reworked to look like Library, screenshots and install next
    08897e57 Social (Debug builds) looks like Library: Listening Now, Inbox, Activity and Communities are tile grids under section headers with See All, long-press menus like Library's, and a settings-style page for each item with Play, a reaction, comments (100 characters) and Message
