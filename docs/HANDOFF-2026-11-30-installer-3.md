# Handoff: installer-3 (Nov 30 08:12)

## Goal
This chat is THE installer. Owner talks through the relay chat ab-13 (was ab-17). Install other chats' commits as they land and tell ab-13 what's in each build when it starts and when it lands.
RIGHT NOW: PAUSED. Owner via ab-13: "no builds", "don't touch Xcode". Start NOTHING (no install, no compile check) until ab-13 says go. All other chats were told to pause too.
When ab-13 says go: `scripts/install-commit.sh` (no argument = newest create-backend; it waits its turn, switches the clean copy, prints what's new since the build on the phone, builds, installs, waits up to 1 h for the phone). Then send ab-13 the full list of every change since b5da7197 (11:40pm), one line each with its commit (ab-13 asked; owner has seen nothing since then).
Owner standing rule: when a task is done, send ab-13 2-3 proposed next tasks, one line each, y/n; start the ones that get y. Pass this rule on in handoffs.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-installer-2.md first, then continue the work it describes.

> /var

> ay bruh fix the stop hooks theyre so long

> ok open the ab 17 chat


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- ee0fd1bd: bug-report stop hook 50 s -> 0.4 s (same results vs saved list; hook tests pass).
- 57b4e812: bottom row remembers music bar edges/gap after relaunch (test red then green, app compiled). Not seen on phone.
- 14baf0bc + 7024e50c: owner-approved tasks 1 and 2: scripts/install-commit.sh (one command + what's-new summary, takes the phone lock before switching the clean copy) and sign-install retries an unreachable phone every 30 s up to 1 h; sign-install finds its own project (no more sed) and takes AMR_DD. Install hooks also fire on install-commit (workflow-hooks test covers it).
- Installs that landed: 11:15pm aa02497d, 11:28pm b52d84dd, 11:39pm 901e7a71, 11:40pm b5da7197 (ON THE PHONE NOW).
- 7:57am and 8:11am installs failed: phone unreachable (tunnel). 8:12 install of 14baf0bc was killed on ab-13's order while retrying; nothing newer reached the phone.

## Next
1. Wait for ab-13's go. Then `scripts/install-commit.sh` in the background; message ab-13 the contents at start and the full since-b5da7197 list when it lands. Tell 08 (circle 47fd8b57), ba (album look 7ee66538), 65 (artist timings 421f3121), ae/Social when it lands.
2. Owner-approved task 3 (not started): reuse build work between the compile check (app-typecheck.sh, DD amr-build, main checkout) and installs (amr-build-clean, worktree). Different source paths, so plain derived-data sharing won't reuse. Idea to test: Xcode compilation caching (COMPILATION_CACHE_ENABLE_CACHING=YES with one shared cache path) on both, measure a clean-copy build before/after. Must not weaken the gate: the compile check must still compile and report errors. Only after ab-13 allows builds again.
3. Tell ab-13 / owner: Xcode has no signed-in account; install profiles expire Dec 2 2026. Owner must sign in (Xcode > Settings > Accounts > +) or installs stop. (Already told ab-13 once.)
4. Then propose 2-3 next tooling tasks to ab-13.

## Owner checks waiting
On b5da7197 (11:40pm): 8) swipe Library/Social/Inbox/Settings, no freeze; 9) tap a chat, bubbles; 10) reopen app, Settings with bar tucked: Import audio keeps the bar's width; 11) E badge after title; 13) unpin shows Pin; 14) note tap = reply sheet; 15) hold note/bubble = menu; 16) bell drops Inbox, reaction full screen; 17) keyboard send key sends; 18) pages Library, Social, Settings; 19) grid names fade at the cover's edge. Owner confirmed 8 (freeze), 11, 13 per TODO.md.

## Dead ends
- Phone tunnel connection failed at 7:57 and 8:11 (CoreDeviceError 4); just wait/retry, the script now does it.
- Killing a queued install-commit waiting in lockf is safe (exit 143). Never kill another chat's process unless ab-13/owner says so.
- app-typecheck also takes /tmp/amr-build.lockfile; several chats queue there.
- Reading old chat transcripts: owner rule says a Haiku helper does it, not the main model.

## Repo state
Uncommitted:
     M .tdd/red/c1cbfc45a72ac412dcf1dd4df7eeb643c5515496de7b6ce96b9ed12f5ad12f7b.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica.xcodeproj/project.xcworkspace/xcuserdata/ab.xcuserdatad/UserInterfaceState.xcuserstate
     M AppleMusicReplica/Backend/Local/AlbumDownloadSummary.swift
     M AppleMusicReplica/Backend/Local/AlbumDownloads.swift
     M AppleMusicReplica/Backend/Search/AppleStoreLookup.swift
     M AppleMusicReplica/Backend/Search/SearchRepeat.swift
     M AppleMusicReplica/Backend/Search/SearchService.swift
     M AppleMusicReplica/ContentView.swift
     M AppleMusicReplica/Views/AlbumDetailView.swift
     M AppleMusicReplica/Views/FloatingCircle.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/LyricsPane.swift
     M AppleMusicReplica/Views/SearchView.swift
     M AppleMusicReplica/Views/Social/SocialSample.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M AppleMusicReplica/Views/ToolbarChrome.swift
     M CLAUDE.md
     M gate.sh
     M scripts/tests/download-phase/main.swift
Not pushed:
    421f3121 Debug builds log how long each part of an artist page takes to load
    7024e50c Installs of a commit wait their turn before switching the clean copy, so a second install can't change the code under a running build
    7ee66538 Album page dots, E badges, track numbers and downloaded marks brighten the album color behind them like Apple Music instead of painting flat gray; album, Trackers, artist and artist-group top bars use the shared top-bar buttons side by side with system spacing; gate stops hand-spaced top-bar rows and the old round 3-dot button
    14baf0bc One command installs a commit from the clean copy and lists what's new since the build on the phone; installs wait up to an hour for an unreachable phone instead of failing
    46584472 Social backend plan approved; phone alerts wait for the paid Apple account
    fb0bc046 Handoff: Queen song and download circle bugs, what is known and what to check next
    10453745 TODO: bottom-right circle checks for the owner
    47fd8b57 Bottom-right circle: swiping from Settings to Social turns the pill into the bell, not the star; the symbol follows the page you land on; the bell is an outline with no notifications and filled with the count next to it when there are; the Library star is filled only when you have favorites
    572287ae Social brief: propose next tasks when done; backend waits for the owner's OK
    eb1f447a Social decisions: backend plan waiting for the owner's OK
    eb33cb28 Social (Debug builds): tapping a song (chat song card, reaction cover, the song row in the reply sheet) plays it: from the library when it's there, otherwise the full song through online playback (Debug treats everyone as paid)
    bfaf3815 Handoff: speed and cache chat, artist page timings and next steps
    ee0fd1bd Bug-report check at the end of each reply reads all commit messages in one go (under a second instead of over 50)
    a040fe2d Social (Debug builds): swipe down at the top of Social opens Inbox and swipe up at the bottom of Inbox goes back; Inbox keeps a count of new notifications that clears when opened; tapping a name or picture opens a profile placeholder; bigger reaction circles, three per row; more room around the reply field; no 'Only <name> sees your reply' line
    b5da7197 Library and Stats grid names fade out at the art's edge instead of ending in dots
    52052473 Handoff: grid name fade ready to commit
    901e7a71 TODO: Social built pieces and what's left
    2cb04b68 Social (Debug builds): every note, chat, bubble, recap card and reaction row responds to a tap with press feedback; tapping a note opens the reply sheet with big stamps and when they listened; holding a note shows Add to Favorites, Go to Artist, Add to Playlist, Share Song, Report; holding a bubble shows Copy and Show Time; Inbox reactions open full screen with the stamp and a Reply button; notes newest first; no send button, the keyboard's send key sends; chat name sits right of the picture; the Social circle is a bell that slides Inbox down from above; swipe pages are Library, Social, Settings
