# Handoff: pinned-library-3 (Nov 29 03:00)

## Goal
Pinned Library chat (brief docs/briefs/pinned-library.md; earlier handoffs docs/HANDOFF-2026-11-29-pinned-library.md and -2.md). All talk goes through the relay chat ab-17 (SendMessage), never the owner directly. Never install: applemusicreplica-37 installs. The owner wants the new Library page to behave like the old one and look like the Stats tab ("don't use the owner as the tester").

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-pinned-library-2.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- bcfa822f: Library grids are the Stats grids (TileGridView / TileGrid.side, sized from the screen), long names scroll (GridTile uses MarqueeText), pinned items are title only with no heading, one dashed drop box (LibraryPins.drop), top-bar buttons TopBarButton / TopBarMenu (Stats, Library pencil, Albums sort+pencil, Songs sort), the pencil fades with the swipe (PagerProgress.blend + a FloatingMorph), Songs See All uses LibrarySongRow. Gate rules: top-bar-one-button, tile-grid-one-path. Red proofs for song-pages and music-folder-change added. Whole app compiled.
- 5c1a3cfc: download circle back on Library album tiles (GridTile badge slot), song length back in LibrarySongRow, shared SongLength (Duplicates switched). Compiled.
- Music bar: the owner says it works on the 2:32am build. Don't touch it (ab-17).
- Freeze on swiping Library pages: ab-17 says Social's pager hookup caused it, not the grid.

## Next
1. NEW bug from 37: the app froze at 1:57am (build 1:39am, before Pinned Library) after turning the phone to landscape on Library and back. The main thread was stuck re-solving a list/collection layout (compositional layout loop, watchdog kill). Last log lines: Library album tiles appearing and disappearing. Hang report: .claude/skills/verify/evidence/night-0300/AppleMusicReplica-2026-11-29-015707.ips; log: night-0300/touch.log (session 06:39:24Z). Check whether the current Library page still does it. Likely suspects: FittedMarquee (measures its own width) in rows, SongPages' width from UIScreen.main.bounds (it changes on rotation), TileGrid.side from UIScreen.main.bounds. Read the .ips stack first. Red test if it's testable, then fix, and tell ab-17.
2. Wait for the Artist Photos chat (applemusicreplica-d8): it is moving SongLength into Views/SongLength.swift and switching AppleSeeAll / LibraryListsView / NowPlayingView, plus scripts/one-song-length.sh. Keep CLAUDE.md, gate.sh, LibraryHome, LibraryListsView, AppleSeeAll, NowPlayingView and its pbxproj lines out of your commits until d8 says it's done. d8 then swaps 4 artist circles to ArtistPhotoView (keep the marquee titles and the GridTile badge slot).
3. After the install, the owner's phone answers come through ab-17. Fix what they report.
4. tdd-check still flags 86d00330 (home-page-by-name, applemusicreplica-30's). Not ours.

## Owner checks waiting
Sent to ab-17 for the next build (not installed yet when this chat ended): 1) Library grids look like Stats, with the same gap under the art. 2) Long names scroll in pinned items, playlists, Recently Added, artists and songs. 3) Pinned: no heading, title only. 4) No freeze swiping Library > Social > Settings. 5) The pencil fades with the swipe (its glass may switch off halfway). 6) Top-bar buttons are the same size as Stats'. 7) One drop box that lights blue; a drop pins; pinned items still reorder. 8) Circle > Import pill on Settings. 9) A song added in the Files app shows up. 10) Download circle beside album names on Library. 11) Song rows show their length.

## Dead ends
- The simulator is banned by a hook. Phone only, and only 37 installs.
- Killing an orphan xcodebuild was refused by the permission check. If app-typecheck says "database is locked", wait for the other build to end (until-loop in the background), then rerun.
- A commit command that names files gets rejected for "code words" by the commit-message hook: git add the files first, then commit with a plain message.
- Bash timeouts over 60 s are refused: run long things in the background.

## Repo state
Uncommitted:
     M .claude/skills/verify/launch.sh
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/LaunchHooks.swift
     M AppleMusicReplica/Views/LibraryView.swift
     D AppleMusicReplica/Views/Social/SocialActivity.swift
     D AppleMusicReplica/Views/Social/SocialCommunities.swift
     D AppleMusicReplica/Views/Social/SocialInbox.swift
     D AppleMusicReplica/Views/Social/SocialListeningNow.swift
     M AppleMusicReplica/Views/Social/SocialSample.swift
     M AppleMusicReplica/Views/Social/SocialView.swift
     M docs/DEBUG-HOOKS.md
     M scripts/tests/page-dots.test.sh
    ?? .claude/skills/verify/evidence/
    ?? .claude/worktrees/
    ?? .gate-passed
    ?? AppleMusicReplica/Views/Social/SocialItemPage.swift
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/ObservationPrivate.framework/Modules/ObservationPrivate.swiftmodule/arm64-apple-ios-simulator.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.private.swiftinterface
    ?? Stubs/_AppIntents_SwiftUI.framework/Modules/_AppIntents_SwiftUI.swiftmodule/arm64-apple-ios-simulator.swiftinterface
Not pushed:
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
    5dde32b0 Songs and album folders added, moved or removed in the music folder show up in the Library by themselves while the app is open
    9852baee The blue Favorites circle on Library turns into the Import audio pill while swiping to Settings, and back
    ec5f7609 TODO: Social picks and the built Listening Now and Inbox screens
