# Handoff: social-draft-2 (Nov 29 01:08)

## Goal
Side chat (applemusicreplica-c4), reports to the go-between ab-17, not the owner. Two jobs: (1) Social tab draft, front end only with made-up data; owner "loves the draft". (2) Search close-swipe "small jiggle/catch right at the start" (likely keyboard drop in SearchView.pullChanged when the edge swipe begins, ~225 ms hitch in the 11:52pm log).

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-29-social-draft.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Social draft v3 (first round): https://claude.ai/artifact/M27sN4CtEydqvBw8zpbugV (kept as is).
- Social draft current: https://claude.ai/artifact/UM8k5oxysUsGnt7KCtHD6v version 4. Source: scratchpad of the old chat (/private/tmp/claude-503/.../fcfa8282.../scratchpad/social-tab-v4.html); if gone, use Artifact read on the URL and save the HTML. 7 phones: Listening Now (comment thread, preview for songs you don't have), Inbox + comments + chat, Profile (Her Mix, Message, match, listening sessions with no times, hearts, 62 mph drive badge, person menu open), Send to Friend, Communities as rooms (seed + artist rooms, trust by mutual friends shield), Block sheet with reasons, Nearby (anonymous cards; options A-D) + red Safety box (Nearby D, Life360, Snap speed filter / Lemmon v. Snap). Checked by running the script in node with a stub document (all phones fill, all taps) and headless Chromium screenshots (~/Library/Caches/ms-playwright/chromium_headless_shell-1243; don't pass a #hash URL, it hangs).
- TODO.md Social line updated (e526e72c).
- Build on the phone includes efcaceb5 (Search swipe lag) and 934241a7 (artist versions).

## Next
1. Send ab-17 this reply (my last send failed at the handoff): "Build has efcaceb5 + 934241a7. Owner checks: 1) swipe Search closed from the left edge 3-4 times: smooth, still a catch at the start? 2) Ye's page, deluxe album card, swipe: regular version there? Need: owner does check 1, then I pull the touch log and measure the catch."
2. After the owner swipes: pull Documents/amr-touch.log (xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination touch.log); read "search edge swipe frames" and "search mini bar" lines; prove the start hitch, then fix it with a red test first.
3. Social: apply further owner edits from ab-17 to the same v4 URL (publish with url after Artifact read).

## Owner checks waiting
Current build (from HEAD 797d8766): 1) Search left-edge close swipe smooth, start catch? 2) Ye's page deluxe card swipe shows regular version. (Not yet relayed: see Next 1.)

## Dead ends
- Patching the artifact HTML with python exact-string replaces: check quotes around JS string pieces; several asserts failed on a stray leading quote.
- Headless Chromium with a #hash URL hung for 2 minutes.
- Shell grep is ugrep: use /usr/bin/grep.

## Repo state
Uncommitted:
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_SwiftMedia_SwiftUI.framework/Modules/_SwiftMedia_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? TIPS.md
    ?? docs/HANDOFF-2026-11-29-social-draft-2.md
    ?? docs/MONETIZATION-PLAN.md
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
    ?? scripts/hooks/__pycache__/
Not pushed:
    797d8766 Move finished items from TODO.md to done.md
    a280f0d7 TODO: bottom stack layout to check on phone
    1b4506f6 Import audio and the page dots line up with the music bar's left and right edges and sit the same gap above it as the music bar sits above the tab bar, on every phone size (measured from the bars, one shared layout); gate blocks hand-set insets and gaps in floating bottom rows
    a62ae3dd Handoff: bottom stack layout (uncommitted work saved as a patch), ff4d99fa install pending
    d5f3a499 Handoff: Duplicate Finder progress, sample data, Bully answer
    b2c6b3e3 TODO: album version swipe approved; end stretch to check
    ff4d99fa Swipes at the first or last page only stretch a little (at most 24 points) instead of following the finger toward a page that isn't there; album version cards don't zoom out when there is no version that way
    d657a724 Duplicates page shows "Checking N of M songs" while it listens and "Looking for songs saved twice" before; the touch log lists skipped regular/deluxe pairs, each sound verdict and the result; Debug switch AMR_SAMPLE_DUPLICATES (or Documents/sample-duplicates-flag.txt) fills the sheet, page and review with sample duplicates
    a5011414 Gate blocks fixed temp paths in tests; three tests keep one cleanup for their temp folder
    d6603036 Tests build in their own temp folder each run, so two gate runs at once never share files
    408a9fa3 Hold-mid-swipe Debug hook is read from the environment variable AMR_HOLD_PAGER
    d8dfb704 Album version swipe works again: a left swipe goes to the next version everywhere except on a song row that has a delete or icon swipe action
    3922fbee TODO: Duplicate Finder built, owner to check
    04c113fc Duplicate Finder: Queue › Duplicates lists songs saved twice (sound-checked), checked copies are kept, Keep Selected / Keep Best archive the rest; a half sheet at launch lists what Keep Best would archive; Review swipes one card per copy (right keeps, left archives) on the shared page swipe; audio format reading shared by album quality and duplicates
    e526e72c TODO: Social draft with the owner's decisions and open questions
    40b22f54 Red proof for the sliding page title gate test (run against the code before 58b829cb)
    123f3b23 Red proof for the download ring test (old Library slider and Queue bar caught)
    cf63dbd9 TODO: album version swipe, sound-check duplicates and download copies
    dc03faa9 Album version swipe zooms out like the app switcher: each page is drawn taller while it moves, so the shrunk card shows more songs below and space above instead of a cropped window; Debug hook -AMR_HOLD_PAGER holds the swipe mid-way for a still
    d09eb4a4 Download version check compiles (song id read from the shared localID)
