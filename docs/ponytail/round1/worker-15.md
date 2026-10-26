# Ponytail audit — worker 15

Slice: `Backend/LastFM/*.swift`, `Backend/Modules/*.swift`, `Resources/BundledModules/youtubeMusicDirect.js`.

What this repo does: An Apple Music–style iPhone app. It keeps a local library, plays whole songs through installed JavaScript modules (the bundled one scrapes YouTube Music), and scrobbles plays to Last.fm. This slice is the Last.fm client, the JavaScript module host and registry, and the bundled YouTube Music module. I assumed one listener on one device, a handful of installed modules, and a scrobble every few minutes — not a server or many users.

## Must fix

1. **Module timers fire immediately and cannot be cancelled** (`Backend/Modules/ModuleEngine.swift:L128-137, L180-181`; `Resources/BundledModules/youtubeMusicDirect.js:L163-170`)
   - **What this is:** Module scripts get `setTimeout` and `clearTimeout`, bridged to native code.
   - **Problem:** The native bridge ignores the delay and runs the callback on the next main-loop turn. `clearTimeout` is an empty function and `setTimeout` always returns `0`. In the bundled module, `setTimeout(() => controller.abort(), 1000)` aborts its own visitor-id fetch almost at once, and the later `clearTimeout` cannot stop it.
   - **Fix:** Keep a `[Int: DispatchWorkItem]` table. Schedule with `asyncAfter(deadline: .now() + ms/1000)`, return the id, and make `clearTimeout` cancel and remove it.
   - **If we skip it:** YouTube requests go out without visitor data (more blocks), and any module retry, backoff or timeout fires in a burst.

2. **Modules can be installed over plain HTTP** (`Backend/Modules/ModuleRegistry.swift:L251-255`)
   - **What this is:** A pasted module URL is accepted if its scheme is `http` or `https`, and the downloaded file is executed.
   - **Problem:** Module scripts are third-party code that run inside the app with the `fetch` bridge. On a hostile Wi-Fi, an `http://` module can be replaced in transit with any script the attacker wants.
   - **Fix:** Require `https` for remote installs (`url.scheme == "https"`). Bundled and local files do not need a URL.
   - **If we skip it:** One pasted http URL is remote code execution inside the app.

3. **Last.fm credentials sit in plain preferences** (`Backend/LastFM/LastFMClient.swift:L36-67`; `Backend/LastFM/LastFMSettings.swift:L24-28`)
   - **What this is:** The API key, API secret and the Last.fm session key are stored in `UserDefaults`.
   - **Problem:** The session key is a long-lived credential that can scrobble as the user. A device backup or a forensic read of the app container returns it verbatim; `UserDefaults` has no per-item access control.
   - **Fix:** Store the API secret and session key in Keychain (`kSecClassGenericPassword`), read them once at launch, and migrate the two old defaults keys on first run. The API key itself is public and can stay.
   - **If we skip it:** A leaked backup lets someone write to the user's Last.fm history.

## Should fix

4. **A module promise that never settles waits forever** (`Backend/Modules/ModuleEngine.swift:L415-447`)
   - **What this is:** `awaitJS` converts a JavaScript promise into a Swift `async` call with a continuation.
   - **Problem:** There is no deadline. A module whose `searchTracks` or `getTrackStreamUrl` promise never resolves (a hung request inside its own JS) leaves Search or playback waiting forever, and every later module call queues behind it on the main actor.
   - **Fix:** Race the continuation against a 20–30 s `Task.sleep`; on timeout resume with `ModuleError.callFailed("timed out")`. Cancel the timeout when the promise settles.
   - **If we skip it:** One bad module makes search spin with no error and no way to retry.

5. **Resolved stream URLs are cached forever** (`Backend/Modules/ModuleRegistry.swift:L347-362, L392-396`)
   - **What this is:** `streamCache` maps module + track to a playable URL, and `clearStreamCache()` has no callers in the app.
   - **Problem:** YouTube media URLs carry an `expire=` time and the module itself caches them for at most 45 minutes. Play a track, wait an hour, play it again in the same session: the cached URL is dead and playback fails until relaunch.
   - **Fix:** Store an expiry with each entry (parse `expire=`, cap at 45 minutes) and treat an expired entry as a miss; or clear the entry when playback of that URL fails.
   - **If we skip it:** "It played earlier, now it won't" bugs in long sessions.

6. **Last.fm errors and the pending queue are never shown** (`Backend/LastFM/ScrobbleService.swift:L15-16, L108-127`; `Views/MusicViews.swift:L729-800`)
   - **What this is:** `ScrobbleService` publishes `pendingCount` and `lastError`. The settings screen observes the service but reads neither value. `flushCache` also sets `lastError = nil` after the loop.
   - **Problem:** An expired session or rejected scrobbles produce no visible message, and the "N scrobbles ignored" notice is wiped before the next render. The user believes scrobbling works while the cache grows or entries are dropped.
   - **Fix:** Show `lastError` and `pendingCount` as one line in the existing Last.fm section; clear `lastError` only on a later fully successful flush, not unconditionally.
   - **If we skip it:** Silent scrobble loss.

7. **Module settings are parsed but nothing can use them** (`Backend/Modules/ModuleModels.swift:L44-58`; `Backend/Modules/ModuleEngine.swift:L641-657`; `Backend/Modules/ModuleRegistry.swift:L350-353`)
   - **What this is:** Modules declare a `settings` block (the bundled one declares `quality`: Low / High / Best Available). The host turns it into `ModuleSetting` values, then never renders or passes the chosen value.
   - **Problem:** Playback always sends the module's declared default, so the quality selector a module author writes is decorative. No view reads `ModuleInfo.settings`.
   - **Fix:** Pick one. Either render the settings in the module row and pass the stored value to `streamURL`, or delete `ModuleSetting`, its parser and the settings field. The smaller fix today is deletion.
   - **If we skip it:** A dead contract that every module author will keep filling in.

8. **Every track is resolved with two player requests** (`Resources/BundledModules/youtubeMusicDirect.js:L377-410`)
   - **What this is:** `resolvePlaybackMedia` asks the iOS client for an HLS manifest first, then asks the Android client for audio-only formats.
   - **Problem:** Normal songs rarely have an HLS manifest, so the first request is wasted on every track: one extra network round trip before playback starts, and a second one when the Android request must be retried.
   - **Fix:** Ask the Android audio-only endpoint first (the common path) and use the iOS/HLS branch only as the fallback.
   - **If we skip it:** Slower playback start on every track.

9. **Two copies of the Last.fm preference keys** (`Backend/LastFM/LastFMClient.swift:L36-40`; `Backend/LastFM/LastFMSettings.swift:L24-28`)
   - **What this is:** Both types define `"lastfm.apiKey"` and `"lastfm.apiSecret"`.
   - **Problem:** They must stay identical. Rename one and the settings screen writes a key the client never reads; scrobbling silently stops.
   - **Fix:** Let `LastFMSettings` use `LastFMClient.Keys` (make it internal) or hoist one shared enum.
   - **If we skip it:** A future rename quietly disconnects the client.

10. **A failed visitor-id fetch is cached for 20 minutes** (`Resources/BundledModules/youtubeMusicDirect.js:L158-183`)
    - **What this is:** `getVisitorData` sets `cachedVisitorDataAt = Date.now()` at the end whether the fetch succeeded or failed.
    - **Problem:** A transient failure at launch (or the timer bug above) means no visitor data is attempted again for the full 20-minute TTL, and YouTube is more likely to block those requests.
    - **Fix:** Set the timestamp only when `responseContext.visitorData` was actually received; on failure leave it `0` so the next call retries.
    - **If we skip it:** One failed request degrades playback for 20 minutes.

11. **No tests for the module host** (`AppleMusicReplicaTests/` has none for `Backend/Modules`)
    - **What this is:** `unwrapModuleScript`, the fetch/storage bridges, promise bridging and the timer bridge have no test.
    - **Problem:** A small change to the wrapper or the promise path breaks every installed module at launch, with no failing test to say so.
    - **Fix:** One test that installs a tiny script (`return { id: "t", searchTracks: () => Promise.resolve({ tracks: [] }) }`), calls `searchTracks`, and asserts it returns; a second asserts `setTimeout(fn, 50)` is not called immediately and `clearTimeout` stops it.
    - **If we skip it:** Module breakage is found by launching the app and noticing search is empty.

## Nice to have

12. **The prewarm path cannot do anything** (`Resources/BundledModules/youtubeMusicDirect.js:L16, L490-495, L497-505, L515-520`)
    - **What this is:** `PREFETCH_LIMIT` is `0`, so `prewarmPlaybackMedia` slices to zero items. `lastSearchedTracks` exists only to feed it, and `resolveCachedDirectAudio` has no caller.
    - **Problem:** About 50 lines and two extra calls per search that can never have an effect.
    - **Fix:** Delete the prewarm function, `lastSearchedTracks`, `resolveCachedDirectAudio` and the `PREFETCH_LIMIT` constant. Re-add a prefetch when it is actually wanted.
    - **If we skip it:** Dead code that suggests prefetching exists.

13. **`storedScripts` is written and never read** (`Backend/Modules/ModuleRegistry.swift:L21, L157, L237, L419`)
    - **What this is:** A `[moduleID: script]` dictionary that is filled, cleared and set, but never queried; scripts are read from disk by `loadScript`.
    - **Problem:** Five lines of state that can drift from the files on disk.
    - **Fix:** Delete the property and its three assignments.
    - **If we skip it:** A second, unused copy of every module script in memory.

14. **An empty HTTP status check** (`Backend/LastFM/LastFMClient.swift:L150-157`)
    - **What this is:** An `if let http = response as? HTTPURLResponse, http.statusCode != 200 { }` block with only comments inside.
    - **Problem:** It reads as if non-200 responses are handled, but nothing happens; the real decision is in `FMResponse`.
    - **Fix:** Delete the `if` and keep the comment on the `return`.
    - **If we skip it:** A reader stops to work out what the branch does.

15. **The module media cache only expires on read** (`Resources/BundledModules/youtubeMusicDirect.js:L19, L121-140`)
    - **What this is:** `mediaCache` entries carry an expiry, but expired entries are only removed when that exact key is looked up again.
    - **Problem:** A long session that plays many tracks keeps one entry per track forever; the 45-minute TTL never frees anything that is not replayed.
    - **Fix:** Before inserting, drop entries whose `expiresAt` has passed (the map is small, a loop is fine).
    - **If we skip it:** Slow memory growth in a long listening session.

16. **Whitespace-only Last.fm keys look configured** (`Backend/LastFM/LastFMSettings.swift:L14-16`)
    - **What this is:** `isConfigured` checks `!apiKey.isEmpty` and `!apiSecret.isEmpty`.
    - **Problem:** Two spaces pass, enable the Connect button, and the request fails with a server error instead of saying the key is missing.
    - **Fix:** Compare `trimmingCharacters(in: .whitespacesAndNewlines)` before the emptiness check.
    - **If we skip it:** A confusing failed sign-in for a typo.

Verdict: Fix the module timer bridge and the plain-HTTP install first; then add the module-call timeout and the stream-cache expiry.

Lean: about −100 lines possible, no dependencies.

Not checked: build, tests and device behavior (read-only slice, no terminal). I read only the call sites needed to confirm hook semantics (`PlaybackCoordinator` passes real deltas to `playbackProgress`, so accumulation is correct) and the Last.fm section of `MusicViews`; the rest of the views, playback and search code belongs to other workers.
