# Ponytail audit — worker 9 (local library backend)

Scope: `Backend/Local/DatabaseStore.swift`, `LibraryScanner.swift`,
`MediaLibrary.swift`, `LocalSearchIndex.swift`, `SilenceTrimmer.swift`.
Read-only. Skill: `docs/ponytail/PONYTAIL-AUDIT.md`.

**What this repo does:** An iOS/iPadOS SwiftUI clone of Apple Music. This slice
is the local half: it walks `Documents/` for audio files, reads their tags with
AVFoundation, caches metadata plus tag overrides in JSON, groups tracks into
albums, imports folders/ZIPs, downloads online tracks into the same folder, and
offers a silence trimmer. **Load assumed:** one person's library, thousands of
tracks (the code cites ~9k rows), one background scan at a time plus download
batches of hundreds; a single app process, not a server.

## Must fix

1. **Two albums with the same title become one album**
   (`MediaLibrary.swift:L225-260`, `ArtworkStore.swift:L288-292`)
   - **What this is:** Albums are grouped by `ArtworkStore.albumKey`, which is
     the album title alone (trimmed and lowercased).
   - **Problem:** Queen's and ABBA's "Greatest Hits" produce the same key.
     Their tracks land in one `LocalAlbum` with one id, one cover and one
     track list; playback order and the album screen mix two artists. The
     comment at `MediaLibrary.swift:L252-254` says the key "carries the artist
     half", but it does not, so the stated protection is not there.
   - **Fix:** make the grouping key album title **plus** album artist (falling
     back to the track artist), and use the same composite key in
     `ArtworkStore.albumKey` so covers and pickers stay in step. The grouping
     change is in this slice; the artwork key is in `ArtworkStore.swift`.
   - **If we skip it:** any library with two same-named albums shows the wrong
     songs under the wrong album, and the cover picker applies one album's
     cover to the other.

2. **"Missing songs" lists every Add-to-Library stream row**
   (`DatabaseStore.swift:L635-639`)
   - **What this is:** Settings → Missing songs asks `missingTracks()` for rows
     whose audio file is gone.
   - **Problem:** `filePath(of:)` returns `nil` for catalog/module rows (they
     have no file by design), and the guard then returns `true`. Every album
     added with "Add to Library" appears as a missing file, ready for the bulk
     delete button, even though its audio was never meant to be local.
   - **Fix:** `guard let path = filePath(of: item) else { return false }` —
     only file-backed rows can be missing.
   - **If we skip it:** Settings lies about missing music, and "delete missing"
     removes perfectly good stream rows from the library.

3. **Tag edits do not reach the screen until relaunch**
   (`MediaLibrary.swift:L98`, `:L144-148`; callers `Views/MusicViews.swift:L2403-2404`,
   `:L2889`)
   - **What this is:** After renaming a song/album, the edit is written to
     `Tag Overrides.json` and the database, then `MediaLibrary.refresh()` runs.
   - **Problem:** `refresh` decides whether to rebuild albums by comparing the
     **set of track ids** (`cachedIDs != publishedTrackIDs`, `finalIDs !=
     publishedTrackIDs`). A rename keeps every id, so both checks are false and
     the old titles, album grouping and search index stay on screen. The same
     trap is already handled for artwork by `republishCachedLibrary()`
     (`L158`), but the two tag-edit call sites use `refresh()` instead.
   - **Fix:** call `republishCachedLibrary()` after tag overrides (both call
     sites), or add a small revision counter that `setTagOverrides` bumps and
     `refresh` compares alongside the ids.
   - **If we skip it:** the user types a new album name, taps Save, and nothing
     changes; relaunching shows it. That reads as a broken editor.

4. **Silence detection reports the wrong time when a buffer is not a multiple
   of the window** (`SilenceTrimmer.swift:L120-154`)
   - **What this is:** `edge` measures the first/last audible sample in a
     window and returns an absolute time.
   - **Problem:** `window = leftover + shorts`, but `sampleIndex += window.count`
     adds the leftover a second time (`L154`). When an audio buffer is not a
     multiple of 2048 samples (AAC packets are commonly 1024), the leftover is
     counted twice and every later position is too high by that amount, growing
     buffer by buffer. The head cut is then placed **after** the first audio,
     so a trim removes real sound; the tail cut under-measures and leaves
     silence.
   - **Fix:** advance by the new samples only (`sampleIndex += shorts.count`) or
     by `window.count - leftover.count`; keep `leftover` for the next window.
     One line, and add a test with 1024-sample buffers.
   - **If we skip it:** trimmed files start mid-word or still have dead air, and
     the original has already been moved to Archive.

5. **`..` is a valid artist/album folder name** (`DatabaseStore.swift:L1414-1418`,
   used at `:L1088-1091`)
   - **What this is:** Downloads build
     `Documents/<artist>/<album>/<nn - title>.<ext>`; each folder component is
     passed through `sanitizePathComponent`.
   - **Problem:** it removes path separators and control characters but accepts
     `.` and `..`. A module or catalog answer with artist `..` and album `..`
     makes the destination resolve two levels above `Documents` (the app
     container), and the track is written there. The filename cannot escape
     (slashes are replaced), but the directory can, and a colliding name would
     overwrite an app file. Remote metadata is not trusted input.
   - **Fix:** after trimming, `if cleaned.isEmpty || cleaned == "." || cleaned
     == ".." { return "Untitled" }`.
   - **If we skip it:** a hostile or malformed provider decides where files in
     the sandbox are written.

6. **Import deletes the existing file before it knows the copy works**
   (`LibraryScanner.swift:L309-320`, folder branch `:L585-592`)
   - **What this is:** Importing a file with the same name as an existing track
     is defined as "replace": the old file is removed, then the new one copied.
   - **Problem:** if the copy then fails (storage full, security-scoped read
     dies, iCloud placeholder), the old song is gone and the new one is not
     there. The folder/ZIP path does the same and hides the failure with
     `try?`.
   - **Fix:** copy to `destination.tmp`, then replace/move over the original
     only after the copy succeeds; count failures and surface them.
   - **If we skip it:** one failed import destroys an existing song with no
     error and no undo.

## Should fix

7. **A scan can delete a cover a download just wrote**
   (`LibraryScanner.swift:L226-229`)
   - **What this is:** After committing a scan, the artwork cache is pruned to
     the files referenced by the scan's working set.
   - **Problem:** `byPath` was loaded before the scan started. A download batch
     that flushes a new row and cover while the scan runs is not in that set, so
     its cover file is "unreferenced" and deleted; the new database row then
     points at a missing image.
   - **Fix:** build the keep set from a fresh `DatabaseStore.loadEntries()`
     *after* `commitScanResults`, under the same write lock.
   - **If we skip it:** a background scan finishing during a download leaves
     random albums with broken covers until the next artwork pass.

8. **Unmerge deletes the undo record before it changes the tags**
   (`DatabaseStore.swift:L312-329`)
   - **What this is:** "Unmerge" removes the `MergeRecord`, then rewrites the
     affected tag overrides.
   - **Problem:** if the override write fails (disk full) or the app is killed
     between the two, the tags stay merged and the only record of how to undo
     them is gone. The merge path explicitly records first for crash safety;
     unmerge does the opposite.
   - **Fix:** compute `updates`, apply `setTagOverrides(updates)`, then remove
     and save the record. Keep the record if nothing was applied.
   - **If we skip it:** a failed unmerge is permanent; the user must retag by
     hand.

9. **Regenerate Database is not protected from a running scan**
   (`DatabaseStore.swift:L695-705`; caller `Views/MusicViews.swift:L2047-2051`)
   - **What this is:** Settings → Regenerate removes the database and clears the
     mirrors, then starts a forced scan.
   - **Problem:** `regenerateDatabase` takes no `dbWriteLock` and does not stop
     an in-flight `scanIncremental`. That scan still holds its `byPath` and
     will `commitScanResults` afterwards, writing the old rows back over the
     wipe. A concurrent download flush can do the same.
   - **Fix:** take `dbWriteLock` around the removal and cache reset, and either
     await/cancel the running scan before regenerating or add a generation
     counter that `commitScanResults` checks and rejects.
   - **If we skip it:** Regenerate sometimes does nothing, and the user retries
     on a library that is now half-written.

10. **A corrupt JSON file silently becomes empty, then is overwritten**
    (`DatabaseStore.swift:L258-266`, `:L268-275`, `:L291-304`)
    - **What this is:** Merge history, tag overrides and the silence cache are
      decoded with `try?`; a failed decode returns `[:]`/`[]`, and the next save
      writes the empty value over the file.
    - **Problem:** `Merge Groups.json` is the only record of how to undo merges.
      One unreadable file (manual edit, truncated write from an older build,
      disk error) silently deletes every merge's undo history on the next
      merge.
    - **Fix:** on a decode failure, move the file to `…json.corrupt` and surface
      a message instead of returning an empty value; never overwrite a file
      that failed to decode.
    - **If we skip it:** a single bad byte permanently loses merge and trim
      history with no warning.

11. **The filename fallback can apply another song's tags**
    (`DatabaseStore.swift:L332-360`)
    - **What this is:** If an override is not found by full path, the code
      matches by last path component, accepting a single hit.
    - **Problem:** `A/01 Intro.mp3` and `B/01 Intro.mp3` are normal in a music
      library. If A's path changes (moved, restored from Archive, `/var` vs
      `/private/var` not canonicalized), the exact lookup misses, the one
      filename hit is B's override, and A gets B's title, album and cover.
    - **Fix:** require the override's parent folder to match, or match on
      filename plus artist and skip when either differs. Do not fall back to a
      hit from a different album.
    - **If we skip it:** a moved file can silently inherit unrelated metadata
      and cover art.

12. **Folder and ZIP imports report success when nothing landed**
    (`LibraryScanner.swift:L557-610`, `:L618-700`)
    - **What this is:** `importAnyItem` returns the number of files copied.
    - **Problem:** per-file copy failures are `try?` and skipped, ZIP write and
      decode failures are also `try?`, and the function returns `0`. The caller
      (`MediaLibrary.importFiles`) only shows an error when the function
      *throws*, so "0 imported" looks like an empty folder. Encrypted or ZIP64
      archives also produce 0 with no reason.
    - **Fix:** count failures and return them (or throw the first one); show
      "N of M imported, first error: …". A one-line `lastImportError` is
      already in place.
    - **If we skip it:** a failed import is silent, and the user retries the
      same archive.

13. **A decode failure is reported as "the whole song is silent"**
    (`SilenceTrimmer.swift:L58-74`, `:L103-118`)
    - **What this is:** `edge` returns `nil` both when it finds no audible
      sample and when it cannot create or start an `AVAssetReader`.
    - **Problem:** the head loop treats `nil` for every window as "silent from
      start to finish" and returns `headCut == duration`. A DRM-protected,
      malformed, or temporarily unreadable file is then described as all dead
      air, and the Trim All flow may archive the original for a cut that keeps
      nothing.
    - **Fix:** distinguish "no audio in this window" from "could not read";
      return a `Result`/enum and show "couldn't analyze this file" instead of
      an all-silent result.
    - **If we skip it:** an unreadable file is presented as a fully silent one,
      and bulk trim can move it to Archive.

## Nice to have

14. **Search lowercases every row on every keystroke**
    (`LocalSearchIndex.swift:L38-44`)
    - **What this is:** `search` calls `.lowercased()` on each song's title,
      artist and album for every query.
    - **Problem:** on the 9k-track libraries the code mentions, that is ~27k
      string allocations per typed character, on the main actor.
    - **Fix:** store one lowercase `searchText` per song when the index is
      rebuilt, then `contains` against it.
    - **If we skip it:** typing in Search does more work than it needs; whether
      it is visible depends on the device.

15. **Download job records only grow** (`DatabaseStore.swift:L724`, `:L1050`)
    - **What this is:** `jobs` keeps one entry per downloaded item for the
      lifetime of the app.
    - **Problem:** a 9k-track import leaves 9k `JobProgress` values (with URLs)
      in memory; nothing removes finished or failed jobs.
    - **Fix:** clear the batch's job entries when `downloadBatch` finishes, or
      cap the dictionary.
    - **If we skip it:** memory grows with every download in a long session.

16. **Legacy override keys pick a winner by dictionary order**
    (`DatabaseStore.swift:L103-118`)
    - **What this is:** When both `/var/...` and `/private/var/...` keys exist,
      "first wins".
    - **Problem:** Swift dictionary iteration order is not stable between
      launches, so the same file can show one override today and another
      tomorrow. The comment says first wins, but "first" is arbitrary.
    - **Fix:** iterate sorted keys, or prefer the `/private/var` key explicitly.
    - **If we skip it:** a rare library shows different tags on different
      launches.

17. **`emptyArchive` is declared `throws` but never throws**
    (`LibraryScanner.swift:L548-554`)
    - **What this is:** It removes each archived file with `try?` and returns.
    - **Problem:** callers must write `try`, but a failed delete is invisible;
      the archive still has files after "Empty".
    - **Fix:** either drop `throws` (lean) or collect and throw the first
      failure. One is honest; the current shape is neither.
    - **If we skip it:** "Empty Archive" can do nothing and report success.

18. **`rescanIfNeeded(urls:)` ignores its argument**
    (`MediaLibrary.swift:L219-222`)
    - **What this is:** The method takes a list of URLs but always calls
      `refresh()`, discarding them.
    - **Problem:** the name and parameter promise per-URL work that does not
      happen; callers must know that.
    - **Fix:** delete the parameter and the wrapper, and call `refresh()` from
      the drop handler.
    - **If we skip it:** a misleading API invites a future caller to pass a
      subset and expect only that subset to be scanned.

Verdict: **not healthy yet** — fix 1–6 first. The library can show two artists
as one album, claim stream rows are missing, hide tag edits, and a silence trim
can cut into the song.

Lean: about −12 lines possible (18, 17, 15 and the unused parameter in 18)
and no dependencies to remove.

Not checked: no build, tests, or on-device timing (read-only worker, no
terminal); callers outside these five files were only grepped where named
(`MusicViews` tag-edit call sites, `ArtworkStore.albumKey`). About five
micro-optimizations were left out.
