# Hand-off: Library import (Dec 15-16)

Branches: `claude/r5-import-autocontinue` (merged into claude/build-dec14), `claude/r6-spotify-signin` (tip b8d657266, on build-dec14 a1496708d). Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

## Done (none confirmed on a phone yet)
- Import matches songs through the user's streaming modules in their saved order, never Apple's catalog (`ImportModuleTurn`, owner Dec 15). Songs already on the phone use that copy.
- No Continue for limits: each module waits what it reports (`ImportPace`: the wait its error names, else 1 min doubling to 10; refusals during one wait count once; 5 in a row moves to the next module). The page shows "Waiting for YouTube Music, 40 s" and Cancel Import; the import resumes when Backroom returns to the front.
- Six songs at once, landing in playlist order (`ImportWindow`; lookups are main-actor Tasks awaited in order, after Swift 6 refused a task group, b8d657266).
- Spotify: Import from Spotify signs in through exportify.app and catches the token Exportify gets (used only against api.spotify.com); the sheet says what happens first, lists the playlists found, and names Google/Facebook/app-jump/load failures (`WebSignIn`). Paste Playlist Link and the sign-in read say plainly why they stopped (`SpotifyImportProblem`).
- YouTube Music: already the default import search (backroom-app/streaming youtubeMusicDirect.js, music.youtube.com, songs only).

## Confirmed by the owner
- Nothing yet.

## Next
- Owner phone checks: Spotify flow (Continue → Get Started → email sign-in → playlist list → Import); time a 200-song import.
- Not verified: that Exportify still sends its token in fetch/XHR headers (exportify.app is blocked from these sessions).
- Not compiled for iOS here: ExportifyImportView.swift, SpotifySession.swift, SpotifyClient.swift. LibraryImporter was checked with `swiftc -emit-sil -wmo -swift-version 6` on Linux against the Core sources and stand-ins (`-typecheck` alone misses region errors).
