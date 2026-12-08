# Handoff: folders (Nov 30 13:49)

You are the Folders chat. Read `docs/briefs/organize-folders.md` (rules 1-8) and `docs/folder-plan.md` first.

## Goal
Owner (Nov 30): the app's files sit in clear folders by feature (Library, Album, Now Playing, Lyrics, Search, Stats, Social, Settings, shared pieces, backend), so anyone can find things. 1:50pm: be careful with the working chats; moves only in a separate worktree on a `folders` branch.

## Owner's last 10 messages (word for word)
> You are the Folders chat. Read docs/briefs/organize-folders.md first and follow it. Start with the plan only; commit docs/folder-plan.md as soon as it is written (the Mac restarts often).

## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.
- This chat never installs and changes no behavior (brief).

## Done (verified)
- Plan committed in 6c33b12b (`docs/folder-plan.md` only). Checked by script: 139 move lines match the file list, none missing or doubled, no duplicate file names; lint rule scopes before and after compared, no new violations.
- Nothing moved. No worktree or `folders` branch made yet.

## Next
1. Send the relay (`ab-3b`, check ListAgents) this summary; it was NOT sent yet:
   "Folders chat. Read rules 6-8. Plan committed 6c33b12b (docs/folder-plan.md only); nothing moved, no worktree yet. 139 of 315 app files move into feature folders (App, Debug; screens: Library, Album, Artist, Trackers, Now Playing, Lyrics, Search, Stats, Queue tab, Create, Onboarding, Settings, Shared; the backend 'Local' mix splits into Library, Albums, Downloads, Duplicates, Audio files, Settings). Apple's Now Playing port, Social and Settings stay put. No renames, no code changes. Owner questions (default if no answer): 1) move Apple's Now Playing port under Now Playing? (stay) 2) Tracker pages own folder? (yes) 3) move about 60 old handoff notes into one folder? (no) 4) separate cleanup of top-level clutter: 190 saved web-traffic files, one with sign-in words (not opened), saved on the private GitHub, plus about 4,500 tool cache files (untouched for now). TODO.md had another chat's uncommitted edits, so I didn't touch it. Line to add under Tooling: '- [ ] (?) Folder tidy-up: plan in docs/folder-plan.md; moves wait for the relay's \"move\".' Waiting for \"move\"."
2. Wait for the relay's "move". Then follow "How the move is made" and "What the move must update" in the plan.

## Owner checks waiting
None (no build).

## Dead ends
- A shell command that both mentions Views/MCUI and writes a file is refused by `scripts/hooks/mcui-no-shell-writes.py`. Edit such files (and docs naming that path) with the Write or Edit tool. This matters during the move: path rewrites in files under Views/MCUI are not needed.

## Repo state
`create-backend`, not pushed. Uncommitted files belong to other chats (Speed lyrics files, Social, gate.sh, page-dots test, project file): leave them. SocialFriends.swift was committed by Social in 54862263 after the plan's base commit.
