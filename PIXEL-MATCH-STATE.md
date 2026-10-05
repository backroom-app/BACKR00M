# Apple Music Replica — pixel-match state (handoff)

Last updated: 2026-10-01 evening — device build green, installed+launched on
"Adam iphone". Simulator dyld blockage cleared itself (cache rebuilt to 4.3G).
Repo: `~/Projects/AppleMusicReplica`, branch `live-backend`.
Target: album detail + Now Playing must be pixel-identical to real Apple Music traces,
verified by 50/50 tinted overlays and programmatic ink measurement.

---

## 0. TL;DR — what to do next (2026-10-01 evening: §2+§3+§4 BUILT, INSTALLED, device-verified "looks great")

1. ~~Reboot the Mac~~ DONE — dyld blockage cleared itself (cache rebuilt 4.3G).
2. ~~Verify §2/§3~~ DONE — device build green (fixed a use-before-decl +
   optional-String bug in LibraryScanner), installed on "Adam iphone".
3. ~~Apply §4~~ DONE — all five Now Playing fixes in, awaiting your screenshot.
4. **Library toolbar (NEW, in progress):** big leading "Library" + trailing
   buttons as plain toolbar items; scroll snaps a fast fade (0.08s, measured
   off real Music) with glass/bar dropping as it lands.
   `scripts/toolbar-video/capture.py` renders the real LibraryView in an
   isolated sim host and scores fade shape/sync/trigger vs the reference —
   currently PASS (trigger 11/13, all zones gone ~0.074s).
5. **Album screen pixel-identical (NEXT per ab).** Then re-screenshot loop.

---

## 1. BLOCKER — simulator dyld cache is wedged

```
PID 4643  update_dyld_sim_shared_cache   ELAPSED 56:00  CPU 2:33  STAT U
cache dir /Library/Developer/CoreSimulator/Caches/dyld -> 0 B
```

- State `U` = uninterruptible kernel I/O wait. **SIGKILL is queued but never
  delivered** until the I/O returns, so `pkill -9` does not clear it.
- Its stdout/stderr capture files exist but are both 0 bytes — it never got started.
- The runtime volume is mounted and readable, so it is NOT a mount problem.
- Contributing conditions at the time: **swap 6.30 GB / 7.17 GB used** (864 MB free),
  **Data volume 94 % full** (14 GiB free and shrinking — swap growth is eating it).
- A simulator *is* reported as Booted (`Album Snapshot Only`,
  `988F8A75-27BA-4579-B42C-077C419FDA18`) but launching processes in it will hang.

**Fix: reboot.** That clears pending kernel I/O and drops the swap. The cache dir
is already empty, so CoreSimulator regenerates it cleanly on the next sim boot.

If you want to try without rebooting (needs a real terminal — `sudo` has no tty here):

```bash
sudo pkill -9 -f update_dyld_sim_shared_cache
sudo rm -rf /Library/Developer/CoreSimulator/Caches/dyld
xcrun simctl list devices | grep -i booted
```

If `pgrep -f update_dyld` still shows 4643 after that, it is the `U` state — reboot.

### Verification loop options

- **Simulator/harness** (needs the fix above): `scripts/album-snapshots/workflow.py`
  renders a SwiftUI view at 1170×2532 @3x and scores it against a reference, no
  device install. Currently hardcoded to `AlbumDetailView` (see `Host.swift`,
  `AlbumPreviewRoot`). Extending it to Now Playing means adding a
  `NowPlayingPreviewRoot` + the fixture fields; `NowPlayingView` has a large
  memberwise init, so that is real work, not a one-liner.
- **Device loop (works today, no simulator)**: I edit → you build & screenshot →
  I measure the two PNGs. Both existing Now Playing captures came from a device,
  so this loop is already proven.

---

## 2. DONE, UNVERIFIED — album detail: all offsets removed

`AppleMusicReplica/Views/AlbumDetailView.swift` now contains **zero `.offset(`**
(previously 6). Each was a pure render-time translation; every one was folded into
layout padding with the following element's padding compensated, which is
**provably identical rendering**. Verified arithmetically: max drift 3.3e-06 pt
(1e-5 px), purely 5-decimal rounding.

| site | was | now |
|---|---|---|
| artists | `.offset(y: 1)` | `.padding(.top, 14.0)` (was 13.0) |
| metadata | `.offset(y: 2/3)` | `.padding(.top, 13.70667)` (was 14.04) |
| pills | — | `.padding(.top, 19.96333)` (was 20.63) |
| "Disc N" | `.offset(y: 4/3)` | `.padding(.top, 19.87333)` + `.padding(.bottom, 20.14)` |
| ellipsis | `.offset(y: -2/3)` | `.padding(.bottom, 4/3)` under the 44pt frame |
| pill label | `.offset(y: 1/3)` | `.padding(.top, 2/3)` inside the 48pt pill |
| play icon | `.offset(y: -1/3)` | `.padding(.bottom, 2/3)` (font applied first!) |

Also applied: metadata font `.medium` → **`.semibold`** (trace ink width 322px =
semibold exactly; medium gives 311px), and the separator `•` U+2022 → **`·` U+00B7**
(measured middot ink h = 5px, bullet = 7px).

Harness kept in sync (`scripts/album-snapshots/workflow.py`): `artist_gap`,
`buttons_gap`, `disc_gap`, `disc_bottom`, `metadata_gap`, `metadata_font`,
`metadata_weight`, `play_icon_y`, `dots_y`, `button_ink_y`, plus the coupling
table. `edit_source` and `dynamic_source` both validate clean (31603 chars).

**Not verified by a render.** No build has been run since these edits.

---

## 3. DONE, UNVERIFIED — metadata now shows "Genre · Year" (scanner change)

The real app was rendering `"16 songs, 83 minutes"` — duplicating the footer — because
the scanner never read genre or year at all. Fixed:

- **`Backend/Models/MusicModels.swift`** — `MediaItem` gained `genre: String?` and
  `year: Int?`, both defaulted, so the JSON database decodes old rows fine.
- **`Backend/Local/LibraryScanner.swift`** — reads both. Genre has no common key, so
  it matches per-format identifiers: iTunes `itsk/©gen`, ID3 `id3/TCON`, Vorbis `genre`.
  Year matches `itsk/©day`, ID3 `TYER`/`TDRC`/`TDRL`, Vorbis `date`, plus
  `commonKeyCreationDate`. Two deliberate details:
  - `itsk/gnre` and ID3v1-style `TCON` hold a numeric **index** ("18"), not a name —
    numeric-only values are refused.
  - the year parser takes the leading 4 digits, so `"2023"`, `"2023-06-30"` and a
    real `Date` all work.
- **`Backend/Local/DatabaseStore.swift`** — `databaseVersion` 2 → **3**. Without this
  bump an existing library keeps the old subtitle forever, because unchanged files
  skip re-parsing.
- **`Views/AlbumPresentation.swift`** — new `albumMetadata(tracks:)` returns
  `"\(genre) · \(year)"`, degrading to genre alone, year alone, or the old
  count/minutes line when neither tag exists. Playlists keep count/minutes (correct
  for playlists).

The real library is tagged exactly right, so this lights up immediately:

```
TAG:genre=Hip-Hop/Rap
TAG:date=2023
```

---

## 4. NOW PLAYING — analysis COMPLETE, fixes NOT applied

### 4.1 The two captures

```
~/Downloads/NowPlayingOfficial.PNG   1170x2532 @3x   (reference)
~/Downloads/NowPlayingOurs.PNG       1170x2532 @3x   (ours)
```

Both are **device** captures. Same cover art — mean |diff| inside the art region is
**3.1**, i.e. identical modulo the shift. So this is purely a layout problem.

Two things to **IGNORE** (confirmed by the user, not layout bugs):

- **Ours has a debug rectangle at y 2..52 px, x 4..44 pt** — a leftover debug artifact.
- **The official has the shuffle indicator at y 754.0..763.7 pt, x 317..337 pt** —
  shuffle was on in that capture. Ours has it off. This is the one element I could
  not identify from pixels alone; it is not missing functionality.

### 4.2 Measured ink bands

| element | official (px) | official (pt) | ours (px) | ours (pt) |
|---|---|---|---|---|
| status bar | 58..97 | 19.3..32.3 | 58..97 | 19.3..32.3 |
| drag bar | 159..173 | 53.0..57.7 | 149..163 | 49.7..54.3 |
| album art | 276..1301 | 92.0..433.7 | 266..1291 | 88.7..430.3 |
| title + artist | 1438..1564 | 479.3..521.3 | 1427..1552 | 475.7..517.3 |
| scrubber | 1662..1682 | 554.0..560.7 | 1652..1672 | 550.7..557.3 |
| time labels | 1723..1748 | 574.3..582.7 | 1714..1740 | 571.3..580.0 |
| transport | 1883..2001 | 627.7..667.0 | 1880..1986 | 626.7..662.0 |
| volume row | 2180..2216 | 726.7..738.7 | 2164..2201 | 721.3..733.7 |
| (shuffle indicator) | 2262..2291 | 754.0..763.7 | — | — |
| bottom row | 2301..2360 | 767.0..786.7 | 2315..2374 | 771.7..791.3 |

The status bar matches **exactly** (identical column segments, correlation 0.997).
Everything else looked like a uniform ~3.33 pt upward shift — which is what made this
look like one simple fix. It is not.

### 4.3 The real finding — two wrong gaps, measured by row CENTRES

Using centres (robust to size differences) instead of ink edges:

| centre-to-centre gap | official | ours | delta |
|---|---|---|---|
| drag bar → art | 207.50 | 207.50 | **0** |
| art → title | 237.45 | 237.00 | −0.45 |
| title → scrubber | 57.05 | 57.50 | +0.45 |
| scrubber → times | 21.15 | 21.65 | +0.50 |
| times → transport (prev/next centre) | 68.65 | 68.35 | −0.30 |
| **transport → volume** | 85.50 | 83.50 | **−2.00** |
| **volume → bottom** | 43.85 | 54.00 | **+10.15** |

Everything matches to under 0.5 pt except the last two. Sum of gaps: official 721.15,
ours 729.50 → **our content is 8.35 pt taller.**

That single height difference explains the confusing top/bottom behaviour: the top
moved up 3.33 pt and the bottom moved down 4.67 pt (3.33 + 4.67 = 8.0 ≈ 8.35). The
popup is sizing/centring to its content, so making the content height match makes the
anchoring question moot — **if the internal gaps match, the positions match regardless
of how the popup anchors it.**

### 4.4 The exact fixes

**Fix 1 — transport → volume gap: +2.0 pt.**
`NowPlayingView.swift` ~line 462, the volume `HStack`'s
`.padding(.top, 56.37)` → **`58.37`**.
(The comment above it says "gap transport.bottom(665.67) -> volume row top(723.83) = 58.17".)

**Fix 2 — volume → bottom gap: −10.15 pt.**
The bottom row `HStack`'s top padding (~line 470, comment "gap volume row
bottom(741.17) -> bottom row glyph top(766.33) = 25.17"). Find its actual padding
value and subtract 10.15.

Note these two are **linked**: fix 1 pushes everything below down 2.0, fix 2 pulls the
bottom row up 10.15. Net content height change = −8.15 ✓.

**Fix 3 — the play/pause glyph is ~11.2 % too small.**
Both captures show a **pause icon** (2 solid bars) — I dumped the region as ASCII to
confirm, they are the same glyph.

| | official | ours |
|---|---|---|
| pause ink height | 39.67 pt | 35.67 pt |
| pause bar span (x) | 29.7 pt | 26.0 pt |

Code at ~line 408: `Image(systemName: isPlaying ? "pause.fill" : "play.fill")`
`.font(.system(size: 44.1))` `.frame(width: 31.7, height: 35.7)`.

Ratio 39.67 / 35.67 = 1.112 → font ≈ **44.1 × 1.112 = 49.0**.

⚠️ **Careful:** `.frame` does not clip, so growing the font overflows the 35.7 pt
frame without changing layout height. That may or may not be what Apple does — the
frame may also need to grow to 39.67, which WOULD push the volume row down ~4 pt and
change Fix 1. **Resolve this first by measuring the residual after a build**, not by
guessing. Note the trace box in the comment is `play 543,1890 95x107` = 31.67 × 35.67 pt,
which matches OUR render but not the official capture — so the trace box is the
suspect, not our code.

**Fix 4 — the bottom row is spread ~21.6 pt too wide in ours.**

| element | official x (pt) | ours x (pt) |
|---|---|---|
| left (quote.bubble) | 69.7..91.7 (w 22.3) | 46.7..68.7 (w 22.3) |
| centre (airplay.audio) | 185.0..205.0 (w 20.3) | 174.0..194.0 (w 20.3) |
| right (list.bullet) | 298.7..332.7 (w 34.0) | 311.0..331.3 (w 20.3) |

Glyph widths match; the positions do not. Ours spans 46.7..331.3 (284.6), official
spans 69.7..332.7 (263.0). Code is `HStack(spacing: 93.17)` at ~line 474. Also note the
official's right element is 34.0 pt wide vs our 20.3 — that one is a content/size
difference, not just spacing.

**Fix 5 — the volume row's flanking icons are inset ~6 pt too far in ours.**

| | official x (pt) | ours x (pt) |
|---|---|---|
| left speaker | 35.0..43.0 | 41.0..49.0 |
| slider track | 58.0..323.0 | 58.0..323.0 ✓ |
| right speaker group | 336.3..354.3 | 329.7..347.7 |

The track matches **exactly**; only the flanking icons are off, by 6 pt inward in ours.
Code: `.padding(.leading, 35)` / `.padding(.trailing, 35.37)` on the volume HStack
(~line 458).

### 4.5 Key code locations (`Views/NowPlayingView.swift`, 1253 lines)

| what | line | note |
|---|---|---|
| `var body` | 167 | `VStack(spacing: 0)` |
| drag bar | ~170 | `.frame(width: 60, height: 5)`, `.padding(.top, 53)` — code intent 53 matches official exactly |
| album art | ~195 | `ArtworkView(size: 249.33)`, `scaleEffect(isPlaying ? 342/249.33 : 1)` |
| transport HStack | ~397 | `.padding(.top, 44.14)` |
| volume HStack | ~426 | `.padding(.top, 56.37)` ← Fix 1 |
| bottom row HStack | ~470 | `HStack(spacing: 93.17)` ← Fix 2 + Fix 4 |
| `Spacer(minLength: 0)` | 524 | end of the main stack |

The file header says it was rebuilt from `~/Downloads/Frame 4.svg` and that "every
vertical gap is the exact distance between adjacent bounding boxes". **Our render has
drifted from its own trace** — e.g. the trace says the bottom row glyph top is 766.33,
the official capture measures 766.3 (agreeing), and ours renders 771.0. So when code
and capture disagree, **the capture wins**; the trace comments are not reliable.

---

## 5. Useful reference

### Screenshots / traces
```
~/Downloads/NowPlayingOfficial.PNG     reference, Now Playing
~/Downloads/NowPlayingOurs.PNG         ours, Now Playing
~/Downloads/Screenshot 2026-09-30 at 7.04.29 PM.png   album reference (U+202F in name — use globs)
~/Downloads/Frame 4.svg                original Now Playing trace
~/Downloads/np_MARKED_official.png     my annotated regions
~/Downloads/np_bottom_compare.png      official vs ours, bottom zoomed
```

### Commands
```bash
# device build (does NOT need the simulator)
cd ~/Projects/AppleMusicReplica
xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
  -configuration Debug -destination 'generic/platform=iOS' \
  -derivedDataPath /tmp/amr-device build CODE_SIGNING_ALLOWED=NO

# install to device "Adam iphone" FF21BA15-09C3-540F-83CC-702FA21B0F90
CONFIG=Debug ./scripts/sign-install.sh --no-build

# album snapshot harness (needs a working simulator)
cd ~/Projects/AppleMusicReplica
python3 scripts/album-snapshots/workflow.py {check,capture,compare,tune,shutdown} '<REF>' --out <dir>
```

### Measurement technique (no image viewing available)
I cannot view images — only programmatic analysis. What worked:

- **Content bands**: `row.std(axis=1) > 6` finds rows with horizontal variation.
- **Sub-elements**: within a band, `col.std(axis=0) > 4` finds column clusters.
  ⚠️ A solid bar can split into 2 clusters (its edges) when there is a gradient
  behind it — this is why the pause icon looked like "4 strokes". Pair the edges.
- **Alignment**: correlate the row-std profiles over a ±40 px window.
- **Glyph identification**: block-average the region and print as ASCII with a
  `' .:-=+*#%@'` ramp. This is how the pause icon was identified.
- **Robustness**: use element **centres**, not ink edges, when comparing rows of
  different sizes.

### Font metrics (AppKit, asc / desc / cap / line / asc−cap)
```
22pt  21.2695 / -4.6406 / 15.5010 / 25.9101 / 5.7685
20pt  19.3359 / -4.2188 / 14.0918 / 23.5547 / 5.2441
17pt  16.4355 / -3.5859 / 11.9780 / 20.0215 / 4.4575
16pt  15.4688 / -3.3750 / 11.2734 / 18.8438 / 4.1954
15pt  14.5020 / -3.1641 / 10.5688 / 17.6660 / 3.9332
11pt  10.6348 / -2.3203 /  7.7505 / 12.9551 / 2.8843
```

⚠️ **These are not the ink slacks.** Measured empirically against the album capture,
SwiftUI's real ink sits **0.56–0.99 pt lower** than `asc − cap` predicts, and the error
grows down the layout. This is exactly why the album header needed the offsets that
were just removed, and why "just switch to natural line boxes" is not a safe blind
edit — it needs a render to verify.

### Verified album header positions (ref == ours)
```
title    1191..1239 px
artists  1279..1333
metadata 1358..1388
pills    1437..1580
divider  1650..1652
art bottom A = 369 pt
```

---

## 6. Loose ends / open questions

- **Now Playing anchoring**: the popup appears to size/centre to its content. Fixing
  the content height should make this moot, but this is a hypothesis, not measured.
  First build after Fix 1+2 will confirm.
- **Fix 3 is deliberately unresolved** — see the warning in §4.4. Do not guess the
  frame size.
- **Harness extension**: `Host.swift` currently renders only `AlbumDetailView`
  (`AlbumPreviewRoot`). Now Playing needs a new preview root + fixture fields.
- **Album view is still unverified** by render since the six offsets were removed.
- **`databaseVersion` bump** means the first launch after install re-parses the whole
  library — expect a longer first scan.
