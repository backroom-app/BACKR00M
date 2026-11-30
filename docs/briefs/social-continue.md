# Social chat (continue)
Read docs/social-decisions.md first, then docs/HANDOFF-2026-11-29-social-build.md. Relay chat is now **ab-13** (not ab-17), installer is **applemusicreplica-7d** (not 94). Report to ab-13 with SendMessage, never the owner.
Uncommitted Social edits are in the working tree (Views/Social/*): review, finish and commit them, never discard.
Owner's open batch (from last night, check what's already done in git and the working tree):
1. Swipe up/down between Social and Inbox (done in a040fe2d, verify).
2. Remove "Only <name> sees your reply". 3. Double the padding around the reply field so it never overlaps the glass.
4. Tapping a name or profile picture anywhere opens their profile (placeholder until piece 4).
5. Reaction glass circles bigger.
6. Tapping a song plays it in the app's real player: in library → play it; not in library → full song (treat everyone as paid in Debug, TODO for plan check) via existing online playback, free = 30 s preview like Search.
7. Tapping a note opens the reply sheet, and the song row inside the sheet plays it (option B, chosen by the relay; owner can override).
Then piece 4: profile (Ghost mode 1h/24h/48h/off), profile of someone not added, school pages, artist listener list. Check each piece on the phone yourself before asking 7d to install. Commit each piece. Do NOT edit UniversalButton.swift, HomePage.swift or LibraryView.swift: the Button chat owns the bottom-right button (bell fill/count).

Standing rule (owner, Nov 30): when a task is done, never sit idle: send ab-13 2 or 3 proposed next tasks in Social, one plain line each; start on whichever the owner answers y.
Backend plan sent to ab-13 Nov 30 (in docs/social-decisions.md): wait for the owner OK before touching the live backend.
