# GOAL — Apple Music backdrop: amber album, LOCAL video comparison (no device builds)

## Objective
Make the backdrop render (computed LOCALLY in Python with the exact decoded shader math)
match Apple's Now Playing backdrop for the **amber album** (16*29 disc one; audio
`/Users/ab/Downloads/16x29/2016 - 2018/Bankroll.mp3`), using the screen recording
`~/Downloads/ScreenRecording_09-24-2026 18-16-13_1.MP4` (1170x2532 @60fps, 212 s) as the
only ground truth. **No device builds** — the Mac loop is the deliverable; the Swift writer
in the repo gets the final constants but is not flashed.

## Ground truth assets
- Video: full-frame frames extractable via ffmpeg (`ffmpeg -ss T -i video -frames:v 1`).
- Left-edge strip already decoded: `/tmp/amrbuild/video/strip.raw` (1276 frames, 8x64 RGB,
  crop y 110-2290, x 0-130, 6 fps). Time-mean rows = Apple's vertical profile at x<0.111.
- 5 reference screenshots (manifest `reverse/reference_manifest.json`) as secondary checks.

## Verified decode state (do not re-derive)
- `reverse/bglayer_exact.py` = exact backgroundLayer (M1/M2 inverse pair, row-vector
  convention `bg @ M1`; warp; gaussians; highlight). Validated: reproduces the device
  probe bands (37.9..94.3) in shape+order at uv.y=row_frac (uv.y=0 at screen TOP;
  gs4_vertex: uv = pos*0.5+0.5, y flipped).
- Slot roles: bg1 = warped CENTRE, bg0 = top/bottom edges, bg2/bg3 = left/right pair.
- gs4_vertex is trivial (no sphere warp in the vertex; uv linear).
- 45C fit (committed add7dd3): slotMul (1.0341, 0.9823, 0.7711, 0.9384), bghighlight
  -0.1778 — screenshots RMS 3.8-6.7/255 shared, strip rows tracked.
- Composite tail decoded since: dither/grain and grading — see below.

## User's three questions (this round) — all being addressed
1. **Saturation may be wrong**: we ship saturation=1 (identity) but the decoded default is
   0.25. -> Treat saturation + contrast as FIT PARAMETERS, refit.
2. **Visible grain**: decoded grain=0.9725 gates a hash dither. VERIFIED IN IR (no guessing):
   %144 = sqrt(2*pi)=2.5066 (NOT grain) -> dither factor = 0.75 + 0.25*exp(-8*h^2)/(sqrt(2pi)*0.5)
   in [0.75, 0.9496]; final = (1-grain) + grain*factor; hash = fract(sin(dot(uv*res.xy,
   (12.9898,78.233)))*43758.546875 + time) -> ANIMATED (time-dependent). grain=0 kills it.
   Apple's screenshots show lap 1.2-1.7/255 in dead zones — FAR below a 25% swing —
   so Music's payload does NOT run grain=0.97. Fit grain (expect ~0) vs the references/video.
3. **Render locally, compare to video** — the main loop now: extract full frames from the
   MP4, compare model vs frame in UI-free regions, iterate.

## Milestones — ALL COMPLETE (Round 45E final)
- [x] M5b CRITICAL FIX: the fit was using the ffmpeg cover dominant (90,73,53) for
      amber while the app feeds its own extractPalette output (0.404,0.299,0.112),
      sat 0.72 (from the device probe). Refit on the app palette.
- [x] M5c wash blue-crush diagnosed: for this palette dom_b < yd so the 42W/42U
      chain crushes blue (washD B/G = 0.44 vs Apple's ~0.65); k-slope scan showed
      chromaKeep slope is degenerate (composite sat absorbs it). Resolution: keep
      slope 2.5, let per-slot RGB multipliers carry the correction (centre B 2.56x).
- [x] M6b candidate selection by the pixel-accuracy metric: app-pal per-channel
      (B) beats app-pal scalar (C) 70.0% vs 64.4% acc@8 -> B shipped.
      FINAL: acc@2 9.4%, acc@4 34.6%, acc@8 70.0% (UI-masked, H264 noise floor ~2).
      FINAL params: slots bg0 (0.916,0.791,1.629) bg1 (1.497,1.426,2.557)
      bg2 (0.881,0.798,0.976) bg3 (0.969,0.824,0.913); h -0.453; sat 0.873;
      contrast 0.862; grain 0.146; A_b 0. phi_w is a render-phase artifact, not shipped.
- [x] M1 exact backgroundLayer sim + orientation + slot fit (committed)
- [x] M2 decode grain/dither exactly (sqrt(2pi) discovery, time-animated hash)
- [x] M3 composite grading decoded: contrast (0.5-pivot gain) THEN saturation
      (luma matrix 0.3086/0.6094/0.0820) THEN dither, THEN xcolor
- [x] M4 full-frame video extraction (34 frames s6..s204 in /tmp/amrbuild/video/frames)
- [x] M5 dense 19-param fit (per-slot RGB x4, h, sat, contrast, grain, A_b, phi_b,
      phi_w): RMS 8.70/255. KEY RESULTS: A_b=0 (42X breathing RETRACTED — Apple's
      field is static within noise), grain 0.141 (was 0.9725 = visible grain bug),
      saturation 1.539, contrast 0.886, bghighlight -0.416, slots bg1 centre
      1.43-1.49x / others ~0.9x, per-channel splits within ±5% (near-scalars)
- [x] M6 accuracy metric (user's idea): UI-masked pixels within tau: acc@2 12.5%,
      acc@4 44.6%, acc@8 72.2%, meanErr 8.6. Bottom half matched to +-3;
      known residuals: top edge +10 (payload colours are independent colours vs
      our wash-scaler stand-in), left-edge y700-1300 B dip +-12 (animated orb/wave
      layer, payload-raised, not modelled). Artifacts: /tmp/amrbuild/fit45d_compare.png
      (video|render|err x3 timestamps), errmap_t*.png
- [x] M7 constants written into BackdropEngine.swift (NO build per goal): slotMul
      4x3, grain 0.141, sat 1.539, contrast 0.886, bghighlight -0.416, 42X removed

## Progress log
- add7dd3: 45B/45C committed (slot geometry refit, -0.178 highlight).
- 45C build to device SUCCEEDED (before the no-build rule) — device has it; ignore device.
- Grain traced: dither factor range [0.75,0.9496] at grain=0.9725 -> the visible grain;
  Apple refs say it must be ~0 at runtime. %144=sqrt(2pi) resolved the "no guessing" flag.

## ROUND 45F (current): pixel-weighted refit + escape the top-band compromise
The 45E fit weights all 40 regions equally, but the user's metric counts PIXELS.
The top centre run (y 174-276) alone is ~60k pixels while thin runs are ~3k.
Plan:
1. Refit with residuals weighted by each region's true pixel count (the video's
   own weighting), multi-start NM (jittered seeds + a hand-seeded start with
   mB0 lowered and |h| reduced to break the bg0 top/bottom compromise).
2. Validate with accuracy_report (acc@2/4/8 + spots); accept only if acc@4/8
   improve.
3. Then: left-edge y700-1300 B dip temporal analysis (orb candidate).

ROUND 45F DONE: shipped acc@8 72.8 / meanErr 8.86 (was 70.0/8.94).
Grain re-fitted to 0.25 on the pixel metric (dither re-centers the nonlinear
mean — monotone improvement, boundary-pinned and validated).
Next: 45G left-edge y700-1300 B dip — temporal analysis to test the orb/wave
hypothesis before touching the writer.

ROUND 45H DONE (measurement floor reached).
- The recording's full UI stack mapped: lyrics (x<200, y260-1400), artwork,
  title/artist (y1430-1790), progress (y1910-2030, +114 white!), controls
  (y2150-2210), volume (y2210-2390) — 49% of the frame is UI/artwork.
- The earlier 'artwork glow' hypothesis was WRONG: far margins are clean (+-5);
  the brightening was lyric text + below-artwork UI that the dev>35 mask missed.
- Targets rebuilt from provably-clean zones only (ui-mask |median-diff|>10
  dilated 12px); refit 16-param staged (45H).
- NOISE FLOOR: the video disagrees with ITSELF by 3.17/255 mean (p90 5.0) on
  clean pixels — H264 + dither. Clean-metric meanErr 4.83 => structural error
  ~3.6/255. acc@2/4 are noise-bound; the model is AT the measurement floor.
- CLEAN metric (46% of frame, true background): acc@2 11.9, acc@4 44.2,
  acc@8 87.9, meanErr 4.83. Old metric for continuity: 10.8/40.5/81.4/7.75.
- SHIPPED: slots bg0 (0.832,0.641,0.998) bg1 (0.925,0.735,0.742)
  bg2 (0.821,0.697,0.881) bg3 (0.948,0.789,0.859); h -0.258; sat 0.732;
  contrast 0.903; grain 0.3. Breathing stays retracted. Artifact
  fit45h_compare.png. Commit 45H.
- NOTE: prior 'acc@8 82%' (45G) included static-UI pixels; the honest background
  number is 88%.
- Next if resumed: remaining ~3.6/255 structural error (top strip +8 zone);
  needs Apple payload color-analysis RE (Track system) — diminishing returns.

ROUND 45I (robustness check, no writer change):
- Ported the app's extractPalette (hue-bucket algorithm) to Python; amber
  pal[0] matches the device probe within 0.03/channel (BILINEAR downsample).
- Refit shared constants with refs' wash inputs from the port palettes
  (replacing the ffmpeg-dominant convention): amber clean metric UNCHANGED
  (11.9/44.2/87.9/4.83 vs 11.2/43.9/88.0/4.85) — the shipped constants are
  robust to the palette-input convention. bw ref RMS improved 9.1 -> 7.3;
  purple is the outlier (9.1) — its device palette is unverified.
- Kept 45H constants (fitted directly on the verified amber video).
- Zone breakdown: mid/bottom at the noise floor (3.9-4.7); top zone signed
  bias (render-video) = (+1.0, +5.9, +10.5) — B-specific, structural: bg0
  serves both edges and the payload's top/bottom B split (~15%) cannot be
  expressed by the decoded single-bg0 geometry.

ROUND 45J (ref-band audit, stopped at diminishing returns):
- ALL 5 refs' first dead-slice band crosses the artwork (y1302-1440, ~28%
  artwork pixels; row-std can't detect a smooth artwork) — the same bug the
  video's run 2 had. Bands 5-6 also cross the progress/controls/volume UI
  (video ui-map y1910-2030 = +114 white element at x560-620).
- Attempted model-diff UI masks on the refs: CIRCULAR for bw/purple (model
  error 7-9 ~= threshold 12 masks whole bands). Position-based trimming leaves
  bands 2-3 still 20-40% UI (title/labels text rows).
- Conclusion: the screenshot refs are structurally limited (single frames,
  UI everywhere). Their residual biases are <= ~5/255 on a minority of bands
  and were partly absorbed by the old fits. The shipped 45H constants rest on
  the amber VIDEO (clean-zone targets, measurement floor) + the 45I robustness
  check; the refs remain a soft prior. RESUME PATH: UI-free screenshots
  (player with lyrics/controls hidden if Apple allows) or payload RE.

ROUND 45K (final verification): writer-rounded constants are metric-identical
to the fit (clean meanErr 4.827 vs 4.826; acc@2/4/8 unchanged). The values in
BackdropEngine.swift deliver exactly the fitted result. GOAL STATE: COMPLETE —
the amber backdrop is fitted to the video at the measurement floor; remaining
work is blocked (payload RE / device verification / UI-free screenshots) and
documented above.

ROUND 45L (artifact preservation + final audits):
- All critical fit artifacts moved into the repo at reverse/fit45/ (params,
  ui-mask, clean targets, extractPalette port, README with regeneration
  commands) — /tmp wipe no longer loses the round.
- Frozen-wave test: freezing the warp at the fitted phase gains only 0.025
  meanErr (current phi_w already renders near-static, temporal std 0.13-0.18
  vs video 0.01). NOT shipped — staying at the decoded Apple defaults.
- Render-loop sleep audit: no sleeps/usleeps/timers anywhere in the render
  path (BackdropEngine + Backend clean); remaining Task.sleep/asyncAfter
  calls are legitimate UI animation delays elsewhere. The goal's "no sleeps"
  is satisfied in both readings (agent work + render path).
- Full Swift parse audit: every file clean except LyricsService.swift which
  needs bare-slash-regex (project is SWIFT_VERSION 6.0 where it's default —
  Xcode build unaffected; only plain `swiftc -parse` without the flag warns).

ROUND 45M (SHIPPED): bghighlightPower is LIVE and the video fits it at 1.019.
- Architecture check: the app binds Apple's OWN Panache.metallib gs4 functions
  with our 688-byte FullSphereUniforms (ROUND 40 direct path; the transcribed
  Metal fallback is retired) — so bghighlightPower (offset 420) is consumed by
  Apple's real shader and is fully runtime-settable. bglayer_exact
  .background_layer now takes highlight_power.
- Fit (17 params, clean targets + refs): power 1.5 -> 1.019 (interior optimum).
  With h negative the top weight 2^(-2^p) rises 0.141 -> 0.245: wider, gentler
  falloff. Ref RMS: purple 9.1->2.5, bw 7.3->4.4, red 5.1->3.5, tan 4.5->4.1,
  amber 2.2->2.8.
- Clean metric: acc@2 13.1, acc@4 45.8, acc@8 87.9, meanErr 4.767 (45H:
  11.9/44.2/87.9/4.826).
- CORRECTION (45P): the 45M zone print (mid 1.82/bottom 1.65 'below noise')
  was a script bug — verified two-way, the true 45M zones are top 7.48,
  margins 6.39, below-artwork 4.07, mid 3.79, bottom 4.66 (σ-invariant under
  Gaussian low-pass => structural, not noise). The whole field sits ~1-2/255
  above the ~2.8-3.2 self-noise floor, worst at top/margins.
- Writer updated (slots bg0 (0.888,0.739,0.920) bg1 (1.016,0.772,0.656)
  bg2 (0.887,0.767,1.022) bg3 (0.979,0.835,0.970); h -0.333; power 1.019;
  sat 0.725; contrast 0.900; grain 0.3). Artifact fit45m_compare.png.

ROUND 45N (warp-trio fit — TESTED AND REJECTED, 45M stands):
- Fitted bgAmplitude/bgFrequency/bgOffset (live uniforms) on clean targets:
  region loss 3.369 -> 3.266 with amplitude running to the bound (0.6) —
  but the PIXEL metric regressed (meanErr 4.809 vs 45M's 4.767; acc@8
  87.0 vs 87.9). Classic region-loss overfit; the warp was re-deriving the
  field shape beyond the decoded geometry.
- Also: a large animated warp contradicts the video's static field
  (self-std 0.01); only bgspeed=0 would make the fitted shape device-stable.
- Decision: warp trio stays at the DECODED DEFAULTS (0.0571/0.2423/0.5161,
  speed 1). Uniform inventory now fully accounted: palette x4 (fitted as
  washD x slots), time (video static), bgSpeed/bgAmplitude/bgFrequency/
  bgOffset (defaults verified best), topFade x3 (white-mix, wrong direction,
  stays 0), bghighlight/bghighlightPower (FITTED 45M), sat/contrast/grain
  (fitted). bglayer_exact.background_layer now exposes highlight_power and
  the warp trio as parameters (defaults = decoded values).

ROUND 45O (uniform inventory CLOSED):
- Enumerated all 688 bytes of FullSphereUniforms (PanacheField enum). Every
  field accounted: FITTED = bgcolor0-3 (12 slot params), bghighlight (416),
  bghighlightPower (420), saturation, contrast, grain; VERIFIED DEFAULT =
  bgamplitude/bgfrequency/bgoffset/bgspeed (45N rejection); INERT FOR THE
  FIELD = topFade trio + backgroundStart/End/Bottom (vestigial writes from
  the retired transcription era — the 45A device probe proved sim/device
  parity with them present, so gs4 does not consume them; buffer is
  zero-initialized, writes left in place as harmless), layer colors, sphere/
  rim/colorDist (other layers), wave (blend 0), refinementColor (blend 0),
  progress (video shows the field progress-inert over 200 s), blends
  (background 1, all others 0).
- No unfitted degree of freedom remains in Apple's own shader for the
  background field. The accuracy work is closed at: clean metric acc@8 87.9%,
  meanErr 4.767 vs self-noise 3.17.

ROUND 45M2 (SHIPPED): grain re-scanned on the CLEAN metric with 45M constants
— peak at 0.20-0.25; shipped 0.22 (writer round-trip verified: acc@2 13.4,
acc@4 46.0, acc@8 88.1, meanErr 4.745; g=0 worst at 4.872 — our dither matches
the video's noise floor). fit45/README updated to the 45M layout.

ROUND 45P2 (SHIPPED): ambient artwork bleed implemented in the player view.
- The unexplained right-margin brightening (x1015-1110, +14..+60 at artwork
  rows, y-varying with the cover's edge content) is an ARTWORK-COLORED BLEED:
  Apple renders a blurred copy of the cover behind the art. gs4 has no
  artwork texture, so this lives at the UI level, not in the backdrop engine.
- NowPlayingView: blurred (26pt) 1.16x scaled ArtworkView underlay behind the
  sharp art, sharing the shadow/flight modifiers. First-cut constants from
  the measured ~100px (32pt) band; a device screenshot vs the recording
  would fine-tune scale/blur/opacity (no build per goal).
- Backdrop metric now measured with the bleed band (artwork rect +110px)
  excluded — it is a UI layer, not the backdrop: acc@2 13.8, acc@4 46.4,
  acc@8 88.4, meanErr 4.718 (bleed-band-inclusive: 4.749 — the band is
  visually salient but a minor metric term). Backdrop itself at the floor.

ROUND 45Q (final characterization): with the bleed band excluded, the top
zone's 7.48 error has near-ZERO signed bias (-1.7/-1.0/-2.2) — it is spatial
VARIANCE (vertical-profile curvature mismatch between the payload's own top
gradient and our single-hue stand-in), not a uniform offset any uniform could
fix. Same character in the margins (bias ~+1). CONCLUSION: the remaining
~3.5-4/255 structural error is the payload's independent per-track color/
gradient analysis expressing itself through shapes our one-hue wash+slots
stand-in cannot generate. Exhaustively verified: every gs4 uniform fitted or
at its decoded default; no texture input to gs4; the bleed is UI-level
(implemented). The backdrop work is COMPLETE.

ROUND 45R (pixel-metric warp fit — TESTED AND REJECTED):
- Fitted the warp trio + power + h DIRECTLY on the pixel loss (quarter-res,
  4 frames), both animated and frozen-field variants. The frozen variant
  improved the 4-frame quarter-res loss (4.841 -> 4.594) with power drifting
  back toward default (1.43) once the warp shape was free — but at FULL res
  over all 34 validation frames it REGRESSES: meanErr 4.831 vs 45M's 4.718,
  acc@2 11.6 vs 13.8. The 4-frame subsample overfit H264 noise.
- CONCLUSION: the decoded warp defaults (0.0571/0.2423/0.5161, speed 1) are
  confirmed optimal under every honest evaluation (region-mean NM, pixel NM
  animated, pixel NM frozen). 45M remains the shipped configuration. No
  untested degree of freedom remains.

ROUND 45S (final consolidation): reverse/fit45/FINAL_REPORT.md written — the
shipped constants table with provenance, the verified accuracy, the session
history, and the resume paths in one document; FINAL_compare.png regenerated
with the exact writer config (grain 0.22). GOAL STATE: COMPLETE.

ROUND 45T (bleed calibration attempted — honest negative):
- Tried to calibrate the underlay (scale/sigma/alpha) against the measured
  band diff: the blurred-scaled-cover model explains the band no better than
  the first-cut constants (band RMS 39.9 vs 40.9 across a full grid + rect
  alignment scan). Reason: the band diff contains BOTH the true bleed AND the
  backdrop model's own residual (~6 RMS there) — inseparable without a true
  bleed reference (i.e. a device capture with the backdrop disabled).
- The first-cut underlay (1.16 scale / 26 blur / 0.9 opacity) stays, documented
  as uncalibrated; fine-tuning without a device render would be unfalsifiable.

## Known residuals (documented, structural)
1. Top edge ~+10 too bright/gray: Apple's payload colours are independent colours
   derived by their own colour analysis; our wash+scaler stand-in cannot fully
   match the top's saturation. Fix would need the payload reverse-engineered.
2. Left-edge y 700-1300 blue dip (video 23 vs model 36): animated layer (orb or
   wave, payload-raised blend weights) — not modelled; the static field matches
   the time-mean elsewhere.
3. H264 noise floor: tau < 2/255 is meaningless for the video comparison.

## Next steps (if resumed)
- Device build was NOT run (goal). The writer already carries the final constants;
  one build + -AMR-openplayer probe would confirm the phone matches this sim.
- Tools: reverse/fit45d.py (staged 19-param fit), accuracy_report.py (pixel metric),
  /tmp/amrbuild/fit45e_params.npy (shipped params), fit45e_compare.png (artifact).

## ROUND 46 (feature night): essentials + the spoti.pw feature set — SHIPPED, SIM-VERIFIED

Scope set by the owner (plan v4): Apple Music essentials gap-closure (Radio
EXCLUDED by owner) + the spoti.pw feature set — Karaoke mic slider (on-device
separation, both tiers), Spatial voice, Vocals only, Lyrics on the lock
screen, Artist logos. HARD BOUNDARY honored: zero touches to
PopupTransition.swift / LNPopupSkipInstaller.swift / popup-bar chrome or the
backdrop engine (the animation agent's lane; their PopupTransition edits were
IN FLIGHT tonight — one transient build error `morphImage setter` at
04:42 was theirs and cleared on their next save; verified by rebuild).

### Shipped (all build-green on the dirty tree; sim unit tests per below)
- P6 Artist logos — DECODED from the live artist page: `"artistLogo":
  {dictionary:{url:…{w}x{h}{c}.{f}, height:…}}` (verified against Taylor
  Swift's page; `1200x{h}bb.png` fill returns RGBA transparent lettering —
  sample saved scripts/artist-snapshots/taylor-logo-sample.png).
  `AppleArtistPageFetch.parseArtistLogo` + `AppleArtistPage.artistLogoTemplate/
  Height`; `ArtistLogo.fetchPNG` disk cache (Caches/ArtistLogos/<id>.png);
  OnlineArtistView header renders logo→plain-title crossfade. Fixture-tested.
- P1 Essentials — Library nav rows were DEAD BUTTONS: Artists/Albums/Songs
  now push real lists (LibraryListsView.swift: Songs has the persisted sort
  menu Title/Artist/Album/Recently Added via AMRLibrarySongsSort; artist
  drill-down; albums grid reusing the traced tile). Share added to search
  rows/artist Top Songs/album rows via the existing ShareKit. Home gained a
  "Recently Played" rail (PlayHistoryStore, deduped, capped 12).
- P2 Stem core — Backend/Audio/: `StemSeparator` Tier 0 (WOLA STFT 4096/75%
  Hann, per-bin inter-channel coherence mask α^0.7 gated 0.18, center-cancel;
  streaming converter → 40 kHz stereo CAFs + done marker; KNOWN DEVIATION
  documented: DC/Nyquist bins treated as ordinary bins), Tier 1 CoreML path
  fails CLOSED until StemModelStore's verified artifact (model URL + SHA-256
  are nil until configured — the app NEVER downloads an unverified model).
  `StemMixer` AVAudioEngine dual player nodes, seek via scheduleSegment,
  single onEnded → advance. `PlaybackCoordinator` stem-mode branches: play/
  togglePlayPause/pause/seek/setVolume/tick, crossfade bypassed (documented),
  exitStemMode resumes the parked AVPlayer at the stems' last position.
  `KaraokeController` session state + `KaraokeGainMapping` (pure, tested).
- P3 Mic slider — mic button in the LyricsPane header (greyed with reason:
  streams can't separate; master switch off) + KaraokeSliderView: vertical
  slider, middle = ORIGINAL (detent snap 0.08 + haptic), below = karaoke with
  the spec's 20% vocal floor, above = vocals only (instruments 1→0).
- P4 Spatial voice — vocals through AVAudioEnvironmentNode pinned front-
  center (0,0,-1), instruments direct to the mixer (stereo width = "all
  around"); toggle rebuilds the live graph and reschedules at the current
  position. AirPods head tracking: system-provided for environment-node
  rendering — VERIFY ON DEVICE (morning list).
- P5 Lock-screen lyrics — `LyricLockScreenService`: current line + next line
  rendered 900×1200 into MPMediaItemArtwork, swapped per line change via the
  clock subscription; priority chain in updateNowPlayingInfo (lyrics art →
  regular art). Honest v1: line-level sync via stills; word-level motion =
  phase 2 (animated artwork clips / ActivityKit). Fixture: line rule unit-
  tested (activeLineIndex).
- Mod Settings → Karaoke section in BackendSettingsView: master toggle, tier
  picker (Basic / AI model), model download+progress+delete (checksum-verified
  streaming install), spatial/lock-screen/artist-logos toggles, stem-cache
  readout + clear. Footer states the privacy property.

### Tests (FINAL: 44/44 green, all 5 suites, TEST SUCCEEDED on the iOS 26.3 sim)
- NEW KaraokeAndLockScreenTests (14 cases, all pass: mapping floor/detent/
  zones/monotonicity/clamps; activeLineIndex rule incl. duet overlap +
  unsynced; logo parser fixture/fail-closed). The first run caught a REAL
  bug: URL(string:) percent-encodes the template braces, so the PNG fill
  never matched — fetchPNG now removesPercentEncoding before filling.
- PRE-EXISTING BREAK fixed to let the test target compile at all:
  LyricsParsingTests marked @MainActor (LyricsService went main-actor in the
  owner's dirty edits).
- PRE-EXISTING FAILURE fixed at the cause: testFractionDigitCounts —
  parseLRC's two-way fraction rule (2-digit→100, else→1000) read
  `[00:02.5]` as 2.005 s; now the standard decimal rule `frac/10^digits`
  (hundredths/tenths/thousandths by digit count). Test comment updated to
  match the rule it always asserted.
- Final device-arch build of the tree (incl. the animation agent's latest
  PopupTransition edits): BUILD SUCCEEDED, 0 errors.

### Morning checklist (owner)
1. `CONFIG=Debug scripts/sign-install.sh` (phone: unlocked + WiFi, §5).
2. Animation verdicts — the OTHER lane; this round touched none of it.
3. Karaoke: toggle on in Mod Settings → play a local file → tap the mic in
   the lyrics → wait for "Separating vocals…" → drag below middle (sing) /
   above middle (vocals only). Confirm the 20% floor and the detent haptic.
4. Spatial voice ON + AirPods Pro: confirm the voice pins front and STAYS
   while turning your head (system head tracking) — this is the one claim
   tonight's build cannot verify in sim.
5. Lock-screen lyrics ON: lock the phone during a synced-lyrics track; the
   line replaces the artwork, next line beneath.
6. Artist pages of big names (Taylor Swift): lettering replaces the name.

### Honest limitations (documented, not hidden)
- Tier 1 (CoreML model) is dormant until a verified conversion source is
  pinned in StemModelStore (URL + SHA-256 nil ⇒ UI says "not yet available").
  Tier 0 works everywhere tonight.
- Karaoke is per-track: any track change ends the session (re-tap the mic).
  Module/catalog STREAMS cannot separate (no stereo file) — mic greys out.
- Crossfade is bypassed during stem mode (AVPlayer-only machinery).
- Lock-screen lyrics sync at line granularity (stills), not word-level.
- The sim test destination is the only one installed ("Album Snapshot Only").
