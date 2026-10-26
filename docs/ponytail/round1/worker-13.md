# Ponytail audit — worker 13 (lyrics)

What this repo does: this is a macOS SwiftUI clone of Apple Music. It plays a local music library and streamed tracks from bundled modules, and it fetches lyrics from several free web services, parses them (plain, LRC line timing, or TTML word timing), shows them in a lyrics pane, and bakes word-timed clips for the lock screen. I read the three files in my slice in full. I assumed one person using the app on a Mac, with a library of thousands of tracks, and every track change starting a lyrics lookup while the pane and the lock-screen renderer may already be reading the same track.

## Must fix

1. **Another song's lyrics can win through the ISRC shortcut** (`Backend/Lyrics/LyricsService.swift:L767-812`)
   - **What this is:** To get word-timed lyrics, the app first asks Deezer for the track's ISRC (a recording code), then downloads `lrc.red/s/<ISRC>.ttml` and returns it before any title search.
   - **Problem:** `searchISRC` prefers a result with the same artist and a duration within four seconds, but when no result passes that test it returns the first ISRC in the five search results anyway (`L793`), even if that row is another recording. `biniByISRC` never checks the sheet's title or artist, and `resolve` returns it immediately (`L195-198`). Example: search "Hello" by Adele on a day when Deezer's top rows are covers; the cover's ISRC is used and the cover's words are shown under Adele.
   - **Fix:** Delete the fallback on `L793`. Return `nil` when no result passes the artist and duration check, so the chain falls through to the normal Bini, QQ and LRCLIB title search. If a fallback is kept, require `titleMatches(...)` before using it.
   - **If we skip it:** the app confidently shows the wrong recording's lyrics, and the user has no way to tell.

2. **A network blip hides lyrics until the app is relaunched** (`Backend/Lyrics/LyricsService.swift:L133-147`)
   - **What this is:** `lyrics(for:)` stores every answer in a per-track cache, including "no lyrics".
   - **Problem:** `resolve` returns `nil` both when every provider says "no lyrics" and when every request failed. Open the lyrics pane once while offline, or while Unison, QQ and LRCLIB are all timing out, and that miss is cached for the rest of the process. Reconnecting and reopening the pane still says "No lyrics", and the lyrics button stays dimmed. Only the refresh button or a relaunch retries. `LyricLockScreenService` also adds the track to `noSyncedLyricsIDs` (`LyricLockScreenService.swift:L82`), so the lock screen stops trying too.
   - **Fix:** Give cached misses a short life: store the time beside the miss and retry after about five minutes. Or do not cache a miss when nothing answered (keep real "no such lyrics" answers cached).
   - **If we skip it:** a one-minute outage looks like "this song has no lyrics" for the rest of the session.

## Should fix

3. **The timeout is per request, not per resolve** (`Backend/Lyrics/LyricsService.swift:L118-132`, `L173-226`, `L228`; `Backend/Audio/LyricLockScreenService.swift:L72`)
   - **What this is:** The comment promises "8s per request / 15s total per resolve". `timeoutIntervalForResource` limits one request, not the serial chain.
   - **Problem:** `resolve` walks Unison, Deezer, lrc.red, Bini search plus up to three files, QQ with up to three artist searches plus the lyric call, LRCLIB with up to twelve exact and fuzzy calls, then lyrics.ovh. That is about two dozen requests, each allowed eight seconds. One host that accepts the connection and then stalls adds eight seconds per call. `candidates` (the refresh path) has no early exit and always runs all of them. The lock screen calls `candidates(...).first(where:)` (`LyricLockScreenService.swift:L72`) and therefore waits for the whole chain before showing any words; until then MusicBackend holds the animated lock-screen slot empty.
   - **Fix:** Put one deadline around `resolve` and `candidates`: race the work against a 15-second sleep and cancel the loser. For the lock screen, add a `firstSyncedCandidate` that returns as soon as any synced sheet lands.
   - **If we skip it:** "Looking for lyrics…" and a blank animated lock-screen slot can last a minute or more on a flaky network.

4. **An auto-saved plain sheet blocks a better synced one forever** (`Backend/Lyrics/LyricsService.swift:L184`, `L142`, `L369`)
   - **What this is:** Every resolved sheet is saved to `Documents/Lyrics/`, and on later plays `resolve` returns the saved sheet before asking Unison, Bini or QQ.
   - **Problem:** If the first play had one Unison timeout but lyrics.ovh answered plain text, that plain sheet is saved. Every later play returns it at `L184`, so word-synced lyrics are never fetched again. A provider being briefly down during the first resolve has the same effect.
   - **Fix:** Early-return a saved sheet only when `saved.isSynced`. Keep a plain saved sheet as the last fallback after the live chain, or only auto-save synced sheets and leave plain text in the memory cache.
   - **If we skip it:** the karaoke/word-fill experience is lost permanently for tracks first resolved during an outage.

5. **The same track is fetched several times at once** (`Backend/Lyrics/LyricsService.swift:L133-147`, `L167-170`)
   - **What this is:** The cache only holds finished answers. Nothing records a lookup that is already running.
   - **Problem:** At the start of a track, `LyricLockScreenService.startMonitoring` (`L57`), the lyrics pane (`Views/QueueListView.swift:L1636`) and the Now Playing prefetch (`Views/NowPlayingView.swift:238`, which includes the current track) can all call `lyrics(for:)` for the same id before the first finishes. Each call runs the whole chain, so one track start can make two or three copies of the same two dozen requests. That doubles rate-limit risk and network use.
   - **Fix:** Keep `inFlight: [String: Task<Lyrics?, Never>]`. If a lookup exists, await it instead of starting another, and remove it when it completes.
   - **If we skip it:** every track change with the player open and lock-screen lyrics on does duplicate provider work.

6. **Turning off lock-screen lyrics leaves the monitor running** (`Backend/Audio/LyricLockScreenService.swift:L48-53`, `L134-142`)
   - **What this is:** `startMonitoring` returns immediately when the Mod Settings switch is off, before `stopMonitoring()`.
   - **Problem:** After the switch is turned off mid-track, the old `clockCancellable` (five ticks a second) and `loadTask` stay alive. `update` keeps calling `republishNowPlaying()` on line changes for the old sheet. Nothing cleans up until the feature is turned on again and another track starts, or the app quits.
   - **Fix:** Call `stopMonitoring()` on the disabled branch, or move it above the guard.
   - **If we skip it:** the clock subscription and extra now-playing pushes continue for the rest of the session.

7. **The lyrics.ovh fallback breaks on names with a slash** (`Backend/Lyrics/LyricsService.swift:L560-565`)
   - **What this is:** Artist and title are percent-encoded with `.urlPathAllowed`, which leaves "/" unescaped, and then placed in the URL path.
   - **Problem:** `AC/DC` becomes `https://api.lyrics.ovh/v1/AC/DC/Back In Black` — extra path segments, so the request 404s. Titles like "Intro / Outro" fail the same way. This is the last plain-lyrics fallback, so those tracks show "No lyrics".
   - **Fix:** Encode with `.urlPathAllowed` minus "/", or build the URL with `URLComponents` and set the path.
   - **If we skip it:** a class of real artists never gets the fallback.

8. **Line breaks from TTML do not round-trip** (`Backend/Lyrics/TTMLParser.swift:L34-38`, `L91-92`; `Backend/Lyrics/LyricsService.swift:L419-430`)
   - **What this is:** `<br>` adds a newline to the paragraph text, but when the paragraph has spans the line is rebuilt from the span texts. `exportLRC` writes line text as-is.
   - **Problem:** `<p><span>one</span><br/><span>two</span></p>` renders as "onetwo" because the break was written to the paragraph buffer and the spans are used instead. If the paragraph has no spans, the newline survives into the saved `.lrc`, where the second half becomes an untimed line on reload (LRC has one line per timestamp).
   - **Fix:** Fold `<br>` into the word stream (append "\n" to the previous word), and replace "\n" with " " in `exportLRC`.
   - **If we skip it:** some word-timed files lose their line breaks, and their offline copies lose timing for the second half.

9. **The TTML parser and the Genius matcher have no tests** (`AppleMusicReplicaTests/LyricsParsingTests.swift`)
   - **What this is:** The LRC parser has seven tests. `TTMLParser` (the main word-sync source) and `GeniusMeanings.apply` (the pure line matcher) have none.
   - **Problem:** A whitespace-folding or time-format regression in TTML silently mangles or drops every word-timed sheet, and a matching regression underlines the wrong lines. Neither fails a test today.
   - **Fix:** Add three focused tests: a two-span paragraph with spaces and a `<br>`, a paragraph whose spans have no `end`, and one `titleMatches` case that must reject a different song.
   - **If we skip it:** these paths can break while the suite stays green.

10. **QQ and LRCLIB search with leak titles that Bini and lyrics.ovh clean** (`Backend/Lyrics/LyricsService.swift:L931-933`, `L1201-1209`)
    - **What this is:** `titleCandidates` only trims. It never calls `sanitizeTrackQuery` (which strips emoji and `[v7]`-style tags), and `qqMatch` queries only the full first candidate.
    - **Problem:** A module title like "Song 🔥 [v7]" goes to QQ and LRCLIB with the emoji and tag, while Bini and lyrics.ovh strip them first. QQ also ignores the clean head candidate it computed, so a track that needs cleaning loses those two searches more often and the chain gets longer.
    - **Fix:** Sanitize each candidate inside `titleCandidates` (one line), and let `qqMatch` query each candidate rather than only the first.
    - **If we skip it:** leak-sourced tracks miss two providers that would otherwise have words.

## Nice to have

11. **LRC `[offset:…]` is ignored** (`Backend/Lyrics/LyricsService.swift:L1259-1290`)
    - **What this is:** Standard LRC files can carry `[offset:500]` to shift every timestamp; the parser skips it as a metadata tag.
    - **Problem:** A `.lrc` sidecar authored with an offset plays half a second early or late, and the in-app timing offset knows nothing about it.
    - **Fix:** Parse `offset` as milliseconds and add `offset / 1000` to every timestamp.
    - **If we skip it:** those sidecars stay slightly out of sync.

12. **`exportLRC` can write `[00:60.00]`** (`Backend/Lyrics/LyricsService.swift:L419-430`)
    - **What this is:** Minutes are truncated from the raw time, then seconds are formatted with `%05.2f`, which rounds.
    - **Problem:** A line at 59.999 seconds becomes minute 0, second "60.00". Our parser reads that as 60 seconds, but stricter players may reject or misplace it.
    - **Fix:** Round to centiseconds first, then compute minutes and seconds from the rounded value.
    - **If we skip it:** rare one-line timing glitches in exported sidecars.

13. **TTML lines without a `begin` on `<p>` are dropped** (`Backend/Lyrics/TTMLParser.swift:L38`)
    - **What this is:** A line is kept only when the `<p>` element has a `begin`.
    - **Problem:** TTML that times only the spans (the `<p>` has no begin) loses the whole line even though its first span has a time. This is valid TTML.
    - **Fix:** Fall back to the first word's start when the paragraph has no begin.
    - **If we skip it:** some word-timed files are missing lines.

14. **The clock runs for tracks with no synced lyrics** (`Backend/Audio/LyricLockScreenService.swift:L109`)
    - **What this is:** The 0.2-second clock subscription is installed even when `synced` is nil, and `update` then returns immediately on every tick.
    - **Problem:** Every lyrics-less track keeps a 5 Hz sink doing nothing for its whole duration. It is replaced on the next track, so this is waste rather than a leak.
    - **Fix:** Move the subscription inside the `if let synced` block.
    - **If we skip it:** a small constant CPU cost whenever the feature is on.

15. **The lyrics service is several jobs in one 1,670-line file** (`Backend/Lyrics/LyricsService.swift:L1322-1660`)
    - **What this is:** `LyricsService` covers provider HTTP, the cache, disk persistence, LRC parsing, TTML parsing and the Genius web scrape. The Genius part alone is about 250 lines.
    - **Problem:** The pure Genius matcher (`apply`) is buried here and untested, and a change to provider order touches the same file as a change to sidecar export.
    - **Fix:** Move `GeniusMeanings` into its own file. It keeps the same cache behavior, and the matcher becomes easy to test. Also inline `cacheGet`/`cacheSet` (`L90-101`): they only wrap `LRUCache.value(for:)` and `set(_:for:)`, so 12 lines disappear.
    - **If we skip it:** the file keeps growing and the untested matcher stays hidden.

Verdict: fix the ISRC fallback first, then stop caching transient misses as "no lyrics", then put a real total deadline on the provider chain.

Lean: -12 lines, -0 dependencies possible.

Not checked: I did not build, run, or measure anything (read-only worker, no terminal). Provider response times and request counts are from the code's own timeouts, not measurements. I read the three slice files in full, plus the tests and the call sites named above; I did not read `LyricVideoRenderer` beyond the two call sites, and I did not verify any provider behavior against the live services.
