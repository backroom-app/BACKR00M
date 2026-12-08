# Handoff: social-stills (Nov 29 22:31)

## Goal
You are the Social chat only. Report to the go-between ab-17 (SendMessage), not the owner; first action: send ab-17 one line with your session name. Installer chat is applemusicreplica-5c (never install yourself). Owner wants Social to "look good... This is a social app, not a music library. Present things differently based on what they are." Stills only until the owner approves; then build with the app's own look, spacing and liquid glass (stills are reference only). Round 5 got "so messy" / "no love put into it" feedback before it; take hero moments seriously.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-social-rework.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- 5651b759 Debug hook AMR_HOME_PAGE=library|social|settings (compiled).
- cc281566 Social item pages use shared SettingsArtRow (new, SettingsSongRow now built on it) — compiled; installed by 5c as build 3:19am. The Library-style Social it belongs to (08897e57) is REJECTED by the owner; will be replaced.
- ba195335 TODO.md Social line holds all design decisions so far (read it).
- Stills (claude.ai artifacts, sources in /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/b3ab27c1-3049-444e-a33f-c55aefeef0f0/scratchpad): round 3 flow https://claude.ai/artifact/BU63tdGSnDnpAoCoVMQrz2 (social-flow-3.html, awaiting owner); next round https://claude.ai/artifact/PQB6hxLdX3gRphSajN4fES (owner: messy; school page liked, Settings liked); round 5 https://claude.ai/artifact/KcZHW5NXADPPYyWKkqsZC7 (social-round5.html) published, NOT yet looked at in a browser and NOT yet sent to ab-17.

## Update (chat applemusicreplica-31)
Round 5 checked in the browser, fixed (Inbox 4 reactions, podium B fits, NO stamp readable, profile friends line, Settings rows) and sent to ab-17 with the 7 questions. Source now: /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/84db84c5-26fc-47c4-8db6-25ea605b8143/scratchpad/social-round5.html. Waiting for owner picks.
Then (ab-17 relayed owner): TWO pages, Social = listening now + chats together, Inbox = reactions + recaps; order Library, Social, Inbox, Settings; no school card on Social. ONE link only from now on: https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z (source social-rounds/ in the scratchpad above; each new round goes on top as "Round N" + Latest tag, older rounds below as round5.html/round4.html frames). Round 6 sent to ab-17.

## Next
1. Open https://claude.ai/artifact/KcZHW5NXADPPYyWKkqsZC7 in the browser (claude-in-chrome), screenshot each section, fix anything broken or ugly (overlaps, cut text, podium B sign card). Republish the same file path (copy social-round5.html from the scratchpad path above; if the scratchpad is gone, read the artifact with Artifact read).
2. Send ab-17 the link with: three pages (my reading flagged: Social = listening now, Messages = chats, Inbox = reactions + recaps; order Library, Social, Messages, Inbox, Settings; school as a card at the bottom of Social), recap reveal A (cover spins in on album colour + confetti) / B (big words, record slides out of sleeve), podium A (glass steps on #1 artist colour) / B (gold/silver/bronze rings, dark), reactions without labels stamped on the cover in Inbox, school page without footer, Westview Top 50 instead of global, new stranger-profile idea (profile song + favorite four + mutual friends + school fame), Settings with only the school switch.
3. Wait for picks; still no building until the owner approves. Then build in Views/Social/ (replace the Library-style SocialView), Debug only, using shared pieces for basics (glass, fonts, accent), and ask 5c to install.

## Owner checks waiting
None on the phone that matters: build 3:19am has the rejected Library-style Social. Owner is judging stills only.

## Dead ends
- Making Social look like Library (rejected). Posts and public comment threads (no posts: everything is a listen; replies/reactions are private). Stories (never). Share on listens. Like counts. Inbox top-bar button. Gradients. Big avatars. Segmented reaction picker. Global Top 50.
- Headless Helium screenshot: the app has no MacOS binary at that path; use the claude-in-chrome tools instead.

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
    ?? docs/HANDOFF-2026-11-29-social-stills.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
    ?? scripts/hooks/__pycache__/
Not pushed:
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
    11cf00f9 TODO: landscape-and-back freeze on Library
    47a6ea65 Handoff: Pinned Library batch committed; landscape freeze to check next
    2bf8df5a Debug log lists the tab bar's parts and their frames whenever its frame changes, to find its visible glass
