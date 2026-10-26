# Ponytail audit — worker 12: search services and Spotify

**Files read in full:** `SearchService.swift`, `SearchProvider.swift`, `PlaybackResolver.swift`, `SpotifyClient.swift`, `SpotifySettings.swift`.

What this repo does: an iOS Apple Music replica. It searches Apple, Deezer, Audius and a bundled YouTube-backed module at once, merges their results into one catalog, and plays full-length audio by resolving catalog rows through the module. Search runs on every keystroke, one person per device, with several network providers on a short budget (the code cites roughly 20 iTunes requests per minute). There is no server and no account.

## Must fix

1. **A new search briefly shows the previous query's albums** (`Backend/Search/SearchService.swift:L302`, `L175-184`)
   - **What this is:** Search paints the song results first, then repaints when the slower album search lands.
   - **Problem:** The first paint passes `albums: self.albums`, but nothing resets `self.albums` when a query starts. The cached branch builds rows from `cached.albums` but never assigns them to `self.albums`. Search "Taylor", then "Beatles": the Beatles screen shows Taylor's albums at the bottom until the album pass returns, up to 8 seconds.
   - **Fix:** Set `self.albums = cached.albums` in the cached branch, and pass `[]` (or that query's cached albums) on the first fresh paint. Two lines.
   - **If we skip it:** Wrong, tappable albums appear under the new results.

2. **A title-only match is accepted as the right song** (`Backend/Search/PlaybackResolver.swift:L281`, `L284-304`)
   - **What this is:** When a catalog row is resolved to full-length audio, the module's candidates are scored by shared title and artist words.
   - **Problem:** A shared title word scores 2, a shared artist word scores 2, and `bestMatch` accepts `score >= 2`. The comment says it requires "one title word + one artist word", but the code only requires the total. A catalog "Hello" by Adele matches "Hello" by Lionel Richie: title 2, artist 0, accepted. The app plays the wrong song instead of reporting no match.
   - **Fix:** Require an artist word too — accept only when `best.score >= 2` and the artist sets intersect (title words count 1, artist words 2, threshold 3). Keep the no-match error for everything else.
   - **If we skip it:** Users hear a different song, which is worse than "no full-length match".

3. **Cancelled searches keep their album pass running** (`Backend/Search/SearchService.swift:L224-227`)
   - **What this is:** The album fan-out starts in an unstructured `Task` so songs can paint first, and is awaited later.
   - **Problem:** `searchTask?.cancel()` cancels the search task but not that `Task`, and `await albumTask.value` does not return early when the caller is cancelled. Every superseded keystroke leaves 2–3 provider album requests running for up to 8 seconds. Typing a 12-character query can exceed the cited iTunes budget and bench providers.
   - **Fix:** Replace `let albumTask = Task { ... }` with `async let albums = albumFanOut(query:limit:)` and await it where it is used; structured concurrency cancels it with the search.
   - **If we skip it:** Wasted data, provider rate limits, and searches that get slower the more you type.

## Should fix

4. **The stream probe can download the whole song** (`Backend/Search/PlaybackResolver.swift:L161-175`)
   - **What this is:** Before trusting an Audius direct stream, the app makes a `bytes=0-1` request to check the content type and measure the bitrate.
   - **Problem:** `URLSession.data(for:)` reads the whole body. A server that ignores `Range` and answers 200 makes the app download a 30–50 MB file only to discard it, then playback downloads it again.
   - **Fix:** Use `URLSession.bytes(for:)`, read the response headers, and drop the stream (cancels the transfer), or treat a 200 as audio with an unknown bitrate without reading the body.
   - **If we skip it:** A multi-second stall and a data charge on tap against such a server.

5. **Search has no tests** (`AppleMusicReplicaTests/`)
   - **What this is:** Other subsystems have tests (lyrics, Last.fm, scanning, Vitrine); merge, ranking and matching have none.
   - **Problem:** Finding 2 is a pure function returning the wrong answer, and one test would catch it. The same applies to rank order and album/track de-duplication.
   - **Fix:** Add a small test file covering: title-only candidate rejected, title+artist candidate accepted, and `SearchService.rank` putting a ranked row before an unranked one.
   - **If we skip it:** These regressions stay invisible until someone hears the wrong song.

6. **The Spotify client secret sits in UserDefaults** (`Backend/Search/SpotifySettings.swift:L22-25`)
   - **What this is:** The user-pasted Client ID and Secret are written to the standard preferences plist.
   - **Problem:** UserDefaults is not the platform's secret store. The value travels in device backups and is readable by anything with container access. The file argues the secret is low-value, which is true, but Keychain already exists for this.
   - **Fix:** Store the Client Secret in Keychain; keep the ID and the enabled flag in UserDefaults.
   - **If we skip it:** Backups and forensic copies carry a working credential.

## Nice to have

7. **A permanent "no source" is reported as a transient failure** (`Backend/Search/SearchService.swift:L523-535`, `L257`, `L762-770`)
   - **What this is:** With no playback module installed, the module provider throws `SearchError.unavailable`, and the outcome loop counts it as a provider failure.
   - **Problem:** Settings reads "Retrying — No full-length source unavailable" for a condition no retry can fix, and the provider is benched after three searches.
   - **Fix:** Treat `.unavailable` as a distinct "not installed" state that neither counts toward the bench nor says "Retrying".
   - **If we skip it:** Misleading status and retries that cannot succeed.

8. **`SearchService.clear()` is dead and incomplete** (`Backend/Search/SearchService.swift:L446-453`)
   - **What this is:** A reset helper with no callers anywhere (grep of the whole tree).
   - **Problem:** It also leaves `rows` and `lastQuery` in place, so whoever calls it next gets stale results.
   - **Fix:** Delete it (about 7 lines).
   - **If we skip it:** Dead code and a trap for the next caller.

9. **`PlaybackResolver.clearCache()` is dead** (`Backend/Search/PlaybackResolver.swift:L241`)
   - **What this is:** A public cache reset with no callers; the file's own comment says so.
   - **Fix:** Delete it (3 lines).
   - **If we skip it:** Unused API surface.

10. **`SearchRelevance.ranked` is dead** (`Backend/Search/SearchProvider.swift:L591-605`)
    - **What this is:** A ranking helper whose own documentation says it is no longer applied to provider output.
    - **Fix:** Delete it; `SearchRelevance.score` stays because `SearchService.rank` uses it as a tie-break (about 15 lines).
    - **If we skip it:** More code to read and keep consistent.

11. **The Spotify search surface is wider than what is used** (`Backend/Search/SpotifyClient.swift:L32-38`, `L94`)
    - **What this is:** `Track` carries `id`, `album` and `duration`, and `search` is public; only `ranking` is called (grep).
    - **Fix:** Make `search` private and keep only `title` and `artist` in `Track`; drop the unused decoding (about 15 lines).
    - **If we skip it:** Three decoded fields and a public method nobody reads.

12. **The search cache key is case-sensitive** (`Backend/Search/SearchService.swift:L175`, `L265`, `L791`)
    - **What this is:** The 20-entry result cache is keyed by the raw query string.
    - **Problem:** "Beatles" and "beatles" are two entries; switching case re-fetches everything and evicts another query.
    - **Fix:** Lowercase the key only, not the query sent to providers.
    - **If we skip it:** Duplicate network work and faster cache eviction.

Verdict: Not healthy. Fix the stale album paint (1) and the title-only match (2) first; the uncancelled album pass (3) is the next one that will hurt under normal typing.

Lean: -45 lines, -0 dependencies possible.

Not checked: no build or tests were run (read-only, no terminal). `CatalogMerge` and `CatalogProviders` were read only where a call needed checking, so their own findings belong to worker 11. Layout, playback and UI behaviour were not exercised.
