# Handoff: bully-version-audio-fix (Nov 29 02:14)

## Goal
Finish and ship the per-version download fix. The owner's answer, relayed by ab-17: "downloading regular shouldn't give you the deluxe album. They're meant to be different." ab-17's full instruction: failing test first, fix, never reuse the other version's file unless the sound check proves it, mark single-audio songs in the touch log, then ask applemusicreplica-37 to install, then tell ab-17 so the owner re-downloads and the sound check can run. Reply to ab-17 in 4 lines max.

## Owner's last 10 messages (word for word)
> Read /Users/ab/Projects/AppleMusicReplica/docs/HANDOFF-2026-11-29-bully-audio-followup.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
All of it is UNCOMMITTED (7 files: CatalogIdentity.swift, PlaybackResolver.swift, PreloadStore.swift, AlbumVersions.swift, DatabaseStore.swift, scripts/tests/catalog-identity/main.swift, .tdd/red/1927decf...txt).
- Cause proven on the phone: saved match for regular I CAN'T WAIT was the deluxe upload (yNQzkSLJA2A). The source has separate uploads only for I CAN'T WAIT and LAST BREATH; other 16 shared songs have one. Module youtube-music-direct returns album names but no lengths (its fixedColumns are empty). Raw results: .claude/skills/verify/evidence/bully-source-results-nov29.json.
- New RecordingPick in CatalogIdentity.swift (title, clean, album/length, then score); alternates from another version refused; ResolvedMatches version 5; preload folder PreloadSlots-5; fallback match key v2; local playback fallback skips other editions; sound-check verdicts reset for re-downloaded files; "version audio" touch log line per match.
- catalog-identity test: proven red (7 failures) before the fix, passes after. download-reuse, version-duplicates, one-store/file-store/state/work pass; swiftlint on the 5 files printed nothing.
- Simulation with real source results: regular and deluxe differ on songs 11 and 17; regular CIRCLES has only a deluxe-labelled upload (logged).
- NOT done: app compile check (was running when the handoff hit; no result), /verify, commit, install.

## Next
1. Reply to ab-17 (session uds:/tmp/cc-socks/53242.sock or by name): it asked "which task, done/left, how far from ready", 3 lines max; the send was blocked by the handoff hook. Answer: Bully per-version audio; fix written and tested; left compile, commit, install.
2. Run scripts/app-typecheck.sh in the background (one compile at a time on the Mac).
3. Run the verify skill, then commit only the Bully files, with trailer "Closes-bug: downloading regular shouldn't give you the deluxe album". For TODO.md commit only this hunk: python3 .claude/skills/verify/evidence/bully-todo-hunk.py right before git commit (it stages HEAD + the Bully line and edits the working copy). Other chats have uncommitted work in many files: never git add -A. .gitignore not checked for the evidence folder: don't commit it.
4. Ask applemusicreplica-37 to include the commit in the next phone build, then tell ab-17. Owner then deletes and re-downloads regular BULLY (and deluxe 11, 17); run the sound check and read the "version audio" log lines.
5. applemusicreplica-23 was asked to commit its CardSwipe edits; no reply seen.

## Owner checks waiting
From build 1:39am (list already sent to ab-17, don't resend): regular BULLY drag right does nothing; deluxe drag left does nothing; normal swipe unchanged; neither Bully page lists the other under "More by". The artist-page question (which page showed regular BULLY) is still unanswered.

## Dead ends
- A second source search that adds the album name finds no extra per-version uploads for Bully.
- Changing PreloadStore.stableStem breaks PreloadStoreTests; the version is in the folder name instead.
- bestMatch keeps returning ModuleTrack? because ResolverMatchTests uses it (those XCTests were not run).
- Foreground Bash timeouts over 60000 are refused by a hook.

## Repo state
Uncommitted:
     M .tdd/red/1927decff3080c55eca6e2257b5c5827517db24fa7928d626adbebed7103dec4.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Backend/Local/AlbumVersions.swift
     M AppleMusicReplica/Backend/Local/DatabaseStore.swift
     M AppleMusicReplica/Backend/Local/DuplicateLibrary.swift
     M AppleMusicReplica/Backend/Playback/PreloadStore.swift
     M AppleMusicReplica/Backend/Search/CatalogIdentity.swift
     M AppleMusicReplica/Backend/Search/PlaybackResolver.swift
     M AppleMusicReplica/Views/AlbumActionMenu.swift
     M AppleMusicReplica/Views/DuplicatesView.swift
     M AppleMusicReplica/Views/LibraryAlbumOrdering.swift
     M AppleMusicReplica/Views/LibraryListsView.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/OnlineArtistView.swift
     M AppleMusicReplica/Views/PlaylistsView.swift
     M AppleMusicReplica/Views/QueueFileRows.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M CLAUDE.md
     M TODO.md
     M gate.sh
Not pushed:
