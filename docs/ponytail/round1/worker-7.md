# Ponytail audit — worker 7

**Skill:** `docs/ponytail/PONYTAIL-AUDIT.md`
(sha256 `2b3223a02c386d1263e1b08343cb8eb3a53e444cdafb1d79e26c8ec2a8fcad28`)
**Files read in full:** `AppleMusicReplica/Views/BackdropEngine.swift` (2,744 lines),
`AppleMusicReplica/Views/BackdropShaders.metal` (693 lines).
Read-only: no source changed, nothing built or run.

**What this repo does:** This slice is the animated album-art backdrop of an Apple
Music replica for iPhone: a Metal view that blurs the playing cover and animates a
rotating, washed colour field behind the player. It now carries two engines — a
legacy fallback transcribed from Apple's fallback shaders, and a direct path that
runs Apple's own decoded gs4 shader — plus palette extraction and debug probes.

**Load assumed:** one person, one iPhone, one backdrop at 60 fps, a track change
every few minutes. No server, no untrusted input, no multi-user concerns.

## Must fix

1. **The live backdrop probe never runs** (`AppleMusicReplica/Views/BackdropEngine.swift:L2443-2444`)
   - **What this is:** Once a second-ish, the renderer is supposed to draw the visible
     backdrop into a 64×138 texture and log five band means, so our field can be
     compared with Apple's recordings.
   - **Problem:** `liveProbeFrames` starts at 0 and is incremented *inside*
     `if liveProbeFrames % 90 == 30`. `0 % 90` is 0, so the branch never runs, the counter
     never moves, and `liveProbeLines` stays 0 for the life of the app. Every ROUND 46
     number that this probe was meant to produce is therefore absent.
   - **Fix:** increment the counter every frame, then gate separately:
     `liveProbeFrames += 1; if liveProbeFrames % 90 == 30, liveProbeLines < 60 { … }`.
   - **If we skip it:** tuning claims stay untested, and the next round will trust a
     measurement that never happened.

2. **Every track change pays for a full blur the live path never uses, and the new
   colours wait behind it** (`BackdropEngine.swift:L1069-1106`, `L1388-1690`, direct
   path `L2304-2375`)
   - **What this is:** `prepareArtwork` runs a downsample, two full-frame Gaussian
     blurs, and a mask composite on a background queue, then extracts the palette.
   - **Problem:** With `panacheEnabled = true` (the default) `draw` returns from the
     direct path before `texOld`/`texNew` are ever sampled. Only `palette` is used, but
     it is extracted *after* the blur job finishes. On a new track the field keeps the
     previous album's colours for the duration of that unused GPU work; a revisit only
     escapes it because the palette is cached.
   - **Fix:** when `panacheEnabled` and a direct pipeline exists, extract the palette
     first (64×64 draw, cheap) and skip `buildBlurredTextures` entirely; build textures
     only for the fallback. Keep the cache keyed the same way.
   - **If we skip it:** visible colour lag on every skip and a pointless GPU/CPU bill.

3. **A slow blur for the previous track can overwrite the current track's backdrop**
   (`BackdropEngine.swift:L1091-1104`, `L1373-1384`)
   - **What this is:** `prepareArtwork` starts an independent background job per track;
     when it finishes it writes `palette`, `artworkMean`, the scrims, and swaps the
     textures.
   - **Problem:** The completion has no "is this still the requested track" check. Skip
     A→B quickly, B finishes first, then A's job lands and replaces B's palette and
     textures. The Coordinator's `guard key == currentKey` (`L2660-2667`) only covers
     the image load, not this later GPU/compute completion.
   - **Fix:** keep `requestedKey` under the lock when a job starts, and drop the result
     unless the key still matches. One comparison before `swapTextures`.
   - **If we skip it:** the backdrop can show the wrong album after a fast skip, which
     is exactly the symptom the guard above was added to stop.

## Should fix

4. **Rotation/resize keeps blurred textures built for the old aspect**
   (`BackdropEngine.swift:L1674-1687`, cache hit `L1071`)
   - **What this is:** `drawableSizeWillChange` updates `drawableW/H`, but the
     `BackdropTextureStore` is not touched.
   - **Problem:** Rotating the phone or resizing an iPad window changes the raster, yet
     a cached texture for the same song is still served at the old size and stretched by
     the fullscreen sample. The fallback path shows a warped cover until the track
     changes; the direct path hides it because it ignores textures.
   - **Fix:** clear the texture store (and reset `rtW/rtH`) in
     `drawableSizeWillChange`, then re-prepare the current artwork.
   - **If we skip it:** the fallback renderer is wrong after every rotation.

5. **Pinch is wired but the live path never draws it** (`BackdropEngine.swift:L2496-2503`,
   gesture `L2713-2725`, rect default `L671`)
   - **What this is:** A `UIPinchGestureRecognizer` sets `pinchTarget`; `draw` eases
     `pinchMix`; the mask/pinch pass is supposed to warp the artwork.
   - **Problem:** The default direct path presents and commits at `L2372-2374`, before
     the pinch encoder at `L2496`. So pinching the backdrop changes state that nothing
     renders. `pinchRect` is also never updated from the artwork frame — it stays the
     traced 249-pt default.
   - **Fix:** either route the pinch into the direct renderer (it currently has no pinch
     stage) or remove the gesture, `pinchPipeline`, `pinchMix`, `pinchRect` and the
     pinch shader. Do not leave a gesture that looks broken.
   - **If we skip it:** a visible feature is a no-op in the shipped configuration.

6. **The crossfade is dead on the live path** (`BackdropEngine.swift:L1373-1384`,
   uniform `L1700-1704`, `BackdropShaders.metal:L530-535`)
   - **What this is:** `transition` ramps 0→1 and the fallback fragment mixes the old
     and new pass-1 textures.
   - **Problem:** The direct path returns before `backdropFragment`; it has no mix at
     all. The palette is replaced the moment the background job finishes, so track
     changes are a hard cut even though the engine builds crossfade textures.
   - **Fix:** either fade the palette values in the direct uniform block over
     `crossfadeDuration`, or delete the crossfade machinery and say changes are cuts.
   - **If we skip it:** two code paths claim a feature only one of them has.

7. **Start-up builds the whole legacy engine before the first frame**
   (`BackdropEngine.swift:L854-1000`, LUT `L1021-1060`, `panacheEnabled` `L18`)
   - **What this is:** `init` compiles `backdropFragment`, the three-instance layer
     pipeline, the pinch pipeline, the masked-blur pipeline, uploads the 32³ LUT and the
     blur mask, and builds a sampler and grey texture.
   - **Problem:** With Panache direct on, only `panacheDirectPipeline` is ever used by the
     live frame. The rest is paid on every player presentation (the comment at
     `L852-856` says this work was moved off-main to avoid a hitch — it is still work),
     and the LUT alone is 131 KB of texture plus the compile.
   - **Fix:** build the fallback resources lazily, only when
     `PanacheDirect.functions` fails. `init` then builds the direct pipeline and the grey
     texture, and nothing else.
   - **If we skip it:** every player open compiles four unused pipeline states.

8. **A failable init force-unwraps three Metal allocations**
   (`BackdropEngine.swift:L931`, `L940`, `L955-970`, `L1057`)
   - **What this is:** `init?` returns nil when the library or pipeline cannot be built,
     but `sampler`, `grayTexture`, and the stub LUT use `!`.
   - **Problem:** On an allocation failure or a device that cannot make one of those
     objects, the app crashes instead of taking the documented red-view diagnostic. The
     failable init suggests this is meant to be graceful.
   - **Fix:** `guard let … else { return nil }` for each, as the code already does for the
     command queue and library.
   - **If we skip it:** a rare memory-pressure path is a hard crash.

9. **Nine uniform fields are written every frame and read by no shader**
   (`BackdropEngine.swift:L1724`, `L1736-1763`, `L1773-1776`;
   `BackdropShaders.metal:L55-80`)
   - **What this is:** The struct still carries `pan`, `layerWeight`, `addMode`,
     `layerCenterA/B`, `useLUT`, `colorRangeLo/Hi`, and `treatmentMonochrome`.
   - **Problem:** No built function reads them. The per-frame code still computes three
     `sin` drifts, copies `layerWeights`, and writes all eight. The comments describe
     per-layer sample centres that the fragment does not use, and the `useLUT` field
     gates a function (`backdropGrade`) that is never called.
   - **Fix:** delete the fields and the drift/centres/washes that feed them. The Metal
     struct shrinks and the render loop loses work; keep `whiteScrim`/`pinchRect` only if
     pinch survives finding 5.
   - **If we skip it:** the next reader will believe the shader uses these values.

10. **`verticalDelta` is computed for every cover and never drawn**
    (`BackdropEngine.swift:L795-830`, `L1095-1101`)
    - **What this is:** A 32×32 top-half vs bottom-half luma difference of the raw cover,
      cached per key and restored on cache hits.
    - **Problem:** It is used only in the one-time `vgrad=` log at `L2291`. No uniform or
      shader consumes it, so every track change pays for a `CGContext` draw and a
      1,024-pixel loop for a log line.
    - **Fix:** delete the analysis and the two caches, or wire it into the background
      wash and delete the "not used" comment.
    - **If we skip it:** dead work on the main-adjacent artwork path, plus a misleading
      per-track cache.

11. **The debug override channel runs in the shipping render loop**
    (`BackdropEngine.swift:L1796`, `L1802-1820`)
    - **What this is:** Every frame reads `UserDefaults` for `AMR-instrument`; every 30
      frames it `stat`s `Documents/amr-unif.txt` and may parse it.
    - **Problem:** This is a dev-only bisect/probe channel, but it is not behind
      `#if DEBUG` or a launch flag. A release build does a defaults lookup every frame and
      a filesystem metadata read twice a second forever.
    - **Fix:** compile the file channel in DEBUG only, and cache the instrument flag in a
      `let` at init.
    - **If we skip it:** a permanent syscall in the 60 fps loop for a feature only a
      developer uses.

12. **The colour-cube path is dead end to end** (`BackdropEngine.swift:L706`, `L946`,
    `L1021-1060`; `BackdropShaders.metal:L217-226`)
    - **What this is:** A 32×32×32 LUT is built and uploaded, `useLUT` is set, and
      `backdropGrade` exists to sample it.
    - **Problem:** `backdropGrade` is never called and `lutTexture` is never bound to any
      encoder. `re/SHADER_DECODED.md` describes a fragment signature that no longer
      exists. Every renderer init inflates and uploads 128 KB for nothing.
    - **Fix:** delete `lutTexture`, `makeLUTTexture`, `makeStubLUT`, `backdropGrade` and
      `BackdropTuning.useLUT` (keep `BackdropLUT.swift` only if another slice uses it).
    - **If we skip it:** 45 engine lines, a texture, and a dependency remain for a grade
      the renderer does not apply.

13. **Two large shader blocks are unreachable, and one is a copy-paste**
    (`BackdropShaders.metal:L217-226`, `L296-350`, `L580-665`)
    - **What this is:** The old transcription of Panache's background shader
      (`panacheBackgroundFragment` plus the OKLab helpers and `PanacheUniforms`) and the
      Material renderer block are still in the file.
    - **Problem:** `PanacheDirect` binds Apple's own metallib, and no Swift code names
      `panacheBackgroundFragment`; the Material block's own comment says nothing builds
      it. In the Panache body the "second octave" is literally the first one repeated:
      `e2 = exp2(-2.0 * warp * warp)` is the same expression as `e`, so `wt2` equals `wt`
      and the second mix does nothing. Reviving the shader would not produce the
      described result.
    - **Fix:** delete both blocks (about 180 lines). If the Panache transcription is kept
      as documentation, fix the second warp to use its own octave and mark it unbuilt.
    - **If we skip it:** the library keeps an unused shader that looks authoritative and
      is wrong.

14. **Eleven tuning knobs have no reader**
    (`BackdropEngine.swift:L82`, `L110`, `L116-120`, `L152`, `L171`, `L224-225`, `L461`)
    - **What this is:** `layerWeights`, `useSwappedWashReading`, `additiveComposite`,
      `additiveWeights`, `downsample`, `layerBlurRadii`, `panDisabled`,
      `scrimLightensDarkArtwork`, `layerDriftPhase`, `layerDriftAmplitude`, and
      `panPeriod` (the last three feed only the dead centres).
    - **Problem:** They are mutable globals on a hot render path with comments that imply
      they matter. One of them, `layerBlurRadii`, still carries retracted numbers.
    - **Fix:** delete them; where a feature was removed, delete the feature's last
      constant too.
    - **If we skip it:** the tuning surface is larger than the engine.

## Nice to have

15. **The display link never pauses when the backdrop is hidden**
    (`BackdropEngine.swift:L2544-2548`, `L2600`, `L1689-1714`)
    - **What this is:** `MTKView` is started with `isPaused = false` and
      `preferredFramesPerSecond = 60`; a hidden view returns early after walking the
      superview chain.
    - **Problem:** Closing the player does not stop the 60 fps display link. The app keeps
      doing a 60 Hz delegate call and a UIKit visibility walk for as long as the view
      exists, even though no GPU frame is encoded.
    - **Fix:** set `view.isPaused = true` when `isVisible` goes false (and unpause on
      visibility changes), rather than returning after the work has started.
    - **If we skip it:** a small but permanent battery cost whenever the player is loaded.

16. **`BackdropTextureStore` is not an LRU** (`BackdropEngine.swift:L2512-2535`)
    - **What this is:** The cache evicts the oldest inserted key.
    - **Problem:** `texture(for:)` does not move the key to the end, so a track revisited
      every few minutes keeps its old position and can be evicted before a track played
      once. The comment calls it "LRU-ish"; a real LRU is one line here.
    - **Fix:** on a hit, `order.removeAll { $0 == key }; order.append(key)`.
    - **If we skip it:** occasional unnecessary full-blur rebuilds on the fallback path.

17. **Palette swatch analysis is computed and only logged**
    (`BackdropEngine.swift:L1440-1560`)
    - **What this is:** Per track, the code builds eight chroma buckets from every
      blurred pixel, picks a swatch, applies a chroma floor and boost, and prints the
      result.
    - **Problem:** Since ROUND 46 only the plain `mean` reaches `u.artworkMean`;
      `paletteVividMix` is 0 and the anchor never drives the shader. The bucket math and
      ~40 lines exist for one log line.
    - **Fix:** keep the mean and delete the swatch/chroma branch, or restore the anchor
      path deliberately.
    - **If we skip it:** a per-pixel pass on every cover for a diagnostic.

18. **Stored/fallback values that disagree with the live numbers**
    (`BackdropEngine.swift:L730`, `L855`, `L1734-1743`)
    - **What this is:** `displayScale` is stored and never read; if `layerPeriods` or
      `layerZooms` were ever short, the draw falls back to 152/180/288 and 1.5/1.7/1.9,
      while the real arrays are 194/158/288 and 0.98/0.98/1.4.
    - **Problem:** Dead state plus a silent wrong fallback. A future edit that trims the
      arrays would change the animation without any error.
    - **Fix:** delete `displayScale`; make the uniforms index safely (or `precondition`
      the arrays have three entries) instead of inventing fallback numbers.
    - **If we skip it:** misleading defaults survive a refactor.

19. **Probe logging writes files on the GPU completion thread**
    (`BackdropEngine.swift:L773-790`, `L1185-1225`)
    - **What this is:** The probe readback formats a line, `print`s it, and opens/seeks/
      writes `Documents/amr-probe.log` inside `addCompletedHandler`.
    - **Problem:** Frame completion waits behind file I/O, and the handler runs for every
      probe. It is DEBUG-only, but it distorts the timing it is trying to measure.
    - **Fix:** hand the line to a serial utility queue and write there.
    - **If we skip it:** measured frame time includes the logger.

20. **The lightening scrim is a dead branch, and the pinch mask bakes `t = 1`**
    (`BackdropEngine.swift:L524-531`; `BackdropShaders.metal:L96-106`, `L556-570`)
    - **What this is:** `scrimOpacities(forLuminance:)` ignores its argument and always
      returns lighten 0; the shader still has a full lightening branch. The pinch mask's
      `inner` is `0.05 * 1 * 1 + 0.42`, i.e. the time term is fixed at 1.
    - **Problem:** The lightening path can never run; the pinch mask comment claims a
      time-varying inner radius that the code does not have (only `w1` animates).
    - **Fix:** delete the lightening branch and its uniform, or implement the luminance
      mapping; compute `inner` from the real t or fix the comment.
    - **If we skip it:** two more places where the comment and the math disagree.

**Verdict:** the live path renders, but it carries a second engine: fix the palette lag,
the stale-result race and the dead probe counter first; the fallback-only items can be
deleted outright.

**Lean:** −400 lines and one 3D texture possible in these two files; deleting the
legacy engine outright is roughly another 1,500 lines and two pipeline generations.

**Not checked:** no build or device run. I did not read `PanacheDirect.swift` (the
uniform layout), `BackdropLUT.swift`, `BackdropBlurMask.swift`, `AudioEnvelope`, the
callers in `NowPlayingView`, or the `re/` decode notes beyond what the comments quote.
Frame times, memory and the band measurements are not measured here; the direct path's
shader output was read, not seen.
