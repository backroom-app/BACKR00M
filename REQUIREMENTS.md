# Music Player Backend — Requirements

Distilled from research (Apple docs, Last.fm API docs, MusadoraKit docs/readme,
open-source player references incl. `~/Carmina`). UI is intentionally out of
scope for this pass — the goal is a correct, testable backend the future UI
drives. Anything not understood was left out on purpose.

---

## Current state (2026-10-04)

This doc describes the original backend-first plan; the app has since outgrown
the "placeholder UI" of §7. Implemented and verified on device:

- **Search tab** per `SEARCH-LIST-SPEC.md` — one ranked list, native
  `UIButton`+`UIMenu` context menus; artist/playlist rows open real views.
- **Trace-matched artist page** — `OnlineArtistView`: video banner + ⓘ facts
  (amp-api `bornOrformed`/`origin` via `AppleSearchSuggestions.artistFacts`),
  Genius-backed bio fallback.
- **Genius lyric meanings** — dotted underline + bubble
  (`LyricsService.swift`, `QueueListView.swift`).
- **Home tab** — ArtistGrid explorer (`HomeExploreView.swift`), streaming via
  `TrackLinkResolver`.
- **AirPlay** audio routing fixes (external playback disabled), animated
  lock-screen artwork, offline playlists with preload rules.
- **Trace tooling** — `scripts/overlay.py`,
  `scripts/search-snapshots/compare.py`, `scripts/artist-snapshots/compare.py`
  (footer vs trace, 7 regions), `scripts/album-snapshots/workflow.py`.

Primary sources
- MusicKit: <https://developer.apple.com/musickit/> and
  <https://developer.apple.com/documentation/musickit>
- MusadoraKit: <https://github.com/rryam/MusadoraKit> (readme + `Agents.md`)
- Last.fm Scrobbling 2.0: <https://www.last.fm/api/scrobbling>
- Last.fm mobile auth: <https://www.last.fm/api/mobileauth>
- Last.fm API (track.scrobble / track.updateNowPlaying / auth.getMobileSession)
- Carmina (reference for architecture only): `~/Carmina` → `CarminaKit`
  (`CarminaModels`, `CarminaPlayback/PlayerCoordinator`, `CarminaSources/DeviceLibrary`)

---

## 1. Foundations

### 1.1 App requirements
- Bundle id is `music.replica` (was `app.snow3181.lion5881`, which collided
  with the sideloaded Spotify's App ID and overwrote it; before that
  `com.thirdparty.musicreplica`); iOS 26.0+, Swift 6 strict concurrency.
  Home-screen name is `Replica`. sign-install.sh signs with the profile's
  application-identifier regardless — do NOT change the id back without a
  dedicated profile.
- **MusicKit capability** must be enabled for the bundle id in the Apple
  Developer portal (one-time, ~2 min):
  1. Go to <https://developer.apple.com/account/> and sign in with the same
     Apple ID used for code signing.
  2. **Certificates, Identifiers & Profiles → Identifiers → App IDs** →
     open the `app.snow3181.lion5881` App ID.
  3. Tick **MusicKit** under the capability list → **Save** (this may
     regenerate the provisioning profile; Xcode's automatic signing refreshes
     it on the next build).
  4. MusicKit requires a paid Apple Developer Program membership — a free
     personal team will not offer the checkbox.
  Then enable signing with the entitlement: in `project.yml`, uncomment
  `CODE_SIGN_ENTITLEMENTS: AppleMusicReplica.entitlements` and run
  `xcodegen generate` before building. Until this is done the app runs fine
  but catalog features report "not configured".
- Build & install (current flow): the Xcode project is generated with
  `xcodegen` from `project.yml` (LNPopupUI vendored under `Packages/`,
  ArtistGridKit referenced at `../ArtistGridKit`); built with `xcodebuild`,
  installed to an iPhone 13 via `scripts/sign-install.sh`.
- Info.plist additions: `NSAppleMusicUsageDescription` (media-library access),
  `UIBackgroundModes = [audio]` (play with screen locked).
- No secrets in source. Secrets live in Info.plist placeholders, user-provided
  at build time (Last.fm API key/secret). Session keys/username persist in
  `UserDefaults`/Keychain at runtime.

### 1.2 Backend shape (UI-agnostic, per CarminaKit's layering)
- `Models` — plain, `Sendable` domain values (`Track`, `Album`, `Playlist`,
  `Lyrics`, …) decoupled from both MusicKit and AVFoundation types.
- `Sources` — adapters that produce `Track`s: Apple Music catalog/library
  (MusadoraKit), and local files (device library, drag-and-drop import).
- `Playback` — a single engine coordinator over whatever audio stack a track
  needs (MusicKit player for catalog, AVPlayer for local files).
- `Services` — Last.fm client + scrobble tracker, now-playing/lock-screen
  session, lyrics service.
- Views later bind to one `@MainActor @Observable` playback/store object; this
  pass ships the store contract only.

---

## 2. Apple Music access (MusadoraKit)

Confirmed from MusadoraKit readme/Agents.md (`MCatalog`, `MLibrary`,
`MHistory`, `MRecommendation`, `MSummary` facades, all `async throws`, MusicKit
authorization under the hood; Apple Music API calls otherwise need the
developer token + user token which MusicKit provides at runtime).

Required, in this order:
1. `MusicAuthorization.request()`; surface `denied`/`restricted`.
2. Check `MusicSubscription.current.canPlayCatalogContent` before offering
   catalog playback (upsell copy is UI's job).
3. Catalog: `MCatalog.search(for:types:limit:)`,
   `MCatalog.album(id:with:[.tracks, .artists])`,
   `MCatalog.song(id:)`, album art via `Artwork.url(width:height:)`.
4. Library (later milestone): `MLibrary.songs()`,
   `MLibrary.search(for:types:)`, `MLibrary.add/remove`, `MHistory.recentlyPlayed*`,
   `MHistory.recentlyAdded()`, ratings/favorites.
5. Playback: queue a catalog album/song on `ApplicationMusicPlayer`
   (MusadoraKit `player.play(album:)` etc). MusicKit players own lock-screen
   integration for catalog content.

Status (2026-10-04): catalog search/lookup and playback are implemented and on
device (search tab, album/artist views, Home explorer streaming via
`TrackLinkResolver`) — see Current state; item 4 (library) is still future
work.

Not implemented: anything needing the developer JWT (server flows), or Apple
Music API write endpoints that require an explicit user token (Milestone 2+).

## 3. Playback core

### 3.1 Queue
- Ordered track list + current index; next/previous wrapping by repeat mode
  (`off | all | one`); shuffle = random permutation over the list with a fixed
  seed per session (stable, avoid repeating until all played).
- Skip a track = move to next; "advance" after natural end is identical from
  the scrobbler's point of view (only *why* differs: skipped tracks scrobble
  only if threshold already met).

### 3.2 Audio engines
- Catalog tracks → MusicKit `ApplicationMusicPlayer` (needs subscription +
  entitlement).
- Local files → `AVPlayer` on a file URL.
- One `PlayerEngine` protocol; `PlaybackCoordinator` picks the engine per track
  and exposes `isPlaying`, `currentTime`, `duration`, play/pause/seek/stop.
- Interruptions (calls, Siri): listen to `AVAudioSession.interruptionNotification`,
  pause + restore; `AVAudioSession` category `.playback`.
- `UIApplication.shared.beginReceivingRemoteControlEvents` not needed in SwiftUI;
  use `MPRemoteCommandCenter` (below) for local-file playback only.

### 3.3 Lock screen / Control Center (local files)
`MPNowPlayingInfoCenter.default().nowPlayingInfo` updated on track change and
periodically (`.elapsedPlaybackTime`, `.playbackRate`, title/artist/album,
artwork via `MPMediaItemArtwork`). `MPRemoteCommandCenter` handlers: play,
pause, toggle, nextTrack, previousTrack, skipForward/Backward (15s), and
`changePlaybackPositionCommand` for scrubbing. Catalog content handled by the
system MusicKit player — do not duplicate.

Status (2026-10-04): implemented and on device, including animated lock-screen
artwork and the AirPlay routing fixes (external playback disabled) — see
Current state.

## 4. Local files (Files-app folder import)

Reference: Carmina `DeviceLibrary` imports files into the app and parses tags.

- Import surface: `UIFileSharingEnabled` exposes the app's Documents as a
  folder under Files → On My iPhone → "Music"; the user drags audio into it.
  The Library rescans on launch/foreground and picks up new files. (Files
  registers the folder at install time — after adding the keys, uninstall &
  reinstall the app or fully quit & reopen Files if it does not appear.)
- Files are **copied** into `Documents/Music/<name>` (no security-scoped
  bookmark juggling needed after copy).
- Tag extraction via `AVURLAsset` metadata (ID3/Vorbis): title, artist, album,
  albumArtist, artwork (cover), duration, embedded lyrics.
- Fallbacks: title/artist from filename when tags absent; **never** guess other
  metadata (Last.fm forbids filename-derived metadata).
- Library store: on-disk index (`Codable`) persisted in Documents; rescan on
  launch to pick up new files; exposes `[LocalTrack]` sorted by title.
- Supported extensions: m4a/mp3/flac/wav/aac (playback support depends on OS
  codecs — FLAC plays on iOS 11+ via AVPlayer).

## 5. Last.fm (must-have)

Ground rules from Scrobbling 2.0 spec — implement exactly:
1. `track.updateNowPlaying` when a play session starts (POST, form-urlencoded,
   authenticated). Failures are not retried.
2. A scrobble is earned when the track is > 30 s **and** has been played for
   `min(duration × 0.5, 4 minutes)` — whichever comes first. Send when the
   track ends, or immediately once the threshold is reached (skip-safe).
3. `track.scrobble` batches ≤ 50; include `timestamp` (unix seconds of play
   start) + artist/track/album/albumArtist.
4. Response handling (always inspect body even on HTTP 200):
   - status `ok`: done; `ignoredmessage code` tells why (0 none, 1 filtered
     artist, 2 filtered track, 3/4 timestamp out of range, 5 daily cap).
   - error 9 → session key invalid → drop session, ask to re-auth.
   - errors 11/16 → keep in cache and retry later.
   - other errors → do **not** retry.
5. Corrections (`corrected="1"`) must NOT be applied automatically.
6. Offline/retry cache persisted across launches; flush oldest-first before new
   scrobbles, ≤ 50 per request.
7. `chosenByUser` only when content is chosen by a recommendation/radio source;
   otherwise omit.
8. Session: mobile auth flow
   `auth.getMobileSession` (api_key + md5(api_secret + args) signature) → store
   `session key` + canonical username. Requires user's Last.fm password in the
   UI (out of scope here) or pre-fetched session key.
9. Configuration: API key + secret are entered by the user in the app's
   Settings (Last.fm credentials section) and persist in `UserDefaults`; if
   absent, scrobble services throw `.notConfigured` and the app runs normally.

## 6. Lyrics

Facts: MusicKit's public API does **not** return lyric text (only a `hasLyrics`
flag on catalog items); Apple's own lyric endpoint is private. Realistic
providers for now:
- Embedded ID3 `USLT`/`SYLT` (local files) — static text.
- LRC files (local, sidecar or embedded) — time-synced; parse `[mm:ss.xx]`.
- `LRCLIB` public API (`GET /api/get?artist_name&track_name&album_name&duration`,
  returns `syncedLyrics`/`plainLyrics`) for catalog tracks as fallback — the
  approach spicy-lyrics-style clients take when official lyrics are
  unavailable.
- Model: `LyricLine { time: TimeInterval?, text }`, `Lyrics { lines }`.
- NOT implementing: scraping Apple Music's private lyrics endpoint (ToS risk),
  translation. (Genius has since been integrated — lyric meanings with dotted
  underline + bubble, plus the artist-bio fallback; see Current state.)

## 7. What "done" looks like for the placeholder UI

(Superseded — the app now has a full UI: Search, Home explorer,
artist/album/playlist pages, lyrics, Now Playing; see Current state.)

Single screen list (ugly) that proves the backend end to end:
- shows music: "Import files" button, drag/drop hint; local tracks list
- search bar → catalog search results (requires entitlement) → tap = queue +
  play
- now-playing strip: title/artist, progress, play/pause, next/prev, seek
- lyrics toggle when a provider returns lines
- last.fm: status dot (configured/connected/disabled) + scrobble counter in
  Debug overlay
- playback continues with the screen locked (background audio)

Acceptance:
- local audio plays, lock-screen controls + metadata correct, scrubbing works
- playing ≥50%/4 min of a local track scrobbles once (no duplicates on
  restart/skip), offline scrobbles flush later in order
- catalog search returns results and plays only when a subscription exists
- no crash when credentials/capability are missing — app shows why

## 8. Deferred (deliberately)
- Apple Music radio/stations, playlists CRUD, downloads/offline sync,
  Apple Music API developer-JWT server components, scrobble corrections
  UI, CarPlay. These stay out until the basics above are proven on-device.
  Since shipped: Genius (lyric meanings + artist-bio fallback) and offline
  playlists with preload rules — see Current state.
