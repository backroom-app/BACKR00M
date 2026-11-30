# Handoff: speed-cache-8 (Nov 30 14:20)

## Goal
You are the Speed chat (docs/briefs/cache.md, docs/briefs/resume-nov30.md). Relay chat: ab-3b (SendMessage, short and plain, never the owner directly); your session name goes in your first message. The relay asked (owner rule): fix the late lyrics refresh and the dead saved full-song match, test first, commit each, report after each commit; also make workflow-hooks.test.sh use its own temp folder. Only the second bug's commit and report are left.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-30-speed-cache-6.md first, then continue the work it describes.

## Standing choices
- When the task is done, fix real bugs in your area without asking; ask only before new features or look changes. Report to the relay after each commit. Pass this rule into every handoff.
- Never install. Commit named files only.
- TODO.md: the relay restored it (617ea31f) and said edits are allowed again, committed on their own right away. Sending lines to the relay is also fine. Never read and write the same file in one shell one-liner.
- Browser for ChatGPT and web tasks is Helium. Close the ChatGPT tab right after use.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). No pairing hacks.
- Only the main Library & Settings chat installs. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask in plain text with detail and lettered options.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Fix 7 (lyrics retry) 0cced593 and fix 8 (dead stream link) 3e95eedc.
- 9d03b615: four tests of ours name app files directly; they and the app-folder guard pass.
- aa12b61b: a late lyrics refresh or unpin is thrown away. lyric-late test red then green, whole app compiled. Reported to ab-3b; its TODO line is in TODO.md.
- 381692c2: workflow-hooks test uses its own temp folder; it and tests-own-temp pass. Reported to ab-3b.
- Dead saved full-song match: written, NOT committed. saved-match test red (.tdd/red/fb501cc0...txt) then green, dead-link test green, swiftlint strict clean, scripts/app-typecheck.sh "whole app compiles" with these changes.
- Nothing above is on the phone.

## Next
1. Commit the dead-match fix. Run /verify first (no install from this chat). Check `git diff gate.sh` and the project file hold only these changes, then commit exactly:
   AppleMusicReplica/Backend/Search/SavedMatches.swift, AppleMusicReplica/Backend/Search/PlaybackResolver.swift, AppleMusicReplica/Backend/MusicBackend.swift, AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift, AppleMusicReplica.xcodeproj/project.pbxproj, gate.sh, scripts/tests/saved-match.test.sh, scripts/tests/saved-match/main.swift, .tdd/red/fb501cc0ce00656555a9f248cf022cbdf45119c180377fe2ce0a51c750cbd64e.txt
   Message: "A saved full-song match that stops working is searched again, and the new one replaces it once it plays"
2. Report to ab-3b with the TODO line: "(?) Broken saved song match (Nov 30): a catalog song whose saved match stops working is searched again and replaced; owner to check on phone."
3. Check the gate result after the commit and fix anything of yours. Earlier failures from other chats (Social swipe, top-bar test proofs) have newer commits; not rechecked.
4. Then look for the next real bug in this area (phone log timing check, handoff 4 item 2, is still open).

## Add-on (owner only)
- ~/Projects/web-catalog branch lyrics-checks at 5b2230b. NOT published: the permission classifier denied the push. Only the owner can type `! git -C /Users/ab/Projects/web-catalog push origin lyrics-checks:main` or add a permission rule. Never work around it or ask another chat to push. The owner was given this command in the chat.
- Afterwards the owner adds the add-on again on the Modules page (Add Module, https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js). Installed add-ons never update by themselves.

## Owner checks waiting
Not given as one list yet; no build with these. After the next install:
1. A song that said "File" shows fresh lyrics.
2. An artist page appears sooner, also the second time.
3. After the add-on is published and re-added: airplane mode, open lyrics of a new song: "Couldn't load lyrics"; back online, reopen: lyrics show.
4. Streamed songs still start, crossfade and pause as before; a song left paused for hours still plays on pressing play.
5. Tap refresh in lyrics and skip right away: the new song keeps its own lyrics.
6. Catalog songs not in the library still play as before.

## Dead ends
- Publishing the add-on from the chat: denied.
- Counting every 403 as "site down" in the add-on: Deezer answers 403 always here.
- `guard let x = await turns.ask { ... } else`: does not compile (trailing closure in a guard).

## Repo state
Uncommitted at handoff. Mine: the files in Next 1. Everything else belongs to other chats (do not touch or commit):
     M .tdd/red/691ef2cb9a6d1835161986bda0eb531bf046f08262d40ab3f472ddc383645b7d.txt
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Views/PageSwipeLanding.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/Social/SocialChatPage.swift
     M AppleMusicReplica/Views/Social/SocialProfile.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M scripts/tests/page-dots.test.sh
     M scripts/tests/page-swipe/main.swift
    ?? .claude/skills/verify/evidence/, .gate-passed, .tdd/red/d0a34308...txt, Stubs/ interface files, older docs and ota backups
