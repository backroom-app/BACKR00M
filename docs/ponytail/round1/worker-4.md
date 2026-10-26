# Ponytail audit — worker 4 of 18

Slice: `AppleMusicReplica/Views/MusicViews.swift` (3,396 lines),
`AppleMusicReplica/Views/AlbumDetailView.swift` (944 lines),
`AppleMusicReplica/Views/AlbumPresentation.swift` (149 lines).

Skill: `docs/ponytail/PONYTAIL-AUDIT.md` (sha256
`2b3223a02c386d1263e1b08343cb8eb3a53e444cdafb1d79e26c8ec2a8fcad28`),
`docs/ponytail/PONYTAIL-SKILL.md` (sha256
`9badd22a32e19cb884e46dfa8d3aae82bb81dfa5484105b8b4f0262df823a509`).

---

What this repo does: a SwiftUI copy of Apple Music for one phone. It browses
music files on the device and albums from online catalogs, plays audio, shows
lyrics and animated covers, and keeps a library database (JSON) on disk.
I assumed one person on one device with a library of hundreds to a few
thousand tracks and albums. That is the load judged below.

## Must fix

1. **Tag edits, album merges and cover picks never reach the library**
   (`Views/MusicViews.swift:2171`, `:2177-2180`, `:2403-2406`, `:2529`,
   `:2556`, `:2571`, `:2889`; `Backend/Local/MediaLibrary.swift:98`)
   - **What this is:** These seven actions write a tag override, a merge or a
     cover choice to the database, then call `MediaLibrary.shared.refresh()`
     so the screens update.
   - **Problem:** `refresh()` rebuilds `albums` only when the *set of track
     ids* changed (`cachedIDs != publishedTrackIDs`). Tag edits, merges,
     unmerges and cover assignments keep every track id, so the check is
     false and the album list is never rebuilt. You rename an album, merge
     two albums or pick a new cover, and the database has the new value while
     the grid and album screen keep the old one until relaunch. The code
     already has `republishCachedLibrary()` for exactly this case; it is only
     used by the artwork-cache path (`DatabaseStore.swift:603-606`).
   - **Fix:** after those writes call
     `await MediaLibrary.shared.republishCachedLibrary()` instead of
     `refresh()` — six one-line call changes. Or make `refresh()` compare a
     content signature (album key + title + art), not just ids.
   - **If we skip it:** merging looks broken, tag edits look ignored and the
     cover picker looks dead. Users retry and merge twice.

2. **Every catalog row is reported as a "missing song"**
   (`Views/MusicViews.swift:879`, `:1081-1086`;
   `Backend/Local/DatabaseStore.swift:633-637`)
   - **What this is:** Settings → "Manage missing songs" lists rows whose
     audio file is gone and offers "Remove all N missing songs".
   - **Problem:** `missingTracks()` returns `true` for every item with no
     file path (`filePath(of:)` returns nil), and catalog rows added with
     "Add to Library" have no file. So every streamed album the user added
     appears as missing, and the bulk button deletes those library entries.
     The function's own doc says "whose audio file no longer exists on disk".
   - **Fix:** skip items that are not local files:
     `guard case .localFile(let url) = item.source else { return false }`.
   - **If we skip it:** after adding a streamed album, Settings claims it is
     missing and offers to delete good library entries.

3. **Swipe-to-delete on an online album or playlist deletes nothing**
   (`Views/AlbumDetailView.swift:242-251`, `:557`;
   `Views/OnlineAlbumView.swift:44`; `Views/OnlinePlaylistView.swift:37`)
   - **What this is:** Every row gets a trash swipe and a "Delete Song"
     confirmation. Callers that pass neither `onDeleteSong` nor
     `onArchiveSong` fall through to `songs.remove(at:)`.
   - **Problem:** that removes the row from local `@State` only. The track
     list and database are untouched, so the next re-render (play state,
     library refresh) restores it. Both online screens pass neither callback,
     so their rows always behave this way.
   - **Fix:** attach `.swipeToDelete` only when one of the callbacks exists,
     and let the dialog action match it. One guard at line 557.
   - **If we skip it:** a destructive-looking control lies, and users think
     songs were deleted when they were not.

4. **Cover images are cached forever and never evicted**
   (`Views/MusicViews.swift:406`, `:416`, `:621`)
   - **What this is:** `ArtworkView` keeps static `fileCache`
     (path → `UIImage`) and `holdLastShown` (URL → `UIImage`);
     `ArtworkLoader.cache` keeps more images for the bar and palette.
     `ArtworkCache` is the bounded one (400 images / 120 MB).
   - **Problem:** none of the three static caches is bounded or cleared on a
     memory warning; holds are removed only when a URL turns nil. A 254 pt
     cover at 3x is about 2.3 MB decoded, so scrolling a 500-album library
     can retain more than 1 GB and the app is killed by the OS. Local files
     bypass the bounded cache entirely.
   - **Fix:** put file art in the same bounded cache, or wrap `fileCache` and
     the hold in the existing `LRUCache<String, UIImage>` (limit ~300 and
     ~16), and drop a hold once it has been used.
   - **If we skip it:** memory grows for the whole session and the app is
     eventually jetsammed; the crash report will not point at the covers.

## Should fix

5. **A 60 fps timer runs for the whole album screen to fade a divider**
   (`Views/AlbumDetailView.swift:672-720`)
   - **What this is:** `SwipeStateWatcher` starts a `CADisplayLink` when any
     row appears and, every frame, checks `isSwiped` on every row's cell and
     the cell below it.
   - **Problem:** a 15-row album does ~30 UIKit lookups every 16 ms, about
     1,800 per second, all the time, even with no swipe. That is CPU and
     battery for a 0.18 s fade, and it grows with rows per screen.
   - **Fix:** poll at 10 Hz instead of every frame (enough to catch the start
     and end of a swipe), or start the link from the row's pan gesture and
     stop it on release.
   - **If we skip it:** measurable idle power on the screen used most while
     music plays.

6. **Merge suggestions ignore the artist**
   (`Views/MusicViews.swift:1112-1140`, `:2549-2555`)
   - **What this is:** "Suggested" merge groups albums by
     `foldAlbumTitle(title)` alone; the confirm alert merges them under
     `group[0]`.
   - **Problem:** two different artists' "Greatest Hits" (or "Live",
     "Untitled") fold to one key and are offered as one split album. Tapping
     Merge rewrites the album artist of every track in both.
   - **Fix:** bucket by folded title *and* folded `album.artistName`, so only
     same-artist splits are suggested.
   - **If we skip it:** a plausible suggestion silently rewrites unrelated
     albums; Unmerge exists, but only if the user notices.

7. **Remote cover retries multiply a network failure**
   (`Views/MusicViews.swift:546-580`)
   - **What this is:** each remote `ArtworkView` runs `AsyncImage` once, then
     a task that calls `ArtworkCache.remember` up to four times with
     0.5 / 1 / 1.5 s backoff.
   - **Problem:** a 100-cover search grid on a dead network issues up to 500
     failing requests (5 per tile) with no shared negative cache. Every cell
     retries independently, so the queue stays busy and the radio keeps
     waking.
   - **Fix:** remember failures in `ArtworkCache` for a short window and skip
     the retry when the same host failed recently; or retry once, only for
     visible cells.
   - **If we skip it:** offline launch/search burns battery and covers are
     slow to appear when the network returns.

8. **A debug downloader ships in Settings**
   (`Views/MusicViews.swift:745-780`, `:3037-3396`)
   - **What this is:** "TEMP DEBUG — delete me" at the top of Settings calls
     `stageDebugEras()`, which downloads 17 hardcoded leak eras through
     ArtistGrid, forces `downloadLatestVersion = true`, and prints a status
     line.
   - **Problem:** every user sees and can trigger a mass download of the
     owner's personal era list, and it changes a user setting. The comments
     themselves say to delete it.
   - **Fix:** delete the Section, its state, `stageDebugEras` and the
     extension (about 350 lines).
   - **If we skip it:** shipped debug UI spends bandwidth and can fill
     storage.

9. **The feedback link goes to a placeholder address**
   (`Views/MusicViews.swift:1149`)
   - **What this is:** "Suggest a feature/change" opens
     `mailto:developer@example.com`.
   - **Problem:** `example.com` is reserved for documentation, so messages
     bounce or vanish, while the same section asks people to send ideas.
   - **Fix:** use the real inbox, or remove the row until there is one.
   - **If we skip it:** every suggestion is lost silently.

10. **Two-digit track numbers shift the song titles**
    (`Views/AlbumDetailView.swift:848`)
    - **What this is:** the number column is
      `Text(...).frame(minWidth: 14)`. The comment says the fixed 14 pt
      column puts titles at 51 pt.
    - **Problem:** `minWidth` lets a wider glyph grow the column. "10" is
      about 18 pt at 16 pt SF, so on albums with 10 or more tracks rows 10…n
      push their titles ~4 pt right while rows 1…9 stay put.
    - **Fix:** keep the layout width fixed:
      `Text(...).fixedSize().frame(width: 14, alignment: .center)`, or use
      one fixed column wide enough for two digits.
    - **If we skip it:** the row grid visibly jitters down long albums.

11. **Archive failures are silent**
    (`Views/MusicViews.swift:1265-1270`, `:1303`;
    `Views/AlbumDetailView.swift:259-263`)
    - **What this is:** restore/delete in `ArchiveView` use `try?` and then
      refresh the list; `archiveRow` removes a row only when the archive
      callback returns true.
    - **Problem:** if `restoreArchivedFile` throws (for example a file with
      the same name already exists in the music folder), the list simply
      stays the same and nothing says why. On an album, a file that vanished
      between render and tap makes the confirmation close with the row still
      there, and no message.
    - **Fix:** capture the error and show it (alert or status line); have
      `archiveRow` report a false result to the caller.
    - **If we skip it:** users repeat the action, and a failed restore looks
      like lost music.

12. **Dead code in the same two files**
    (`Views/AlbumDetailView.swift:410-421`; `Views/MusicViews.swift:2824`,
    `:2934`, `:2843`, `:2948`, `:1758-1775`)
    - **What this is:** `headerContent` duplicates `header` and is never
      referenced; `loading` in `TrackInfoPopoverView` is written and never
      read; `TrackInfoBody.onSaveEdits` is passed and never called (the
      toolbar calls `saveEdits` directly); the remote-roadmap block in
      `RoadmapView` is about 18 lines of commented code.
    - **Problem:** dead state and parameters make readers think there is
      another path, in a file that is already 3,400 lines.
    - **Fix:** delete the four pieces (about 40 lines). No behavior change.
    - **If we skip it:** every future edit has to re-check code that cannot
      run.

## Nice to have

13. **`MusicViews.swift` holds a whole feature area in one 3,400-line file**
    (`Views/MusicViews.swift`)
    - **What this is:** album glue, artwork views/loader, Settings, Archive,
      Trim, Artwork manager, Roadmap, merger, folder browser, tag editor,
      track info and the debug stager all live together.
    - **Problem:** one file, many jobs; a trim change cannot be reviewed
      without scrolling past settings and artwork, and the compiler
      type-checks all of it as one unit.
    - **Fix:** move each screen to its own file (`ArchiveView.swift`,
      `TrimManagerView.swift`, `ArtworkManagerView.swift`,
      `RoadmapView.swift`, `AlbumMergerView.swift`,
      `DirectoryListingView.swift`, `TrackInfoPopoverView.swift`,
      `TagEditorPopoverView.swift`). Leave the album glue and
      `ArtworkView`/`ArtworkLoader` here.
    - **If we skip it:** it keeps growing; the debug section shows what that
      looks like.

14. **A cover picked in the tag editor is written before Save**
    (`Views/MusicViews.swift:2361-2367`)
    - **What this is:** `storeCustomCoverData` writes the image file
      immediately; Save stores the path, Cancel discards the path.
    - **Problem:** pick a new cover, then Cancel or close the popover, and
      the file stays in the Artwork folder forever.
      `removeUnreferencedArtwork` runs during an artwork pass, not on cancel.
    - **Fix:** keep the `Data` in `@State` and write it in `saveOverrides`,
      or run the cleanup on cancel.
    - **If we skip it:** a few hundred KB per aborted edit accumulate with no
      UI to see them.

Verdict: fix 1 first — edits, merges and cover picks currently lie about
being applied. 2 and 3 are the next user-visible lies; 4 is the one that can
kill the app.

Lean: -400 lines, -0 dependencies possible (debug stager, dead code, and the
file split).

Not checked: I read all three slice files in full. I could not build, run on
a device, or measure memory/CPU (no terminal). I read `MediaLibrary.refresh`
and the `DatabaseStore` calls above for context only; other files were not
audited.
