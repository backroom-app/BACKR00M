# Handoff 2026-11-28: song + music video in one row (option A)

Main chat. Phone is off; nothing installed since build 59655bff.

## Goal
Owner picked option A from https://claude.ai/artifact/Eq7wFpsLEdrowxN9XAmoEK: when an album has a song and its music video, show one row with a round TV button on the right; red when the video is picked. Tapping the row, Play and Shuffle use the song, or the video when picked.

## Done (committed with this handoff, latest edits NOT yet compiled)
- Pairing + queue rules, Foundation-only, tested: `SongVideoPairs.partners` / `.queue` at the end of AppleMusicReplica/Backend/Search/CatalogIdentity.swift; tests in scripts/tests/catalog-identity/main.swift (passing).
- AppleMusicReplica/Views/SongVideoSwitch.swift: `SongVideoChoice` (picked songs saved in settings key amr.songVideoPicked.v1) and `SongVideoSwitchButton`.
- `Song.videoBackendIndex` (Models.swift); `AlbumPresentation.pairingVideos` hides the paired video row in albums.
- AlbumDetailView: button left of the download disc, title space reserved, number column shows the TV when the video is picked.
- StartPlayback.album (now @MainActor), LocalAlbumView.playAt and OnlineAlbumView.play(at:) build the queue through `SongVideoChoice.shared.queue`.

## Next
1. Run scripts/app-typecheck.sh (the last run passed before the StartPlayback / playAt edits). Fix errors (StartPlayback.album callers off the main actor, if any).
2. Add "Play Music Video" / "Play Song" to the row's 3-dot menu (rowActions in AlbumDetailView).
3. Install once the phone is on; owner checks an album with a song and its video. Away from the Mac: use AltStore/Anisette (memory remote-install-altstore).
4. Owner still to answer: social draft https://claude.ai/artifact/4NkeL53CmPPw9SXk7f4PNG.
5. Owner asked to ask ChatGPT in their browser what features they discussed: the Chrome extension was not connected; retry when it is.
6. Music bar fix (docs/HANDOFF-2026-11-28-music-bar-and-remote-install.md) still waits for a phone check.
