# Hand-off: library writer, fix round (Dec 15)

Branch `claude/fix-library` (from build-dec14 dc5c742e). Plan and spec: `docs/owner-requests/PLAN.md` and `STATUS.md` on `claude/wizardly-allen-z1pay2`. Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

## Done (each with a test; none confirmed on a phone yet)
- #41 raw `<i>` tags: `DescriptionText` (Core/Search) cleans Apple bios, module bios and album notes; `HTMLText` moved to Core/Search.
- #40 artist About: one section, Apple first then Wikipedia, either alone; `[From Wikipedia]` one link tinted `ModSettings.accent`.
- #38 tall album header about square (`AlbumHeaderLayout.coverHeight`), title and Play row over the fade.
- #39 docked top-bar buttons keep one view (`hiddenWhile` uses opacity), so no rebuilt duplicate zooms in. Phone check needed.
- Amazon Music removed from Import Library; Spotify and YouTube Music steps are sign-in only (`ImportService.readsExportFile`).
- Opened Favorites and playlists show the Library tile's moving mosaic (`AlbumDetailView.coverItems`); also covers stats' #1.
- Delete Playlist: no alert, shared Undo toast.
- Album hold menu Edit (`AlbumEditOpen`) opens the page with the Edit panel.
- Album + says "Added <album> to your Library".
- #43: `Covers.albumMotion/albumMotionNow(disc:)` return nil when the disc has its own cover (`DiscCover`, Core).
- For social #10/#11: Library page change no longer closes Inbox.
- For chrome #19-20: own drop's Upload uses +.

## Left for the manager at merge
- NowPlayingView: pass `disc: track.coverDisc` to both `Covers.albumMotion*` calls.
- LibraryScanner: backend's `if !commitUpserts.isEmpty { await DuplicateLibrary.shared.sweep() }` after `ArtworkStore.removeUnreferencedArtwork()`.

## Not fixed
- #77 red empty-Library buttons: conflicts with the newer rule (red = destructive only); the buttons follow the accent.
- Matching hierarchy, community match sheet, Tune My Music, $2 import charge, App Store risk: features or decisions, not built.
- Namespaced IDs: already `catalog.<provider>:` / `module.<id>:`.

## Status
- DONE sent to the manager at a924e967; Release build of a924e967 passed on GitHub. Choose Export File is hidden for Spotify and YouTube Music on this branch (social's OK). Chrome adds the recapPending jump in LibraryView on its branch. The Chroma tile look was cancelled by the owner.

## Next
- Read the IPA, Gate and Release runs for the branch head (`gh api repos/backroom-app/BACKR00M/actions/runs?branch=claude/fix-library`), fix compile errors, then send "DONE library" to the manager.
- Local gate: only `ci-last-green.test.sh` fails, same as on the base branch (it needs GitHub).
