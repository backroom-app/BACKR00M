# GOAL: 1:1 Apple Music Now-Playing animated blur backdrop (adaptive to album art)

> **GOAL MODE ACTIVE (autonomous)**: current objective = **COPY APPLE MUSIC'S BLUR**.
> Milestones for this run:
> 1. [x] Locate the blur consumer in MediaCoreUI (who reads the 196x241 deepmap2 mask +
>       BackdropLUT) — strings sweep + Ghidra dumpat-mcui
> 2. [x] Decode the radius law (mask value -> sigma) + kernel + composite order
> 3. [x] ROUND 45 (4e7341d): replace OURS-fitted uniform constants with DECODED values
>       — full default block from FUN_10087dac8, instruction-anchored (provenance
>       labels at every fill site; CHECKLIST golden rule respected)
> 4. [x] Build + install + probe verify: meanRGB=(.282,.257,.170) meanA=1.0 nonBlack=1.0
>       (black-screen root cause decoded: gs4_fragment ends `ret out*color` — the
>       decoded zero seed for `color` is the invisible state; identity substitution
>       required. -AMR-openplayer YES = unattended probe loop.)
> 5. [ ] Cross-check Panache payload blur keys (blendRefinement @0x676 etc.) from
>       the Music project now that import works (program name "Music") — PARTIAL:
>       gs4frag.ir shows progress/softness are UNDEF in gs4_fragment (progress is
>       CPU-side Track animation; softness feeds the other metallib entry)
> 6. [x] Update this file; commit each verified step
>
> PENDING USER VERDICT: the decoded-constants look (topFade .729 active, decoded
> grain .97, decoded blob sigmas .25-.60, decoded bg wave + fade gate) vs the
> verdicted 42U look. color=(1,1,1,1) and saturation=1 are identity substitutions
> (runtime-role OURS) — the decoded defaults are the invisible seed (color) and
> payload-paired (saturation).
>
> **USER DIRECTIVE (2026-09-24, goal mode): IGNORE re/SHADER_DECODED.md for the blur
> work. Do not source constants, structure, or conclusions from that file. Decode
> everything from the binaries (Music project, program "Music", fresh symbol-intact
> import; MediaCoreUI project). Primary sources only.**
> If blocked on device (locked/cellular), continue decode work and batch installs.

> **START HERE: read `CHECKLIST.md` before touching anything.** It carries the
> standing rules (run Apple's compiled shaders directly, provenance labels, verdict
> discipline, environment traps). This file is the deep record; that file is the gate.

## What "done" means
The replica's now-playing backdrop is visually indistinguishable from real Music.app
(iPhone 13): same solid adaptive color field, same wash, same barely-visible rotation,
same crossfade on track change — values from Apple's binary where decodable, measured
from screenshots where not.

## VITAL INFO (build / device / files)
- Project: ~/Projects/AppleMusicReplica
- Build+install: `CONFIG=Debug scripts/sign-install.sh` (~2 min; tmux session `amrbuild`
  for background runs; logs /tmp/amrbuild/*.log — NOTE /tmp gets cleaned, mkdir -p first)
- Launch+console: `xcrun devicectl device process launch --device FF21BA15-09C3-540F-83CC-702FA21B0F90 --terminate-existing --console app.snow3181.lion5881`
- iOS refuses launch while device LOCKED (FBSOpenApplicationServiceErrorDomain "Locked")
- User may be on cellular = cannot install; batch fixes and install when on WiFi
- Key files:
  - AppleMusicReplica/Views/BackdropEngine.swift  (MTKView delegate, Coordinator,
    BackdropTextureStore, ALL tuning constants in BackdropTuning enum ~line 8)
  - AppleMusicReplica/Views/BackdropShaders.metal (fragment math + decoded pinch pass)
  - AppleMusicReplica/Backend/Playback/AudioEnvelope.swift (band-energy envelope)
  - AppleMusicReplica/Views/NowPlayingView.swift (host; passes fileURL/isPlaying/time)
  - re/SHADER_DECODED.md + re/metallib-disasm.txt (AIR dump — source of all decode facts)
- Swift uniform struct `BackdropUniforms` must stay in sync with Metal `BackdropUniforms`
  (append-only; stride changes on both sides together)
- Pitfalls hit already: MPS GaussianBlur ZERO-PADS outside edges -> set
  `mps.edgeMode = .clamp` (a /16 raster + big sigma went black because of this);
  Metal "toolchain missing" -> run `scripts/ensure-metal-toolchain.sh` (it is wired into
  sign-install.sh). ROOT CAUSE, established 2026-09-15: on Xcode 26 the toolchain is a
  MobileAsset shipped as a read-only DISK IMAGE, mounted at
  ~/Library/Developer/DVTDownloads/MetalToolchain/mounts/<asset-hash>. When that image
  is detached (reboot, low disk, interrupted re-mount) the mount dir is left EMPTY and
  xcodebuild fails CompileMetalFile with "cannot execute tool 'metal' due to missing
  Metal Toolchain; use: xcodebuild -downloadComponent MetalToolchain". That advice is
  WRONG here: the asset is installed and IS the right build (Xcode 17C529 -> asset build
  17C7003j, per ~/Library/Developer/Xcode/XcodeToMetalToolchainIndexMapping.plist;
  image at /System/Library/AssetsV2/com_apple_MobileAsset_MetalToolchain/
  058e1b31129b642e40598a87b55aa54b2a29e538.asset/AssetData/Restore/022-21521-014.dmg).
  It is a MOUNT problem, not a missing component — re-attach, do not re-download 2.4 GB.
  Note it fails on the first .metal file, so it looks like a shader source error.
  MECHANISM (measured): xcodebuild's Metal preflight does NOT lazy-mount the asset,
  so a detached image fails the build immediately and the mount only appears after
  the failure; `xcrun`/the metal driver DO lazy-mount on first use. A/B on the same
  touched .metal: detached -> BUILD FAILED; guard first -> ** BUILD SUCCEEDED **.
  The guard works by touching the toolchain once (it compiles a trivial kernel)
  before the preflight runs. `xcrun --find metal` alone is NOT a valid check — with
  the image detached it still prints the path and exits 0.

## DECODED FACTS (verified in disasm — re/SHADER_DECODED.md, re/metallib-disasm.txt)
- 3 rotating layers; periods 152.75 / 180.0 / 288.0 s (exact immediates); quad 448pt wide
- Per-layer blur radii 25 / 24 / 26.25 (config table; UNIT ambiguous — see calibration)
- Engine clock +1/60 per frame; downsample uniform 4.0
- Wash (verbatim, exact AIR immediates + exact FIELD sources): darken by
  blackScrimAlpha(idx12) + layerIndex*0.0075 (0x3F7EB851) -> contrast
  (1 + 0.076*spectrumPower.X = BASS) (0x3FB374BC) -> BT.709 saturationMatrix(color,
  saturation(idx10) + spectrumPower.Z = HIGH * 0.166) (0x3FC53F7C), luma
  0.2126/0.7152/0.0722; fallback gray 0x34CD = 0.30005; fragment alpha = 1.0.
  CORRECTIONS to earlier notes: the contrast gain is driven by spectrumPower.x, NOT
  whiteScrimAlpha — rotation_fragment never reads idx 11; whiteScrimAlpha is used only
  by pinch_fragment/mask_pinch_fragment. (The `position.z = instanceId/3` note WAS right:
  rotation_vertex does `z = float(udiv(instanceId, 3))` — integer divide, then float —
  which is the depth ordering for the three stacked layer quads.)
- ANIMATION CORE (ROUND 3, re/SHADER_DECODED.md): the real field is not 3 static
  layers — ShaderFallback owns a private `Calculator` that animates blurRadius,
  saturationAmount, blackScrim, whiteScrim, warpMix and BOTH pan axes toward goals,
  driven by 5 LFOs (lfoBlur/lfoWarp/lfoBass/lfoMid/lfoHi) + audio bands, with
  `speed`/`speedForPan`/`speedForXPan`. Configuration.init(...) (fw 0x8c6988,
  demangled) is the real parameter set — values built by the stripped Music binary.
- Config tuple (0.35, 0.0, 0.25, 1.0) @0x8b0a9c — LABELS ambiguous (sat/black/white order)
- Audio pulse: scale = 1 + 0.35 * mix(spectrum.x, spectrum.y, 0.1)^2
- Crossfade: LINEAR mix old->new, 0.5s (fw 0x8c11a8); pan = config-fed uv.y drift
- Fragment alpha 1.0 + setBlendingEnabled: present => blending can't be alpha-based;
  additive is the leading theory (toggle shipped, untested A/B)
- Pinch pass fully decoded + ported: vertex morph mix(s*(p-0.5), target, pinchMix),
  s = 2.5-0.5*pinchMix; 6-lobe smooth-min SDF mask (feather 0.5, h^3*F/6 term,
  smoothstep(0.001,0.6)); premultiplied out (rgb*(1-m), 1-m) -> blend ONE, 1-srcA;
  mask is time-animated but pinch-INDEPENDENT (constants 0.05/0.4/0.42/0.09/0.001/0.6)

## CALIBRATION (measured from real Apple screenshot — "Screenshot 2026-09-14 at 3.37.19 PM.png", Bankroll/16*29)
Method: PIL/numpy — sample cleanest 80px windows per 40px row band in the Apple
screenshot (min-std windows avoid UI text), extract Bankroll cover from the mp3 APIC
frame, simulate the pipeline (fill/fit -> GaussianBlur -> shader wash math), fit the
apple/sim ratio curve. Reusable — do this for any album to re-verify.
- Measured Apple field: warm brown, local std 0.1-2 (essentially solid), vertical fade
  ~1.0 top-half -> 0.70x at bottom; R-B gap 19-25 mid, 13 bottom
- CURRENT VALUES in BackdropTuning (user-verified 2026-09-14: "looks better, closer
  to the real thing"):
  - raster: FULL-SCREEN ASPECT drawable/4 ((w+3)>>2, (h+3)>>2 — decoded), not /8 square
  - sigma = radius * displayScale / downsample(4.0)  (decoded; was *0.8 which gave a
    40%-of-raster blur that averaged the cover to one tone = "generically blurred")
  - layerZooms [1.45, 1.52, 1.60] (>= sqrt2: the rotated window stays off the clamp edge)
  - layerCenters [(0.5,0.5), (0.38,0.56), (0.62,0.44)] + per-layer vertical drift
    (layerDriftPhase [0, .33, .67], layerDriftAmplitude 0.14, panPeriod 60s)
    *** THIS is the fix that finally moved the look: three co-centred full-frame
    samples composite straight back into one blurred whole cover no matter how they
    rotate. The decoded driver gives every layer its own mesh/Model, i.e. its own
    region of the artwork. Distinct centres + drift = the moving colour regions. ***
  - saturation 0.65 (measured; decoded 0.35 reads pale at every interpretation)
  - black 0.25 + white 0.25 (both active — tuple labels unresolved but this matches)
  - bottom fade in fragment: c *= 0.70 + 0.30*(1 - smoothstep(0.45, 0.95, 1-uv.y))
  - additiveComposite = false (default off), useSwappedWashReading = true
- Lesson learned: do NOT dial constants blind — measure from screenshots, fit, ship.
- Lesson learned #2: a rotation applied to a fullscreen sample of one texture is a
  NO-OP perceptually. If the output still looks like "the cover, magnified", the
  sampling is co-centred; make the layers read different regions instead.

## 2026-09-17 STORAGE-CASUALTY NOTE + RECOVERY
- User deleted large files (disk pressure). BOTH Ghidra project databases
  (proj_app/Music.rep, MusicApplication.rep) lost their .gbf blobs — only 28K shells
  remain; ALL Ghidra queries need re-import. RUN `run-music-import.sh` (tmux ghidra
  session, marker /tmp/amrbuild/DONE_musicimport) — ~30-60min for the 20MB binary.
- SURVIVED: reverse/Music.app (main binary, 96MB), the 9.3GB IPSW, ALL text dumps
  (dumpat-music{,2,3}.txt, dec-region.txt, mcui-disasm.txt), scan_consts.py output,
  the fits (reverse/fit_*.py, reference_manifest.json), Panache metallib + extracted
  LUT/mask. Nothing decode-side is lost except interactive Ghidra state.
- ROUND 42U state COMMITTED (e7fa4d9) + built + installed + VERIFIED LIVE on device
  (markers: BD-PANACHE-DIRECT gs4 98880B sha dd065034, BD-LUT 32^3 cube, BD-BLUR
  variable-blur mask 196x241). Awaiting user verdict on the corrected wash.

## OPEN ITEMS (CORRECTED 2026-09-15)

### #1 — "port the Calculator" is INVALID. Do not do it.
This file previously made the Calculator port the next task. That is wrong for iOS 26,
and ROUND 5 of re/SHADER_DECODED.md is why: the live backend is
`MediaCoreUI.Backdrop.*` (extracted from the dyld shared cache). MediaCoreUI contains
**no Calculator**, **no `Configuration(transitionSpeed:...)`**, and none of
`transitionSpeed / ySpeed / xSpeed / bassAmount / whiteScrim / blackScrim` as strings.
It also has **no `pan` field in its Uniforms AIR**, **no `pan_fragment`**, and **zero
`TexturePan` symbol hits**. All of those belong to the OLD ShaderFallbackKit copy that
is embedded in MusicApplication.framework. So there is no LFO/pan animation to port on
the live path, and `u.pan` stays pinned to zero.
Corollary: any constant derived from that old copy (pan speeds, the Calculator's
goal/value fields, the Configuration tuple's labels) is evidence about the fallback,
NOT about what the user sees. Treat the earlier "3 layers animated by 5 LFOs" model
as superseded.

### #2 — the real remaining unknowns, in order of visual impact
1. **The Treatment's numbers (pass 2).** The three named passes are decoded and pass 2
   is implemented, but its strength, curve shape, flattening amount and the two scrim
   opacities are stated hypotheses (`BackdropTuning.treatment*` / `scrim*`). The
   luminance CURVE TABLE behind `_kCAFilterLuminanceCurveMap` is not recovered.
2. **Layer geometry.** `wideMesh`/`compactMesh` are built at runtime, so `layerZooms`,
   `layerWeights`, `layerCenters` and the drift are fitted, not decoded.
3. **Settings default values** for `BackdropIntensityKey`,
   `__Key_backdropCrossfadeDuration`, `warpTimingSpeed`, `AlbumAnimationDuration`.
4. **The crossfade curve.** The field `crossfadeTimingFunction` exists (so the fade is
   eased rather than linear); the specific curve and duration are not read out.

### #3 — tooling built for this (use it instead of re-deriving)
- `reverse/scan_consts.py` -> `reverse/consts-report.txt`: resolves MediaCoreUI's whole
  double/float literal pool from `adrp`+`ldr` pairs, and lists __cstring references.
- `reverse/ghidra/BackdropRecon.java` + `run4.sh`/`run5.sh`: Ghidra headless. Maps a
  string (stage name, settings key, `*.swift`) to the function that references it and
  decompiles it, resolving `DAT_` constants to their numeric values inline.
  Ghidra is at /usr/local/Cellar/ghidra/12.1.3, Java at /usr/local/opt/openjdk@21.
  Project + output are kept in reverse/ghidra/{proj,out} so /tmp cleaning can't lose them.

### #4 — known-inaccurate artefacts, fixed 2026-09-15
- `BackdropShaders.metal` header claimed MusicApplication's `material_treated_fragment`
  was the live backdrop and that the wash contrast gain was driven by `whiteScrim`.
  Both were wrong (Material is the chrome per ROUND 14; the gain is `spectrumPower.X`).
  Header rewritten; the dead Material shaders are now explicitly marked DISPROVEN.
- `backdropLayer` still applied `u.pan.y` with a `// pan_fragment` comment although the
  live engine has no pan. The line is gone; the unused uniform field remains for layout.

## Bug fixes already shipped (do not regress)
- Stale album art on fast skips: ArtworkView has .id(url) remount (loadedImage @State
  used to survive song switches and take precedence)
- Stale backdrop on fast skips: coordinator decode Task guarded by `key == currentKey`
  (out-of-order swaps impossible)
- Envelope invalidated synchronously on track change (no wrong-track pulse)

## Decoded-but-approximate / unknowable statically
- Spin direction (CW/CCW) — swap ang sign in backdropLayer to test
- Model parent-chain composition (assumed independent layers, parent = -1)
- Exact blend-mode constants (needs the Music.app binary — copy vanished; IPSW at
  reverse/ 19.4GB can re-derive if ever needed)
- Pinch gesture semantics app-side (ours: UIPinch on backdrop view; visual verbatim)
- Pan source (config/UI-fed in Apple; ours: sin drift amp 0.02 / 60s)

## Runbook (each flip = 1 line + ~2 min rebuild)
- More colorful: BackdropTuning.saturation (try 0.8); or blur ratio down (sigma*0.6)
- Less colorful / flatter: saturation 0.5; sigma ratio up (0.5+)
- Brightness/darkness: blackScrim/whiteScrim (or the bottom fade constants in metal)
- Motion too visible/invisible: layerZooms spread (1.15..1.75 range, keep sorted)
- Pulse not visible: check AudioEnvelope loaded (file URLs only), spectrumPower path
- additiveComposite = true for the additive-quads theory A/B

## USER VERDICTS (42U build, per-album)
- black/white album: "i love the look" — MATCHES
- red album: "looks good enough" — PASSABLE
- amber album: "still doesnt match yet" — OPEN. Amber was the lowest-RMS album in the
  reference fit (2.08/255), so suspect live-vs-model divergence (palette extraction,
  bgcolor corners, or fade gate), not the wash constants. Probe build (lum=/drv= in
  [BD-PANACHE-PROBE]) shipped to instrument it: open amber on device, read probe,
  compare vs amber reference dead-zone bands, correct the single diverging stage.

## Status
- Engine is the correct one: `ShaderFallbackKit.Backdrop.*` (RotatingArtworkRenderer,
  CompositeRenderer, TexturePan, TextureBlender, PinchRenderer) + `Music.BackdropView`.
  A detour put `MusicApplication.MaterialRenderer` on screen instead — WRONG target:
  that class is a collection-view-cell / video material renderer
  (`MaterialRendererImageLoadable`, `MaterialRendererVideoCoordinatable`,
  `CollectionViewMaterialRendererVideoCoordinator.outputMediaDataWillChange:`, used by
  `PosterCell.materialImage` / `FeaturedMaterialCell`). It renders a single blurred
  texture = a static blurred cover, i.e. the "identical / generically blurred" build.
  Reverted.
- Latest installed build (Debug, iPhone 13 FF21BA15, bundle app.snow3181.lion5881), ROUND 40:
  DIRECT Panache — Apple's own compiled gs4 shaders from the verbatim metallib run
  unmodified; 688-byte uniform block filled at Apple's reflected offsets. Wave/orb/
  hero layers still OFF (payload values not decoded); background layer live.
  pass 1 now runs the decoded `rotation_vertex` composition and, for the first time, a real
  depth-stencil state (`.less`, writes on). See re/SHADER_DECODED.md ROUND 34.
  Two defects fixed, both measured rather than tuned:
  (a) NO DEPTH STATE EXISTED, so pass 1's `.always` default meant the last instance drawn won
      every pixel and the depth-ordered fall-through had never run — the backdrop was one
      rotated blurred cover because that is all that was drawn;
  (b) the two `0.35` saturations (pass-1 wash + pass-2 treatment) plus the per-channel clamp
      floor at 0.25 together kept 0.35*0.35 = 0.1225 of the artwork's chroma and forced any
      pixel with all channels < 0.25 to exactly neutral grey. Both 0.35s are ROUND 30
      retractions, so both are now the identity, and the range is mean-derived
      (`mean*(1+r)`), which flattens the field without greying it.
- Superseded: decoded raster + decoded sigma + per-layer sample centres with drift.
- 2026-09-15 VERIFIED-GOOD BUILD (ROUND 18), user verdict "WOW this looks WAY better."
  Four gates were each partially shut, so the artwork's own detail kept leaking to
  screen and every individual fix looked like no change. Do NOT reopen any of these
  without an A/B, and do not re-reverse the engine looking for a fifth missing stage
  before checking that these four are open:
    1. treatmentMonochrome = 1.0   (was an 0.45 blend that kept 55% of the cover chroma)
    2. treatmentIntensity  = 1.0   (was 0.55; the fragment composites mix(artwork,
                                    treated, intensity), so 46% of the visible pixels
                                    came straight from the cover)
    3. variableBlurExtraScale = 3.0 (was sqrt(2)x, because `extra` re-blurred the
                                    already-blurred texture at the same sigma)
    4. treatmentMapRange   = 0.18  (was mean*0.30 -> mix(mean, white, 0.55), i.e. most
                                    of the dynamic range, which turned every residual
                                    luminance detail into a colour swing)
  Remaining suspected double-count, left alone while the look is good: the screen-space
  fade 0.70 + 0.30*(1-smoothstep(0.45,0.95,uv.y)) ramps the same vertical axis as the
  now-live variable-blur mask. A/B it, do not just delete it.
- NEW AREAS (ROUND 22): every metallib in the IPSW is now mapped. `material_treated_fragment`
  is BYTE-IDENTICAL (sha fd072cf8cde1) in MediaCoreUI, MusicUI AND MusicApplication, so the
  treatment never varies by library - only its uniform VALUES do. MusicUI.framework's
  library was never examined before and carries it too, plus `vertex_resizepassthrough`.
  The MediaCoreUI/ShaderFallbackKit rotate-and-wash copies differ only by the old `pan`
  field. A never-examined subsystem exists: `NowPlayingArtworkBackgroundEffect` with
  nested EffectLayer / BlurLayer / LiveColorAdjustmentsLayer (`saturationMatrix`,
  `dimmingMatrix`) / SnapshotColorAdjustmentsLayer, plus CAFilter keys `inputColorMatrix`
  and `inputNormalizeEdges`. It asserts "colorRange not yet defined for MTLPixelFormat",
  i.e. colorRange is per-PIXEL-FORMAT, not per-artwork - so our artworkMean-derived
  colorRange is a flagged guess. ROOT CAUSE of every "no references found": property names
  live only in Swift reflection metadata (code never reads them), the metadata pointers are
  RELATIVE 32-bit, and this image has no LC_DYLD_CHAINED_FIXUPS. Name->code is impossible
  by construction; only structural metadata parsing (method IMPs) can get there.
- BREAKTHROUGH (ROUND 21, re/SHADER_DECODED.md): the treatment shader is decoded exactly.
  `material_treated_fragment` exists BYTE-IDENTICAL in MediaCoreUI.framework/ and
  MusicApplication.framework/default.metallib (4346 chars of IR, six constants, same
  struct `MaterialUniforms { float saturation; float scrim; float2 colorRange; }`), and
  MediaCoreUI's library is `BackdropShaders.metal`. Algorithm:
  unpremultiply -> M(saturation)*rgb -> clamp(colorRange) -> mix(out, black, scrim),
  with M(u0) = (1-u0)*LumaMatrix + u0*Identity using BT.709 weights 0.2126/0.7152/0.0722
  and complements 0.7873/0.2848/0.9278. So Apple's treatment PARTIALLY DESATURATES by a
  parameter; it does not destroy hue and rebuild it from an anchor. Our monochrome+
  anchor reconstruction is a different route, which is why anchor tuning kept missing.
  `material_vertex_scale` (uv.x*(s.x/2)+0.5, 0.5-uv.y*(s.y/2)) is the "reflect" half.
  REMAINING UNKNOWN: how saturation / scrim / colorRange are derived from the artwork -
  the code that fills MaterialUniforms. Ghidra project proj_app is analysing it.
  Also: ROUND 14's "material_treated_fragment is DISPROVEN as the backdrop" was too
  strong - it is the backdrop's TREATMENT PASS, not the whole backdrop.
- CORRECTION (ROUND 20, re/SHADER_DECODED.md): do NOT treat `colorPalette` /
  `WaveformColorPalette` as the backdrop's palette anchor. Those symbols are the
  WAVEFORM subsystem's and have no code references. ROUND 19's swatch rule was invented
  on that false lead and made a warm-brown cover bright gold; it is OFF
  (`paletteVividMix = 0.0`, `paletteChromaFloor = 0.0`) and the ROUND 18 anchor stands.
  Also decoded: FUN_1c5adf710 returns `max(0, |lum - 0.65| - 0.05)` (bands [0,0.6),
  [0.6,0.7] -> 0, (0.7,1.0]), which is probably a SCRIM/curve driver, not the treatment
  intensity - a cover in the dead band would otherwise get no treatment at all.
  The luminance chain is linear with NO algorithm fork:
  FUN_1c5adf710 -> FUN_1c5ae0100 -> FUN_1c5ae0520 (the "two branches" there are Swift
  conformance-witness caching). Real variant machinery does exist and is state-driven:
  treatment types are separate Swift types, ViewConfiguration is standard (useMask 0) vs
  masked (useMask 1), and FUN_1c5967e58 inspects the active treatment + 9 pause reasons.
- CORRECTION (ROUND 6, re/SHADER_DECODED.md): the engine target is right but our
  **shader shape was incomplete**. `rotation_fragment` in MediaCoreUI declares BOTH
  `texture2d<half> texture` AND `texture3d<half> lutTexture` plus a `bool useLUT`
  (from the metallib's own reflection metadata). We had no LUT sampler at all.
  - `BackdropLUT` extracted byte-exact from MediaCoreUI.framework/Assets.car
    (32x1024 RGB8 `deepmap2` → a 32x32x32 rgba8 cube; `FUN_1c5ada50c` asserts
    width 0x20 / height 0x400 and uploads 32 chunks of 4096B at bytesPerRow 0x80).
    Axis order measured: texture3d (x,y,z) = (red, green, blue), mean |dev| 6.32
    vs 54-83 for every other permutation. Identity on neutrals, pulls pure red to
    (177,14,15) and pure blue to (9,9,181) — hue-dependent, so NO saturation matrix
    can reproduce it.
  - Shipped: `AppleMusicReplica/BackdropLUT.swift` (zlib RGBA8, verified byte-exact)
    + `backdropGrade()` in the shader + `texture3d` bound at texture(6), gated by
    `BackdropTuning.useLUT` for A/B. Built, installed, launched.
  - Also found: `variable-blur-mask` (196x241, mask in alpha) — the progressive-blur
    mask our fixed `0.70 + 0.30*(1-smoothstep)` fade should be replaced by, and a
    `ColorReplacements` palette pass we have no counterpart for.
  - ~~Numeric constants 0.4, 0.7, 0.1, 0.5, 0.2 as settings-key default candidates~~
    CLOSED as a dead lead (ROUND 17): 0.4 / 0.1 / 0.2 have 6 / 10 / 17 loading sites
    across unrelated functions, so they are ordinary layout numbers, and ROUND 16 showed
    the settings-key strings are referenced only by metadata.
  - The treatment is a STRATEGY selected per content kind, not one numeric recipe
    (ROUND 17): NowPlaying{Standard,BackgroundStatic,ArtworkBackground,Video,
    VideoPlayer,MPCVideo}ArtworkTreatment + LockScreenArtworkBackgroundTreatment,
    chosen from PlayerStyle and whether the track is static art or video. That is the
    most promising remaining thread.
- OPEN ITEM #1 (port the Calculator) was INVALID and is withdrawn — the live engine has
  no Calculator, no Configuration and no pan. See the CORRECTED OPEN ITEMS section above.
- Verify a build is really live: `xcrun devicectl device process launch --device
  FF21BA15-09C3-540F-83CC-702FA21B0F90 --console --terminate-existing
  app.snow3181.lion5881` (prints `[BD] ...` and `[BD-LUT] loaded 32^3 cube`).
