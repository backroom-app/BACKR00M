# GOAL: 1:1 Apple Music Now-Playing animated blur backdrop (adaptive to album art)

## What "done" means
The replica's now-playing backdrop is visually indistinguishable from real Music.app on
the iPhone 13: same blur, same muted color wash, same barely-visible rotation/drift
movements, same crossfade on track change — all values taken from Apple's binary where
decodable, A/B'd on-device where not.

## Pipeline (built & installed via scripts/sign-install.sh; Debug + Release)
- `AppleMusicReplica/Views/BackdropShaders.metal` + `BackdropEngine.swift`
- 3 rotating layers of the blurred album art, per-layer MPS Gaussian, wash, linear
  crossfade, vertical pan drift. Rendered by MTKView behind NowPlayingView (line ~528).
- Build: `CONFIG=Debug scripts/sign-install.sh` (tmux!) → signs with MUMYA32UL3 dist
  identity → installs to Adam's iPhone 13 (FF21BA15-09C3-540F-83CC-702FA21B0F90) →
  launches. Console prints via `--console` → /tmp/amrbuild/consoleN.log.

## DECODED FACTS (all verified in disasm — see re/SHADER_DECODED.md)
- Wash: saturation **0.35**, whiteScrim **0.0**, blackScrim **0.25** (immediates @0x8b0a9c-0x8b0aac)
- Wash math (shader, verbatim): darken blackScrim+layer*0.01 → contrast (1+0.07*white) → BT.709 sat
- Layers: periods **152.75 / 180.0 / 288.0 s**, per-layer blur radii **25 / 24 / 26.25 pt**
- Blur: **MPSImageGaussianBlur** (decoded class), downsample **4.0**, sigma = r*scale/4
- Engine clock: +1/60 per frame; crossfade = linear mix (shader); pan = uv.y drift
- Audio pulse: 1+0.35*mix(sx,sy,0.1)², sat boost 0.17*z (spectrumPower — not hooked yet)

## BLOCKER NOTE
- ~/Projects/AppleMusicUI-clones/music-app/Music.app binary copy DISAPPEARED (dir empty;
  not user-approved; likely manual cleanup during disk crunch). All analysis continues from
  the complete disasm corpus in re/ (fw-disasm 135MB, music-disasm 137MB — text, intact).
  IPSW at reverse/ (19.4GB) can re-derive the binary if ever needed (rootfs extract pipeline).

## Secondary goals (user directive)
- Full functionality app: everything working, NO placeholders, all totally accurate to Apple.
- Backlog: audit codebase for placeholders/stubs (grep TODO/placeholder/mock), inventory
  non-functional features, fix one by one. AFTER backdrop is 1:1.

## Milestones
- [x] M1: Metal engine renders (fixed: dyld debug-dylib signing, gray-texture OOB, CI black)
- [x] M2: Screen-aspect + aspect-correct rotation (no more stretch)
- [x] M3: Decoded wash + per-layer MPS blur + exact periods — STABLE on device (ok(3) textures, no crash).
- [ ] M4: Remaining driver params from binary: crossfade duration, pan amplitude/period,
      layer quad scale (448-500pt entries) → replace approximations
- [ ] M5: Visual parity pass vs real Music.app (side-by-side on device), tune remaining
      ambiguities (zooms/weights) with user
- [x] M6a: audio pulse — REAL band-energy envelope per track (AudioEnvelope.swift: AVAudioFile
  + one-pole ladder 120/500/2000Hz, RMS @10Hz, peak-normalized), sampled at the playhead by
  the renderer clock (sync'd from SwiftUI updates); drives decoded pulse + saturation lift.
- [x] M6b: pinch pass ported (5b08aae) — pinch_vertex + mask_pinch_fragment + pinch_fragment
  FULLY DECODED from AIR (re/metallib-disasm.txt): quad morph mix(s*(p-0.5), target, mix)
  with s = 2.5-0.5*mix; screen-anchored 6-lobe smooth-min SDF mask (feather 0.5, cube term
  h^3*F/6, smoothstep(0.001,0.6)); premultiplied out (rgb*(1-m), 1-m). Skipped at rest;
  UIPinch on backdrop area drives it (app-side gesture semantics = our choice, visual verbatim).

## Progress log (latest at bottom)
- AUDIO PULSE SHIPPED (commit 1cfee63 + a025411): NowPlayingView passes currentTrack.source
  file URL + isPlaying + currentTime -> AnimatedArtworkBackground -> AppleBackdropView ->
  coordinator playbackChanged() -> renderer.syncPlayback/setAudioEnvelope. AVPlayer can't be
  tapped, so the envelope is extracted from the audio file itself (cached per URL).
- ADDITIVE TOGGLE SHIPPED (commit 55188bf, build G EXIT 0, installed): decoded fragment
  hardcodes alpha=1.0 yet the engine calls setBlendingEnabled: -> blending can't be alpha
  (alpha=1 = opaque either way) -> additive is the only coherent config, and overlap-sum
  matches the user's "lighter areas" report. BackdropTuning.additiveComposite=false default;
  flip true for A/B (weights 0.6/0.5/0.4, saturate(sum), crossfade still linear).
- BUILDS F/G/H EXIT 0 (audio pulse + additive toggle + envelope invalidation, installed).
- BUILD I NOTE: install succeeded, auto-launch DENIED (device locked — iOS refuses
  launches while locked). Retry loop armed: on unlock the app auto-launches with console
  capture (tmux amrlaunch, 30s interval, /tmp/amrbuild/consoleJ.log).
- PINCH DECODE COMPLETE: the exact 6-iteration mask formula came out of the AIR dump
  (constants 0.05/0.4/0.42/0.09/0.001/0.6 + 50/49 + 2pi/6 factors all recovered as exact
  doubles). pinch pass compiled+installed via build I. Deviations documented in code.
- M3 stable on device (ok(3) textures, no crash) — consoleB.
- Crossfade CONFIRMED decoded: linear, mix += 2*dt/1.0 → 0.5s (fw 0x8c11a8-0x8c11d8, tuple field4 = 1.0).
- downsample=4.0 re-confirmed @0x8c1230 (str to uniforms 0x14c).
- NO sin in engine: pan is config/UI-fed, not oscillator. Sin drift = approximation (subtle).
- User: "colors aren't accurate" → two structural fixes shipped:
  1. Wash mapping flipped: black 0.0 / white 0.25 (pinch-white evidence; A/B toggle useSwappedWashReading)
  2. Zooms 2.6-3.0 → 1.9-2.2 (decoded 448pt quads on 390x844 = partial overlap = the darker/lighter patches)
- Color space CONFIRMED gamma: all engine textures BGRA8Unorm (80) @0x8b3308+ — no linear pipeline needed.
- Commits: a6d9bbb (wash toggle), 085f6ec (zooms). Build C in flight (dbg-installC.log).

- USER VERDICT #1 (live test): "too colorful, not one solid color like macOS".
  ROOT CAUSE FOUND + FIXED: blur sigma was baked at texture scale but the shader
  samples through a ~2x zoom window -> on-screen blur was ~12pt instead of the
  decoded 25pt. Fix: sigma *= per-layer zoom (commit "zoom-aware blur sigma").
  Installed + launched (phone unlocked, console captured). SATURATION/SCRIMS WERE
  NOT the issue (0.35/0.25 are Apple's exact constants). Await verdict on blur fix.

- ZOOM ROOT CAUSE (second live verdict round): the original layerZooms 1.9-2.2 sampled
  only the central ~half of the screen-aspect raster -> local hue patches = "too
  colorful". Apple's 448pt quad shows ~the whole texture -> rotational average = one
  solid adaptive color. New zooms 1.25/1.35/1.45 + sigma reverted to radius*scale/4
  (the earlier zoom-mult "fix" was the wrong direction — caught before user tested it).
  Installed + launched ("Launched application"). Awaiting verdict; next lever if too
  flat: widen zoom spread.

- ZOOM VERDICT PRE-STAGE (BackdroptTuning.layerZooms, one line + 2min rebuild):
  too flat / no depth -> [1.45, 1.6, 1.75]; still too colorful -> [1.15, 1.2, 1.25]
  AND try useSwappedWashReading=true; brightness wrong -> flip scrim reading.

- SCREENSHOT-CALIBRATED PIPELINE (user provided the Bankroll Apple screenshot; measured):
  * Apple field = blurred whole-cover (SQUARE raster, homogenized: local std 0.1-2)
    + FIXED bottom fade 0.70+0.30*(1-smoothstep(0.45,0.95,sd)) (fit from the
    per-row apple/sim ratio curve — the "darker coffee" at the bottom)
    + effective sat ~0.65 (decoded 0.35 under-saturates at every reading), black 0.25.
  * Sim vs measured: profile matched via ratio-curve fit; implemented in build
    "install-meas2" (square /8 raster ~148px, sigma ratio 0.4, fade in fragment).
  * User to verify against Apple on the same album.

- OPEN (latest verdict): "apple's is more colorful" than our sat-0.65 build. The decode's
  one ambiguous label is the saturation SEMANTIC (formula decoded: BT.709 matrix; constant
  0.35 in the label-ambiguous config tuple). NEXT STEP (surgical, measured): user provides
  TWO screenshots of the SAME album — Apple's and ours — measure both fields, adjust
  saturation (likely 0.8+) and/or blur ratio (less homogenization = more local hue) until
  the two fields' RGB stats match. Also untested: additiveComposite toggle.

## WHERE WE ARE (full state, 2026-09-14)
- ENGINE: complete Metal port of ShaderFallbackKit's backdrop, decoded from the Music 26.1
  metallib (AIR dump: re/metallib-disasm.txt; notes: re/SHADER_DECODED.md):
  3 rotating layers (152.75/180/288s), per-layer blur (25/24/26.25, unit ambiguous),
  wash = blackScrim+layer*0.01 -> contrast(1+0.07*white) -> BT.709 sat + spectrum boost,
  linear track-change crossfade, vertical pan drift, pinch pass FULLY decoded + ported
  (6-lobe smooth-min mask, 2.5x->target morph, premultiplied reveal, UIPinch driver).
- AUDIO PULSE: real per-track band-energy envelope (AudioEnvelope.swift: AVAudioFile +
  one-pole ladder 120/500/2000Hz, RMS @10Hz, peak-normalized, cached) sampled at the
  playhead; drives decoded pulse 1+0.35*mix(sx,sy,0.1)^2 and 0.17*z saturation lift.
- CALIBRATION (Bankroll screenshot, measured): square /8 raster (~148px, whole cover),
  blur sigma ratio 0.4, sat 0.65, black 0.25 + white 0.25, bottom fade
  0.70+0.30*(1-smoothstep(0.45,0.95,sd)) — all fitted to the apple/sim ratio curve.
- FIXED: stale art/backdrop on skip (ArtworkView .id(url) remount + backdrop
  out-of-order decode guard), MPS zero-pad black (edgeMode .clamp), Metal toolchain
  reinstalled via xcodebuild -downloadComponent MetalToolchain.
- BUILD/INSTALL: CONFIG=Debug scripts/sign-install.sh, device FF21BA15-09C3-540F-83CC-
  702FA21B0F90, bundle app.snow3181.lion5881. All committed; tree clean.
- BLOCKED/UNPROBED: exact blend-mode constants (needs the Music binary), pinch gesture
  app-side semantics, saturation label ground truth (user measurement loop open).

## MORNING A/B RUNBOOK (each = edit + commit + build + relaunch, ~2min)
Base command after every flip: `CONFIG=Debug scripts/sign-install.sh` then relaunch:
`xcrun devicectl device process launch --device FF21BA15-09C3-540F-83CC-702FA21B0F90 --terminate-existing app.snow3181.lion5881`
1. SWAPPED WASH READING: BackdropEngine.swift `useSwappedWashReading = true`
   (contrast<->saturation order). Verdict: does the field pop like Music?
2. ADDITIVE COMPOSITE: `additiveComposite = true` (0.6/0.5/0.4 weights, saturate sum).
   Verdict: lighter overlap patches like Music? If YES, probe full additive (1/1/1).
3. AUDIO PULSE: play a loud local track with popup open — does the field breathe
   with the beat (subtle, ~1.3x max)? Pause -> pulse freezes. Seek -> stays in sync.
4. ALL THREE AT ONCE for the composite verdict, then bisect.

## Next step (morning A/B with user — phone has Debug build D installed)
1. User compares backdrop vs real Music.app. Toggle useSwappedWashReading in
   BackdropTuning flips wash reading A<->B in one line if colors still off.
2. If motion looks wrong: suspect model parent-chain composition (decoded: parent !=
   -1 composes parent rotation; assumed -1 = independent) or spin direction (CW/CCW
   unknowable statically; swap sign of ang in backdropLayer to test).
3. Blend mode = last decode gap (selref setBlendingEnabled: exists; call site not
   traceable without the binary — Music.app copy vanished, see BLOCKER NOTE).
4. M6 spectrum: AVPlayer has no tap; needs MTAudioProcessingTap + FFT + unknown band
   mapping. Only pursue if user wants beat-breathing (pulse 1+0.35*sPow^2, decoded).

## Known-approximate (documented, not decoded)
- layerZooms [1.9, 2.05, 2.2] from 448pt-quad reasoning (model matrices not decoded)
- layerWeights [0.5, 0.3, 0.2] (0.2 literal seen; others inferred)
- pan: sin drift amp 0.02 / 60s (engine has no sin; pan is config/UI-fed)
- sigma = radius_pt * scale / 4 (vs raw radius as sigma — 33% difference; pt semantics fit 'blurRadius' name)
