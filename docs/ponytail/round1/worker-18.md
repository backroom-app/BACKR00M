# Ponytail audit — worker 18

What this repo does: Apple Music Replica is an iOS app that plays a local music library and streams catalog tracks from Apple Music / Spotify / modules. This slice covers `ArtistGridKit`, the app's own Swift package that fetches the ArtistGrid artist catalog and per-artist tracker sheets, searches them, resolves file-host links and downloads tracks, plus the app's unit tests and the MenuLab UI test.

Load assumed: one person on an iPhone browsing artist pages one at a time, with a local library of thousands of tracks and a flaky set of public file hosts. Tests are assumed to run on a developer machine or CI, sometimes offline. Nothing here runs on a server or for multiple users at once.

## Must fix

1. **The test suite goes to the network for up to three minutes** (`AppleMusicReplicaTests/VitrineEngineTests.swift:L63-L84`)
   - **What this is:** `testLiveAnimatedCoverResolves` asks Apple Music for a real animated cover and waits up to 180 seconds for it.
   - **Problem:** Unlike the package's live tests, which are skipped unless `ARTISTGRID_LIVE=1`, this one runs every time `xcodebuild test` runs. Offline, behind a captive portal, or after Apple changes the catalog, the whole suite fails after a three-minute wait. Even online it makes every test run at least that slow.
   - **Fix:** Gate it the same way: `try XCTSkipUnless(ProcessInfo.processInfo.environment["VITRINE_LIVE"] == "1", ...)` at the top, and document the flag next to the package's `ARTISTGRID_LIVE`.
   - **If we skip it:** CI is red on any offline machine, and local test runs cost three minutes for one asset check.

2. **A failed re-download deletes the copy that still works** (`Packages/ArtistGridKit/Sources/ArtistGridKit/TrackDownloader.swift:L60-L63`)
   - **What this is:** `download(from:to:)` writes to a temporary file, then removes `destination`, then moves the temp file into place.
   - **Problem:** Between the remove and the move there is no file at `destination`. If the move fails (disk error, file-system change, process killed), the old working download is gone and the new one is still in the system temp folder, which iOS purges. Re-downloading a track to repair it can therefore delete the playable copy.
   - **Fix:** Swap instead of delete-then-move: if `destination` exists, `try FileManager.default.replaceItemAt(destination, withItemAt: temporaryURL)`; otherwise `moveItem`. Nothing else changes.
   - **If we skip it:** A repair download that fails leaves the song missing even though it was playable before.

## Should fix

3. **The HTTP cache keeps every tracker body in memory forever** (`Packages/ArtistGridKit/Sources/ArtistGridKit/HTTPCache.swift:L23`, `:L86-L90`)
   - **What this is:** `HTTPCache` stores each response in a `[String: Entry]` dictionary and in a disk folder.
   - **Problem:** A tracker response is several megabytes. The dictionary has no limit, so browsing through twenty artists keeps twenty tracker payloads (and their `Data`) alive for the life of the app. The app does not call `clearCache()`.
   - **Fix:** Cap the memory layer, for example keep the eight most recently used entries (a small LRU on the existing dictionary) or use `NSCache` with a `totalCostLimit`. Disk can stay as the long-term cache.
   - **If we skip it:** Memory grows with every artist visited; a long browsing session can get the app killed by the system.

4. **A forced refresh still returns old data when the server errors** (`Packages/ArtistGridKit/Sources/ArtistGridKit/HTTPCache.swift:L99-L101`)
   - **What this is:** On a 5xx, `HTTPCache.data` returns the stale cached copy if one exists.
   - **Problem:** The fallback ignores `allowCache`. `fetchArtists(allowCache: false)` and `fetchTracker(..., allowCache: false)` promise a fresh fetch, but on a 502 they return the old body with no error. A caller cannot tell a fresh catalog from a stale one, and the live tests can pass while the service is down.
   - **Fix:** `if allowCache, let entry, http.statusCode >= 500 { return entry.data }`. When the caller asked to bypass the cache, throw `httpStatus`.
   - **If we skip it:** A refresh after editing a tracker silently shows the old tracker.

5. **One track can occupy a resolve worker for a minute** (`Packages/ArtistGridKit/Sources/ArtistGridKit/TrackLinkResolver.swift:L89-L96`)
   - **What this is:** `resolve(track:)` tries each link in order, and each network link can take 10 seconds to connect and 15 seconds in total (`resolveSession`, L28-L34).
   - **Problem:** There is no budget for the whole track. A track with four dead Imgur or Exoshare links occupies a worker for 40-60 seconds. The artist screen resolves a whole tracker with a fixed pool of workers, so a single bad track visibly stalls the rest of the "Checking links" progress.
   - **Fix:** Stop after the first two links, or wrap the loop in a 15-second deadline and return the first success; alternatively resolve the links concurrently and take the first non-nil result.
   - **If we skip it:** Trackers with many dead links make the artist page crawl, which is the exact problem the 10-second session was added to avoid.

6. **Any 200 response is saved as a song** (`Packages/ArtistGridKit/Sources/ArtistGridKit/TrackDownloader.swift:L52-L58`)
   - **What this is:** The downloader checks the HTTP status and nothing else before moving the body to `destination`.
   - **Problem:** File hosts often return an HTML page ("file expired", "too many requests") with status 200. That page is saved as `.mp3`; the download job reports success, and playback fails later. `fileExtension(for:contentType:)` exists but sees no response headers here.
   - **Fix:** Check `http.mimeType` before the move: accept `audio/*` and `application/octet-stream` (some hosts omit or generalise the type), and throw for `text/html`. One guard.
   - **If we skip it:** A dead link produces a corrupt library entry that looks downloaded until the user taps it.

7. **`TrackHit`'s identity is not unique** (`Packages/ArtistGridKit/Sources/ArtistGridKit/TrackSearch.swift:L8-L20`, id at L17; `Models.swift:L181-L192`)
   - **What this is:** A `TrackHit` is `Identifiable` by `track.stableID`, which is a hash of the first link, or of the title when there is no link.
   - **Problem:** A tracker can repeat the same link or the same title many times; the artist screen's own comment records 629 duplicate IDs in one Kanye tracker. The package's README tells consumers to write `ForEach(era.tracks, id: \.stableID)`, which drops or reuses rows when IDs repeat. The app avoids this only because it builds its own era+index+stableID key.
   - **Fix:** Make the advertised identity unique: give `TrackHit` an era plus position and return `"\(eraName)|\(position)|\(stableID)"`, or remove `Identifiable` so callers cannot use the non-unique value by accident. Update the README example.
   - **If we skip it:** Anyone following the package docs gets missing songs in the tracker list.

8. **The album-grouping tests lock in a rule that merges different artists' albums** (`AppleMusicReplicaTests/AlbumGroupingTests.swift:L25-L30`, `:L50-L56`)
   - **What this is:** `testTitleOnlyIgnoresArtist` and `testDifferentArtistsSameTitleCollapse` assert that albums group by title only, even when two different artists both have an album called "Greatest Hits".
   - **Problem:** The rule fixes the "billion duplicate albums" symptom for feature credits, but it also merges genuinely different albums. The tests make that the required behaviour, so the matching code cannot be fixed without editing them. Worker 9 reports the same issue from `MediaLibrary.group` / `ArtworkStore.albumKey`.
   - **Fix:** Group by `albumArtistName` when it exists, and fall back to title only when it does not (which still collapses feature-credit variants). Replace the "different artists collapse" test with one that keeps the two "Greatest Hits" apart.
   - **If we skip it:** Two artists' albums share one cover and one track list, and the tests prevent a fix.

9. **The fuzzy track ranker has no offline test** (`Packages/ArtistGridKit/Tests/ArtistGridKitTests/ArtistGridKitTests.swift:L262-L281`, `TrackSearch.swift:L44-L62`)
   - **What this is:** `TrackSearch.tracks(in:matching:)` scores titles, credits and notes and sorts the result.
   - **Problem:** The only test for it is `testLiveTrackerFetchAndSearch`, which needs `ARTISTGRID_LIVE=1` and the real Kanye tracker. A change that reverses the score order, drops notes or breaks the subsequence fallback passes `swift test` and only fails when someone runs the live test with network.
   - **Fix:** One offline test with a small hand-written `V3Response`: an exact title, a prefix match, a credits-only match and a notes-only match, asserting the exact title comes first. No network.
   - **If we skip it:** The package's main search path is untested in normal runs.

10. **The cache's destructive and error paths are untested** (`Packages/ArtistGridKit/Sources/ArtistGridKit/HTTPCache.swift:L101`, `:L119-L131`)
   - **What this is:** `HTTPCache` has tests for the freshness window and the 304 path, but not for the 5xx stale fallback, `invalidate` or `removeAll`.
   - **Problem:** `removeAll` deletes the cache directory, and the 5xx branch decides whether an outage looks like success. Both can break without a failing test. The 304 test is named "no download" but only counts requests; it never checks the body came from cache.
   - **Fix:** Two small `MockURLProtocol` tests: a 500 with a cached body (assert the cached body and the `allowCache` rule), and `removeAll` followed by a fetch (assert one new network request).
   - **If we skip it:** The next cache change can silently serve stale data or delete more than intended.

## Nice to have

11. **The subsequence scorer rescans the whole target from every start** (`Packages/ArtistGridKit/Sources/ArtistGridKit/TrackSearch.swift:L106-L130`)
   - **What this is:** `subsequenceSpan` walks `start` from 0 to the end, and for each start scans forward until the query is consumed.
   - **Problem:** In the worst case this is quadratic in the target length. `tracks(in:matching:)` runs it against every track's notes, so a scattered query over a long notes field on a multi-thousand-track tracker can stall the search. The app only uses `TrackSearch.artists` today, so this is latent; the README advertises the track search.
   - **Fix:** After the first match, move `start` forward while the window still contains the query (the standard minimum-window scan), which makes it linear. Or cap the notes text scored to a few hundred characters.
   - **If we skip it:** The advertised track search can freeze on large trackers.

12. **Two screenshots are taken and thrown away** (`MenuLabUITests/MenuLabTests.swift:L39`, `:L53`)
   - **What this is:** Each test builds an `XCTAttachment`, sets `lifetime`, and never calls `add`; the `attachment(...)` helper then captures a second screenshot and adds it.
   - **Problem:** The discarded line still performs a full-screen capture. Nothing is asserted with it, and it is one more thing to read in a diagnostic test.
   - **Fix:** Delete the two `XCTAttachment(...).lifetime` lines; the helper already attaches a named screenshot.
   - **If we skip it:** Only wasted work and noise; no test changes behaviour.

13. **A one-element loop and unused public helpers** (`Packages/ArtistGridKit/Sources/ArtistGridKit/ArtistGridAPI.swift:L136-L146`; `Models.swift:L289-L298`)
   - **What this is:** `invalidateTracker` loops over a single path; `clearCache`, `V3Response.isFlat` and `V3Response.allEraTracks` have no callers in the app or tests.
   - **Problem:** The loop is a leftover, and unused helpers are code that has to be read and kept compiling. The package is vendored inside this app, not a published dependency.
   - **Fix:** Drop the loop (`if let url = ...`), and either delete the unused helpers or state in the README that they are part of the package API. No behaviour change.
   - **If we skip it:** Small, permanent carrying cost.

14. **`suggestedFilename` has no length limit** (`Packages/ArtistGridKit/Sources/ArtistGridKit/TrackDownloader.swift:L81-L91`)
   - **What this is:** It strips characters that are illegal in a filename and returns `title.ext`.
   - **Problem:** A very long tracker title produces a filename over the 255-byte limit most file systems enforce, so the move in `download` fails after the body has been downloaded. The README tells callers to use this helper directly.
   - **Fix:** Keep the first ~100 characters (on a character boundary) after cleaning, and fall back to `"track"` if that leaves nothing.
   - **If we skip it:** A long title makes that one download fail with a file-system error.

Verdict: The package is small and mostly sound; fix the ungated live test and the delete-then-move download first, then cap the cache and give resolve a per-track deadline.

Lean: -40 lines possible (unused helpers, the one-element loop, two dead screenshot lines). No dependencies to remove.

Not checked: I did not build, run tests or profile — this worker has no terminal. All 15 slice files were read in full; caller context came from `HomeExploreView`, `DatabaseStore`, `project.yml`, `README.md` and the package manifest. Memory and timing claims are from the code, not measurements.
