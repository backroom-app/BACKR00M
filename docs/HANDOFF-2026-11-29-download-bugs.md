# Handoff: download-bugs (Nov 29 00:07)

## Goal
Owner (via ab-17): fix the download bugs. (1) Every Bully song starts and fails within a split second, circle stuck on "downloading"; owner saw "Download failed: the server returned HTTP -1." (2) Cancel didn't cancel (it resumed). (3) Old bug the owner hates: the download indicator sometimes shows as a slider/bar; in Library it must only ever be a download ring showing progress. Prove the cause from the log, test first, commit, ask applemusicreplica-0b (installer) to install, reply to ab-17. Album versions work (regular + deluxe as one album) is this chat's earlier job and is done.

## Owner's last 10 messages (word for word)
> Read docs/HANDOFF-2026-11-28-album-versions.md first, then continue the work it describes.


## Standing choices
- Browser for ChatGPT and web tasks is Helium (the Chrome extension lives in Helium). Close the ChatGPT tab right after use, because it leaks RAM.
- Phone installs: scripts/sign-install.sh. If the phone is unreachable, sideload with AltStore (Anisette). Don't invent pairing hacks.
- Only the main Library & Settings chat installs. Other chats commit and ask it to include their commits. One compile at a time on the Mac.
- The owner answers by voice: no popup question tool. Ask questions in plain text, with detail (where in the app, what it does now, lettered options).
- Status, questions and install notices go to the go-between chat when one is running (check ListAgents), not straight to the owner.
- Phone off or busy: wait. Don't ask the owner to plug it in.

## Done (verified)
- c852f1d6 Library one tile per regular+deluxe (AlbumVersions.folded, shared AlbumEditions.group with Search). Typecheck passed, on phone.
- 6bd9a9eb / 8c694f4c album page swipes between versions as shrinking cards (SwipePager cards: true, PageCard; AlbumVersionsPage, OnlineAlbumVersionsPage). On phone; owner likes swipe-anywhere.
- 1c79a5ce owner's 6 fixes: duplicate warning no longer between versions (VersionDuplicates in AlbumVersions.swift, scripts/tests/version-duplicates.test.sh proven red), one toolbar (pagerShowsPage env), full-screen blended backdrops (SwipePager background:), download/add one version also gets the other, sound check waits for both versions complete and never caches a failed read. My files typechecked; owner hasn't checked yet.

## Next
1. Get an install with f2d6ebfa (0b's debug line "download failed <title> source= id= error=" in OfflineDownloadManager.download's catch) + 1c79a5ce; owner taps Download on BULLY once; pull log: xcrun devicectl device copy from --device abs-iPhone.coredevice.local --domain-type appDataContainer --domain-identifier com.thirdparty.musicreplica --source Documents/amr-touch.log --destination touch.log (grep -a). I asked 0b for this install (message may not have gone through: resend).
2. "HTTP -1" = TrackerKit TrackDownloader.download got a non-HTTP response: the stream address passed in isn't http(s) (file:// or custom scheme from player.resolveStreamURL, DatabaseStore.swift ~1160-1207). Find which from the new log line, write a failing test, fix.
3. Cancel resumes: not looked at yet.
4. Slider look: LibraryListsView.swift:445 uses Slider(value: .constant(progress)) as a progress bar: almost certainly the "slider" the owner sees. Replace with the shared download ring (see AlbumDownloadSummary / LocalAlbumView ring ~line 715) and ban Slider-as-progress in gate.
5. Reply to ab-17 when committed; send commits to applemusicreplica-0b to install.

## Owner checks waiting
Owner checks for 1c79a5ce (not yet given as a list): no yellow warnings on Bully songs; Share/3-dot once while swiping; blurred background fills screen and blends; downloading one version gets both; tile one name, each page its own.

## Dead ends
- Log of 12:04 build (11:52 session): "album download tapped BULLY songs=18", jobs created, each ends in ~20 ms, missing=17, circle stays "downloading". In the 11:52 build (BEFORE the both-versions change) the regular already failed this way, so album versions work is not the whole cause. No failure reason was logged then (hence f2d6ebfa).
- Local deluxe files sent with the batch are a no-op in DatabaseStore.download (returns early for existing local files); filterLatestVersions only touches tracker streams: neither explains -1.
- Previous log pull sometimes fails with a socket error: just retry.

## Repo state
Uncommitted:
     M .tdd/red/851a5b5f300d1d91473e48de59dd8cbb5cf65cca0a2d45861ca3f551848d51ff.txt
     M AppleMusicReplica.xcodeproj/project.pbxproj
     M AppleMusicReplica/Backend/Local/AlbumOrder.swift
     M AppleMusicReplica/Backend/Local/PlayHistoryStore.swift
     M AppleMusicReplica/Views/LibraryAlbumOrdering.swift
     M AppleMusicReplica/Views/LibraryView.swift
     M AppleMusicReplica/Views/PageDotsPlacement.swift
     M AppleMusicReplica/Views/RadioView.swift
     M AppleMusicReplica/Views/UniversalButton.swift
     M scripts/tests/album-order/main.swift
     M scripts/tests/page-dots/main.swift
    ?? .claude/skills/verify/evidence/
    ?? .gate-passed
    ?? .tdd/red/07de9df4fc99c73a4ca8d5ac96921f05fc07b03412b3d9b724feec31ecab251f.txt
    ?? .tdd/red/3bc7b9fe0cd189d98ef4f1f4c1926fcb38277ccd80e44044875a002c0b378a8b.txt
    ?? .tdd/red/66f74bd8d6d3f79288922eefe4f98b5caec274b118b00a9f3ca81083e11fde31.txt
    ?? .tdd/red/8caf91e6bacb2f7439f34ae3b377e901d6a2697b94a0ae4a86379117d11f33f3.txt
    ?? .tdd/red/ccb81f4189b579153a70666ed173cd1732f583cde0f1ad71824939387ba7125f.txt
    ?? .tdd/red/f273f2216bfe2ae50aae3b4c047869ef40e50d964d81d9ae69d5fc6bc2386e6e.txt
    ?? .tdd/red/f311d785dde30eef19bb15679f30efb80498589501b110333d4c4f497380bfad.txt
Not pushed:
    93973eb1 TODO: close album open lag, slow lyrics and library reload loop (owner: fixed)
    f2d6ebfa Debug log writes why each song download failed
    ad762456 Library artist list's 3-dot menu has Open Artist Page; the artist's Apple page is saved on the phone (names, covers, albums) and preloaded so it opens at once
    1c79a5ce Album versions: songs shared by regular and deluxe no longer show the duplicate warning; one toolbar while swiping; blurred backgrounds fill the screen and blend between versions; downloading or adding one version gets the other too; sound check waits for both versions to be fully downloaded and never saves a failed read
    fe9a683c TODO: Search close swipe lag fix and artist page versions to check
    efcaceb5 Search close swipe no longer searches the whole screen for the mini bar or writes log lines on every frame; the mini bar lookup logs how long it takes
    604bd85c Handoff: album versions chat's notes on the download path
    d11f77ed Handoff: download regression, artist page link (uncommitted, needs a compile fix), music bar fix waiting on install
