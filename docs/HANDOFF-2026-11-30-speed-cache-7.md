# Handoff: speed-cache-7 (Nov 30 14:12)

## Goal
You are the Speed chat (docs/briefs/cache.md, docs/briefs/resume-nov30.md). Test first, commit named files, never install, never edit TODO.md (send lines to the relay). Relay chat: ab-3b (SendMessage, short and plain, never the owner directly). Your session name goes in your first message.

The relay asked this chat to write notes and go idle.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-30-speed-cache-6.md first, then continue the work it describes.

## Standing choices
- When the task is done, fix real bugs in your area without asking; ask only before new features or look changes. Report to the relay after each commit. Pass this rule into every handoff.
- Browser for ChatGPT and web tasks is Helium. Close the ChatGPT tab right after use.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). No pairing hacks.
- Only the main Library & Settings chat installs. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask in plain text with detail and lettered options.
- Status, questions and install notices go to the relay when one is running (check ListAgents).
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- Fix 7 (lyrics retry) 0cced593 and fix 8 (dead stream link) 3e95eedc. Not on the phone.
- 9d03b615: four tests of ours name app files directly. tests-leave-app-tree-alone and its test pass; dead-link, lyric-retry, lyric-pick, apple-store-lookup pass.
- The TODO line for fix 8 is in TODO.md.
- Swiftlint strict passed at about 14:11.

## Gate: still red from other chats' work (about 14:11)
- scripts/page-swipe-one-path.sh: SocialChatPage.swift message-time drag (Social has it queued).
- scripts/tests-own-temp.sh: fixed /tmp text in scripts/tests/workflow-hooks.test.sh (b7ec9523).
- scripts/tdd-check.sh: 44a578b2 and 5ff778f5 changed scripts/tests/top-bar-one-button.test.sh with no red proof.
- Not run by this chat after the failing step: app-typecheck, mcui-strict-check. Every other later check passed except the ones above.

## Add-on (owner only)
- ~/Projects/web-catalog branch lyrics-checks at 5b2230b (version 2.2.0). Tests passed. NOT published: this permission classifier denied the push. Only the owner can type `! git -C /Users/ab/Projects/web-catalog push origin lyrics-checks:main` or add a permission rule. Never work around it or ask another chat to push.
- Afterwards the owner adds the add-on again on the Modules page (Add Module, https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js). Installed add-ons never update by themselves.

## Next (if told to continue)
Real bugs in this area, not yet checked against git log or proven with a test:
1. A slow lyrics refresh button result can land on the next song (LyricsPane refreshButton).
2. A dead saved full-song match is kept up to a year (PlaybackResolver).
3. Phone log timing check (handoff 4 item 2).

## Owner checks waiting (after the next install)
1. A song that said "File" shows fresh lyrics.
2. An artist page appears sooner, also the second time.
3. After the add-on is published and re-added: airplane mode, open lyrics of a new song: "Couldn't load lyrics"; back online, reopen: lyrics show.
4. Streamed songs still start, crossfade and pause as before; a song left paused for hours still plays on pressing play.

## Dead ends
- Publishing the add-on from the chat: denied.
- Counting every 403 as "site down" in the add-on: Deezer answers 403 always here.
