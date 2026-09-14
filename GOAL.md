# GOAL: 1:1 Apple Music Now-Playing animated blur backdrop (adaptive to album art)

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
  Metal toolchain can vanish -> `xcodebuild -downloadComponent MetalToolchain`

## DECODED FACTS (verified in disasm — re/SHADER_DECODED.md, re/metallib-disasm.txt)
- 3 rotating layers; periods 152.75 / 180.0 / 288.0 s (exact immediates); quad 448pt wide
- Per-layer blur radii 25 / 24 / 26.25 (config table; UNIT ambiguous — see calibration)
- Engine clock +1/60 per frame; downsample uniform 4.0
- Wash (verbatim): darken by blackScrim+layerIndex*0.01 -> contrast (1+0.07*white)
  -> BT.709 saturationMatrix(color, saturation + spectrumPower.z*0.17); fragment alpha = 1.0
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
- CURRENT VALUES in BackdropTuning (all committed):
  - raster: SQUARE drawableSize/8 (~148px, whole cover, edgeMode .clamp)
  - sigma = radius * displayScale * 0.8  (sigma/raster ratio ~0.4)
  - layerZooms [1.25, 1.35, 1.45] (near-whole-raster sampling; rotational average)
  - saturation 0.65 (measured; decoded 0.35 reads pale at every interpretation)
  - black 0.25 + white 0.25 (both active — tuple labels unresolved but this matches)
  - bottom fade in fragment: c *= 0.70 + 0.30*(1 - smoothstep(0.45, 0.95, 1-uv.y))
  - additiveComposite = false (default off), useSwappedWashReading = true
- Lesson learned: do NOT dial constants blind — measure from screenshots, fit, ship.

## OPEN ITEM #1 (next session, surgical)
User verdict: "apple's is more colorful" than our sat-0.65 build. The saturation
SEMANTIC is the one ambiguous decode label. Next step: get TWO screenshots of the SAME
album — Apple's AND ours — run the measurement script on both, diff the field stats
(saturation proxy = R-B gap + chroma std; structure = local std), then adjust
saturation (likely 0.8+) and/or blur ratio (lower ratio = more local hue) until the
stats match. Also try: wash order (sat before scrim), additiveComposite=true.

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

## Status
- All milestones M1-M6b done (engine, rotation, wash, blur, crossfade, pan, pulse, pinch)
- Tree clean, everything committed; latest: screenshot-calibrated pipeline installed
- WAITING ON: same-album Apple-vs-ours screenshot pair for the colorfulness diff
