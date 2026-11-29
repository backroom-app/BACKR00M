# Handoff: social-build (Nov 29)

## Goal
You are the Social chat only. Report to the go-between ab-17 (check ListAgents), not the owner.
First action: send ab-17 one line with your session name.

## Task from ab-17 (owner), word for word
> The owner says Social is "never being done". From now on you're the Social chat only. The Search keyboard tweak just waits for the owner's phone check, and I'll pass that on. Start moving Social now:
> 1. Decide the 4 open Communities questions and Nearby yourself with your recommended answers (Nearby: not in the second release, no map or location ever). Mark them as your picks in the draft so the owner can override them.
> 2. Then build the front end only, with no backend: a Social page between Library and Settings with placeholder data, Debug-only so it doesn't affect anything else. Start with Listening Now and Inbox, following the v4 draft. Use shared pieces and follow CLAUDE.md and gate.sh. Commit each piece and don't install. Tell me when something is ready for the installer.
> 3. Don't touch the Library page (the Pinned Library chat is on it), Duplicates, or the album carousel.
> Reply in 3 lines at most with your plan.

Plan already sent to ab-17. Nothing of it is started.

## Owner's messages to this chat (word for word)
> Read docs/HANDOFF-2026-11-29-social-draft-2.md first, then continue the work it describes.

## Draft
- https://claude.ai/artifact/UM8k5oxysUsGnt7KCtHD6v version 4. Artifact read on that URL is the source of truth; publish back to the same URL.
- Old scratchpad (may be gone): /private/tmp/claude-503/-Users-ab-Projects-AppleMusicReplica/fcfa8282*/scratchpad/ (social-tab-draft.html, shot.html, s.js).
- 7 screens: Listening Now (comment thread, preview for songs you don't have), Inbox + comments + chat, Profile (Her Mix, Message, match, sessions with no times, hearts, drive badge, person menu), Send to Friend, Communities as rooms (seed + artist rooms, trust by mutual friends), Block sheet with reasons, Nearby (options A-D) + red safety box.
- Decisions so far and open questions: the Social line in TODO.md (open: Communities A/B/C, Nearby, chat 1:1 or groups, message requests from strangers).
- Check by running the script in node with a stub document and headless Chromium screenshots (~/Library/Caches/ms-playwright/chromium_headless_shell-1243; a #hash URL hangs it).

## Standing choices
- No installs from this chat; ask ab-17 to have the installer include your commits.
- One compile at a time: scripts/app-typecheck.sh locks itself; run it in the background. Foreground Bash timeout max 60000 ms.
- The owner answers by voice: no popup question tool.
- Browser for ChatGPT and web tasks is Helium; close the ChatGPT tab right after use.
- Run /verify right before committing app code.

## Repo
- Several chats have uncommitted edits, including ContentView.swift, UniversalButton.swift, RadioView.swift, gate.sh, CLAUDE.md, TODO.md. Commit only your own paths or hunks (`git commit -- <paths>`).
- zsh: write "${c}:path" in git show, not $c:path. Shell grep is ugrep: use /usr/bin/grep.

## Search (done here, ab-17 owns the follow-up)
- 5db1d933 (keyboard drop keeps switcher and results still) and bec9de63 (video switch font): compiled, not on the phone.
- If asked to judge it: baseline with keyboard up was one 46-76 ms hitch at +31..54 ms in 14 of 15 swipes. Pull Documents/amr-touch.log (xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination touch.log), read "search edge swipe hitch/frames" lines; undo 5db1d933 if not clearly shorter.
