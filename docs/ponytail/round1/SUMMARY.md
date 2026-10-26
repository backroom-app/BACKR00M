# Ponytail audit — AppleMusicReplica, round 1 (read-only)

2026-10-25. Eighteen auditors, each reading its slice in full. Nothing was built,
run, or changed.

Skill fetched by URL (sha256 recorded in [SLICES.md](SLICES.md)):

- `https://raw.githubusercontent.com/DietrichGebert/ponytail/main/skills/ponytail-audit/SKILL.md`
- `https://raw.githubusercontent.com/DietrichGebert/ponytail/main/skills/ponytail/SKILL.md`

## Scope and load

136 live source files, 53,900 lines: the app target (Swift, ObjC, Metal, the
bundled JS module), `Packages/LNPopupUI`, `Packages/ArtistGridKit`, both test
targets, and the build config. Excluded: vendored `Packages/LNPopupController`,
`ota/`, `re/`, `reverse/`, `scripts/`, build output, captured proxy dumps, and
assets.

Load assumed: one person, one Mac, a local library that can reach thousands of
tracks and a queue of hundreds; catalogs and artwork fetched over the network.
Not a multi-user server.

## Totals

279 findings: **59 must fix**, 134 should fix, 86 nice to have.
Lean estimate: **about −4,700 lines** (9% of the source) and **0 dependencies**
to remove. The biggest single deletions are the unused `OwnSheet` folder
(~350 lines), `ImpressionistPalette` (~790), the dead Vitrine port (~720), the
dead artwork composition paths (~440), the old queue/menu views (~600), and the
dead backdrop engine (~400).

## Fix first

These are the must-fix findings that lose data, show the wrong thing, or break
at normal use. Each links the full finding in its worker report.

1. **In-place library edits never reach the screen.** Tag edits, album merges,
   unmerges and cover picks call `MediaLibrary.refresh()`, which only rebuilds
   albums when the *set of track ids* changes; these edits keep every id, so
   the database changes and the UI does not until relaunch. The existing
   `republishCachedLibrary()` is the intended path. ([worker 4](worker-4.md)
   finding 1, [worker 9](worker-9.md) finding 3)
2. **The popup bar pages by queue position.** `ContentView` hands
   `.popupItems(selection: queueIndex)` an array index as the item identity.
   Remove or reorder an entry and the bar shows one song while another plays,
   and tapping it plays the wrong one. Key items by track id. ([worker 17](worker-17.md)
   finding 1)
3. **Favorites vanish when the app container path changes.** Favorites are
   keyed by `local.<absolute path>` ids; a restore or reinstall empties the
   Favorites view and breaks playlist rows. The root is that `MediaItem.id`
   is documented as stable but is the absolute path. Key by the stable library
   id. ([worker 19](worker-19.md) finding 2, [worker 10](worker-10.md) finding 1)
4. **Every catalog row is listed as a missing song.** `missingTracks()` treats
   Add-to-Library stream rows as files that no longer exist, so an album can be
   bulk-removed as if its audio were gone. ([worker 4](worker-4.md) finding 2,
   [worker 9](worker-9.md) finding 2 — same bug, fix once)
5. **A crossfade can steal a play and retry forever.** The crossfade path bumps
   the same generation counter as a user play, so a tap in the last five seconds
   is dropped and its own resolve restarts every 0.2 s. ([worker 8](worker-8.md)
   finding 1)
6. **Song identity is title-only in the resolver.** A single title match passes
   the `>= 2` threshold, so "Hello" by Adele can resolve to "Hello" by Lionel
   Richie. ([worker 12](worker-12.md) finding 2)
7. **Albums with the same title merge, even across artists.** `ArtworkStore.albumKey`
   ignores the artist despite a comment saying it carries one; the album tests
   lock the title-only rule in. ([worker 9](worker-9.md) finding 1,
   [worker 18](worker-18.md) finding 8)
8. **Lyrics can belong to another recording.** The ISRC fallback accepts an
   unguarded search result, and a transient provider failure is cached as "no
   lyrics" until relaunch. ([worker 13](worker-13.md) findings 1–2)
9. **Module timers fire immediately and HTTP installs are allowed.** The JS
   host's `setTimeout` ignores its delay and `clearTimeout` does nothing, and
   module installs accept plain `http://`, so a network attacker can swap the
   script. ([worker 15](worker-15.md) findings 1–2)
10. **Secrets sit in UserDefaults.** The Last.fm API secret and session key
    (`worker 15` finding 3) and the Spotify client secret (`worker 12` finding 6)
    are stored unencrypted in preferences.
11. **Remote metadata can write outside Documents.** `sanitizePathComponent`
    accepts `..`, so an artist or album name from a provider becomes a traversal
    in the artwork/library path. ([worker 9](worker-9.md) finding 5)
12. **Import and download delete the working copy first.** Both replace a file
    only after removing the old one, so a failed copy leaves nothing.
    ([worker 9](worker-9.md) finding 6, [worker 18](worker-18.md) finding 2)
13. **A fresh clone could not build.** `project.pbxproj` referenced
    `SilenceTrimmer.swift`, which was untracked. Build 19 has since committed
    the file, so this one is already fixed. ([worker 1](worker-1.md) finding 1)
14. **The live test suite goes to the network.** `VitrineEngineTests` performs a
    real animated-artwork wait, ungated, for up to 180 s; offline/CI runs fail.
    ([worker 18](worker-18.md) finding 1)
15. **The fullscreen player keeps the old track's art.** Its motion loader only
    starts in `.onAppear`, so a queue advance while it is open leaves the
    previous album on screen. ([worker 16](worker-16.md) finding 1)
16. **A schema change silently eats saved data.** The persisted lyric types use
    synthesized `Codable`, so an old sidecar fails to decode and the `try?`
    discards the whole sheet; one undecodable metadata row does the same to
    every row, and the empty map is then written back over it.
    ([worker 19](worker-19.md) findings 1 and 3)

Other must-fix groups worth taking in the same pass:

- **Transitions:** rotation leaves the popup transition stuck; the tap-close
  glass "dip" is removed before it plays; landscape geometry uses portrait
  screen bounds. ([worker 2](worker-2.md) findings 1–3)
- **Landscape player:** a fixed 552 pt skip band covers the whole player, so
  play/pause and the scrubber stop receiving taps. ([worker 6](worker-6.md)
  finding 1)
- **Search:** a new query briefly shows the previous query's albums; a
  superseded keystroke leaves its album pass running. ([worker 12](worker-12.md)
  findings 1, 3)
- **Artwork renderers:** the still-artwork path locks a track out for the whole
  song, the motion gate is a no-op actor, the 25 s watchdog cannot interrupt the
  work it names, and a half-written cached video is trusted forever.
  ([worker 14](worker-14.md) findings 1–4)
- **Search parsers:** Apple's ranked list is dropped when a page ranks no songs;
  names differing only after a spaced dash merge; multi-word suggestions are
  double-encoded; bios show `\u003Cbr>` escape junk. ([worker 11](worker-11.md)
  findings 1–4)
- **Playback:** an incoming short track that ends during a crossfade stops the
  queue; duplicate queue ids jump to the first copy; Previous wraps with repeat
  off. ([worker 8](worker-8.md) findings 2, 3, 7)

## Cross-cutting themes

- **Identity by position or path instead of a stable id.** Queue paging indexes
  the array, favorites key the absolute path, albums key the title. Fixing the
  id once removes several must-fix items.
- **Mutation without republication.** `refresh()` compares ids; in-place edits
  need `republishCachedLibrary()`. Several screens also keep their own stale
  copies.
- **Work that is never cancelled.** Album passes, provider fan-outs, transitions,
  lyric lookups and module promises outlive the thing that started them.
- **Unbounded caches.** Decoded covers in `ArtworkView.fileCache` and
  `ArtworkLoader`, the play-history stats cache, and ArtistGridKit's in-memory
  `HTTPCache` all grow for the process lifetime.
- **Whole-file work on the main thread.** The queue is JSON-encoded to
  UserDefaults every five seconds, playlists are re-encoded per edit, loudness
  normalization decodes the whole track before playback, and artwork clears the
  main actor.
- **Two implementations of the same thing.** Live + legacy backdrop engines, the
  live + dead Vitrine lyric paths, and the dead `OwnSheet` folder duplicate work
  that is already done elsewhere. This is where the ~4,700 deletable lines are.

## Overlaps to fix once

- Missing-songs classification: worker 4 finding 2 = worker 9 finding 2.
- Album grouping by title: worker 9 finding 1 = worker 18 finding 8.
- Artwork pass without `dbWriteLock` / stale cover writes: worker 9 (cross-slice
  note) = worker 10 finding 3.
- Queue index identity: worker 17 finding 1, fixed in `ContentView.swift`
  (worker 1's slice).
- Stale lyrics / duplicate fetches: worker 3 finding 1 = worker 13 finding 5.
- Sleep countdown publishing 5×/second: worker 3 (cross-slice note) belongs to
  `PlaybackCoordinator` (worker 8).

## Baseline

The round read the working tree that became Build 19. Two commits
(`9cd57a5`, `dfa44b1`) landed while the round ran. Findings that could have
been fixed by them were re-checked against `HEAD`: `SilenceTrimmer.swift` is
now tracked (finding 13 above is resolved), while album grouping is still
title-only and the popup bar still pages by queue index.

## Not checked

Nothing was compiled, run, profiled, or tested — these workers have no terminal.
Line numbers and behaviour come from reading the source. Claims about frame
rate, memory and layout maths are estimates, not measurements. Captured traffic,
the OTA snapshots, and vendored `LNPopupController` were not audited. The
vendored `LNPopupUI` findings are mostly patch-or-upgrade candidates rather than
local bugs.

## Reports

[1 shell/palette/config](worker-1.md) · [2 popup transition](worker-2.md) ·
[3 now playing/queue](worker-3.md) · [4 music/album views](worker-4.md) ·
[5 explore/library](worker-5.md) · [6 placeholder/chrome](worker-6.md) ·
[7 backdrop](worker-7.md) · [8 playback](worker-8.md) ·
[9 database/scanner](worker-9.md) · [10 local stores](worker-10.md) ·
[11 catalog search](worker-11.md) · [12 search services](worker-12.md) ·
[13 lyrics](worker-13.md) · [14 artwork renderers](worker-14.md) ·
[15 modules/LastFM](worker-15.md) · [16 Vitrine](worker-16.md) ·
[17 LNPopupUI](worker-17.md) · [18 ArtistGridKit/tests](worker-18.md) ·
[19 persisted models](worker-19.md)
