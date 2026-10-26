# Worker 19 — domain models (`MusicModels.swift`)

**What this repo does:** a SwiftUI Apple Music replica. It scans a local music
folder into a JSON metadata database, searches Apple/Deezer/Audius/Spotify
catalogs, plays local files and streamed previews through AVFoundation, resolves
lyrics from several providers, and scrobbles to Last.fm. This slice is the shared
model file every one of those services and screens uses.

**Load assumed:** one person on one Mac, a library of up to a few thousand
tracks, a queue of a few hundred, and a UI at 60 fps. Persisted JSON is read at
launch and written on every scan and tag edit.

## Must fix

1. **A lyrics-schema change makes every saved lyric sheet unreadable** (`AppleMusicReplica/Backend/Models/MusicModels.swift:L245-L280`, decoded at `AppleMusicReplica/Backend/Lyrics/LyricsService.swift:L388-L395`)
   - **What this is:** `Lyrics`, `LyricLine` and `LyricWord` are saved as JSON
     sidecars under `Lyrics/*.json` and loaded with
     `JSONDecoder().decode(Lyrics.self, …)` inside a `try?`.
   - **Problem:** their `Codable` is synthesized. A property default does not
     make a key optional in Swift — the synthesized decoder still calls
     `decode` for every non-optional field. This model has grown fields over
     time (`words`, `meaning`, `translation`, `source`, `altSources`, plus the
     random `id`s). Any sidecar written before one of those existed throws, and
     the `try?` turns that into "no lyrics". The user loses offline and
     lock-screen lyrics after an update, with no message.
   - **Fix:** one small `init(from:)` on `Lyrics`, `LyricLine` and `LyricWord`
     using `decodeIfPresent` for the added fields — exactly what this file
     already does for `MediaItem.isrc` at L84-L89. Keep the required old fields
     strict.
   - **If we skip it:** every lyric sheet saved by an earlier build silently
     stops loading; the app re-fetches over the network or shows nothing.

2. **`MediaItem.id` says "stable" but is the absolute file path** (`MusicModels.swift:L8-L11`, built at `AppleMusicReplica/Backend/Local/LibraryScanner.swift:L477`)
   - **What this is:** a local row's id is `local.<url.path>`, documented as
     "Stable identifier".
   - **Problem:** renaming a file, moving the library folder, or mounting the
     same drive at a different path changes every local id. Favorites and play
     history key on the id, tag overrides key on the path, and the lyric
     sidecar filename is derived from the id. A folder rename therefore empties
     Favorites, orphans listening history, and makes saved lyrics unfindable
     even though the audio is untouched.
   - **Fix:** give local rows an id that survives a move — a library-relative
     path plus a volume identifier, or a persisted row UUID — and keep the
     absolute URL in `TrackSource.localFile` for playback only. Migrate once.
     If path identity is intentional, delete the word "Stable" and document the
     cost.
   - **If we skip it:** moving the music folder silently resets favorites,
     history and lyrics for the whole library.
   - **Cross-slice:** the id is built in `LibraryScanner`, and the consumers are
     `FavoritesStore`, `PlaylistStore`, `PlayHistoryStore` and `TagOverride`.

3. **One unreadable row empties the whole metadata database** (`MusicModels.swift:L91-L113`; `AppleMusicReplica/Backend/Local/DatabaseStore.swift:L447-L457`)
   - **What this is:** `DatabaseStore.loadEntries` decodes `[StoredEntry]`, and
     every `StoredEntry` contains a `MediaItem`.
   - **Problem:** `MediaItem.init(from:)` throws for a missing or wrong-typed
     `id`, `title`, `artistName`, `source`, `duration` or `artworkURL`.
     Foundation fails the entire array on one bad element; `loadEntries` then
     caches an empty map, and the next `persist` or scan commit writes that
     empty/partial map back. One corrupt row (an interrupted write, a hand edit,
     or a `TrackSource` case renamed later) costs every album, tag override and
     play stat. The decoder's own comment at L84-L89 describes this exact
     failure; only `isrc` was hardened.
   - **Fix:** decode the file row by row (split the array with
     `JSONSerialization`, or wrap each element in a lossy decoder that yields
     `nil` on error), log and skip the bad row, and keep the old file when
     nothing decodes.
   - **If we skip it:** a single bad byte wipes the library metadata and the
     user's edits; only a full rescan (and re-entering overrides) recovers.

## Should fix

4. **Random UUIDs sit inside persisted, `Hashable` lyrics** (`MusicModels.swift:L245-L247`, `L252-L254`, `L269`)
   - **What this is:** `LyricWord` and `LyricLine` each have `let id = UUID()`;
     both are `Codable` and `Hashable`, and so is `Lyrics`.
   - **Problem:** saving identical lyrics writes different JSON every time, two
     sheets with the same words never compare equal, and `QueueListView` uses
     `id: \.element.id` (`L1401`), so re-parsing the same sheet rebuilds every
     row. Persisting the id buys nothing: the sidecar is loaded whole.
   - **Fix:** leave `id` out of `CodingKeys` (the default UUID is regenerated on
     load) and base `Hashable`/`Equatable` on time and text, or drop those
     conformances. No caller needs a persisted id.
   - **If we skip it:** harmless today, but value equality stays a trap for the
     next cache or diff.

5. **`isExplicit` hides a decode error** (`MusicModels.swift:L106`)
   - **What this is:** every field in the custom decoder throws on a wrong type
     except `isExplicit`, which uses `try?` and falls back to `false`.
   - **Problem:** a row whose flag was written as `1` or `"true"` (or is
     corrupt) silently loses its Explicit badge, while the neighbours fail
     loudly. The one field that cannot fail is the one that hides bad data.
   - **Fix:** `isExplicit = try c.decodeIfPresent(Bool.self, forKey: .isExplicit) ?? false`
     — tolerant of a missing key, strict about a wrong type, like the rest.
   - **If we skip it:** explicit tracks can show clean with no signal.

6. **The Last.fm pending queue has the same schema trap** (`MusicModels.swift:L286-L294`; `AppleMusicReplica/Backend/LastFM/ScrobbleService.swift:L154-L164`)
   - **What this is:** `[ScrobbleItem]` is persisted to
     `Documents/Scrobble Queue.json` and decoded with `try?`.
   - **Problem:** synthesized `Codable` requires every non-optional key. Adding
     one field to `ScrobbleItem` in a later build makes the whole queue fail to
     decode, and the service replaces it with `[]`. Queued scrobbles from before
     the update vanish without a message. It has not broken yet only because no
     field has been added since the queue shipped.
   - **Fix:** when this model is touched, add `init(from:)` with
     `decodeIfPresent` for the new fields, or decode the queue element-wise.
     Same hardening as finding 1.
   - **If we skip it:** the next model tweak silently drops offline scrobbles.

## Nice to have

7. **`isMusicVideo` accepts a host prefix** (`MusicModels.swift:L119-L122`)
   - **What this is:** a row is a music video when `streamURL.host` starts with
     `"video-ssl"`.
   - **Problem:** `video-ssl-mirror.example` and
     `video-ssl.itunes.apple.com.example.org` also match, and that row then
     takes the video path (no loudness normalization, no full-length resolve).
     Today the URL comes from the trusted iTunes payload, so this is small.
   - **Fix:** compare the whole host, or require a dot boundary:
     `host?.hasSuffix(".itunes.apple.com") == true && host?.hasPrefix("video-ssl.") == true`.
   - **If we skip it:** only a malformed provider URL can trigger it.

**Verdict:** not healthy. Fix the two persisted decoders (1–3, and the same fix
for 6), then the path-derived id (2). Findings 4 and 5 are small follow-ups; 7
is cosmetic.

**Lean:** no dead code in this file; -0 lines, -0 dependencies possible.

**Not checked:** only this file and its callers were read (`DatabaseStore`,
`LyricsService`, `ScrobbleService`, `LibraryScanner`, `QueueListView`). No build,
tests or runtime check — this worker has no terminal, and the audit was
read-only.
