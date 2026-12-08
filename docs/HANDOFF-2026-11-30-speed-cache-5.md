# Handoff: speed-cache-5 (Nov 30 13:49)

## Goal
You are the Speed chat (docs/briefs/cache.md, docs/briefs/resume-nov30.md). Owner-approved: 7) retry lyrics next time after no internet, timeout or a site down; keep the 30-minute "no lyrics" only when every site answered with nothing; "Couldn't load lyrics" vs "No lyrics" messages. 8) when a streamed song link dies, ask the same provider once for a fresh link, no loop, never switch providers. Test first, commit named files right away (the Mac restarts often). Do NOT publish the lyrics add-on; ask the relay for the owner's OK. Never install.
Relay chat: ab-3b (SendMessage, short and plain, never the owner directly). Report after each commit. Your session name goes in your first message.

FIRST: ab-3b got only "started, finishing 7 then 8". The handoff status message was blocked by the context limit, so send item 2 below right away, and say fix 7's app side is not committed yet (the Folders chat should still wait).

## Owner's last 10 messages (word for word)
> You are the Speed chat. Read docs/HANDOFF-2026-11-30-speed-cache-4.md first. The Mac restarted: fix 6 committed (7d987e1c, add-on side on its own branch, NOT published). Fix 7 was half done and unsaved (check git diff in the Lyrics files and LyricsPane). Owner-approved: 7) retry lyrics next time after no internet, timeout or a site down; keep 30-minute no lyrics only when every site answered with nothing; Could not load lyrics vs No lyrics messages; 8) when a streamed song link dies, ask the same provider once for a fresh link, no loop, never switch providers. Test first, commit named files right away (the Mac restarts often). Do NOT publish the lyrics add-on; ask the relay for the owner OK. Never install. Report to the relay chat (ListAgents, the ab-* session) after each commit.
>
> [skill router: the pstack-tdd skill likely applies; read ~/.claude/skills/pstack-tdd/SKILL.md with the Read tool and follow it if it does (it is hidden from the skill list, so do not use the Skill tool), and start your reply with "(tdd)" so the user sees which one.]

## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.
- Bash timeouts over 60000 ms are blocked by a hook; use run_in_background for long commands.

## Done (verified)
- Fix 7 add-on side: web-catalog (~/Projects/web-catalog) branch lyrics-checks, commit 59f9a63, NOT pushed, NOT published (sits on a870cd0, fix 6). `node test-lyrics.mjs` green, failing first for the Deezer case. Run against the real sites: missing songs answer empty, "Hello" finds sheets. /verify was not run before this commit.
- Fix 7 app side: written, NOT COMMITTED. `scripts/tests/lyric-retry.test.sh` green (red proof .tdd/red/5dd1ddd2...txt matches the test file), lyric-match and lyric-pick green, `scripts/app-typecheck.sh` "whole app compiles" at about 13:45. Nothing checked on the phone.

## Next
1. Commit fix 7 first. Run /verify (blocked here by the context limit; no install), then commit only: AppleMusicReplica/Backend/Lyrics/LyricLookup.swift, Backend/Lyrics/LyricsService.swift, Backend/Modules/ModuleRegistry.swift, Backend/Audio/LyricLockScreenService.swift, Views/LyricsPane.swift, gate.sh (only diff is the lyric-retry line, recheck), scripts/tests/lyric-retry.test.sh, scripts/tests/lyric-retry/main.swift, .tdd/red/5dd1ddd2e29c3fe2bce38297b662f5776072563ad44c4ad4f3c4d7c67fa70431.txt, project.pbxproj (LyricLookup entries; xcodegen also reordered a SocialFriends / SocialChatPage line, harmless if those files are in git: scripts/project-files-in-git.sh). Message in plain words, with a Closes-bug or No-test trailer as fits.
2. Send ab-3b: fix 7 commit; ask for the owner's OK to publish the lyrics add-on (fix 6 + 7; until published, offline still looks like "No lyrics" and wrong-song marks don't arrive). Note Deezer's search refuses this Mac's network (403), now ignored for lyrics. TODO line for TODO.md (don't edit it): "(?) Lyrics retry (Nov 30): 'Couldn't load lyrics' retries next open; add-on waits for owner OK to publish."
3. Fix 8. Test written, untracked: scripts/tests/dead-link.test.sh + scripts/tests/dead-link/main.swift. No app code yet. Add stubs so it compiles, run `scripts/tdd-red.sh scripts/tests/dead-link.test.sh`, then:
   - New Backend/Playback/DeadLinkRecovery.swift (@MainActor, AVFoundation): `follow(item, freshLink: async throws -> URL?, play: (URL) throws -> AVPlayerItem?, giveUp: (Error) -> Void)` and `stop()`. Watches item.status (.initial) and failedToPlayToEndTimeNotification, asks once per follow, watches the returned item and gives up on its death, ignores answers after stop/new follow.
   - ModuleStreamLinks (ModuleMoves.swift): `handOut(url, moduleID:, trackID:)`, `retire(url) -> (moduleID, trackID)?` (forgets the saved link). Replaces `forget(url)`.
   - ModuleRegistry: handOut at all return points of resolvePlaybackURL (split out a moduleID/trackID version); `freshStreamURL(replacing:)` = retire, then same module and track, nil if unknown; streamLinkFailed (no caller today) retires.
   - PlaybackCoordinator: split startEngine's player setup into a shared attach (after the seek await, bail if avPlayer changed; honour a new pausedByUser flag set in pause() before its guard); `watchLink(item, track, url)` from startEngine and completeOverlap (OverlapState needs the url), skip file URLs; capture playGeneration; fresh link: drop preloaded entries with the dead url, createTrack uses CreateService.shared.playURL, else freshStreamURL(replacing:); on give up retire the url, drop the engine (avPlayer = nil, so play tries again from the same spot), isPlaying false, reportPlayFailure; also reportPlayFailure in resumeRestoredTrack; tick() must not overwrite clock.time when the item failed; deadLinks.stop() in pauseEngineOnly.
   - Add dead-link test to gate.sh, TODO line to ab-3b, tell ab-3b when fully committed and idle (a Folders chat waits for no unsaved work).
4. Not proposed yet: a slow lyrics refresh button result can still land on the next song (LyricsPane refreshButton); dead saved full-song match kept up to a year (PlaybackResolver); artist page disk copy in the first frame. Phone log timing check from handoff 4 item 2 still open.

## Owner checks waiting
On the combined build (not confirmed installed): 1) a song that said "File" shows fresh lyrics 2) an artist page appears sooner, also the second time. For fix 7 after install and publish: airplane mode, open lyrics of a new song: "Couldn't load lyrics"; back online, reopen: lyrics show.

## Dead ends
- Counting every 403 as "site down" in the add-on: Deezer (only a song-code helper) answers 403 always here, so "No lyrics" never showed.
- First background app compile ended with exit 144 while another compile ran; the rerun passed.

## Repo state
Other chats' uncommitted work, do not touch: CreateService.swift, SocialFriends.swift, Views/Social/*, scripts/tests/social-friends/main.swift, scripts/tests/page-dots.test.sh (mode), music-video-download test, Stubs/, docs/briefs, ota/, TIPS.md, docs/MONETIZATION-PLAN.md.
