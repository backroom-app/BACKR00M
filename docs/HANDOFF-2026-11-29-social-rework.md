# Handoff: social-rework (Nov 29 03:03)

## Goal
You are the Social chat only. Report to the go-between ab-17 (SendMessage), not the owner; first action: send ab-17 one line with your session name.
Latest task from ab-17 (owner's words quoted): "compared to the rest of the app, Social has very bad UX and a completely different design." Tonight, rework every Social screen so it looks and works like the rest of the app: same shared pieces as Library, Stats and the album/artist pages (rows, grids, section headers, top-bar buttons, glass, fonts, spacing, context menus), no one-off styling. Screenshot each Social screen next to Library and Stats and compare before asking for an install. Hold Profile, Send to Friend and Block/Report until the existing screens match. Commit each piece, then ask applemusicreplica-37 to install, and send ab-17 a short summary for the morning.
Don't touch Duplicates or the album carousel. Library page files (LibraryView, LibraryHome) are edited by other chats: change only your own lines and commit only those (temp-index method below).

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-social-build-2.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- aec70f88 Social page shell; 4ce46fee / fbc78ca9 first card designs (since replaced).
- f18b9cea page dots fix (owner bug: dots sideways on Library; swipe freeze): test red then green (scripts/tests/page-dots.test.sh, red proof in .tdd/red, 13aa6215). Dots used the whole bottom row frame; morph button now reports its own frame; Favorites circle -> Import pill only on Settings via HomePage.floatingPill (Views/HomePage.swift). Installed by 37 as build 2:46am. Freeze cause likely the dots/button loop; owner hasn't confirmed it's gone.
- 86d00330 gate: scripts/home-page-by-name.sh (no page-number checks in LibraryView). It also swept in applemusicreplica-07's gate/CLAUDE.md lines for top-bar-one-button and tile-grid-one-path; ab-17 said leave it, 07 commits those scripts.
- 08897e57 Social rework (compiled, lint and button/tint checks clean, NOT yet seen on screen): one scrolling page like Library: LibrarySeeAllHeader sections Listening Now / Inbox / Activity / Communities, each a TileGridView of GridTile (round for people and artist rooms), See All -> SocialSeeAll grid, long-press SocialMenu with .plainMenuTint(), tap -> SocialItemPage (List: art row + note, ListActionSection Play/Preview .universal, segmented Reaction picker, Comments with 100-char limit, NavigationLink Message -> SocialChat List). Files: Views/Social/SocialView.swift, SocialSample.swift, SocialItemPage.swift.

## Next
1. Uncommitted, mine, not yet compiled: Debug hook AMR_HOME_PAGE=social (LaunchHooks.homePage; LibraryView `@State libraryPage = HomePage.shown.firstIndex { "\($0)" == LaunchHooks.homePage } ?? 0`; docs/DEBUG-HOOKS.md row; .claude/skills/verify/launch.sh passes it). Compile (scripts/app-typecheck.sh), then commit only those lines (LibraryView also has another chat's pencil edits).
2. Ask applemusicreplica-37 to install 08897e57 + the hook commit. Then (owner asleep, phone free) AMR_OK_TO_RELAUNCH=1 AMR_TAB=library AMR_HOME_PAGE=social .claude/skills/verify/launch.sh, wait ~12 s, .claude/skills/verify/screen.sh social; same with AMR_HOME_PAGE=library, and AMR_TAB=radio for Stats. Compare sizes, fonts, spacing; fix what differs. Don't tap the phone.
3. Detail pages can't be reached without tapping: judge them in code against Settings lists, or add another Debug hook if needed.
4. Send ab-17 a short morning summary; update TODO.md Social line (Social is now one Library-style page; picks unchanged).
5. Only after the owner OKs the look: Profile, Send to Friend, Block/Report.

## Owner checks waiting
Given via ab-17: build 2:46am (f18b9cea): dots flat on Library and Social, upright only on Settings; no freeze swiping Library/Social/Settings. Earlier Social card checks are obsolete (design replaced).

## Dead ends
- Compiling in a scratch git worktree fails (LNPopupController header not found); compile in the main tree, commit from a temp index (GIT_INDEX_FILE: read-tree HEAD, update-index --cacheinfo per file from a worktree copy regenerated with xcodegen, commit, then git reset -q HEAD -- those paths).
- Hooks block `git reset --soft`/undoing commits and `git add -A <folder>`: list exact files.
- "database is locked" from app-typecheck = an install build running outside the lock; just rerun.
- ActivityItem name is taken elsewhere in the app.

## Repo state
Uncommitted:
     M .claude/skills/verify/launch.sh
     M AppleMusicReplica/LaunchHooks.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M docs/DEBUG-HOOKS.md
     M scripts/tests/page-dots.test.sh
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
    ?? docs/HANDOFF-2026-11-29-social-rework.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
Not pushed:
    08897e57 Social (Debug builds) looks like Library: Listening Now, Inbox, Activity and Communities are tile grids under section headers with See All, long-press menus like Library's, and a settings-style page for each item with Play, a reaction, comments (100 characters) and Message
    11cf00f9 TODO: landscape-and-back freeze on Library
    47a6ea65 Handoff: Pinned Library batch committed; landscape freeze to check next
    2bf8df5a Debug log lists the tab bar's parts and their frames whenever its frame changes, to find its visible glass
    459bd989 Handoff: artist photos done and saved, two status messages left to send
    c67c03be Every song length and play time is written the same way everywhere in the app
    13aa6215 Red proofs for the page dots and page-by-name tests
    3251f42b TODO: download circle and song lengths back
    fbc78ca9 Social (Debug builds) gets Activity (friends' adds, playlists and repeats by day) and Communities (who is in a room and what they play, a post, join requests with a Trusted badge, rooms to Join); Inbox and Activity share one row and day header
    5c1a3cfc Library page album tiles show the download circle again, and song rows on the Library page and in Songs See All show the song length; every song length on screen is written one shared way
    679f543e Library artist tiles, the Artists list and the Stats artist grid and list show Apple's artist photo, with album art only when there is none; the gate allows artist pictures only through the shared photo view
    d2221c67 TODO: Pinned Library second batch
    bcfa822f Library grids are the Stats grids (one shared tile grid, sized from the screen, long names scroll); pinned items show only their title and no Pinned heading; edit mode has one drop box that lights up and pins what is dropped on it; top-bar buttons on Library, Albums and Songs See All are the same system-sized buttons as Stats; the pencil fades out while swiping to Social or Settings; Songs See All uses the Library's song row
    86d00330 Gate blocks picking Library, Social or Settings by page number
    f18b9cea Page dots stay flat in the middle on Library and Social and turn upright only beside Import audio on Settings; the Favorites circle turns into Import audio only on Settings; Social is back between Library and Settings in Debug builds
    e3693616 Artist circles in search, See All, Similar Artists and the album artists list show Apple's artist photo, with album art only when there is none
    0cfb1fd0 TODO: artist photos bug and two failing gate checks
    eaf77370 Handoff: artist photos, shared photo view written, not yet committed
    e730082e Handoff: add music bar, Songs See All row and pre-install check
    a35ead94 Handoff: Pinned Library batch (Stats grids, freeze, drop box, top-bar buttons, music bar) in progress
