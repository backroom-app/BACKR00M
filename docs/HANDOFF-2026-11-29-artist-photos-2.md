# Handoff: artist-photos-2 (Nov 29 02:58)

## Goal
Artist Photos chat (brief docs/briefs/artist-photos.md): artist pictures are the real Apple artist photo, album art only as fallback. THE TASK IS DONE AND COMMITTED; only the two status messages in Next remain. Talk goes through ab-17 (SendMessage), never install (applemusicreplica-37 installs).

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-artist-photos.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- e3693616: artist photos in search, See All, Similar Artists, album artists list (shared ArtistPhotoView). Test scripts/tests/artist-photo.test.sh, app compiled, Apple's live artist page checked to carry the photo.
- 679f543e: Library artist tiles, Artists list, Stats grid and list; guard scripts/artist-photo-one-path.sh replaces artist-avatar-one-path.sh. Red-proven, compiled.
- c67c03be: one shared song-length formatter (Views/SongLength.swift, asked by applemusicreplica-07) with guard scripts/one-song-length.sh. Red-proven, compiled; tdd-check.sh passes after it.
- Not seen on a phone. The full gate.sh was not seen to pass after c67c03be.

## Next
1. Send to ab-17 (was blocked at handoff, not sent): "Artist Photos: saved (c67c03be), ready with e3693616 + 679f543e for installer 37; tdd check passes. Extra phone check: song lengths look right in an artist's song list and under the playback bar. FYI the fixed commit check reads only -m messages, so a message given with -F is not checked at all."
2. Send to applemusicreplica-07 (also not sent): "SongLength switch committed (c67c03be). CLAUDE.md, gate.sh and those view files are free again. SongLength now lives in Views/SongLength.swift (.text and .clock)."
3. Nothing else, unless gate.sh reports a failure in these commits or the owner's phone check finds a problem.

## Owner checks waiting
Sent to ab-17 for the next install (no build yet), internet on:
1) Library > Artists circles show the artist's real photo, not an album cover.
2) Artists > See All, same.
3) Stats > Artists, grid and list, same.
4) Search an artist, and Similar Artists on an artist page, same. A circle may show a cover for a moment first.
5) (not yet sent) Song lengths look right in an artist's song list and under the playback bar.

## Dead ends
- iTunes search has no artist pictures; the photo comes from the Apple catalog / artist page. Tracker artist images (HomeExploreView) are a separate source, left alone.
- Other chats share this working tree: stage only your own lines (the Social file deletions and page-dots.test.sh below are not ours).
- Possible follow-up, not measured: Stats can ask for up to 60 artists at once, and Apple's lookup may rate limit (misses retry after 10 minutes).

## Repo state
Uncommitted:
     D AppleMusicReplica/Views/Social/SocialActivity.swift
     D AppleMusicReplica/Views/Social/SocialCommunities.swift
     D AppleMusicReplica/Views/Social/SocialInbox.swift
     D AppleMusicReplica/Views/Social/SocialListeningNow.swift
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
    ?? docs/HANDOFF-2026-11-29-artist-photos-2.md
    ?? docs/MONETIZATION-PLAN.md
    ?? docs/briefs/
    ?? ota/manifest-50-settings.plist.bak
    ?? ota/manifest-91.plist.bak
Not pushed:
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
    4ce46fee Social (Debug builds) shows sample screens: Listening Now has friend cards with Play / Up Next or Preview / Album and a comment thread (100 characters) on the first card; Inbox has a sent song with a quote, 4 emoji reactions, comments, Message opening a one-to-one chat, and Earlier rows
    aec70f88 Debug builds get a Social page between Library and Settings, with a Listening Now / Inbox switch
