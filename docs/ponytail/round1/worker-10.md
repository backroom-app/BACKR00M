# Ponytail audit — worker 10

## What this repo does:

An iOS SwiftUI recreation of Apple Music. It scans a local music folder into a JSON database, plays local files and streamed catalog/module tracks, and adds cover-art management, playlists, favorites, listening stats, lyrics, and lock-screen artwork. Load assumed: one person using one phone, a personal library of a few thousand songs, one app process at a time.

## Must fix

1. **Favorites disappear when the app's data container changes** (`FavoritesStore.swift:L22-L36`, id built at `LibraryScanner.swift:L477`)
   - **What this is:** Favorites are saved as a set of `MediaItem.id` strings, and a local item's id is `"local.<absolute file path>"`.
   - **Problem:** iOS moves Documents to a new container path after a device restore or reinstall. The scanner then makes new ids, while the saved set still holds the old ones. `FavoritesView` filters the live library by id, so every starred song silently vanishes even though the files are still there. Playlists have the same issue: their stored `MediaItem`s keep dead absolute paths, so playback reports "Audio file was deleted."
   - **Fix:** key local items by the path relative to `DatabaseStore.folder` (e.g. `local:Music/Artist/Song.m4a`), and when loading favorites/playlists, rewrite an old absolute id/path onto the current folder by its suffix. `ArtworkStore.rebasedArtworkURL` is the same repair, already written for covers.
   - **If we skip it:** every restore or fresh install wipes the user's favorites view and breaks their playlists, with no warning.

2. **The stats cache grows for the life of the app** (`PlayHistoryStore.swift:L36-L38`, `L232-L238`)
   - **What this is:** `stats(in:sortBy:)` memoizes results in `statsCache` under a key that includes `statsRevision`.
   - **Problem:** the revision changes on every recorded play, so each play creates new cache entries instead of replacing old ones. Each `StatsSummary` holds full top-artist/song/album arrays (potentially thousands of items). With the Stats tab open through a long listening session, memory grows without bound. The comment "12 combos max, no eviction needed" counts windows and metrics but misses the revision in the key.
   - **Fix:** keep the cache valid only for the current revision: when `statsRevision` changes, clear `statsCache` (or keep a single `cachedRevision` and reset on mismatch). A few lines.
   - **If we skip it:** a long session with the stats tab open can be killed by the OS for memory, and the leak is invisible until then.

3. **A disc-cover change can overwrite a library scan** (`ArtworkStore.swift:L455-L461`)
   - **What this is:** `applyArtworkPass()` loads every database row, reconciles the artwork, then persists the whole map.
   - **Problem:** it does the load → mutate → persist sequence without `DatabaseStore.dbWriteLock`, while every other writer (scan commit, add-to-library, tag overrides) holds that lock end to end. If a scan commits new songs between the load and the persist, the pass writes its older snapshot and those songs disappear until the next scan. The file's own comment (`DatabaseStore.swift:L429-L434`) says every full-database rewrite must hold this lock.
   - **Fix:** move the sequence behind one `DatabaseStore` method that takes `dbWriteLock` (it is `fileprivate` today, so the helper belongs in `DatabaseStore`), or give `applyArtworkPass` a lock-taking `mutateEntries` entry point.
   - **If we skip it:** changing a cover during the launch scan can drop freshly scanned tracks, which then look "missing" until the next refresh.

## Should fix

4. **Playlist save errors are swallowed** (`PlaylistStore.swift:L121-L125`)
   - **What this is:** every playlist edit ends in `persist()`, which encodes and writes with `try?`.
   - **Problem:** a full disk or a file-protection error makes the write fail silently. The in-memory list still looks saved; the next launch loads the previous file, so the user's playlist edit is gone and nothing was reported. The same pattern exists in `ArtworkStore.saveRegistry` and the debounced `PlayHistoryStore` write.
   - **Fix:** have `persist()` return `Bool`, log the failure (`NSLog`/`print`) and keep a dirty flag so a later mutation retries. Do not add a UI layer for it.
   - **If we skip it:** a failed write looks like a successful save until the app restarts.

5. **Every playlist edit re-encodes the whole playlist file on the main thread** (`PlaylistStore.swift:L121-L125`, called at L59, L69, L74, L85, L92, L108)
   - **What this is:** `PlaylistStore` is `@MainActor` and `persist()` synchronously JSON-encodes every playlist and writes the file.
   - **Problem:** with a large playlist, adding one song or finishing one drag re-encodes the entire collection on the UI thread and blocks animation. `PlayHistoryStore.persistSoon()` already solves exactly this with a 1.5 s debounce and an off-main write.
   - **Fix:** reuse that debounced pattern (or extract it into one small helper) for playlist writes. The in-memory array stays the source of truth.
   - **If we skip it:** playlists get noticeably laggy as they grow, and a drag-reorder can hitch.

6. **Drag-reordering a playlist crashes if two items share an id** (`PlaylistStore.swift:L100`)
   - **What this is:** `reorder` builds a lookup with `Dictionary(uniqueKeysWithValues:)` from the playlist's item ids.
   - **Problem:** that initializer traps when a key appears twice. `add()` prevents duplicates, but an imported or hand-edited `Playlists.json` can contain them, and the crash happens on a normal drag.
   - **Fix:** build the dictionary with a loop (`for item in items { byID[item.id] = item }`), which keeps the last copy instead of trapping.
   - **If we skip it:** one bad playlist file makes every reorder attempt crash the app.

7. **Registry and choices writes can land out of order** (`ArtworkStore.swift:L249-L260`, `L271-L282`)
   - **What this is:** both savers update the in-memory cache under `prefsLock`, then release the lock and write the JSON file.
   - **Problem:** the scan pass and a Settings-driven artwork pass can both save the registry. Whichever thread finishes its file write last wins, so an older registry snapshot can overwrite a newer one on disk. The in-memory cache stays correct for this launch; the next launch reads the stale file and loses candidate covers.
   - **Fix:** encode and write while still holding the lock (or serialize both writes on one serial queue). The file is small, so holding the lock through the write costs nothing.
   - **If we skip it:** cover choices and the "covers this disc has carried" list can silently roll back after a relaunch.

8. **Clearing history may not stick, and the relaunch path guarantees it can be lost** (`PlayHistoryStore.swift:L96-L99`, `L116-L128`; `ModSettings.swift:L117-L135`)
   - **What this is:** `clear()` cancels the pending save and schedules a new one 1.5 s later. `ModSettings.relaunchForTabRoleChange` calls `exit(0)` 0.4 s after a toggle.
   - **Problem:** clearing history and then flipping the "connected search tab" setting exits the app before the debounced write runs, so the old history comes back on the next launch. The same window loses a just-played track.
   - **Fix:** add a `flushNow()` that writes synchronously, call it before `exit(0)` (and from `applicationWillTerminate` if the app has one). Keep the debounce for normal edits.
   - **If we skip it:** the user clears 50k history rows, restarts, and they are back.

9. **ModSettings does not persist a clamped column count** (`ModSettings.swift:L94-L102`)
   - **What this is:** `libraryGridColumns` snaps any value outside 2/3/4 to 2.
   - **Problem:** the reassignment inside `didSet` does not fire `didSet` again, and the early `return` skips the `defaults.set`. A programmatic set to 5 leaves 2 on screen but the old value on disk, so the next launch shows the old count.
   - **Fix:** compute and persist the clamped value directly, assigning only when it differs.
   - **If we skip it:** only a non-UI caller hits it today; the setting and disk can still disagree.

## Nice to have

10. **Dead `persist()` in PlayHistoryStore** (`PlayHistoryStore.swift:L131-L134`)
    - **What this is:** a private synchronous save helper that nothing calls; all writes go through `persistSoon()`.
    - **Problem:** dead code that looks like a second save path.
    - **Fix:** delete it. −4 lines.
    - **If we skip it:** a reader has to check both paths before changing persistence.

11. **The artwork pass prints a perf line on every scan** (`ArtworkStore.swift:L303-L309`)
    - **What this is:** `reconcileArtwork` wraps itself in a `CFAbsoluteTimeGetCurrent` and `print("[Perf] …")`.
    - **Problem:** library scans are already the slow path, and this always writes to the console (device builds included).
    - **Fix:** drop the timer and the print, or gate it behind an existing debug flag.
    - **If we skip it:** console noise only; no user-visible effect.

Verdict: fix 1 and 2 first — they lose user data and memory silently. 3 is a race that only shows up during a scan, but the same lost-rows outcome makes it worth closing now.

Lean: −4 lines possible (finding 10). No dependencies to remove.

Not checked: nothing was built or run (read-only worker, no terminal). I read all seven slice files in full and only consulted `DatabaseStore`, `LibraryScanner`, `PlaybackCoordinator` and the views for callers; I did not audit those files. Memory and timing claims are from code structure, not measurements.
