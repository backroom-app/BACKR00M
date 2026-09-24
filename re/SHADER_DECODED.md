# Apple Music Animated Backdrop — RE Notes (decoded from the REAL app)

Source artifacts (all local, verified real iOS 26.1 23B85 iPhone14,5):
- `~/Projects/AppleMusicUI-clones/music-app/Music.app` — full Music.app copy, main binary 20,591,920 B arm64e, LC_BUILD_VERSION platform=2 (iOS) minos 26.1
  (same binary as in the 9.3GB IPSW at ~/Projects/AppleMusicReplica/reverse/ — do NOT delete IPSW without asking user)
- Disassembly: `re/metallib-disasm.txt` (LLVM IR of default.metallib), `re/metallib-strings.txt`
- metallib: `Music.app/MusicFoundation_ShaderFallbackKit.bundle/default.metallib` (64KB)
- Disassembler: `~/Library/Developer/DVTDownloads/MetalToolchain/mounts/058e.../Metal.xctoolchain/usr/metal/32023/bin/metal-objdump -d <metallib>`

## Classes (Swift, in main Music binary)
- `Music.BackdropView` (source path string "Music/BackdropView.swift")
- `ShaderFallbackKit.Backdrop.{RotatingArtworkRenderer, TexturePan, PinchRenderer, TextureBlender, CompositeRenderer}`
- Also present in binary: `MusicCoreUI.ProgressiveBlurView`, `blur_radius`, `blurredTexture`, private
  UIVisualEffect API `_effectWithVariableBlurRadius:imageMask:scale:` ← Apple's variable blur

## Uniforms struct (368 bytes — exact offsets from metallib reflection)
```
   0  float  time
   8  float2 pan
  16  float4x4 viewMatrix
  80  Model models[3]          // THREE layers. Model = { float4x4 matrix; short parent(-1=none); float timeScale } = 80B
 320  float textureTransitionMix
 324  float warpMix
 328  float pinchMix
 332  float downsample
 336  short width
 338  short height
 340  float saturation
 344  float whiteScrimAlpha
 348  float blackScrimAlpha
 352  float4 spectrumPower     // audio reactivity
```
ColorReplacements = { float3 base, secondary, tertiary; float mix } (64B) — declared in rotation_fragment but arg_UNUSED in this build.

## Shaders (all decoded)
- rotation_vertex: angle = time*2π/model.timeScale → timeScale = seconds per revolution.
  Optional parent chain: if parent != -1, compose rotation by time*2π/models[parent].timeScale too.
  Audio scale: 1 + 0.35 * mix(spectrumPower.x, spectrumPower.y, 0.1)^2   (0.1 mix, 0.35 gain, squared)
  position.z = instanceId/3 (depth ordering). Texture coords pass through.
- rotation_fragment:
  color = tex.rgb (fallback 0x34CD = 0.30005 gray if no texture)
  color = mix(color, 0, blackScrimAlpha + layerIndex*0.0075)  // 0x3F7EB851
  color = (color - 0.5) * (1 + 0.076*whiteScrimAlpha) + 0.5    // 0x3FB374BC, pivot 0.5
  color = BT.709 saturationMatrix(color, saturation + spectrumPower.z*0.166)  // 0x3FC53F7C, luma 0.2126/0.7152/0.0722
  out alpha = 1
- pan_fragment: uv.y += pan.y  (vertical-only drift)
- blended_fragment (track change): mix(textureD, textureS, textureTransitionMix) — LINEAR crossfade, curve/duration Swift-side
- textured_fragment: passthrough sample
- pinch_fragment: unpremultiply tex (rgb/a), mix toward white by whiteScrimAlpha
- mask_pinch_fragment: same + procedural wavy-lobe mask (6-iteration cos superposition; consts 0.05,0.4,0.42,0.09,0.001,0.6 feather) → pinch deformation region

## Swift-side driver findings (framework binary, symbol-anchored)
Framework: Music.app/Frameworks/MusicApplication.framework/MusicApplication (32MB, HAS symbols, own copy of ShaderFallbackKit)
Disasm artifacts: re/fw-disasm.txt (objdump -d), re/fw-fixups.txt (dyld_info -fixups), re/fw-objc.txt (otool -oV), re/music-disasm.txt (Music binary, stripped)

- Engine composition (Swift symbolic string): tuple (blend: TextureBlender, rotation: RotatingArtworkRenderer, pinch: PinchRenderer), orchestrated by CompositeRenderer (MTKView delegate: init 0x8bcc74, drawableSizeWillChange 0x8bcefc, drawInMTKView 0x8bd1a8 in framework __TEXT)
- Engine advances time by dt = 1/60 per frame (float 0x3c888889 passed into uniform-update fn 0x8c10f0)
- Uniforms.downsample = 4.0 (written twice: Music bin 0x100c14c24, fw 0x8c1230) → texture pre-downsampled 4x, blur pre-baked
- Uniforms propagation fn copies saturation/scrims from a Uniforms stored in a config object (Music bin 0x100c14ae4)
- RotatingArtworkRenderer ivars (framework): colorPixelFormat@16, blurRadius@24(float), outputSize@32, displayScale@48, context@56, vertices, indices, buffers, pipelineState, renderPassDescriptor, texture, rotationDrawTexture, blurredTexture, pan, blur
- Audio: ShaderFallbackKit.SpectrumAnalysis wraps MPCAudioSpectrumObserver (MediaPlaybackCore) → spectrumPower
- MusicCoreUI.ProgressiveBlurView + UIVisualEffect _effectWithVariableBlurRadius:imageMask:scale: = Apple's variable blur tooling

### Static config table (global registry @ fw 0xe1e000+0x1c0..0x1f0, built at init, readers at 0x8ac308–0x8aef68)
Each entry = object built from constant doubles (args d0..d4 of builder call 0xabc5c0):
```
[0x1c0]: (1.0, 448.0, 21.0)
[0x1c8]: (1.0, 464.0, 40.0)
[0x1d0]: (1.0, 180.0, 24.0)
[0x1d8]: (0.35, 0.0, 0.25, 1.0)
[0x1e0]: (1.0, 152.0, 25.0)
[0x1e8]: (1.0, 0.35, 1.0)
[0x1f0]: (1.0, 288.0, 26.0)
```
+ standalone getter returning 52.0 (fw 0x8b0978)
+ literal 0.2 double loaded at fw 0xae2f4 (0xaf8310 in file) into model-builder call

INTERPRETATION (high confidence, field names not 100% pinned): the three (1.0, BIG, N) entries with
BIG = 152/180/288 = the THREE layers' timeScale (seconds per revolution — matches shader: angle=time*2π/timeScale)
and N = 21/24/25/26(40) = per-layer blur radius (points) — deeper layers slightly blurrier.
(1.0,448,21)/(1.0,464,40) = alt configs (wide/compact layout, cf PinchRenderer.isWide/wideMesh/compactMesh).
0.35/0.25/0.2/1.0 entries = wash candidates (saturation/blackScrim/whiteScrim).
Reader flow: config object → 4 typed field accessors → model builder(args..., w2=6 (pinch mask iterations), closure, 0).

## Remaining unknowns → resolve by on-device A/B vs real Music app
- Exact field-label mapping in config table (which N is blur vs index)
- textureTransitionMix duration/curve (crossfade) — linear mix per shader; duration Swift-side (~0.3-0.6s est)
- pan.y speed; spectrumPower bin mapping (float4)
- CompositeRenderer pass order/blend modes
Plan: implement with these seeded constants, expose all as debug sliders (pattern already used in app for backdrop tuning), A/B against real app on the iPhone 13.

## ROUND 2 DECODE (config table construction found @ fw 0x8b0a4c–0x8b0c4c)
The table values are runtime-built from immediates (NOT in __data; built lazily).
Builder calls with FP args decoded verbatim:
- (1.0, 180.0, 24.0)          -> stored 0x1d0
- wash: (0.35, 0.0, 0.25, 1.0) -> 0x1d8   [s0=w8=0x3EB33333=0.35f, d1=0, s2=0.25, s3=1.0]
- (1.0, 152.75, 25.0)          -> 0x1e0   [152.75! exact imm 0x4063C00000000000]
- wash: (1.0, 0.0, 0.35, 1.0)  -> 0x1e8   [alt style / pinch]
- (1.0, 288.0, 26.25)          -> 0x1f0   [26.25 = 0x403A800000000000]
- (1.0, 288.75, 40.0), (2.0, 500.0, 40.0)  [layout variants]
=> INTERPRETATION: 3 rotating layers = (period 152.75s, blur 25pt) / (180s, 24pt) / (288s, 26.25pt)
   PER-LAYER blur radius; wash = saturation 0.35, whiteScrim 0.0, blackScrim 0.25 (matches muted look)
- Blur mechanism CONFIRMED via strings: MPSImageGaussianBlur (So20MPSImageGaussianBlurCSg),
  imageByApplyingGaussianBlurWithSigma:, filters.gaussianBlur.inputRadius
- sigma = radius_pt * displayScale / downsample(4). [radius vs sigma convention = the one open question; MPS-class sigma used]
- Implemented in BackdropEngine.swift/BackdropShaders.metal: 3 textures per side (6 bindings), MPS per layer.

## ROUND 3 DECODE — the animation core (Calculator + LFOs + Configuration)
All symbols in `reverse/Music.app/Frameworks/MusicApplication.framework/MusicApplication`
(arm64e, HAS symbols). This is what makes the real field *alive* — it was never layers
alone.

- `ShaderFallbackKit.ShaderFallback` owns exactly one `calculator`
  (`_$s17ShaderFallbackKit0aB0C10calculator33_..._LLAC10CalculatorAELLCvpfi` @0x8ba598);
  `Calculator` is a private nested class (`__IVARS__...10Calculator` @0xd8ef88).
- Calculator ivars — the whole animation model:
  - value + goal pairs: `blurRadius`/`goalBlurRadius`, `saturationAmount`/
    `goalSaturationAmount`, `blackScrim`/`goalBlackScrim`, `whiteScrim`/`goalWhiteScrim`,
    `warpMix`/`goalWarpMix`, `bassAmount`/`goalBassAmount`
  - rates: `speed`/`goalSpeed`, `speedForPan`/`goalSpeedForPan`,
    `speedForXPan`/`goalSpeedForXPan`
  - pan accumulators: `XPanAmount`, `YPanAmount`, `deltaTimeForPan`,
    `deltaTimeForXPan`, `totalTimeElapsedForPan`, `totalTimeElapsedForXPan`
  - LFOs: `lfoBlur`, `lfoWarp`, `lfoBass`, `lfoMid`, `lfoHi`
  - clock/transition: `currentTime`, `startTime`, `lastUpdateTime`, `elapsedTime`,
    `totalTimeElapsed`, `deltaTime`, `transitionDuration`, `transtionStartTime` (sic),
    `uniforms` (the Calculator owns + writes the Uniforms)
  => Blur radius, saturation, BOTH scrims, `warpMix` and BOTH pan axes are continuously
     modulated (LFO + bass/mid/hi bands) toward goals at per-value speeds. Our engine
     shipped them fixed, with a 0.02 y-only pan. That is the missing animation.
- `ShaderFallbackKit.ShaderFallback.Configuration` = the real parameter set.
  Memberwise init @fw 0x8c6988, demangled:
  `init(fallbackImage:transitionSpeed:intensity:blur:pinchMix:speed:ySpeed:xSpeed:bassAmount:saturation:whiteScrim:blackScrim:)`
  (enum + 11 Doubles) => `speed`/`ySpeed`/`xSpeed` drive pan (`pan = speed * dt`,
  accumulated in the totalTimeElapsed fields); `intensity`/`bassAmount` scale audio
  reactivity; `blur`/`saturation`/`whiteScrim`/`blackScrim` are the wash seeds.
- Values live in the **Music main binary** (stripped): `transitionSpeed` occurs in
  `reverse/Music.app/Music` and in `MusicWidgets.appex`, `MusicMessagesApp.appex`,
  `MusicScriptUpdateService.xpc`. NEXT: find the Configuration construction there
  (`nm -u reverse/Music.app/Music | grep ShaderFallbackKit` -> stub -> `dyld_info -fixups`),
  then read the d-register immediates -> real pan speeds, blur, scrims, LFO rates.
- `identity_vertex` (disasm @metallib line 383) + `textured_fragment` (line 928) are the
  two shaders we never used: `identity_vertex` takes NO Uniforms (position/uv in, uv out)
  and pairs with `textured_fragment` (plain sample). They are the flat blit pair used to
  move a texture between passes — not a third backdrop path.

## ROUND 4 — COMPLETE FIELD AUDIT (authoritative, from the AIR field map)
`%struct.Uniforms = { float, <2 x float>, matrix, [3 x Model], float, float, float, float,
                      i16, i16, float, float, float, <4 x float> }`  (368 B)
`%struct.Model = <{ matrix, i16 parent, [2 x i8], float timeScale, [8 x i8] }>`   (80 B)

Field index -> who reads it (extracted by walking every `getelementptr ... i32 N`):
```
 idx off  field                read by                     used in our build?
  0    0  time                 rotation_vertex, mask_pinch YES
  1    8  pan (float2)         pan_fragment  (.y ONLY)     YES (y only, correct)
  2   16  viewMatrix (float4x4) rotation_vertex            NO  — approximated
  3   80  models[3]            rotation_vertex             PART — see below
  4  320  textureTransitionMix blended_fragment            YES
  5  324  warpMix              pinch_vertex                NO  — absent from our struct
  6  328  pinchMix             pinch_vertex                YES
  7  332  downsample           *** NO SHADER READS IT ***  n/a — Swift-side only (correct)
  8  336  width (i16)          mask_pinch_fragment         NO  — we use a float aspect
  9  338  height (i16)         mask_pinch_fragment         NO  — we use a float aspect
 10  340  saturation           rotation_fragment           YES
 11  344  whiteScrimAlpha      pinch_fragment, mask_pinch  YES (pinch only — was misused)
 12  348  blackScrimAlpha      rotation_fragment           YES
 13  352  spectrumPower        rotation_vertex, rot_frag    YES — .x bass, .y mid, .z high
```

Verified composition rules (AIR `rotation_vertex`):
```
pos = diag(audioScale, audioScale, 1, 1) * rotZ(parentAngle) * viewMatrix
      * models[instanceId].matrix * vertexPosition
audioScale = 1 + 0.35 * mix(spectrum.x, spectrum.y, 0.1)^2
parentAngle = time*2pi / models[parent].timeScale     (only when parent != -1)
uv_out = uv_in (pass-through);  layerIndex = instanceId -> rotation_fragment
pos.z = float(instanceId / 3)     (integer udiv, then convert)
```
- The layer's OWN rotation is applied OUTERMOST, to the NDC result:
  `pos = rotZ(theta_layer) * (S * rotZ(theta_parent) * view * model) * vertex`.
  Because it rotates the already-projected position, the pivot is the SCREEN centre,
  not the layer's own centre — so an off-centre layer's artwork centre orbits the
  screen centre at that layer's angular rate. That orbit is the drift you see; a
  centre-pinned layer would only spin in place. Our per-layer UV `layerCenters`
  reproduce this (an off-centre centre = an orbiting artwork centre); `layerCenters[0]`
  sits exactly on 0.5, which makes layer 0 spin without orbiting.
- `pos.z = float(instanceId/3)` means the three quads are depth-ordered, so Apple
  composites them as STACKED OPAQUE QUADS, not as a weighted average. Our
  `layerWeights [0.5,0.3,0.2]` is an invention (the `0.2` literal @0xae2f4 aside) —
  it is the one composite-model difference left.
- The parent rotation is applied as a Z-rotation of `viewMatrix`'s first two rows
  (`row0' = c*row0 - s*row1`, `row1' = s*row0 + c*row1`) — i.e. layers compose their
  angular velocity through their parent. Default `parent = -1` = none (our assumption).
- `pan` is NOT read by rotation_vertex — it is applied in the separate `pan_fragment`
  pass that pre-drifts the texture. Our in-layer `suv.y += pan.y` is sampling-equivalent.
- `downsample` is Swift-side only; every shader that could read it ignores it.

Verified `blended_fragment`: sample(source) / sample(destination) at the SAME uv, then
`mix(destination, source, textureTransitionMix)`, in half. Linear, so crossfading the
composited layers (our approach) is mathematically identical to Apple's texture-space
blend. NO CHANGE NEEDED.

`ColorReplacements { float3 base, secondary, tertiary; float mix }` (64 B) is passed to
rotation_fragment TWICE but is `readnone` — provably unused in this build. No colour
mechanism is missing.

`pinch_vertex` (verified): `pos.xy = mix( (2.5 - 0.5*pinchMix) * (p.xy - 0.5),
mix(fromPosition.xy, toPosition.xy, warpMix), pinchMix )` — so `warpMix` morphs the
quad between its two vertex maps (`VertexMap+UniqueMeshes`) and `pinchMix` crossfades
that morph in. `mask_pinch_fragment` uses width/height + time + whiteScrimAlpha.

### What is still NOT byte-exact, and why
Every SHADER-side field is now decoded and implemented. The remaining unknowns are all
Apple-side *Swift values* that no shader contains:
1. `models[3].matrix` contents and `models[3].parent` (the layer geometry/ownership).
2. `viewMatrix` contents.
3. `ShaderFallback.Configuration` numbers (transitionSpeed/intensity/blur/pinchMix/
   speed/ySpeed/xSpeed/bassAmount/saturation/whiteScrim/blackScrim) and the Calculator's
   LFO rates.
Those are constructed OUTSIDE the binaries we have: `ShaderFallbackKit` is not referenced
by `Music`, `MusicApplication.framework`, or any of the appexes (MusicWidgets,
MusicMessagesApp, MusicScriptUpdateService all show 0 undefined ShaderFallbackKit
symbols). => the constructor is a system framework (MusicUI / MediaCoreUI are both linked
by Music) living in the **dyld shared cache** of the IPSW at
`reverse/iPhone14,5_26.1_23B85_Restore.ipsw` (9.3 GB). Extracting it needs a shared-cache
dump (ipsw/dyld_shared_cache_util) — that is the only remaining route to those numbers.

## ROUND 5 — THE LIVE ENGINE IS MediaCoreUI (from the dyld shared cache)
Extracted from `reverse/rootfs_work/dsc` (`ipsw extract --dyld --dyld-arch arm64e`) with
`ipsw dyld extract <dsc> MediaCoreUI`; 4.6 MB arm64e dylib kept at
`reverse/rootfs_frameworks/MediaCoreUI.dylib`.

Why this matters: everything in ROUND 3/4 (ShaderFallbackKit's `Configuration`, the
`Calculator`, `TexturePan`, `pan_fragment`) is the OLD copy embedded in
MusicApplication.framework. iOS 26 Now Playing runs **MediaCoreUI.Backdrop**:
```
MediaCoreUI.Backdrop.CompositeRenderer   (the only @objc class)
MediaCoreUI.Backdrop.RotatingArtworkRenderer
MediaCoreUI.Backdrop.TextureBlender
MediaCoreUI.Backdrop.PinchRenderer
MediaCoreUI.Backdrop.Recorder
MediaCoreUI.BackdropHostView / BackdropLayerHostView
MediaCoreUI.NowPlayingViewController.BackdropView (+ nested VideoOverlayView)
MediaCoreUI.NowPlayingViewModel.Backdrop
MediaCoreUI.BackdropMaskModifier.BackdropGroup
```
`MediaCoreUI.framework/default.metallib` (78 KB) carries ALL TEN shaders — the same
rotation/pinch/blend/textured set we transcribed PLUS `material_sampled_fragment` and
`material_treated_fragment`. Its wash literals are BYTE-IDENTICAL to ShaderFallbackKit's
(`0x3F7EB851`, `0x3FB374BC`, `0x3FC53F7C`, the BT.709 matrix), so the shader maths we
shipped is correct for the live path too.

### Differences that invalidate earlier work
1. **NO PAN.** `TexturePan` has ZERO symbol hits in MediaCoreUI, there is no
   `pan_fragment` in its metallib, and its `Uniforms` has no `pan` field:
   `{ float time, matrix viewMatrix, [3 x Model] models, float textureTransitionMix,
      float warpMix, float pinchMix, float downsample, i16 width, i16 height,
      float saturation, float whiteScrimAlpha, float blackScrimAlpha, float4 spectrumPower }`
   (same 368 B, pan's 8 bytes absorbed as padding). A pan value cannot reach the live
   shaders at all. BackdropEngine now pins `u.pan = (0,0)`.
2. **NO Calculator, NO Configuration(transitionSpeed:…).** MediaCoreUI contains no
   `Calculator` and none of `transitionSpeed` / `ySpeed` / `xSpeed` / `bassAmount` /
   `whiteScrim` / `blackScrim` as strings. Those belong to the old copy only.
3. **The live parameters are SETTINGS-KEYED, not immediates** — which is why repeated
   disassembly found no constant to read:
   `BackdropIntensityKey`, `BackdropIsPausedKey`, `__Key_backdropCrossfadeDuration`,
   `AlbumAnimationDuration`. Also present: the source comment
   `"Reflect, saturate + scrim treatment"` (the material treatment) and
   `ArtworkTreatmentKey`, `ActiveArtworkPlacementKey`.
   => next move is to find the DEFAULTS for those keys (settings plist /
   UserDefaults registration / JS settings), not to chase immediates.

Artifacts: `reverse/rootfs_frameworks/{MusicUI,MediaCoreUI}.framework` (resources incl.
their `default.metallib`s), `MediaCoreUI.dylib`, and the raw cache+images under
`reverse/rootfs_work/` (regenerable; ~14 GB — safe to delete).

---

## ROUND 6 — THE SHADER SHAPE WAS WRONG: `rotation_fragment` SAMPLES A 3D LUT

**Corrects ROUND 4/5.** The `rotation_fragment` we transcribed is *not* the whole
shader: it takes a **second sampler and a bool gate** we had never modelled.
Authoritative source: the metallib's own reflection metadata (plain strings inside
`MediaCoreUI.framework/default.metallib` — no Ghidra needed), cross-checked with a
Ghidra decompile of the Swift loader.

```
air.struct_type_info
  float time  float4x4 viewMatrix  short parent  timeScale  Model models
  textureTransitionMix  warpMix  pinchMix  downsample  width  height
  saturation  whiteScrimAlpha  blackScrimAlpha  spectrumPower
Uniforms uniforms
texture2d<half, sample> texture
        texture3d<half, sample> lutTexture      <-- MISSED
        bool useLUT                             <-- MISSED
air.sample_texture_3d.v4f16 -> air.convert.f.v3f32.f.v3f16 -> air.mix.v3f16 -> air.sample_texture_2d.v4f16
```

Also present: `__ZL6useLUT` (file-static), `_GLOBAL__sub_I_BackdropShaders.metal`,
`MTL_FC_INIT_0`, `air.fc_initializer`. `pinch_fragment` carries the same
`texture3d` + `useLUT` pair. Our `BackdropShaders.metal` had **no LUT sampler at all**.

### The asset — `BackdropLUT`, extracted byte-exact

`MediaCoreUI.framework/Assets.car` → image `BackdropLUT` (RenditionName
`ArtworkLUT.png`), **32x1024**, RGB8, `deepmap2`. There is also
`variable-blur-mask` (= `blur-input-mask.png`, 196x241, mono, mask in **alpha**).

Decoded from the binary (Ghidra headless, decompiled Swift):

* `FUN_1c5ada50c` — the loader. `CGImageGetWidth == 0x20` (32) and
  `CGImageGetHeight == 0x400` (1024) hard-asserted; the failure string is
  `"Incorrect dimension for LUT image. Provided: %ldx%ld. Expected: %ldx(%ldx%ld)"`,
  i.e. **Expected 32x(32x32)**. Then it copies the pixels into 32 chunks of
  0x1000 (4096) bytes.
* `FUN_1c5addb3c` — builds the texture: requires exactly 0x20 chunks, each exactly
  0x1000 bytes, uploading at **`bytesPerRow = 0x80` (128 = 32 px * 4)**. So a
  `32 x 32 x 32` **rgba8** cube → 131072 bytes = 32 * 4096. Strings: `"LUT image
  data not available"`, `"Couldn't build LUT texture"`, `"Invalid LUT data"`.
* `FUN_1c596ce64` — the pair of doubles **0.5 (`0x3fe0000000000000`) and
  0.7 (`0x3fe6666666666666`)**.
* `FUN_1c5ae0520` — **`ArtworkTreatment`**: logs `"Deriving ArtworkTreatment from
  image %{public}s"` / `"derived treatment"`, and runs an
  **`"Artwork Luminance Analysis"`** pass carrying a **1.25** constant. It is the
  stage that derives a treatment *intensity* from the artwork.
* `FUN_1c5ac6424` — the draw loop: two pipelines, `resize` and `treatment`
  (`"Pipeline states weren't ready - resize: %s, treatment: %s"`,
  `"Couldn't make treatment render encoder"`).

No CoreImage and no vImage are imported by MediaCoreUI, so the treatment is a
**GPU pass**, not CPU/CIFilter: the LUT is a Metal texture (`lutTexture`).

### Flattening / axis order (measured, not guessed)

Image column = **red**, image row = **blue*32 + green**, so the `texture3d` axes are
`(x, y, z) = (red, green, blue)` and the sample coordinate is the input colour
itself. Least-squares best fit against identity over all six axis permutations:

| layout | mean abs dev (0-255) |
|---|---|
| `x=r  y=b*32+g` | **6.32** |
| `x=b  y=r*32+g` | 54.89 |
| `x=g  y=b*32+r` | 58.14 |
| `x=r  y=g*32+b` | 58.23 |
| others | 82+ |

### What the grade actually does

Identity on **neutrals** (gray ramp in == out, every step) and on the secondaries
(yellow/magenta/cyan) and green; it pulls the **pure primaries in**:

| input | LUT output |
|---|---|
| black / white | unchanged |
| (255,0,0) red | (177,14,15) |
| (0,255,0) green | (0,254,0) |
| (0,0,255) blue | (9,9,181) |
| (255,255,0) yellow | (254,255,0) |
| (255,0,255) magenta | (255,1,255) |
| (0,255,255) cyan | (0,253,254) |

The measured chroma scale is **hue-dependent** (0.64 at red, 1.00 at green,
0.68 at blue) — so this is **not** a uniform saturation, and no single
luminance/saturation matrix reproduces it. Only the real cube does.

### Shipped

* `AppleMusicReplica/BackdropLUT.swift` — the cube, zlib-compressed RGBA8
  (131072 raw bytes → 78629 → base64). Verified byte-exact by round-tripping the
  blob out of the Swift source and comparing against the PNG pixels; the
  `78**` zlib header matches `NSData.decompressed(using: .zlib)`.
* `BackdropShaders.metal` — `backdropGrade()` samples the `texture3d` cube
  (rgba8Unorm, **not** `_srgb`; the identity-on-neutrals property holds in the
  numeric sRGB-encoded domain) and is applied per layer to the sampled artwork
  colour before the wash, gated by `useLUT`.
* `BackdropEngine.swift` — `BackdropUniforms.useLUT`, a `texture3d` built exactly
  as Apple builds it (32³, bytesPerRow 128, bytesPerImage 4096), bound at
  `texture(6)`, plus `BackdropTuning.useLUT` for A/B.

### Still open from this round

1. **Where in `rotation_fragment` the mix lands.** The AIR lists
   `sample_texture_3d` first and `sample_texture_2d` last, consistent with applying
   the cube to the sampled artwork, but the exact position relative to
   `blackScrim` darken / contrast / saturation is not pinned. We apply it to the
   artwork colour *before* the wash.
2. **`ColorReplacements`** — a fifth fragment takes
   `{ float3 base, secondary, tertiary; ColorReplacements mix; sourceColors;
   destinationColors }` plus a `source` texture. That is a palette colour-replacement
   pass with **no counterpart in our engine**. ROUND 4's "ColorReplacements is
   readnone" applied to the MusicApplication copy, not this one.
3. **`variable-blur-mask`** — the 196x241 progressive-blur mask. Shape: alpha 0 at
   the top rising smoothly to 255 by y≈165/241, iso-lines are shallow arcs
   (128-crossing at y=81 at the edges vs y=104 at the centre), horizontally
   symmetric. This is the `_effectWithVariableBlurRadius:imageMask:scale:` mask for
   the variable/progressive blur — our shader still bakes a fixed
   `0.70 + 0.30*(1-smoothstep)` fade instead.
4. **The settings-key DEFAULTS** (`BackdropIntensityKey`, `BackdropIsPausedKey`,
   `__Key_backdropCrossfadeDuration`, `AlbumAnimationDuration`) are still unread;
   Ghidra can now be pointed at their readers.

---

## ROUND 7 — THE LIMIT OF STATIC RE: GEOMETRY IS RUNTIME-COMPUTED

**Retracts a claim that earlier rounds (and ROUND 6's own notes) relied on.**

### RETRACTED: "quad widths 448/464/500pt"

Scanned for float32 `448.0` / `464.0` / `500.0` at **4-byte alignment** across
`MediaCoreUI.dylib`, `MusicApplication` and `Music`:

| value | aligned hits |
|---|---|
| 448.0 | **0** |
| 464.0 | **0** |
| 500.0 | **0** |

MediaCoreUI has none of them at all. The original "hit" was an **unaligned** read
(`00 00 e0 43` spanning an `int 1` and a pointer inside dyld chained-fixup data at
`0x36a816`). So there is **no static quad-width table**, and the
`1.149/1.190/1.282` zooms derived from it have no binary basis. Any earlier note
citing 448/464/500pt as decoded is wrong.

### `models[i].matrix` / `viewMatrix` are not tabulated

Exhaustive scan for affine `float4x4` constants
(`[sx,0,0,tx, 0,sy,0,ty, 0,0,sz,tz, 0,0,0,1]`, plausible scales and translations):

* **exactly one hit** in the whole dylib, and it is the **identity matrix**
  (`0x2b8760`).

So `Model.matrix` defaults to identity and is computed per frame — there is no
constant matrix to read.

### There is no static vertex table either

Searched for quad corner signatures as `float2` runs — NDC strip/fan
`(-1,-1)(1,-1)(-1,1)(1,1)`, unit variants, half-unit variants — and for any 8-float
run whose absolute values are all in `{0, 0.5, 1.0}`. **No hits** (only zeros in the
Mach-O header). `VertexMap+UniqueMeshes.swift` / `vertices` / `Vertex` / `CAMeshVertex`
appear in the metallib metadata, but the data is built at runtime.

### Why Ghidra decompilation is not readable for this target

Two independent blockers, both verified:

1. **The Swift function bodies are stripped.** `nm -a` on MediaCoreUI yields only
   **24** `$s11MediaCoreUI…` symbols and every one is a `_symbolic` protocol
   descriptor. The ObjC method lists do survive (the triples in `__objc_methlist`
   decode cleanly — each entry's third `int32` is a relative offset landing in
   `__text`), but they point at anonymous `FUN_…` bodies.
2. **Every external call is an unresolved stub.** Decompiled bodies are full of
   `func_0x0001c6950910(...)`, and Ghidra truncates with `halt_baddata()`
   ("Bad instruction - Truncating control flow here"). The dylib was imported
   without its dependencies, so MTL/Foundation/Swift-runtime calls have no names.
   Making this readable would mean importing the **dyld shared cache** as the
   program so the system symbols resolve — a much heavier analysis.

Decompiled output retained anyway at `/tmp/ghidra_out/decomp_all.txt` (23
functions, string-annotated) plus the runner scripts in `reverse/ghidra/`.

### Consequence

Everything on the **shader / uniform / LUT** side is genuinely decoded (ROUND 6).
Everything on the **geometry** side (per-layer quad size and placement, `parent`,
`timeScale` wiring, `viewMatrix`) is **runtime-computed in a closed binary and
cannot be read out of the static image**. The only remaining sources are:

* a **dynamic dump** of the live `com.apple.Music` process — not attachable on
  this device (Apple-signed, no `get-task-allow`, no jailbreak); or
* **fitting those few parameters by measurement** against the real app.

That is not a preference for tuning over reversing; it is the boundary of what
the static image contains, established by exhaustive search.

---

## ROUND 6 — CORRECTION: there IS a colour LUT, and it is sampled IN THE SHADER

Round 5 claimed the shader set was complete. It was not: **every round so far missed
that `rotation_fragment` samples a 3D colour cube.** Two independent proofs, both from
MediaCoreUI itself.

### 6a. The metallib carries its own reflection metadata (plain strings)
`strings -a MediaCoreUI.framework/default.metallib` yields the AIR type/field names
verbatim. `rotation_fragment`'s block reads:

```
air.struct_type_info
  float time   float4x4 viewMatrix   short parent   timeScale   Model models
  textureTransitionMix  warpMix  pinchMix  downsample  width  height
  saturation  whiteScrimAlpha  blackScrimAlpha  spectrumPower
Uniforms uniforms
air.texture air.sample
  texture2d<half, sample> texture
  texture3d<half, sample> lutTexture      <-- missed by every earlier round
bool useLUT                                <-- missed
air.sampler_state
```

`pinch_fragment` declares the same `texture3d` + `useLUT` pair. The AIR op list for the
file includes `air.sample_texture_3d.v4f16`, `air.convert.f.v3f32.f.v3f16`,
`air.mix.v3f16`, and the symbols `__ZL6useLUT`, `_GLOBAL__sub_I_BackdropShaders.metal`,
`MTL_FC_INIT_0`, `air.fc_initializer` (`useLUT` is a file-static / function constant).

**This also re-confirms the Round 5 "no pan" conclusion:** the `Uniforms` field list
above has no `pan`, and the dylib has zero `TexturePan` symbols.

### 6b. The asset exists and its dimensions are asserted in code
`MediaCoreUI.framework/Assets.car` holds image **`BackdropLUT`** (RenditionName
`ArtworkLUT.png`), 32x1024, RGB8 sRGB, `deepmap2`-compressed, plus a second image
**`variable-blur-mask`** (RenditionName `blur-input-mask.png`), 196x241 monochrome,
which is the `_effectWithVariableBlurRadius:imageMask:scale:` mask.

Dumped via Ghidra headless (`reverse/ghidra/DumpDecompiled.java`, MediaCoreUI.dylib,
4.6 MB with symbols):

* `FUN_1c5ada50c` — the LUT loader. Builds the Swift literal `"BackdropLUT"`
  (`0x706f72646b636142` / `0xeb0000000054554c`), then asserts
  `CGImageGetWidth() == 0x20` and `CGImageGetHeight() == 0x400` — i.e. **32x1024**, the
  `"Incorrect dimension for LUT image. Provided: %ldx%ld. Expected: %ldx(%ldx%ld)"`
  check is `32x(32x32)`. It then allocates a 32x1024 RGBA bitmap context and copies the
  pixels out as `0x20` (32) chunks of `0x1000` (4096) bytes.
* `FUN_1c5addb3c` — builds the `MTLTexture`: requires exactly 32 chunks of 4096 bytes,
  uploads each with `bytesPerRow 0x80` (= 32 px * 4) and length 4096
  (`"LUT image data not available"`, `"Couldn't build LUT texture"`, `"Invalid LUT data"`).
  => **32*1024*4 = 131072 bytes = a 32x32x32 rgba8 cube.**
* `FUN_1c5ae0520` — `ArtworkTreatment` ("Deriving ArtworkTreatment from image",
  "ArtworkTreatment [%s] derived treatment %s"), whose first stage logs
  **"Artwork Luminance Analysis"** and carries the constants `1.25` and `0.5`/`0.7`
  (`0x3fe0000000000000`/`0x3fe6666666666666` in `FUN_1c596ce64`).
* `FUN_1c5ac6424` — the draw loop: `"Pipeline states weren't ready - resize: %s,
  treatment: %s"`, `"Couldn't make treatment render encoder"` => the renderer has two
  pipelines, **resize** (`material_vertex_passthrough` + `material_sampled_fragment`)
  and **treatment** (`material_vertex_scale` + `material_treated_fragment`).
* `xcrun dyld_info -imports MediaCoreUI.dylib` shows **zero** CoreImage/vImage symbols,
  so the treatment is GPU-side, not CIColorCube.

Shader function names the dylib requests from its library: `rotation_fragment`,
`pinch_fragment`, `blended_fragment`, `mask_pinch_fragment`, `identity_vertex`,
`textured_fragment`, `material_vertex_passthrough`, `material_vertex_scale`,
`material_sampled_fragment`, `material_treated_fragment`. Symbols also present:
`lutTexture`, `treatment`, `resizeTexture`, `rotationDrawTexture`, `useLUT`.

### 6c. The cube's flattening (decoded empirically, then confirmed by the layout)
Image **column = red**, image **row = blue*32 + green**, so as a `texture3d` the axes are
`(x, y, z) = (red, green, blue)` and the sample coordinate is the input colour itself.
Proof: a least-squares best fit against identity over all six axis permutations scores
this layout **6.32** mean |dev|; every alternative scores **54-83**. It also matches
Apple's own upload shape (slice z = blue, row y = green) exactly.

The grade itself is mild and chroma-only: mean deviation from identity is 6.32/255
(~2.5%), **exact identity on the neutral axis** (gray N -> gray N at every step), and
identity at the yellow/magenta/cyan corners. Only the pure primaries are pulled in:
red `(255,0,0) -> (177,14,15)`, green `(0,255,0) -> (0,254,0)`, blue `(0,0,255) -> (9,9,181)`.
Expressed as a BT.709 luma-preserving chroma scale that is **hue-dependent**:
s ~= 0.64 at red, ~= 0.68 at blue, ~= 1.0 at green, ~= 0.82-0.86 on mixed hues.
It is therefore NOT reproducible with a single saturation scalar — which is exactly why
the `saturation 0.65` vs `0.35` guessing in Rounds 3-4 could never settle.

### 6d. There is ALSO a `ColorReplacements` palette path
A fifth fragment in the same metallib takes
`ColorReplacements { float3 base; float3 secondary; float3 tertiary;
                     ColorReplacements mix; sourceColors; destinationColors }`
alongside a `texture2d<half, sample> source`. Round 4 called `ColorReplacements`
`readnone` based on the *MusicApplication* copy; in MediaCoreUI it is a live parameter.
That is the palette/colour-replacement mechanism and it has no counterpart in our engine.

### 6e. Status: shipped
* `AppleMusicReplica/BackdropLUT.swift` — the cube, zlib-compressed RGBA8, byte-exact
  (131072 raw bytes -> 78629 compressed), so no asset-catalog repacking or colour
  management can alter it.
* `BackdropShaders.metal` — `backdropGrade()` added; `backdropFragment` now takes
  `texture3d<half> lutTexture [[texture(6)]]`, `BackdropUniforms.useLUT` gates it with a
  uniform branch (`mix(artwork, graded, useLUT)`), matching
  `sample_texture_3d -> convert -> mix -> sample_texture_2d`.
* `BackdropEngine.swift` — builds the `type3D` / `.rgba8Unorm` / 32^3 texture (with a
  1x1x1 stub fallback), binds it at index 6, `BackdropTuning.useLUT` for A/B.

### 6f. Correction to Round 4's field audit
The Round 4 claim that "every shader-side field is now decoded" was wrong: it missed
`texture3d lutTexture` and `bool useLUT` because those are *samples and a bool*, not
`Uniforms` fields, and the audit only walked `getelementptr` on the uniform block.

### 6g. Still open
* `ColorReplacements` (6d) — the palette path, unimplemented.
* `variable-blur-mask` (6b) — 196x241, alpha-carried, 0 at the top ramping to 255 by
y ~ 165 of 241 on an arc that bows down at the centre (the 128 iso-line sits at
y=104/241 at the centre vs y=81/241 at the edges). This is the real variable blur
radius profile; our shader still uses the old fitted `0.70 + 0.30*(1-smoothstep)`
full-screen fade instead.
* `ArtworkTreatment`'s luminance-derived intensity and the `1.25`,`0.5`,`0.7`
constants from `FUN_1c5ae0520` / `FUN_1c596ce64` are located but not yet tied to a
named uniform.

## ROUND 8 — WHY NOTHING LANDED FOR SO LONG: TWO SILENT PIPELINE BUGS

Everything below was verified on device (`xcrun devicectl device process launch
--console`) on 2026-09-14. Both bugs were invisible: the build succeeded, the
source looked correct, and the UI gave no sign at all.

### BUG A — the pipeline installed one app and launched another

* `project.yml` built `com.thirdparty.musicreplica` (since the initial commit).
* `scripts/sign-install.sh` hardcoded `BUNDLE=app.snow3181.lion5881` and launched
  that.
* The provisioning profile is issued for `MUMYA32UL3.app.snow3181.lion5881`.

So every build installed `com.thirdparty.musicreplica` while every launch — and
every console log, and everything on screen — came from a **stale, older**
`app.snow3181.lion5881`. The device genuinely never ran the new code, no matter
how many times it was "installed". This is the single reason the backdrop looked
identical across many rounds of correct changes.

Fixes:
* `project.yml` now builds `app.snow3181.lion5881` (matches the profile, so the
  signed app is the app that launches).
* `sign-install.sh` no longer hardcodes the id: it reads
  `CFBundleIdentifier` from the bundle it just built, warns if it disagrees with
  the profile's `application-identifier`, and launches exactly what it installed.

### BUG B — the LUT and blur-mask blobs never decompressed

`NSData.decompressed(using: .zlib)` takes a **raw DEFLATE** stream (RFC 1951).
It rejects a **zlib-wrapped** stream (RFC 1950, the `78 da` header + 4-byte
Adler-32). Python's `zlib.compress` — which generated both blobs — emits the
*wrapped* form.

Result: both loaders returned `nil`, both fell back to a stub, and the device
console said so on every launch:

```
[BD-LUT]  blob unusable — falling back to stub
[BD-BLUR] mask blob unusable — masked blur disabled
```

So the colour cube and the variable-blur mask were both fully reversed, fully
written, and **never once active**. Fix: `BackdropBlob.inflate` detects the
wrapper from the header (CM nibble 8 and header checksum % 31 == 0) and strips
the 2-byte header + 4-byte trailer before handing the DEFLATE stream to NSData.

Verified: old path returns `nil` for both blobs; new path returns exactly
131072 B (32^3 x RGBA8) and 47236 B (196x241). On device:

```
[BD-LUT]  loaded 32^3 cube (131072 bytes), format rgba8Unorm
[BD-BLUR] loaded variable-blur mask 196x241
```

### Lesson recorded

A silent fallback is worse than a crash. Both of these hid for rounds because
the failure path was quiet and the success path was unobservable. The device
console (`devicectl device process launch --console`) is the only place either
bug was visible, and it should be checked after every install.

## ROUND 9 — THE ACTUAL ARCHITECTURAL GAP: A TREATMENT PIPELINE

Prompted by "background blur isn't anything new". Correct — and the same is true of
the LUT, measurably:

```
mean |delta| over all 32768 cube entries: 6.32/255   (53% of colours move <3/255)
pure red    (255,  0,  0) -> (177, 14, 15)   36/255
pure blue   (  0,  0,255) -> (  9,  9,181)   31/255
pure green  (  0,255,  0) -> (  0,254,  0)    0.3/255
vivid teal  ( 25,140,140) -> ( 25,140,139)    0.7/255
mid grey    (127,127,127) -> (132,132,132)    4.5/255
```

Blurred album art averages toward muted mids, which is exactly the region the cube
leaves alone. So the cube cannot change the look, and it does not. Same for the
blur mask: it only modulates radius. Neither is "anything new", and no amount of
shader-level fidelity in either will get there.

### The evidence (MediaCoreUI log/description strings, verbatim)

```
Artwork Luminance Analysis
Deriving ArtworkTreatment from image %{public}s
ArtworkTreatment [%{public}s] derived treatment %{public}s
ArtworkTreatment [%{public}s] failed to update treatment: calculated impossible luminance of %f
ArtworkTreatment [%{public}s] failed to update treatment: image has invalid size %s
ArtworkTreatment [%{public}s] failed to update treatment: no CGImage available
Reflect, saturate + scrim treatment
Treatment Pipeline
Couldn't make treatment render encoder
Pipeline states weren't ready - resize: %{public}s, treatment: %{public}s
Pausing backdrop because current treatment is video
```

So the live engine is a **treatment pipeline**, not a compositor of blurred quads:
it *derives* an `ArtworkTreatment` from the artwork image (via an average-luminance
analysis, hence the `impossibleAverageLuminance` case), then renders that treatment
through reflect + saturate + scrim. The backdrop is a *function of the artwork's
luminance*, which is what produces "one adaptive field with minor variation" rather
than "the album, blurred".

### Field-name adjacency from `__swift5_reflstr` (7624 names)

Adjacency in that table is a concatenation of field names in declaration order, so
these are real neighbouring members (label it as adjacency evidence, not a decoded
struct layout):

```
liveColorAdjustmentsLayer, snapshotColorAdjustmentsLayer,
dimmingMatrix, saturationMatrix, _isBlurEnabled, _isColorAdjustmentEnabled

unableToCreateCIImage, saturation, image, color, theme, color, artwork,
automatic, lighteningScrimOpacity, darkeningScrimOpacity, saturation

analyzer, $__lazy_storage_$_spectrumObserver, delayCount, delayedReports,
power, intensity, unprocessed, target, recentSamples, ramp
```

Three things follow, and they are the missing pieces:

1. **A colour-adjustment stage with `dimmingMatrix` and `saturationMatrix`**, gated
   by `_isColorAdjustmentEnabled`, with a *live* and a *snapshot* layer. We have
   neither a dimming matrix nor a saturation matrix — we have a fixed saturation
   scalar.
2. **`lighteningScrimOpacity` / `darkeningScrimOpacity`** — the scrims are
   *derived*, and there are two of them (lighten + darken). We have fixed
   `whiteScrimAlpha` / `blackScrimAlpha` constants.
3. **An intensity smoother: `unprocessed` -> `target` -> `recentSamples` -> `ramp`.**
   The backdrop intensity is *ramped over recent samples*, which is the machinery
   behind "it changes with time ... and now it's fully red". We have no ramp at all;
   the only time-driven term we have is the layer rotation.

Also present: `_artworkIsVideo`, `_isVideoAssetRejected`, `isVideoFullscreenSubject`
and the "current treatment is video" log — treatments have a video variant.

### What this changes

The earlier model — three rotating blurred quads + a wash — explains colour and blur
and *nothing else*. The look is governed by a per-artwork `ArtworkTreatment`
(luminance -> saturation + dimming + scrim + a ramped intensity) that we have never
implemented. That, not the blur and not the cube, is the remaining gap.

**Stated honestly:** names, log strings and adjacency are direct evidence. The
*numeric* mapping from luminance to treatment values is still not decoded, so any
implementation of these stages would currently be a structural fit with fitted
constants — the same trap as the retracted `448/464/500` page. What is now ruled out
is the opposite mistake: continuing to refine blur and colour, which are measurably
not the cause.

## ROUND 10 — THE THREE PIPELINES, AND THE STAGE WE NEVER HAD

Direct strings from `MediaCoreUI.dylib` (offsets given), no inference:

```
@0x48be6e  _kCAFilterColorMonochrome     _kCAFilterColorSaturate
           _kCAFilterInputAmount  _kCAFilterInputBias  _kCAFilterInputColor
           _kCAFilterLuminanceCurveMap   _kCAFilterVariableBlur
           _kCAFilterVibrantColorMatrix
           _kCAGradientLayerAxial   _kCAGradientLayerRadial   _kCAGravityResize

@0x2d9518  Offscreen Rotation and Blur Pipeline
           Treatment Pipeline
           Display Buffer Pinch Mesh Pipeline
           Artwork Luminance Analysis
           (lighteningScrimOpacity: , darkeningScrimOpacity: )
```

So the live backdrop is **three GPU passes**, and they are named:

1. **Offscreen Rotation and Blur Pipeline** — rotate + blur the artwork offscreen.
   This is the one we implemented (rotation + blur + the variable-blur mask).
2. **Treatment Pipeline** — a *separate* pass over that offscreen result, whose
   stages are literally named after the CA filters: `ColorSaturate`, `ColorMonochrome`,
   `LuminanceCurveMap`, `VibrantColorMatrix`.
3. **Display Buffer Pinch Mesh Pipeline** — the pinch warp.

Plus the scrims, which are **`_kCAGradientLayerAxial` and `_kCAGradientLayerRadial`**
layers driven by `lighteningScrimOpacity` / `darkeningScrimOpacity` — not the flat
full-screen darken/lighten constants we use.

### Why this finally explains the look

The treatment pass contains `_kCAFilterColorMonochrome` **and**
`_kCAFilterVibrantColorMatrix`. Monochrome followed by a vibrant colour matrix is
**vibrancy** — Apple's documented technique that maps ordinary blurred content onto a
restricted, vivid palette. Vibrancy is what flattens a blurred photograph into "one
solid adaptive colour with minor variation". Our engine has *neither* stage: we blur,
we rotate, we apply a saturation scalar and a constant scrim. There is no pass whose
job is to collapse the image into a vibrant adaptive field.

This is also the reason every shader-level refinement failed to close the gap, and
why "background blur isn't anything new" was exactly right: pass 1 was already
faithful. The difference lives in pass 2, which we have never had at all.

`_kCAFilterLuminanceCurveMap` ties back to `Artwork Luminance Analysis` and
`BackdropIntensityKey`: the curve is driven by the artwork's average luminance, so the
treatment is adaptive per track — the "now it's fully red" behaviour.

`_kCAFilterVariableBlur` confirms the masked blur we shipped is the right primitive
(and that it is a filter, not a hand-written kernel).

### The actionable consequence

Implementing the Treatment Pipeline is the single highest-value change available, and
it can be done with **public API**: `CIVibrance` / `CIColorControls`,
`CIColorCurves` (the luminance curve), `CIColorMonochrome`, and a blurred artwork
input, composed into the backdrop — or mirrored as one Metal pass. That is a
structural change, not another constant to tune.

Still not decoded: the numeric curve itself (luminance -> treatment values). But the
*shape* of the missing pass is now known, which is what was blocking every previous
attempt.

Correction to ROUND 9: `Reflect, saturate + scrim treatment` is a pipeline label, not
an enum case, and "reflect" is not a toggle we can find — do not implement a mirror
on the strength of that string.

## ROUND 11 — PASS 2 IMPLEMENTED (the Treatment Pipeline)

Added the missing second pass, in the shader (`backdropTreatment`,
`backdropLuminanceCurve`) and driven from Swift (`BackdropTuning.treatment*`,
`BackdropRenderer`). Structure, per ROUND 10:

* `backdropGrade` (pass 1) is unchanged and still runs first.
* `backdropTreatment` runs on the composited pass-1 result, before the scrim,
  and contains the named stages: `_kCAFilterLuminanceCurveMap` (a curve over
  BT.709 luminance) then `_kCAFilterColorMonochrome` + `_kCAFilterVibrantColorMatrix`
  (vibrancy: keep the curved luminance, restore chroma around it, pushing
  low-chroma pixels harder than saturated ones).
* `treatmentIntensity` is **ramped** per frame toward a target
  (`BackdropTuning.treatmentRamp`), matching the live engine's own
  `unprocessed -> target -> recentSamples -> ramp` naming.
* The target comes from the artwork's **average luminance**, measured on the
  raster in `buildBlurredTextures` ("Artwork Luminance Analysis"), so the
  treatment is per-track. Luminance is cached per artwork key so a
  texture-store hit restores the target instead of leaving pass 2 off.

Verified on device:

```
[BD-TREAT] artwork luminance=0.280 intensityTarget=0.540 vibrancy=1.0 curve=0.35
```

### Two things deliberately NOT claimed

1. The luminance-curve **shape** is a plain smoothstep. Apple's curve table
   (what `CIColorCurves` would carry as `curvesData`) is still not decoded, and
   the code says so at the point of use.
2. The luminance -> intensity **sign and scale**
   (`1.15 - 0.6 * lum`) is a stated hypothesis, not a decode, and is labelled as
   such in `BackdropTuning.treatmentIntensityTarget`. Flip it there if it reads
   wrong against the real app.

Both are tunable without a code change to the shader:
`BackdropTuning.treatmentEnabled` / `treatmentIntensity` / `treatmentVibrancy` /
`treatmentCurve` / `treatmentRamp`. Setting `treatmentIntensity = 0` restores the
exact pre-pass-2 output.

## ROUND 12 — GRADIENT SCRIMS

Replaced the flat screen-space fill with the two scrims the live engine actually
has: `_kCAGradientLayerAxial` and `_kCAGradientLayerRadial`, driven by
`lighteningScrimOpacity` / `darkeningScrimOpacity` — both real fields of its
treatment type (its own `description` prints exactly those two names).

`backdropScrims()`: an axial scrim running top -> bottom (lightening strongest at
the top, darkening at the bottom, the direction the previously measured fade
already ran), plus a radial centre-out falloff. Opacities come from the artwork's
average luminance via `BackdropTuning.scrimOpacities`, which converts the distance
from mid grey into the two opacities.

The `fade` term measured from the Bankroll screenshot is kept and now multiplies
the pre-scrim colour, so the scrims are additive on top of it rather than
replacing a measurement.

Device, on a dark cover:

```
[BD-TREAT] artwork luminance=0.280 intensityTarget=0.540 vibrancy=1.0 curve=0.35
           scrims lighten=0.070 darken=0.000
```

Check: `deficit = (0.5 - 0.280) * 2 = 0.44`, `0.44 * scrimMaxOpacity(0.16) = 0.070`
— the derived value matches the formula exactly, and `darken = 0` because the
cover is darker than mid grey. Dark covers lighten, bright covers darken.

Still not decoded, and labelled as a hypothesis in the code: the assignment
direction (`BackdropTuning.scrimLightensDarkArtwork`, flip to swap the two), the
peak opacity (`scrimMaxOpacity`), and the radial contribution (`scrimVignette`).

## ROUND 13 — PASS 2 FIXED: MONOCHROME FIRST, THEN THE MATRIX

The ROUND 11 treatment preserved the artwork's chroma
(`float3(yc) + vib * (c - y)`), which keeps the cover's local structure entirely
intact. Measured against a synthetic blurred cover, that version retains **90.5%**
of the field's structure — i.e. it was near-invisible by construction, which is why
it did not change the look.

The named stage order is `_kCAFilterColorMonochrome` -> `_kCAFilterVibrantColorMatrix`.
Monochrome acts **first** and discards chroma, leaving only luminance; the vibrant
colour matrix then maps that luminance back to colour. Composed, the two are a
**gradient map**: every pixel of equal luminance resolves to the same colour. That
is the mechanism that collapses a blurred cover into "one solid colour with minor
variations" — and it cannot work if chroma is preserved across the pair.

`backdropTreatment` now builds the map from the artwork's own mean colour (the
`colorPalette` field named in the reflection table), so the flattening stays in the
track's hue instead of imposing a tint. `treatmentFlatten` blends between the
chroma-preserving reading (0) and the palette-mapped one (1).

Measured on a synthetic blurred cover (96x96, smooth gradients + local structure):

```
flatten=0.0   structure 90.5% retained   chroma spread 37.7 -> 31.0   drift 4.46/255
flatten=0.15  structure 85.1% retained   chroma spread 37.7 -> 29.1   drift 5.41/255
flatten=0.45  structure 74.4% retained   chroma spread 37.7 -> 25.4   drift 7.29/255
flatten=1.0   structure 55.7% retained   chroma spread 37.7 -> 18.5   drift 12.01/255
```

Monotone in the knob, so the effect is real and dialable. Default is 0.45.

### Also verified this round

* **Uniform layout.** Appending fields to a struct mirrored in two languages is a
  classic silent-garbage bug. All 25 offsets now agree between Swift and Metal
  (`float2`/`float4` alignment 8/16), stride 224 on both sides. Checked rather than
  assumed, since a mismatch would corrupt rendering with no build error.
  Name field order must stay identical in `BackdropShaders.metal` and
  `BackdropEngine.swift`.

### Not yet verified on device

The build installed (`bundleID: app.snow3181.lion5881`) but the phone was locked, so
`devicectl` refused to launch it (`reason: Locked`) and the `[BD-TREAT]` line with
`mean=(...)` / `flatten=...` has not been observed on hardware yet. Launch and read
the console once the device is unlocked.

## ROUND 14 — THE BACKDROP TYPE'S REAL FIELD LIST, AND THE CROSSFADE EASING

The stored-property list of MediaCoreUI's backdrop type is recoverable from the
dylib's string table (two copies, at 0x2d9043 and 0x30c203), verbatim:

```
crossfadeDuration, imageStorage, placeholderColor, context, environment,
crossfadeTimingFunction, modeTimingFunction, warpTimingFunction, warpTimingSpeed,
textureTransitionMix, pinchMix, uniforms, spectrumAnalysis, aspectRatio, renderers
```

and the renderer sub-list:

```
useMask, texture, lutTexture, wideMesh, compactMesh, isWide, pipeline...
```

Four things follow.

1. **Three timing functions, not a linear ramp.** `crossfadeTimingFunction`,
   `modeTimingFunction`, `warpTimingFunction`, plus `warpTimingSpeed`. Our crossfade
   was a straight linear `mix(oldC, newC, transition)` — the shader comment said so
   explicitly. **Fixed**: `BackdropTimingFunction` now eases the crossfade, and it
   reads the control points out of `CAMediaTimingFunction` itself via
   `getControlPoint(at:values:)`, so the curve is Apple's preset rather than a
   hardcoded approximation. Verified: `easeIn` y(0.5)=0.3154, `easeOut` y(0.5)=0.6846,
   `easeInEaseOut` y(0.5)=0.5000, all monotone over 100 samples — the canonical
   cubic-bezier values.
   The dylib references `_kCAMediaTimingFunctionLinear/EaseIn/EaseOut/EaseInEaseOut`,
   so the presets are the right family. Default is `easeInEaseOut`.

2. **The geometry is meshes, not quads.** `wideMesh` / `compactMesh` / `isWide`
   alongside `pinchMix`, and a `Display Buffer Pinch Mesh Pipeline`. That is
   consistent with the earlier negative result (no quad vertex constants, no
   `models[3]` constants in the static image): the vertex data is built at runtime
   and switched by `isWide`. It also explains why every hunt for a 448/464/500pt
   quad table came up empty — there is no such table.

3. **`UIVisualEffectView` and `CABackdropLayer` are both referenced by
   MediaCoreUI**, and the `_kCAFilter*` set from ROUND 10 is the *standard* Core
   Animation backdrop-filter-group vocabulary (`ColorSaturate`, `ColorMonochrome`,
   `LuminanceCurveMap`, `VariableBlur`, `VibrantColorMatrix`, axial/radial gradient
   layers). So the treatment stage overlaps with machinery the *system* provides:
   Apple ships it via `UIVisualEffectView` / `CABackdropLayer`. Adopting that
   directly is the only way to get its exact maths, since it is not our code to
   reproduce. See item 4 for why this does not mean we should drop the Metal path.

4. **`Material` is the chrome, not the backdrop.** `materialBackgroundView` sits in
   the same property list as `barView`, `videoOverlayView`, `highContrastBackground`
   and `gradientView` — i.e. MediaCoreUI's Material renderer
   (`MaterialRenderer.swift`, `material_sampled_fragment`, `material_treated_fragment`)
   draws the bars/cards. The rotating artwork field is the `Backdrop` path
   (`BackdropRenderer.swift`, `BackdropView.swift`, `NowPlayingBackdropView.swift`).
   So the engine we have been building since ROUND 5 is the right one — this is worth
   stating plainly because an earlier round briefly mistook `material_treated_fragment`
   for the backdrop.

### Still unknown

* The numeric values of `warpTimingSpeed`, `crossfadeDuration`, `BackdropIntensityKey`
  and `AlbumAnimationDuration` — the names are known, the numbers are environment/
  settings values set in code, not literals in the image.
* The `wideMesh` / `compactMesh` vertex data (runtime-built).
* The luminance-curve table behind `_kCAFilterLuminanceCurveMap`.
* `VibrancyModifier` is real but file-private
  (`33_232822231B27B7AFE8FDA983A2EA7701LL`), so it cannot be adopted by name.

### Device confirmation this round

```
[BD-LUT]   loaded 32^3 cube (131072 bytes), format rgba8Unorm
[BD-BLUR]  loaded variable-blur mask 196x241
[BD-TREAT] artwork luminance=0.280 intensityTarget=0.540 vibrancy=1.0 curve=0.35
           scrims lighten=0.070 darken=0.000 mean=(0.34,0.27,0.18) flatten=0.45
```

All three passes are live on hardware: the LUT, the masked blur, the treatment with
its artwork-derived mean colour and scrims, and the eased crossfade (installed and
launched from this build).

## ROUND 15 — THE LUMINANCE FORMULA, DECODED FROM THE CODE

Prompted by "if it's unknown why would you stop when you could have found it".
The xref route was a dead end and worth recording as such: Ghidra resolves the
references to every one of these field-name strings to `<no function>` at
0x1c5c3xxxx, i.e. into `__swift5_fieldmd` / `__swift5_reflstr`. They are referenced
by *metadata*, not by assigning code, so a field name can never lead to its value.

What works instead: **resolve the literal pools.** Swift on arm64 does not use
`movz`/`movk` for doubles here (the 17938 `movk` in MediaCoreUI are almost all
pointer authentication — `mov x17, x20; movk x17, #0x6ae1, lsl #48; autda`). Doubles
come from `adrp` + `ldr dN, [xM, #off]`. So: parse `otool -tvV`, track `adrp`/`add`
per register, and read the 8 bytes at the resolved VM address out of the file using
the segment map. That yields the dylib's full double constant pool: **58 distinct
values**, including

```
pi 3.141593   pi/2 1.570796   3pi/2 4.712389   2pi 6.283185 (x5)
0.42 (x9) and 0.58 (x10), adjacent  -> cubic-bezier easing (easeInEaseOut)
16/9 = 1.777778, 16/7 = 2.285714     -> aspect constants
41.887902, 83.8                      -> unexplained (41.887902 = 2pi * 20/3)
```

and the hit that matters:

### `Artwork Luminance Analysis` is `sqrt(0.299*r^2 + 0.587*g^2 + 0.114*b^2)`

Decoded at 0x1c5adf8f4:

```
ldur  b0, [x20, #0x20]        ; r      (then #0x21 = g, #0x22 = b)
ucvtf d0, d0
mov   x11, #0xe00000000000
movk  x11, #0x406f, lsl #48   ; 0x406FE00000000000 = 255.0
fdiv  d1, d0, d1              ; r / 255
ldr   d0, [0x1c5be72a8]       ; 0.299   (0x2b0 = 0.587, 0x2b8 = 0.114)
fmul  d4, d1, d0
fmul  d1, d1, d4              ; 0.299 * r^2
... g, b ...
fadd  d1, d1, d3
fsqrt d1, d1                  ; sqrt(sum)
```

with the accumulation loop right after (`cmp x27, #1` / `lsr ..., #2` — four bytes
per pixel, i.e. RGBA). So it is a weighted **root-mean-square** with **BT.601**
weights, averaged over the pixels — not the linear BT.709 luma our wash uses, and
not a linear BT.601 luma either.

**Fixed** in `buildBlurredTextures`: the artwork luminance now uses exactly that
expression. Measured difference:

```
colour         rgb            old BT.709 luma   new decoded RMS   delta
pure red       (255,0,0)            0.2126           0.5468      +0.3342
pure blue      (0,0,255)            0.0722           0.3376      +0.2654
hot pink       (229,51,153)         0.3773           0.5529      +0.1756
warm brown     (87,69,46)           0.2791           0.2855      +0.0064
white / greys                       1.0000           1.0000      +0.0000
```

Internal consistency check: the cover that logged `luminance=0.280` on device had
`mean=(0.34,0.27,0.18)`; the old formula on `(87,69,46)` gives 0.2791 and the new one
0.2855 — a near-match for that particular warm, unsaturated cover, and the two agree
exactly on greys either way. The change bites on saturated artwork (pure red +0.33),
which is precisely the artwork that drives the treatment hardest, so this can flip
the intensity and scrim branches on those tracks.

### Device status

Installed and launched (`bundleID: app.snow3181.lion5881`, `BUILD SUCCEEDED`). The
new `luminance=` value is **not yet observed on hardware**: the app now comes up on
the Library screen and the backdrop only initialises on the Now Playing screen, which
cannot be driven from `devicectl` (`--console` showed the MediaLibrary scan and no
`[BD-*]` lines). To confirm, open Now Playing and read the `[BD-TREAT]` line.

## ROUND 16 — GHIDRA RECON: THE TREATMENT IS A STRATEGY TYPE, AND THE SETTINGS
## VALUES ARE NOT IN THIS BINARY

Tooling (both now kept inside the repo, because /tmp cleaning destroyed earlier runs):

* `reverse/scan_consts.py` -> `reverse/consts-report.txt` — resolves MediaCoreUI's
  literal pools from `adrp`+`ldr` pairs (402 doubles found, 59 plausible after
  filtering), labels each by nearest symbol, and lists __cstring references.
* `reverse/ghidra/{run4.sh,run5.sh,BackdropRecon.java}` — Ghidra 12.1.3 headless
  (/usr/local/Cellar/ghidra/12.1.3, Java /usr/local/opt/openjdk@21). For each target
  string: find it, find references to it, find the containing function, decompile it,
  and rewrite every `DAT_<hex>` inline as its numeric value. Project + output live in
  `reverse/ghidra/{proj,out}`.

### 1. Only four of the target strings have CODE references

| string | kind of reference |
|---|---|
| `Artwork Luminance Analysis` | CODE -> `FUN_1c5ae0520` |
| `BackdropLUT` | CODE -> `FUN_1c5ad9d58`, `FUN_1c596ce64` |
| `lighteningScrimOpacity`, `darkeningScrimOpacity` | metadata only (@0x1c5c2e4xx) |
| `backdropCrossfadeDuration`, `BackdropIntensityKey`, `warpTimingSpeed`, `ArtworkTreatmentKey` | metadata only |
| `AlbumAnimationDuration`, the 3 pipeline names, `Reflect, saturate + scrim treatment`, the two `.swift` names | metadata only |

Every reference in the second group lands in the 0x1c5c2xxx / 0x1c5c3xxx range, i.e.
`__swift5_reflstr` / `__swift5_fieldmd`. This is ROUND 15's result confirmed by a second,
independent method: those names are reached by *metadata*, never by assigning code, so a
name can never lead to its value. `contrastSensitiveBackdrop` is not present at all.

**Consequence: the defaults for `BackdropIntensityKey`, `__Key_backdropCrossfadeDuration`,
`warpTimingSpeed` and `AlbumAnimationDuration` are NOT in MediaCoreUI.dylib.** They are
supplied at runtime (app settings / environment). Stop hunting them here. If they are to be
recovered at all it must be from the app's settings layer or from a device read, not from
this framework.

### 2. The treatment is a STRATEGY TYPE, not a bag of numbers

`FUN_1c5ae0520` (the function behind `Artwork Luminance Analysis`) is surrounded by a type
set that was not previously known:

```
NowPlayingArtworkTreatment                    (protocol)
NowPlayingStandardArtworkTreatment            <- "standard"
NowPlayingBackgroundStaticArtworkTreatment    <- "background static"
NowPlayingArtwork.Placement
NowPlayingArtworkRestrictionsMonitor
```

and the backdrop renderer exposes `get_useMask`, `get_standard`, `get_masked`.

So a treatment is *derived* (one variant chosen per artwork), rather than a single numeric
recipe — which fits the earlier field-name find of `ArtworkTreatmentKey` and the earlier
`unprocessed -> target -> recentSamples -> ramp` intensity smoother. This is actionable:
the variants are a better thread to pull than more constant hunting.

### 3. The derivation contract, verbatim from the function's own strings

```
Deriving ArtworkTreatment from image %{public}s
Artwork Luminance Analysis
ArtworkTreatment [%s] derived treatment %s
ArtworkTreatment [%s] cancelled
ArtworkTreatment [%s] failed to update treatment: calculated impossible luminance of %f
ArtworkTreatment [%s] failed to update treatment: image has invalid size %s
ArtworkTreatment [%s] failed to update treatment: no CGImage available
```

Note `calculated impossible luminance of %f` — a validation branch we do not implement.
Our `treatmentIntensityTarget(forLuminance:)` will happily accept an out-of-range or
degenerate artwork, where the live engine rejects it.

### 4. Numeric constants that appear in decompiled code

`0.4` (twice, @0x1c5bd6920), `0.1` (@0x1c5bd4e90), `0.2` (@0x1c5bd3188) — the same
`0.4 / 0.1 / 0.2` candidates GOAL.md already listed. They are real code constants; which
setting or stage each belongs to is still not pinned, so **do not paste them in as truth.**

### What ROUND 16 changes

* The live engine's remaining numeric unknown is narrower than stated: it is the
  luminance-curve table and the variant parameters, not the settings defaults.
* The earlier "3 layers animated by 5 LFOs" model is confirmed dead for iOS 26 (ROUND 5),
  and the `pan`/Calculator material in this file is now explicitly marked as such.
* `u.pan.y` was still being applied in `backdropLayer` despite the engine pinning pan to
  zero; that line is removed, and the dead Material shaders are now labelled DISPROVEN so
  the next session cannot repeat the wrong-target detour described in ROUND 14.

## ROUND 17 — THE ANALYSIS FUNCTION, THE FULL TREATMENT FAMILY, AND ONE DEAD LEAD

Two more Ghidra passes, both kept in the repo: `TreatmentRecon.java` (run6.sh) and
`DumpFns.java` (run7.sh). Outputs: `reverse/ghidra/out/treatment.txt`,
`reverse/ghidra/out/dumpfns.txt`.

### 1. The luminance formula, confirmed at decompiler level

ROUND 15 read this out of the disassembly. It is now confirmed in decompiled C. The BT.601
weights have exactly ONE load site each and all three are `FUN_1c5adf710`:

```c
dVar28 = (double)NEON_ucvtf((ulong)*(byte *)(lVar11 + 0x20));   // r, then 0x21 g, 0x22 b
dVar28 = SQRT((dVar28 / 255.0) * (dVar28 / 255.0) * DAT_1c5be72a8[0.299] +
              (dVar21 / 255.0) * (dVar21 / 255.0) * DAT_1c5be72b0[0.587] +
              (dVar22 / 255.0) * (dVar22 / 255.0) * DAT_1c5be72b8[0.114]) + 0.0;
```

read at byte offsets 0x20/0x21/0x22 of a 4-byte pixel (RGBA), in a loop, accumulating.
So it is the **mean over pixels of the per-pixel weighted norm**
`sqrt(0.299r² + 0.587g² + 0.114b²)` with channels normalised by 255 — which is what
`buildBlurredTextures` implements. Naming note: calling it "root-mean-square" is sloppy
(sqrt-of-mean-of-squares would be RMS); the two coincide only for uniform artwork.

### 2. The rejection branches are real, and we now implement them

`FUN_1c5adf710` is not a bare average — it validates first, and its own strings are:

```
failed to update treatment: no CGImage available
failed to update treatment: image has invalid size %s
failed to update treatment: calculated impossible luminance of %f
```

with the error type `WaveformTheme.ArtworkTreatment.CalculationError` carrying the case
`impossibleAverageLuminance`, and the higher-level
`ArtworkTreatment [%s] cancelled`. So a treatment is *derived or rejected*, never applied
degenerate. We skipped all three checks.

**Implemented** as `BackdropTuning.BackdropTreatmentError` + `validateArtworkAnalysis`,
using the engine's own wording in the log lines so device output is comparable. On
rejection the treatment stays OFF for that artwork instead of being driven by a garbage
value. Also fixed a real cache bug this exposed: the texture-store hit path derives the
treatment target straight from the cached luminance, so caching a *rejected* artwork
(lum 0) would later restore it as a near-maximal treatment. Rejected analyses are now
removed from the cache rather than stored.

### 3. The full treatment family — a strategy selected per content kind

Unmangled from MediaCoreUI's field strings:

```
NowPlayingArtworkTreatment                    (protocol)
NowPlayingStandardArtworkTreatment
NowPlayingBackgroundStaticArtworkTreatment
NowPlayingArtworkBackgroundTreatment
NowPlayingVideoArtworkTreatment
NowPlayingVideoPlayerArtworkTreatment
NowPlayingMPCVideoArtworkTreatment
LockScreenArtworkBackgroundTreatment
WaveformTheme.ArtworkTreatment  (+ .CalculationError)
```

and the factory signatures show how one is chosen — by what the track *is*:

```
...asset: AVAsset?, treatment: ArtworkTreatment
...videoURL: URL?, treatment: ArtworkTreatment
...showsPlainMotion: Bool, maximumSize: CGSize?, staticArt: ..., namespace: Namespace.ID?, treatment: ...
```

So static art and video take different treatment types, and `NowPlayingViewModel.PlayerStyle`
is combined into the choice. That is the real shape of "the treatment": not one numeric
recipe but a selected strategy. It also explains the earlier string
"Pausing backdrop because current treatment is video".

Plumbing, from the symbol strings: `NowPlayingViewModel.artworkTreatment` ->
`displayedTreatment`, `displayedTreatmentSubject`,
`$__lazy_storage_$_displayedTreatmentPublisher`, published as
`CurrentValueSubject<NowPlayingArtworkTreatment, Never>` and combined with `PlayerStyle`.

### 4. DEAD LEAD: 0.4 / 0.1 / 0.2 are not the settings defaults

GOAL.md listed `0.4, 0.7, 0.1, 0.5, 0.2` as "candidates for the settings-key defaults".
Xref counts say otherwise:

```
0.4  (0x1c5bd6920)   6 loading sites, 6 different functions
0.1  (0x1c5bd4e90)  10 loading sites, 10 different functions
0.2  (0x1c5bd3188)  17 loading sites, 17 different functions
```

Spread that wide across unrelated functions, they are ordinary layout/animation numbers,
not a settings default. Combined with ROUND 16 (the settings-key strings are referenced
only by metadata), this closes the "hunt the defaults in the binary" line of work.

### 5. The analysis does more than one number

Past the luminance loop, `FUN_1c5adf710` continues with dozens of separate
`auVarNN._0_8_ / 255.0` extractions over many SIMD values — a much larger computation than
an average. Consistent with the earlier finds of `colorPalette`, `ColorReplacements`,
`WaveformColorPalette` and `average` handling, i.e. the analysis also derives palette /
dominant-colour data. **Not decoded**, and deliberately not faked: what is implemented is
the average luminance plus the two derived opacities, nothing more.

### Device status — installed and verified

Installed through the fixed pipeline (`CONFIG=Debug scripts/sign-install.sh`, exit 0,
bundle `app.snow3181.lion5881`) and read back from the device console:

```
[metal-toolchain] OK — the metal toolchain compiles a trivial kernel
[BD] makeUIView device=ok
[BD-LUT] loaded 32^3 cube (131072 bytes), format rgba8Unorm
[BD-BLUR] loaded variable-blur mask 196x241
[BD] renderer init OK
[BD] prepareArtwork key=file:///var/mobile/... image=ok
[BD] first draw frame
[BD-TREAT] artwork luminance=0.290 intensityTarget=0.537 vibrancy=1.0 curve=0.35
           scrims lighten=0.067 darken=0.000 mean=(0.34,0.27,0.18) flatten=0.45
[BD] blurredTextures result=ok(3)
```

**This is the first hardware observation of the decoded BT.601 luminance**, which ROUND 15
listed as outstanding. It is `0.290`, not the `0.280` the earlier BT.709 version produced
for the same cover — and it is the decoded formula, not the old one:

```
mean = (0.34, 0.27, 0.18) -> rgb (87, 69, 46)
new per-pixel weighted norm : sqrt(0.299*0.3412^2 + 0.587*0.2706^2 + 0.114*0.1804^2) = 0.2855
old BT.709 luma             : 0.2126*0.3412 + 0.7152*0.2706 + 0.0722*0.1804        = 0.2791
device reports              : 0.290   <- matches the NEW formula
```

and the scrim value is checkable too: `deficit = (0.5 - 0.290) * 2 = 0.42`, `* 0.16`
scrimMaxOpacity `= 0.0672`, matching the logged `lighten=0.067`. `darken=0.000` because
the cover sits below mid grey — the expected branch.

## ROUND 18 — THE FOUR NEUTRALISED GATES (why every fix looked like no change)

User reactions in order: "it looks identical to before" (three separate builds), then
"bottom is flat now", then after the fourth change: "WOW this looks WAY better".

All four were the SAME class of bug: the mechanism was already correct, and a parameter or
gate let the artwork's own detail back through. Because the gates MULTIPLY, fixing any one
alone barely moved the output — so each build looked unchanged and looked like the wrong
theory rather than a wrong number.

| # | gate | defect | now |
|---|---|---|---|
| 1 | inner flatten (pass 2) | `mix(chroma-preserving, palette, 0.45)` kept 55% of the cover's chroma INSIDE the pass | `treatmentMonochrome = 1.0` (full `_kCAFilterColorMonochrome` amount) |
| 2 | outer blend | the fragment composites `mix(artwork, treated, intensity)`; at 0.55 -> 0.537, **46% of the visible pixels came from the cover** no matter what the treatment computed | `treatmentIntensity = 1.0` -> 0.976 |
| 3 | variable-blur range | `extra` was made by blurring the ALREADY-BLURRED texture at the SAME sigma, so it was only sqrt(2)x the base radius: a "variable" blur that varied 41%, i.e. a no-op | `variableBlurExtraScale = 3.0`, blurred from the source |
| 4 | colour-map range | the map spanned `mean*0.30 -> mix(mean, white, 0.55)`, most of the dynamic range, so every residual luminance detail of the 3-layer composite became a colour swing | `treatmentMapRange = 0.18` -> `mean*0.82 -> mean*1.18` |

Effective artwork-chroma retention through gates 1+2: **75.8% -> 2.4%**.
For the reference cover, mean (0.34,0.27,0.18), the map band went from
(0.10,0.08,0.05)->(0.70,0.67,0.63) to (0.28,0.22,0.15)->(0.40,0.32,0.21).

### The lesson (written down so it is not repeated)
A visually invisible change does NOT mean the theory is wrong. Before concluding that,
enumerate every multiplicative gate between the correct mechanism and the screen and check
that each one is actually OPEN. Four correct mechanisms behind four closed gates look
exactly like one wrong theory. Earlier rounds kept re-reversing the engine hunting a fifth
missing stage while the four existing ones were each partially shut.

### Verified-good build (2026-09-15), Debug, bundle app.snow3181.lion5881

```
[BD-TREAT] artwork luminance=0.290 intensityTarget=0.976 ... monochrome=1.0
[BD-TREAT] artwork luminance=0.573 intensityTarget=0.806 ... darken=0.023
```

User verdict: "WOW this looks WAY better."

### Still suspected double-count (left in place, A/B only)
The screen-space fade `0.70 + 0.30*(1-smoothstep(0.45,0.95,uv.y))` is a screenshot-fitted
SUBSTITUTE for the vertical ramp, and it still multiplies on top of the now-live
variable-blur mask, which ramps the same axis. One of the two is probably redundant.

## ROUND 19 - THE PALETTE ANCHOR (the colour fix)

User, after ROUND 18: "the only issue now is colors."

### The mistake in ROUND 18's colour work
ROUND 18 kept the plain arithmetic mean as the anchor and tried to fix the muddiness by
re-lifting that mean's own chroma toward the artwork's mean per-pixel chroma. The device
log killed it: `chroma=0.156/0.173 restore=1.11`. The average pixel of that cover carries
almost exactly the chroma the average colour has, so there was nothing to restore - the
mean was ALREADY as saturated as the artwork's average pixel. An average cannot be a
palette colour, because it mixes complementary hues into mud.

### What the binary actually says
MediaCoreUI treatment strings decoded earlier, and restated here because they settle it:
- "Reflect, saturate + scrim treatment" (string @1c5bfa980) - the treatment's three
  ingredients, named in order: reflect, SATURATE, scrim.
- `colorPalette`, `ColorReplacements`, `WaveformColorPalette` (type/field names).
- `_kCAFilterInputColor` (nm -u) - monochrome is fed a COLOUR, i.e. the anchor.
So: palette colour for the anchor, then a saturate stage. Implemented both.

### Implementation (Swift side only - no uniform/struct change, so no parity risk)
1. PALETTE SWATCH. The analyse loop already computed per-pixel chroma, so it now also
   fills 8 chroma buckets (0.125 wide) with summed RGB and a count. The anchor's swatch
   is the HIGHEST bucket holding >= paletteMinShare (0.02) of the pixels - most chromatic
   significant cluster - so one stray saturated pixel cannot own the background.
2. VIVID MIX. anchor = mean + paletteVividMix * (swatch - mean), paletteVividMix = 0.65.
3. SATURATE STAGE. Luma-preserving, and SELF-LIMITING: `chromaScale` is
   min(paletteChromaMaxBoost, max(1, paletteChromaFloor / anchorChroma)), so an anchor
   already at or above paletteChromaFloor (0.35) is left exactly alone.

New tunables: paletteMinShare 0.02, paletteVividMix 0.65, paletteChromaFloor 0.35,
paletteChromaMaxBoost 3.0 (cap).

### Device evidence, two tracks, same build
```
mean=(0.340,0.273,0.184) swatch=(0.711,0.502,0.047) band=5 artworkChroma=0.173 saturate 0.486->0.486 x1.00 anchor=(0.581,0.421,0.095)
mean=(0.665,0.509,0.514) swatch=(0.809,0.552,0.556) band=3 artworkChroma=0.275 saturate 0.222->0.350 x1.58 anchor=(0.859,0.509,0.516)
```
Track 1 anchor moved from brown (0.346,0.272,0.173) to gold (0.581,0.421,0.095) - the
palette swatch it was hiding. Track 2 is pale, so the saturate stage engages (x1.58) to
lift it to the floor. Both branches of the stage are exercised, and neither is a guess:
the swatch is measured from the artwork, the floor is the only invented number.

### The generalisable bug class (fifth instance)
Every previous colour fix operated on the wrong quantity: the treatment rebuilds colour
FROM the anchor, so the anchor IS the colour you see. Getting the treatment's maths
exactly right could never change the hue while the anchor stayed an average.

## ROUND 20 - TESTING "ARE THERE TWO ALGORITHMS?" (Ghidra), AND A CORRECTION TO ROUND 19

### The guess, and the two places it could be true
User hypothesis: the backdrop may switch between two algorithms, or one algorithm may
choose between two variants. Ghidra (VariantChooser.java + DumpFns.java) tested both.

### TEST 1 - is there a second algorithm downstream of the luminance analysis? NO.
The luminance function FUN_1c5adf710 has **exactly one call site in the whole dylib**,
0x1c5ae0304, inside FUN_1c5ae0100. And FUN_1c5ae0100 has exactly one caller,
FUN_1c5ae0520 (the "Artwork Luminance Analysis" / rejection-path function). So the
chain is strictly linear with no fork:

    FUN_1c5adf710  (luminance)  ->  FUN_1c5ae0100  ->  FUN_1c5ae0520

Right after the luminance call, FUN_1c5ae0100 DOES branch:

    FUN_1c5adf710();
    if (unaff_x21 == 0) { FUN_1c5adf3fc(...); }
    else { FUN_1c5ae12bc(); func_0x0001c6950bd0(&DAT_1f4525358, ...); FUN_1c5adf3fc(...); }
    return param_5;

That looked exactly like a two-algorithm switch, so both targets were decompiled:

    void FUN_1c5ae12bc(void) {
      if (DAT_1ec197468[u0] != 0) return;                      // already cached
      pTVar1 = &TargetProtocolConformanceDescriptor_1c5be751c;
      func_0x0001c6950fa0(&TargetProtocolConformanceDescriptor_1c5be751c, &DAT_1f4525358[u513]);
      DAT_1ec197468[u0] = pTVar1;                              // cache it
    }

That is `_swift_getAssociatedConformanceWitness` caching - Swift generic metadata
registration, not a second algorithm. FUN_1c5adf3fc is the ordinary twin of
FUN_1c5ae0100 (same five parameters, same boxing/epilogue). CONCLUSION: no algorithm
fork here. The branch tests whether the associated conformance witness is registered.

### TEST 2 - are there two VARIANTS with a runtime chooser? YES, but not on luminance.
This part of the guess holds. Distinct treatment types exist as separate Swift types
(`NowPlayingStandardArtworkTreatment`, `NowPlayingBackgroundStaticArtworkTreatment`,
video variants, `LockScreenArtworkBackgroundTreatment`), and `Backdrop.ViewConfiguration`
has exactly two configurations: `get_standard` (useMask = 0) and `get_masked` (useMask = 1).

Better, the discriminator was found: FUN_1c5967e58 references 11 vocabulary symbols,
including `$$type_metadata_for_MediaCoreUI.NowPlayingBackgroundStaticArtworkTreatment`
and NINE pause reasons - "Pausing backdrop because current treatment is video",
"...for thermal pressure", "...for scenePhase:", "...during view transition",
"...during queue transition", "...because player is ...", "...because full bl...",
"...because increas...". So the running code INSPECTS which treatment variant is active
and changes behaviour on it. The selection is by content kind and player state, not by
artwork luminance.

### CORRECTION to ROUND 19: `colorPalette` is the WAVEFORM palette, not the backdrop's
ROUND 19 leaned on `colorPalette` / `ColorReplacements` / `WaveformColorPalette` as
proof that the backdrop anchor is a palette colour. That was a misattribution. Every
`colorPalette` / `WaveformColorPalette` symbol resolves to a type or string with **no
code references at all** (`colorPalette` @1c5c2a496, @1c5c2ea92, @1c5bf6426), and the
live ones are all waveform view modifiers (`WaveformColorPaletteModifier`,
`WaveformColorPaletteKey`, `waveformColorPalette(_:)`, `$waveformColorPalette`). The
waveform is a different subsystem. The swatch rule I built on that lead was invented,
and it showed: it pulled a warm-brown cover to (0.581,0.421,0.095), a bright gold the
real backdrop does not show. REVERTED: `paletteVividMix = 0.0` and
`paletteChromaFloor = 0.0`, machinery kept wired and logged but neutral.

The surviving evidence for a palette-like anchor is narrower: the treatment is named
"Reflect, saturate + scrim treatment" (a real string, @1c5bfa980), and CoreAnimation
filter keys are real imports (`_kCAFilterColorMonochrome`, `_kCAFilterColorSaturate`,
`_kCAFilterLuminanceCurveMap`, `_kCAFilterVibrantColorMatrix`, `_kCAFilterInputColor`).
But NONE of those keys has a code reference in MediaCoreUI's symbol table, so which
filter receives which colour is still UNPROVEN. Do not invent an anchor rule again.

### NEW DECODE - the luminance value is piecewise, and it is NOT the treatment intensity
FUN_1c5adf710 does not return the mean luminance. After `dVar28 /= pixelCount` it maps
the value through three bands (`dVar28` in 0..1, weighted-norm RMS mean):

    lum in [0.00, 0.60)  ->  0.6 - lum
    lum in [0.60, 0.70]  ->  0.0
    lum in (0.70, 1.00]  ->  lum - 0.7

i.e. `max(0, |lum - 0.65| - 0.05)` - a distance from 0.65 with a 0.05 dead band, written
as an if/else chain with the exact boundaries 0.6 and 0.7.

Device measurements through it:
    lum 0.290  ->  0.31
    lum 0.573  ->  0.027

Our current `treatmentIntensityTarget` is an invention. Note that this decode CANNOT be
the treatment intensity: a cover landing in [0.6, 0.7] would then get a treatment of
exactly 0, i.e. a plain blurred album, which the real backdrop never shows. A
scrim/curve driver is the far better fit - and our scrim rule (linear about 0.5, no dead
band) is the thing that disagrees with it most.

### Still unknown, explicitly
- Which filter key receives which colour (`_kCAFilterInputColor` supply path).
- What the piecewise value drives (intensity vs scrim vs curve). Unresolved, so unchanged.
- The mesh vertex data; the luminance-curve table.

## ROUND 21 - THE TREATMENT SHADER, DECODED (and it was in front of us the whole time)

### Where it came from
ROUND 20's sweep showed the CAFilter keys have no code refs in MediaCoreUI and that
MusicApplication carries the treatment name. Following that:

  - `MusicApplication.framework/default.metallib` (19 KB) contains FOUR functions:
    material_vertex_passthrough, material_vertex_scale, material_sampled_fragment,
    material_treated_fragment.
  - Strings adjacent to "Reflect, saturate + scrim treatment" name the source file:
    **MusicApplication/MaterialRenderer.swift**, plus the shader names, the
    `$__lazy_storage_$_treatmentRenderPipelineDescriptor`, "Treatment Pipeline", and
    "Failed to create treatment render pipeline state: error=%@".
  - **MediaCoreUI.framework/default.metallib (78 KB, 1470 lines of IR) has the SAME
    four material_* functions**, in a library whose static initialiser is literally
    `_GLOBAL__sub_I_BackdropShaders.metal`. Its function list is: identity_vertex,
    rotation_vertex, rotation_fragment, textured_fragment, blended_fragment,
    pinch_vertex, pinch_fragment, mask_pinch_fragment, mask_pinch_fragment, the
    `mask` compute kernel (_Z4maskDv2_f12MaskUniformsf), material_vertex_passthrough,
    material_vertex_scale, material_sampled_fragment, material_treated_fragment.
  - The two `material_treated_fragment` bodies are **byte-identical** (4346 chars of IR,
    same six constants, same struct, same three AIR ops in both binaries).

So the treatment shader is part of the Backdrop shader library, not chrome-only. The
ROUND 14 "DISPROVEN" label on material_treated_fragment was too strong: it is not the
*whole* backdrop, but it IS the backdrop's treatment pass, and MusicApplication's
MaterialRenderer uses the same function for cell material.

### The algorithm (exact, from the IR)
```
uniforms: MaterialUniforms = { float saturation; float scrim; float2 colorRange; }  // 16 B

half4 tex = texture.sample(uv);
half3 c   = tex.rgb / tex.a;                 // fdiv -> UNPREMULTIPLY
half3 out = M(saturation) * c;               // 3x3 colour matrix, see below
out = clamp(out, colorRange.x, colorRange.y);
out = mix(out, 0, scrim);                    // scrim darkens toward BLACK
```
The matrix is built from one parameter, u0 = saturation, and the six constants are
exactly the BT.709 luma weights and their complements:

  0.2126 (C2), 0.7152 (C3), 0.0722 (C5)          <- luma weights
  0.7873 = 1-0.2126 (C1), 0.2848 = 1-0.7152 (C4), 0.9278 = 1-0.0722 (C6)

```
row0 = ( C1*u0 + C2,   C2*(1-u0),     C2*(1-u0)   )
row1 = ( C3*(1-u0),    C4*u0 + C3,    C3*(1-u0)   )
row2 = ( C5*(1-u0),    C5*(1-u0),     C6*u0 + C5  )
```
which is `M(u0) = (1-u0) * LumaMatrix + u0 * Identity`:
```
u0 = 0.0 -> full BT.709 luma (greyscale)
u0 = 1.0 -> identity (artwork untouched)
```
So the "saturate" in "Reflect, saturate + scrim treatment" is a rigorous
saturation matrix - the same shape as CIColorControls saturation, but with the two ends
pinned to Apple's own constants. And `colorRange` is a CLAMP applied after the matrix,
which is where an artwork-derived colour range enters.

### The "Reflect" half
`material_vertex_scale` maps the vertex through `uv.x*(scale.x*0.5) + 0.5` and
`0.5 - uv.y*(scale.y*0.5)`: a centring scale with the V axis flipped, so a NEGATIVE
scale reflects the texture. That is the "reflect" in the treatment name, and it is the
same quad/uv maths we mirror in backdropVert.

### Why this matters for our colour problem
Our treatment destroys chroma (monochrome at 1.0) and rebuilds it from an anchor colour.
Apple's treatment never destroys the artwork's hue: it *partially desaturates* toward
luma by u0 and then clamps into a colour range. That is a fundamentally different route
to the same "one adaptive field" look, and it explains why the anchor experiments kept
overshooting - there is no anchor colour to find in this shader at all.

### What is still unknown
How (saturation, scrim, colorRange) are DERIVED from the artwork. `colorRange` is the
artwork-dependent one and is almost certainly where the per-track colour comes from.
That lives in the code that fills MaterialUniforms, which is what the MusicApplication
Ghidra project (proj_app) is analysing now.

## ROUND 22 - NEW AREAS: EVERY SHADER LIBRARY IN THE IPSW, AND WHY NAME->CODE NEVER WORKS

### A. Full metallib sweep (every `default.metallib` in the tree)
| library | size | functions |
|---|---|---|
| MediaCoreUI.framework | 78 KB | 14 - the SUPERSET: identity_vertex, rotation_vertex, rotation_fragment, textured_fragment, blended_fragment, pinch_vertex, pinch_fragment, mask_pinch_fragment, mask kernel (`_Z4maskDv2_f12MaskUniformsf`), material_vertex_passthrough, material_vertex_scale, material_sampled_fragment, material_treated_fragment. Library is `BackdropShaders.metal`. |
| MusicFoundation_ShaderFallbackKit.bundle (in Music.app AND 4 appex/xpc bundles) | 64 KB | 10 - the same set PLUS `pan_fragment`, minus the material_* four. |
| MusicApplication.framework | 19 KB | 4 - material_vertex_passthrough, material_vertex_scale, material_sampled_fragment, material_treated_fragment. |
| **MusicUI.framework** (never examined before) | 19 KB | 4 - material_sampled_fragment, material_treated_fragment, material_vertex_passthrough, **vertex_resizepassthrough** (+ `resizeVertexOut` struct). |
| Music.app | 13 KB | fragment_alchemy / vertex_alchemy - a noise shader, unrelated. |
| Panache_Panache.bundle | 99 KB | 23 - hero sphere / orb / lattice / wave gradient. The "Panache" animation, unrelated to the backdrop. |

Two hard results:
1. **`material_treated_fragment` is BYTE-IDENTICAL in MediaCoreUI, MusicUI and
   MusicApplication** (sha1 of the IR body = `fd072cf8cde1`, 4064 chars, same six
   constants, same `{float, float, <2 x float>}` struct). It appears in three separate
   libraries and never varies. So the treatment is not a "two algorithm" thing at the
   shader level - only its uniform VALUES vary, and by state (live vs snapshot, video vs
   static art).
2. The two rotate-and-wash copies differ ONLY by the old `pan` field:
   MediaCoreUI `Uniforms = { float, matrix, [3 x Model], ... }`;
   ShaderFallbackKit `Uniforms = { float, <2 x float> pan, matrix, [3 x Model], ... }`.
   Their `rotation_fragment` bodies are 4607 vs 4608 chars with the same constants.
   Same algorithm, shifted layout.

### B. A subsystem we had never looked at: NowPlayingArtworkBackgroundEffect
MediaCoreUI's reflection cluster around `MediaCoreUI/MaterialRenderer.swift` also names a
whole layer stack:

```
MediaCoreUI/NowPlayingArtworkBackgroundEffect.swift
  ...EffectLayer                    isBlurEnabled, isConfiguredForSnapshot,
                                    blurLayer, liveColorAdjustmentsLayer,
                                    snapshotColorAdjustmentsLayer
  ...9BlurLayer
  ...25LiveColorAdjustmentsLayer    dimmingMatrix, saturationMatrix
  ...29SnapshotColorAdjustmentsLayer  (+ nested 4Mask)
inputColorMatrix, inputNormalizeEdges      <- CAFilter input keys
variable-blur-mask                         <- the mask asset
"colorRange not yet defined for MTLPixelFormat "
```

So the live backdrop is a **Core Animation layer stack**, not only a Metal pass: a blur
layer (variable blur, using the same `variable-blur-mask` asset) plus a
*snapshot* colour-adjustment layer for the paused/transition state. This is also where
`colorRange` actually comes from: it is derived **per MTLPixelFormat**, not per artwork
(the assert above says so). Our implementation derives it from `artworkMean` - that is a
guess and is now labelled as one.
MediaCoreUI also owns its own `MaterialRenderer` Swift class (`MediaCoreUI/MaterialRenderer.swift`),
separate from MusicApplication's, so there are two material renderers, and the framework
one is the backdrop's.

### C. Why NAME -> CODE has never worked here (root cause, finally)
Every xref attempt in this project has ended in "no references found by analysis".
It is not stripping, and not missing symbols. Three structural reasons, all measured:

1. **Property names are never read by code.** `saturationMatrix`, `dimmingMatrix`,
   `colorPalette`, the treatment name - these live in `__swift5_fieldmd` / `__swift5_reflstr`
   and are read only by the *reflection* API. Swift compiles property access as field
   loads/stores at static struct offsets, so the code that touches a property does not
   mention its name anywhere. Name -> code is impossible by construction.
2. **The metadata pointers are RELATIVE, not absolute.** Swift field descriptors store
   their string targets as 32-bit offsets from the descriptor itself. That is why the one
   reference Ghidra did resolve (`saturationMatrix` @1c5c2d9b0 referenced from data at
   1c5c369e8) sits only a few KB away, and why a scan for 8-byte absolute pointers to the
   same string finds **zero** slots across every segment.
3. **This image has no `LC_DYLD_CHAINED_FIXUPS`**, so the classic dyld chained-fixup
   decoder does not apply either (`xcrun dyld_info -fixups` refuses it:
   "__DATA_CONST segment missing SG_READ_ONLY flag" - it is a cache-extracted image).

The route that CAN work is structural, not nominal: parse the class/type metadata of
`LiveColorAdjustmentsLayer` and `MaterialRenderer` to recover their method IMPs, then
decompile those. `reverse/fixups.py` holds the segment/VM<->file mapping helpers already
written for this; the first method-list parse mis-read the entry size (relative-method_t
layout still to be nailed down).

### D. What this changes for implementation
- `colorRange` from `artworkMean` is a guess -> our treatment clamp is structurally right,
  numerically unsourced. Flagged in code.
- The saturation/dimming matrices are the *other* colour site, and they are CA-layer side,
  driven by `NowPlayingArtworkBackgroundEffect`, with a snapshot variant.

## ROUND 23 - THE LAST THREE SHADERS: WHERE THE LUT REALLY LIVES, AND THE MASK KERNEL

The three functions in MediaCoreUI's library we had never read are now decoded.

### `pinch_fragment` - the ONLY sampler of the 3D cube
Signature: `(float4, float2, float2, i32, Uniforms*, texture2d, texture3d)` - it is the
one shader in the whole library that takes a `texture3d`, and its op list contains
`air.sample_texture_3d.v4f16`. Its body, in order:

```
sample texture2d                     -> the current field
mix(colour, WHITE, Uniforms[10])     -> idx 10 = whiteScrimAlpha
convert to float, then sample_texture_3d(the cube)   <- the BackdropLUT grade
```

So the `BackdropLUT` cube is applied in the PINCH pass, after a white lift driven by
`whiteScrimAlpha`. It is not in `rotation_fragment` (whose signature has no 3D sampler
and whose ops are 2D-only). ROUND 6's assumption is now settled in both directions:
in ROUND 21 we stopped applying it in the layer path; here is the call site that proves
where it belongs. `whiteScrimAlpha` is therefore the pinch's whitening amount - it is
NOT part of the steady wash, which is `blackScrimAlpha`'s job.

### `mask_pinch_fragment` - the mask pass around the blob
```
unpremultiply (rgb / alpha)                        <- fdiv 1.0/alpha, then multiply
mix(rgb, WHITE, Uniforms[10] = whiteScrimAlpha)
mask = kernel(uv, Uniforms[0] = time, (Uniforms[7], Uniforms[8]) = (width, height) as i16, N=6)
output.rgb = (1 - mask) * colour
output.a   = (1 - mask)
```
So the mask pass darkens by the mask amount and carries it in alpha - a destination-out
shape, not a blur. Width/height are the i16 fields, confirming the ROUND 4 field map.

### The kernel `_Z4maskDv2_f12MaskUniformsf` - decoded term by term
18 scalar parameters, all but three supplied as literals by the fragment. Reconstructed:

```
pn   = (p.x * width / height, p.y) / scale        // scale = %14
d    = length(pn) - R0                            // R0 = %8
w1   = speed * time                               // %7 * time
N    = int(%5)  (6)
lobe = 0.05 * t*t + inner                         // %17*%17*0.05 + %10
k    = F / 6                                      // %6 * 0.166667
for i in 0..N-1:
    theta = i*2*pi/N + w1*1.02
    r     = cos(0.5*i + w1) * phase + amp1        // phase = %13, amp1 = %9
    theta = theta + cos((i+1)*w1) * amp2          // amp2 = %12
    q     = (cos(theta), sin(theta)) * r + pn
    s     = length(q) - lobe
    h     = max(0, F - |d - s|) / F               // normalized smooth-min
    d     = min(d, s) - h*h*h * (F/6)
return smoothstep(edge0, edge1, d)                // 0.001 .. 0.6
```

Two corrections to our Metal port (`backdropPinchMask`), both applied and shipped:
1. **`phase` was 0.09, it is 0.11.** The 0.09 came from an early read of the compute
   kernel's own literal pool; 0.11 is what `mask_pinch_fragment` actually passes as that
   argument (it is one of the six two-decimal constants in the fragment's literal list:
   0.001, 0.05, 0.11, 0.4, 0.42, 0.6).
2. **`w1` had 1.02 folded into it.** The IR uses `w1 = speed*time` for the `r` term and
   `w1 * 1.02` only for the `theta` term. Our `w1 = 0.05*time*(50/49)` applied the 1.02
   to both, so the lobe-radius modulation was over-driven by 2%.
The smooth-min term was checked term by term and is right: `h*h*(F/6)*h` with `h` already
normalized by `F` equals the IR's `(h/F)^2 * (F/6) * (h/F)`.

### `textured_fragment`
Signature takes `Uniforms*` as **readnone** and its only op is
`air.sample_texture_2d.v4f16` - a pure pass-through with no uniform read at all. Our
pass-through matches.


---

## ROUND 24 — THE NO-GUESSING AUDIT (every live value, by provenance)

Instruction: "100% no guessing." So every value the live path uses is now classified, and every
one that was neither decoded nor measured has been set to its NEUTRAL value or deleted.

### DECODED — read out of the binary, the AIR, or an asset (do not tune)

| value | source |
|---|---|
| `layerPeriods = [194, 158, 288]` | config objects at fw `0x1d0/0x1e0/0x1f0` — see ROUND 25 |
| `layerBlurRadii = [25, 24, 26.25]` pt | config constants (sigma = r * scale / downsample) |
| `fixedDt = 1/60` | engine clock advances exactly one frame tick |
| `downsample = 4.0` | textures pre-shrunk 4x |
| wash: `mix(c, 0, blackScrim + 0.0075*i)` | literal immediates in `rotation_fragment` AIR |
| contrast `(c-0.5)*(1 + 0.076*bass) + 0.5`, pivot 0.5 | same AIR (`spectrumPower.X` = bass) |
| saturate `M(saturation + 0.166*spectrum.z)` | same AIR |
| audio scale `1 + 0.35 * mix(sx, sy, 0.1)^2` | same AIR |
| `material_treated_fragment`: M(u) = grey + u*(c-grey), `clamp(c, colorRange)`, `mix(c, 0, scrim)` | byte-identical in MediaCoreUI + MusicUI + MusicApplication, sha `fd072cf8cde1` |
| BT.709 weights 0.2126/0.7152/0.0722 + complements 0.7873/0.2848/0.9278 | that fragment's six literals |
| composite = **opaque, depth-ordered** (`alpha = 1.0`, `pos.z = id/3`) | `rotation_fragment` + `rotation_vertex` AIR |
| crossfade = `mix(dst, src, textureTransitionMix)` | `blended_fragment` |
| mask kernel: `0.05*t`, `1.02` theta-only, amp 0.4, R 0.5, feather 0.5, `smoothstep(0.001, 0.6)`, phase 0.11 | `mask()` compute IR |
| blur-mask profile 196x241, 0 at top -> 255 by y ~= 165/241 | the asset's own pixel values |
| `colorRange` = the **pixel format's** range -> [0, 1] for rgba8Unorm | the engine's own assert string |
| LUT sampled only in `pinch_fragment` | AIR signature (`texture3d` appears in exactly one function) |
| luminance = mean over pixels of `sqrt(0.299r^2 + 0.587g^2 + 0.114b^2)` | `FUN_1c5adf710` decompiled |
| artwork validation (no CGImage / invalid size / impossible luminance) | the engine's own log strings |

### MEASURED — none left in the live path

`saturation = 0.65` was the last one. It is now **0.35**, decoded (ROUND 25). It had been fitted
by eye *while* the black scrim was hardcoded to 0.25 behind the tuning value, so the two were
tuned against each other and neither number stood on its own.

### WAS INVENTED — now neutral or deleted this round

| was | now | why |
|---|---|---|
| `layerZooms [1.15, 1.19, 1.28]` | `[1.0, 1.0, 1.0]` | chosen by eye for coverage; the real scale is in `models[i].matrix` (runtime) |
| `layerWeights [0.5, 0.3, 0.2]` | **not read at all** | decoded composite is depth-ordered opaque quads — there is no weight to invent |
| off-centre `layerCenters` + drift `0.02`/`[0, .33, .67]` | centred, drift `0.0` | invented to break the degeneracy of three co-centred windows |
| `whiteScrim 0.25` | `0.0` | both decoded wash tuples carry **0.0** in that slot (ROUND 25) |
| hardcoded `blackScrim 0.25` in the swap branch | tuning value, now `0.25` **decoded** | the hardcode was un-guessable but it was also *right*: 0.25 is the third value of the decoded wash tuple. It is now set where it belongs, in tuning, instead of being forced in the packing code |
| `scrimMaxOpacity 0.16`, `scrimVignette 0.35` + the luminance->opacity map | `0.0` | the two scrim LAYERS are decoded, the map is not |
| `treatmentMapRange 0.18` (artwork-derived colour range) | `0.0` = the format's [0, 1] | the range belongs to the pixel format |
| screen-space fade `0.70 + 0.30*(1 - smoothstep(0.45, 0.95, y))` | deleted | fitted to a screenshot |
| `variableBlurExtraScale 3.0` | `1.0` | mechanism decoded, the filter's radius range is not |
| `crossfadeTimingFunction .easeInEaseOut` | `.linear` | time-scale error |
| `additiveComposite` / `additiveWeights` | off / unread | contradicts the decoded opaque composition |

Device log after the change (both scrim branches now genuinely zero, so the tuning values are the
ones actually reaching the shader):

```
[BD-TREAT] luminance=0.290 intensityTarget=0.976 treatSat=1.0 treatScrim=0.0
           scrims lighten=0.000 darken=0.000 mean=(0.34,0.27,0.18) monochrome=1.0
```

### STILL UNKNOWN — listed, not papered over

1. `models[i].matrix` — the per-layer transform (zoom + translation). Runtime-built; not
   statically recoverable from this image.
2. The **clear colour** where no quad covers a pixel. We fall back to the farthest layer.
3. `crossfadeDuration` (0.5 s). The *mechanism* is decoded; the length is not in the dylib.
4. The map from artwork luminance to `lighteningScrimOpacity` / `darkeningScrimOpacity`.
5. `colorRange` for formats other than the rgba8Unorm target we render to.
6. The per-artwork `saturation` value (the field is decoded; the number is not).
7. The variable blur filter's radius range.
8. `LiveColorAdjustmentsLayer.saturationMatrix` / `dimmingMatrix` — a second colour site
   (CA layer stack, `NowPlayingArtworkBackgroundEffect`) we have located but not read.


---

## ROUND 25 — THE CONFIG TABLE, RE-READ (and two of our numbers were WRONG)

Trigger: "ok so we dont have any of the values to make it look like the real thing..."
That prompted an audit of the *citations*, not the code — and the citations were bad.

### What was wrong

The values in `BackdropTuning` cited "exact immediates @0x8b0ae8/0x8b0a4c/0x8b0b84". Reading those
addresses in `Music.app/Music` gives zeros — wrong binary. In the right one
(`Music.app/Frameworks/MusicApplication.framework/MusicApplication`) those addresses are real
instructions, and the value the old note quoted for the first layer,
`0x4063C00000000000`, **decodes to 158.0, not 152.75**. `152.75` does not exist anywhere in the
extracted images as f32 or f64. Same class of error for the third radius: the table says 26.5.

### How the table is actually built

Seven lazily-initialised statics, each one function: `adrp/ldr` a key, call the allocator, then
assemble each double with `mov x8, #imm` + `movk x8, #imm, lsl #48` + `fmov dN, x8`, and store the
result. **The numbers are in the instructions, which is why every `__data` scan missed them.**

| slot | d0 | d1 (period, s) | d2 (radius, pt) |
|---|---|---|---|
| 0x1c0 | 1.0 | 465.0 | 21.0 |
| 0x1c8 | 1.0 | 300.0 | 40.0 |
| **0x1d0** | 1.0 | **194.0** | **24.0** |
| **0x1e0** | 1.0 | **158.0** | **25.0** |
| **0x1f0** | 1.0 | **288.0** | **26.5** |
| 0x1f8 | 1.0 | 300.0 | 40.0 |
| 0x200 | 2.0 | 500.0 | 40.0 |

The three bold rows are the live three-layer set (radii increase monotonically 24 -> 25 -> 26.5,
matching "deeper layers slightly blurrier"); 0x1c0 and 0x1c8/0x1f8/0x200 are the wide/compact
variants. `BackdropTuning.layerPeriods` is now `[194.0, 158.0, 288.0]` and `layerBlurRadii`
`[24, 25, 26.5]`.

### The wash tuples, verbatim

Two of the seven slots are not geometry. They pass four values:

```
0x8b0a9c-b0:  s0 = 0x3EB33333 = 0.35f   d1 = 0.0   s2 = 0.25   s3 = 1.0
0x8b0b38-4c:  s0 = 1.0                  d1 = 0.0   s2 = 0.35   s3 = 1.0
```

Both variants put **0.0 in the second slot**. With the uniform order
`(saturation, whiteScrimAlpha, blackScrimAlpha, ...)` that is `whiteScrimAlpha = 0.0` in both, and
the two variants differ as `(sat 0.35, black 0.25)` vs `(sat 1.0, black 0.35)`. Live path now uses
the first: `saturation = 0.35`, `whiteScrim = 0.0`, `blackScrim = 0.25` — all three decoded, and the
0.65 that had been measured by eye is gone.

### The honest lesson from this round

The previous "no-guessing audit" classified values as DECODED while citing addresses that did not
resolve to them. Two of the three periods and one of the three radii were wrong **and had been
wrong for several rounds** — `152.75` and `180` were not Apple's numbers at all. Reading a value
out of the binary is not the same as reading it out of a *note about* the binary; the citation has
to be re-read with the same care as the value.


---

## ROUND 26 — THE COMPOSITE RENDERER'S FRAME, READ IN MACHINE CODE

Found by decompiling `MusicApplication` (Ghidra, `DumpAt`) **and** re-reading every claim
against raw instructions (`otool -tv`, then a manual `fmov`-immediate decoder). Everything
below is an instruction sequence with an address, not an inference.

The class is `ShaderFallbackKit.Backdrop.CompositeRenderer`. Its per-frame entry is
`draw(in:)` @ `0x8c6740`, which forwards to `drawInMTKView:` @ `0x8bcf60`.

### 26.1 The blur law, three levels deep

**(a) The factor — `0x8c688c`-`0x8c68b4`**

```
008c688c  ldr   s0, [x20, #0x190]        ; calculator.blurAmount  (a smoothed f32)
008c6890  mov   w8, #0x8000
008c6894  movk  w8, #0x4444, lsl #16     ; w8 = 0x44448000
008c6898  fmov  s1, w8                   ; s1 = 786.0f   <-- the divisor
008c689c  fdiv  s0, s0, s1               ; blurRadiusFactor = blurAmount / 786
008c68b0  str   s0, [x8]                 ; renderer.blurRadiusFactor
008c68b4  strb  wzr, [x8, #0x4]          ; ...and its "already in points" flag := false
```

`786.0f` is built from two register immediates, which is why a data-segment scan for
`786.0` finds nothing: the constant lives in the instructions.
(An earlier round claimed this divisor was reachable as a `{Float, Bool}` config slot number
and that no store wrote it. Both were wrong — it is a code immediate, and the flag is
*cleared* here every frame, so the branch below always runs.)

**(b) The radius — `0x8c11a8`-`0x8c11a4`** (this is the site the docs previously quoted as `max`)

```
008c117c  ldr   s0, [x8]                 ; blurRadiusFactor
008c118c  ldp   d1, d2, [x20, #0x20]     ; renderer.outWidth, renderer.outHeight
008c1190  fcmp  d2, d1
008c1194  fcsel d1, d2, d1, mi           ; d1 = min(outWidth, outHeight)   <-- MIN
008c1198  fcvt  s1, d1
008c119c  fmul  s0, s0, s1               ; blurRadius = factor * min(w, h)
008c11a0  str   s0, [x20, #0x18]         ; renderer.blurRadius
008c11a4  bl    0x8bf79c                 ; rebuild the MPS blur
```

The earlier note ("`factor * float(max(w,h))`") is corrected: **it is the minimum**, read off
`fcsel d1, d2, d1, mi`.

**(c) The sigma — `FUN_008bf79c`**

```
fVar7 = renderer.blurRadius                        ; f32
fVar8 = fVar7 / (4.0 / (float)renderer.<dbl+0x30>) ; = radius * scale / 4.0
blur  = MPSImageGaussianBlur(device, sigma: fVar8) ; rebuilt only when sigma changes
```

So our `sigma = radius * displayScale / 4` is **the same shape as Apple's** — but Apple's
`radius` is `factor * min(w, h)`, i.e. a fraction of the render size, not one of the decoded
config-table radii. That is the difference between a recognisable blurred cover and soft
regional colour.

**(d) Where the blur sits.** The MPS encode is issued **inside pass 2, after the 3-instance
draw** (`FUN_008becc8`: `drawIndexedPrimitives(… instanceCount 3)` then
`encodeToCommandBuffer:sourceTexture:`). Apple blurs the *rotated* output; we blur the source
artwork. Different order, visible result.

### 26.2 The easing law: smoothstep

`0x8c7408`-`0x8c7418`, in the integrator that animates the calculator's fields:

```
clamp:   ldr d1,a ; ldr d2,b ; ldr d3,c
         fsub d1,d1,d2 ; fdiv d1,d1,d3        ; t = (a - b) / c
         fcmp d1,#0.0 ; fcsel d2,d1,d2,ge     ; max(t, 0)
         fmov d3,#1.0 ; fcmp d1,d3 ; fcsel d1,d2,d3,mi   ; min(t, 1)
curve:   fmul d2,d1,d1       ; t*t
         fadd d1,d1,d1       ; 2t
         fmov d3,#3.0
         fsub d1,d3,d1       ; 3 - 2t
         fmul d1,d2,d1       ; t*t*(3 - 2t)   <-- SMOOTHSTEP
```

and then, applied to field after field:

```
field = (target - field) * alpha + field
```

### 26.3 Every animated uniform is a smoothed lerp

Fields lerped with that alpha, target on the right (targets live in a parallel struct off `x8`):

| calculator field | uniform offset | target |
|---|---|---|
| `0x180` (vec2) | — | `x8+0x0c` |
| `0x188` | — | `0x1b8` |
| `0x158` | `0x148` | `0x1c0` |
| `0x168` (vec2) | `0x158` | `0x1e0` |
| **`0x190` (vec2)** | — (**the blur field**) | `x8+0x2c` |
| `0x198` | `0x188` (carried to `0x154` next frame) | `0x1d8` |

`0x190` being a lerped value is why no literal blur amount exists anywhere: it is *animated
state*, and `786` normalises it into the `factor` the renderer consumes.

### 26.4 The crossfade

```
008c11a8  fadd  s0, s8, s8               ; 2 * dt
008c11b4  ldr   s1, [x21, crossfadeDuration]
008c11b8  fdiv  s0, s0, s1               ; 2*dt / duration
008c11c8  fadd  s0, s0, mix              ; + current mix
008c11cc  fmov  s1, #1.0
008c11d4  fcsel mix, s1, s0, gt          ; min(..., 1.0)
008c11d8  str   mix, [x21, <mix slot>]
```

Ours ramped at `dt/duration`, i.e. **half Apple's rate**. Fixed this round.

### 26.5 The frame graph, by name

`drawInMTKView:` @ `0x8bcf60`, with the tick pinned to `0x3c888889` (= `1/60f`):

| # | function | identity (its own log string / draw call) | output |
|---|---|---|---|
| 1 | `FUN_008be55c` | "could not encode **texture blender**" — 2 fragment textures, `instanceCount 1`; blits `copyFromTexture:toTexture:` when flag `+0x68` is set | `renderers[0].+0x28` |
| 2 | `FUN_008becc8` | "could not encode **rotating artwork**" — `instanceCount 3`, fragment texture `+0x98`; then `FUN_008c00d8` (texture blender #2) and the **MPS gaussian** | `renderers[1].+0xa8` |
| 3 | `FUN_008bd660` | final composite, one triangle, indexCount from a Swift array | the drawable |

Handoffs, verbatim from `draw`:
`renderers[1].+0x98 = renderers[0].+0x28`, then `renderers[2].+0x20 = renderers[1].+0xa8`.

Pass 3 picks between **two** vertex-buffer/index-buffer pairs (`+0x38`/`+0x40`/index `+0x30`
vs `+0x58`/`+0x60`/index `+0x50`) on the same `+0x68` flag that pass 1 blits on. That is the
"two algorithms" guess made concrete: two geometry sets + two pipelines, not two maths paths.

### 26.6 The uniform source object

```
008c687c  add  x0, x22, <incomingUniforms>
008c6880  add  x1, x20, #0x10            ; calculator + 0x10
008c6884  mov  w2, #0x170                ; 368 bytes
008c6888  bl   _memmove
```

The 368-byte `Uniforms` block **is the calculator's field block at `+0x10`**. The calculator
owns it, the renderer copies it. Also carried: `pinchWarpMix = calculator.+0x158`
(`0x8c685c`), and `spectrumAnalysis.+0x40 = (float)config.+0x10` (`0x8c6850`, an `ldr d0` +
`fcvt s0,d0` pair — a **double** in the config, truncated to f32).

### 26.7 `drawableSizeWillChange:` @ `0x8bcdc8`

```
ar = w / h
if (ar >= 1) { x = 1.0;      y = ar }    else { x = 1/ar;  y = 1.0 }
uniforms.+0x10 = (x, 0, 0, y)            ; aspect diagonal
uniforms.+0x30 = (0, 0, 1, 0) \_ read from __TEXT 0xb34e00 / 0xb34e08 / 0xb34e10 / 0xb34e18
uniforms.+0x40 = (0, 0, 0, 1) /
landscape = renderer[1].height < renderer[1].width     ; fcmp on the two doubles
environment = landscape ? (2.4, 120.0) : (2.0, 85.0)   ; XOR-mask select, 0xb35b98 / 0xb35b90
```

A third variant sits at `0xb35b88` = `(2.4, 160.0)`. These are real, orientation-selected
config pairs — previously unknown, now read off `__TEXT`.

`FUN_008bec38` is the size propagator: it compares the incoming `(w, h)` against the stored
pair and, when they differ, rebuilds (`FUN_008bf5c0`, `FUN_008bf79c`) and pushes the new size
to `renderers[2]` (`+0x18`/`+0x20`) before rebuilding again (`FUN_008bf93c`).

### 26.8 Raster sizes, decoded

* `FUN_008bf93c` — `texture2DDescriptorWithPixelFormat(renderer.+0x10, width >> 2, height >> 2, mipmapped: 0)`.
  The `/4` raster is Apple's, not a choice.
* `FUN_008bf5c0` — the sibling builder at full size (with a round-toward-zero adjust), pixel
  format from `+0x10`.
* `0x8c1230` — `mov w8, #0x40800000` = **4.0f**, stored into `uniforms.+0x14c`. The
  downsample constant, in code.

### 26.9 What this round changed in our code

1. `BackdropTimingFunction.smoothstep` — Apple's curve, computed exactly as `0x8c7408` does
   (`t*t*(3 - 2t)`), and made the default. The engine used a CA bezier because the *existence*
   of a timing function was decoded but its identity was not; it is now decoded.
2. Crossfade rate corrected to `2*dt/duration`.

Build verified (`xcodebuild … BUILD SUCCEEDED`); not yet deployed to the device this round.

### 26.10 Still open

* Who writes `calculator.+0x190`'s **target** (the value the lerp moves toward). The field is
  smoothed state; its target comes from the parallel struct off `x8` at `x8+0x2c`, and `x8`'s
  origin has not been resolved. Until it is, the blur *magnitude* cannot be computed, only the
  law that consumes it.
* `uniforms.+0x140` = `objc_msgSend(calculator.<object @0xac0>, <selref 0xd9f1f8>, mix)` — a
  mix-dependent value. The selref is a chained-fixup entry and did not resolve by direct read.
* The two geometry/index-buffer pairs behind the `+0x68` flag (pinch vs steady) have not been
  read byte-for-byte.


---

## ROUND 27 — THE SUBSYSTEM'S OWN FIELD TABLE (reflection metadata)

`strings` on `MusicApplication` yields only **five** nested types in the whole backdrop
subsystem — the class set is closed:

```
ShaderFallbackKit.Backdrop.TexturePan
ShaderFallbackKit.Backdrop.PinchRenderer
ShaderFallbackKit.Backdrop.TextureBlender
ShaderFallbackKit.Backdrop.CompositeRenderer
ShaderFallbackKit.Backdrop.RotatingArtworkRenderer
```

So `CompositeRenderer.renderers` is **TextureBlender → RotatingArtworkRenderer → PinchRenderer**,
in the same order the three encode functions are called. Nothing else exists. The field-name
strings sit contiguously after `ShaderFallbackKit/BackdropRenderer.swift` (offset found at
string line 98671), and they name the properties directly. This is metadata, not inference:
the *names* are byte-exact; only the offset→name mapping below is inferred from blob order.

### 27.1 `PinchRenderer`
`useMask`, `texture`, **`wideMesh`**, **`compactMesh`**, **`isWide`**, `pipelineState`,
`$__lazy_storage_$_pipelineDescriptor`, `colorPixelFormat`, `outputSize`, `displayScale`,
`context`, `vertices`, `indices`, `vertexBuffer`, `indexBuffer`, `renderPassDescriptor`,
`pan`, `blur`.

→ The "two geometry sets and two pipelines" behind flag `+0x68` are **`wideMesh` vs
`compactMesh`**, selected by **`isWide`** — which is exactly the `bVar8 = (height < width)`
comparison computed in `drawableSizeWillChange:` (`FUN_008bcdc8`). A portrait phone gets the
compact mesh, landscape the wide one. `useMask` is what switches `mask_pinch_fragment` on.

### 27.2 `TextureBlender`
`outputSize`, `outputTexture`, `sourceTexture`, **`blitToDest`**, `destTexture`.

→ The `+0x68` flag that gated `copyFromTexture:toTexture:` is a named property, `blitToDest`.

### 27.3 `CompositeRenderer`
`placeholderColor`, **`crossfadeTimingFunction`**, `warpTimingSpeed`, `textureTransitionMix`,
`pinchWarpMix`, `pinchMix`, `uniforms`, `incomingUniforms`, `spectrumAnalysis`, `aspectRatio`,
`renderers`, `blurRadiusFactor`.

→ **`placeholderColor` is the clear colour** that fills where no rotated quad reaches — the
open question from ROUND 26. It is a stored property, so it is a value we can read once the
`__DATA` half is available; we no longer have to guess that it is black.
→ `crossfadeTimingFunction` exists as a property, which is the field ROUND 26 proved is used
as a **smoothstep**.

### 27.4 `ShaderFallback` (the owner)
`isPaused`, `metalView`, `calculator`, `reduceMotionObserver`, `powerStateObserver`,
`thermalLevelObserver`, `isHighContrastEnabled`, `isReduceMotionEnabled`,
`isLowPowerModeEnabled`, `thermalLevel`.

→ The backdrop **degrades on low-power and thermal pressure** and honours Reduce Motion and
High Contrast. We model none of this.

### 27.5 The calculator — `ShaderFallback.Calculator` (private nested struct)

```
speed, speedForPan, speedForXPan, warpMix
bassAmount, saturationAmount, YPanAmount, XPanAmount
goalSpeed, goalSpeedForPan, goalSpeedForXPan, goalWarpMix, goalBlurRadius
goalBassAmount, goalSaturationAmount, goalWhiteScrim, goalBlackScrim
totalTimeElapsed, totalTimeElapsedForPan, totalTimeElapsedForXPan
deltaTime, deltaTimeForPan, deltaTimeForXPan
lastUpdateTime, currentTime, elapsedTime, transtionStartTime
lfoBlur, lfoWarp, lfoBass, lfoMid, lfoHi
transitionDuration
```

Three findings fall straight out:

1. **`goalBlurRadius` is the target of the ROUND 26 `0x190` lerp.** The blur is not a tuned
   constant at all: it is a smoothed current value chasing a *goal*, and the goal list is
   `goalBlurRadius`, `goalWarpMix`, `goalBassAmount`, `goalSaturationAmount`, `goalWhiteScrim`,
   `goalBlackScrim`. So the entire uniform block is a set of **current/goal pairs**.
2. **`lfoBlur`, `lfoWarp`, `lfoBass`, `lfoMid`, `lfoHi` are LFOs.** There is a whole oscillation
   layer we have never had — five oscillators on blur, warp and three audio bands. That is the
   mechanism behind the constant slow drift, and it explains why a static frame never matched.
3. **There is a two-axis pan subsystem** (`speedForPan`, `speedForXPan`, `goalSpeedForPan`,
   `goalSpeedForXPan`, `YPanAmount`, `XPanAmount`, `totalTimeElapsedForPan`,
   `totalTimeElapsedForXPan`, `deltaTimeForPan`, `deltaTimeForXPan`) with its own integrators
   and its own elapsed clocks — matching `RotatingArtworkRenderer.pan` and `TexturePan`.

The transition is likewise explicit: `transitionDuration`, `transtionStartTime` (sic),
`elapsedTime` — a crossfade measured from a start timestamp, not an accumulator (the
accumulator at `0x8c11a8` is the *normalised* variant of the same thing).

### 27.6 `SpectrumAnalysis`
`analyzer`, `$__lazy_storage_$_spectrumObserver`, `delayCount`, `delayedReports`, `power`,
`intensity`, `target`, `recentSamples`, `ramp`.

→ Audio-reactive state with its own **target + ramp + recentSamples** smoothing, and delayed
reports. `SpectrumAnalysis.+0x40` (set from `config.+0x10` as a double, ROUND 26) is inside
this block.

### 27.7 Meshes are generated, not authored

The source-file string beside the type table is **`ShaderFallbackKit/VertexMap+UniqueMeshes.swift`**.
`wideMesh`/`compactMesh` are produced from a *vertex map*, which is why no vertex data appears
in `__DATA` as a literal mesh and why the quad extent has resisted direct reads.

### 27.8 Pipeline and label inventory (verbatim)

```
rotation_fragment                     Offscreen Rotation and Blur Pipeline
blended_fragment                      Rotating texture + blur offscreen draw
mask_pinch_fragment                   Display Buffer Pinch Mesh Pipeline
                                      Mesh display buffer draw
```

### 27.9 Open, now much narrower

* `placeholderColor`'s **value** (needs the `__DATA` half of the image).
* `wideMesh`/`compactMesh` **geometry** — generated by the vertex map.
* The LFO and pan **rates** (`lfoBlur` etc. targets/curves) — the fields are named, the maths
  is in the calculator's update function, which is the next thing to decompile in full.


---

## ROUND 28 — CONSTANT MINING: THE VALUES THAT ARE NOT IN `__DATA`

Method: scan `/tmp/amr_tv.txt` for every float assembled from `mov`/`movk` register
immediates followed by `fmov sN, wM`, then attribute each to its address. This finds constants
that no data-segment scan can, because they live inside instructions. (The first pass of my
scanner mis-assembled two of them — it reported `114048.0`/`128768.0` where the instructions
give `3500.0`/`24000.0`. Values below are hand-decoded from the hex, not taken from the
scanner.)

### 28.1 **Correction to ROUND 26: the crossfade curve is a bezier, not a smoothstep**

`FUN_008bbaa0`-region, verbatim:

```
0x8bbab8  ldr  x0, [x8, #0x5f0]        ; _OBJC_CLASS_$_CAMediaTimingFunction
0x8bbabc  bl   _objc_allocWithZone
0x8bbac8  mov  w8, #0x999a
0x8bbacc  movk w8, #0x3e99, lsl #16    ; 0x3e99999a = 0.3f
0x8bbad0  fmov s2, w8
0x8bbad4  movi d0, #0
0x8bbad8  movi d1, #0
0x8bbadc  fmov s3, #1.0
0x8bbae0  bl   objc_msgSend            ; +[CAMediaTimingFunction functionWithControlPoints::::]
0x8bbae4  str  x0, [x19, x20]          ; field-offset slot 0xac0
```

Control points **(0, 0, 0.3, 1)** — a custom ease-out. Two things follow:

* ROUND 26's `uniforms.+0x140 = objc_msgSend(calculator[0xac0], <selref 0xd9f1f8>, mix)` is
  **this object**: `uniforms.+0x140` is the crossfade mix passed through the stored timing
  function. The unresolved selector was the curve solve, and the object was
  `crossfadeTimingFunction` — a name the ROUND 27 field table already listed.
* ROUND 26 set the *crossfade* to the smoothstep. That was one curve applied to the wrong
  stage. **Corrected**: crossfade = `CAMediaTimingFunction(0, 0, 0.3, 1)`; the smoothstep
  remains the goal-lerp alpha, which is where `0x8c7408` actually lives.

### 28.2 The spectrum's frequency bands

`0x8c2428`-`0x8c2474`, three two-float constructor calls in sequence:

```
0x8c2428  mov w8,#0x43960000 ; fmov s8, w8   ; 300.0f
0x8c2430  fmov s0, #20.0  ; fmov s1, s8      -> call(20.0, 300.0)
0x8c2440  mov w8,#0xc000 ; movk w8,#0x455a,lsl#16  ; 0x455ac000 ≈ 3500.0f
0x8c2450  fmov s0, s8 (300)                   -> call(300.0, 3500.0)
0x8c2460  mov w8,#0x8000 ; movk w8,#0x46bb,lsl#16  ; 0x46bb8000 = 24000.0f
0x8c2470  fmov s0, s9 (3500)                  -> call(3500.0, 24000.0)
```

So the analyser's bands are **20 / 300 / 3500 / 24000 Hz** — bass below 300, mid 300-3500,
high 3500-24000, over the full audible span. These are exactly the three bands the
calculator's `lfoBass` / `lfoMid` / `lfoHi` oscillate.

### 28.3 The spectrum's intensity law

`0x8c2770`-`0x8c27b0`:

```
0x8c2770  bl    _log10f
0x8c2774  fmov  s1, #20.0
0x8c2778  fmul  s0, s0, s1              ; 20 * log10(power)      <-- dB
0x8c2788  mov   w8, #0x42f00000         ; 120.0f
0x8c2790  fdiv.4s v2, v2, v3            ; /120, four lanes
0x8c2798  fdiv  s1, s1, s3              ; /120
0x8c27a8  fmaxnm.4s v0, v2, #0
0x8c27b0  fminnm.4s v0, v0, #1
```

**`intensity = clamp01(20 * log10(power) / 120)`** — decibels normalised against a 120 dB
full scale, clamped. That is the audio-reactive curve, and it is what feeds the vertex shader's
`1 + 0.35*mix(spectrum.x, spectrum.y, 0.1)^2`. Our synthetic spectrum envelope can now be
replaced by this law exactly.

### 28.4 Other values confirmed in code

| address | value | note |
|---|---|---|
| `0x8bcfe0` | `0.016666668f` | the `1/60` tick, as an immediate (matches `0x3c888889` passed at `0x8bcf60`) |
| `0x8b0aa4`, `0x8b0b40` | `0.35f` | the wash saturation, both variants |
| `0x8c6898` | `786.0f` | the blur divisor (ROUND 26) |
| `0x8c2794` | `120.0f` | same 120 as the landscape `environment` pair and as the dB scale |
| `0x88a300`, `0x93e9f4`, `0x93f018`, `0x93f8c8`, `0x940098` | `0.33f` | paired 1:2 with `0.67f` at each neighbouring site — a (0.33, 0.67) weight pair, five independent uses |

### 28.5 Code changes this round

`BackdropTimingFunction.custom` added with the decoded control points `(0, 0, 0.3, 1)` and made
the default for the crossfade; `.smoothstep` is retained for the goal-lerp easing. Build
verified (`BUILD SUCCEEDED`).

### 28.6 The (0.33, 0.67) pair — unresolved

Five sites, each storing the pair adjacently (`0x88a300`/`0x88a30c`, `0x93e9f4`/`0x93ea00`,
`0x93f018`/`0x93f024`, `0x93f8c8`/`0x93f8d4`, `0x940098`/`0x9400a4`). All outside the backdrop
range, so probably a different subsystem, but the 2:1 ratio and exact repetition make it a
shared weight pair worth identifying if those addresses turn out to be reachable from the
backdrop path.


---

## ROUND 29 — VERIFICATION PASS, ONE RETRACTION, AND THE SELECTOR DECODER

### 29.1 The selector decoder (this is the unlock)

Every earlier round concluded that names could not be tied to code, because the pointer slots
in `__objc_selrefs` hold values like `0x8000000ad1bfe` rather than a plain address. That
conclusion was wrong in an important way. **Mask bit 51 and the C-string address falls out:**

```python
v = u64(slot)
target = v & 0x7FFFFFFFFFFFF      # -> 0xad1bfe
name   = cstring(target)          # -> "_solveForInput:"
```

Validated on four independent slots, all consistent with their call sites:

| selref slot | resolves to | where it is used |
|---|---|---|
| `0xd9f1f8` | `_solveForInput:` | `uniforms.+0x140 = [<timing function> _solveForInput: mix]` |
| `0xd9dec0` | `initWithControlPoints::::` | the `CAMediaTimingFunction` construction |
| `0xda2488` | `addFrequencyBand:` | the three float-pair calls |
| `0xda2520` | `powerLevel` | the function containing `_log10f` |

ROUND 22's claim that name -> code is impossible holds for **property** names (they exist only
in `__swift5_fieldmd`, which no code references). It does **not** hold for **selectors**: every
objc_msgSend site in the image can now be named. That is what verified the rest of this round.

### 29.2 RETRACTION — the `(0.33, 0.67)` "weight pair" was false

ROUND 28 §28.6 reported five sites storing `0.33`/`0.67` adjacently as a shared weight pair.
That reading was wrong. Both instructions at each site are:

```
adrp x8, 0xd9d000 ; ldr x1, [x8, #0xec0]   ; slot 0xd9dec0 = initWithControlPoints::::
mov  w8, #0xf5c3 ; movk w8, #0x3ea8, lsl #16 ; fmov s0, w8   ; 0x3ea8f5c3 = 0.33
mov  w8, #0x851f ; movk w8, #0x3f2b, lsl #16 ; fmov s2, w8   ; 0x3f2b851f = 0.67
movi d1, #0 ; fmov s3, #1.0
bl   objc_msgSend
```

They are the four control points of a timing function: **`(0.33, 0, 0.67, 1)`**, the standard
ease-in-out bezier — a sibling of the crossfade's `(0, 0, 0.3, 1)`. Not weights, and no
weighting mechanism for the layers exists anywhere. **The jackpot is withdrawn.**

Note the sites (`0x88a300`, `0x93e9f4`, `0x93f018`, `0x93f8c8`, `0x940098`) are all outside the
backdrop's code range, so this second timing function **cannot** be attributed to the backdrop's
`warpTimingFunction` / `modeTimingFunction`. We therefore leave those alone rather than wire a
curve we cannot place.

### 29.3 Verified, with evidence

| claim | verification |
|---|---|
| crossfade timing function is `CAMediaTimingFunction(0, 0, 0.3, 1)` | `initWithControlPoints::::` selector + control points in `d0..d3` at `0x8bbac8-0x8bbae0` |
| that curve is applied to the crossfade mix | `_solveForInput:` at the `uniforms.+0x140` write |
| bands are 20 / 300 / 3500 / 24000 Hz | receiver is `_OBJC_CLASS_$_MPCAudioSpectrumObserver` (`0x8c2408`), method is `addFrequencyBand:` called three times |
| `intensity = clamp01(20*log10(powerLevel)/120)` | function head `0x8c262c` reads `powerLevel`, calls `_log10f`, multiplies by `20.0f`, divides by `0x42f00000` (120.0f), clamps |
| the tick is `1/60` | `mov w8,#0x8889 ; movk w8,#0x3c88,lsl#16` = `0x3c888889` at `0x8bcfe0`, immediately `bl 0x8c10f0` |

### 29.4 Method-name corrections to earlier rounds

* ROUND 26 wrote `uniforms.+0x140 = objc_msgSend(calculator[0xac0], <selref 0xd9f1f8>, mix)`
  and listed the selector as unresolved. It is `-_solveForInput:`.
* ROUND 28 §28.1 labelled the constructor `+functionWithControlPoints::::`. The instructions
  show `_objc_allocWithZone` **then** an instance `objc_msgSend`, so it is the instance
  initialiser `-initWithControlPoints::::`. The control points themselves were right.


---

## ROUND 30 — THE SELECTOR SWEEP: 25 CLASSES, 147 SELECTORS, AND TWO RETRACTIONS

Method: walk the backdrop's code range (`0x8b0000`-`0x8c8000`), pair every `adrp`+`ldr x1`
against the `__objc_selrefs` slot it names, resolve each slot with the ROUND 29 decoder, and
collect the `_OBJC_CLASS_$_` literal-pool references. This is the first complete method-level
inventory of the subsystem.

### 30.1 The `0x1c0`-`0x200` "config table" is a TIMING-PARAMETER cluster

ROUND 25 called those globals a geometric config table and read per-layer periods and radii out
of them. They are not a table of geometry. The cluster at `0x8b09a0`-`0x8b0c80` is eight
lazily-built **`UISpringTimingParameters`** plus three **`CAMediaTimingFunction`s**, each stored
into a global on page `0xe1e000`:

```
selector slot 0xda2068 = initWithMass:stiffness:damping:initialVelocity:   (verified)
  0x8b09a4  (1, 465,  21, 0, 0)
  0x8b09f4  (1, 300, 300, 0, 0)
  0x8b0a48  (1, 194,  24, 0, 0)   -> global 0xe1e1d0
  0x8b0ae4  (1, 158,  25, 0, 0)   -> global 0xe1e1e0
  0x8b0b80  (1,   ?, 416, 0, 0)
  0x8b0bd4  (1, 300, 300, 0, 0)
  0x8b0c28  (2, 500, 500, 0, 0)
  0x8b0c7c  (1, 300, 300, 0, 0)

selector slot 0xd9dec0 = initWithControlPoints::::                        (verified)
  0x8b0a98  (0.35, 0, 0.25, 1)    -> global 0xe1e1d8
  0x8b0b18  (1.00, 0, 0.35, 1)    -> global 0xe1e1e8
  0x8bbac4  (0.00, 0, 0.30, 1)    -> CompositeRenderer.crossfadeTimingFunction (slot 0xac0)
```

### 30.2 RETRACTION #1 — the "wash tuple" is a timing function's control points

ROUND 25 decoded `(0.35, 0.0, 0.25, 1.0)` at `0x8b0a9c` as a wash tuple
`(saturation, whiteScrimAlpha, blackScrimAlpha, ...)`, and `(1.0, 0.0, 0.35, 1.0)` at `0x8b0b38`
as its variant. Those instructions are the arguments of `initWithControlPoints::::` — the two
sites above. Consequences:

* `BackdropTuning.saturation == 0.35` has **no source**. It is unsourced tuning.
* `BackdropTuning.blackScrim == 0.25` likewise.
* `BackdropTuning.treatmentColorRange == (0.25, 1.0)` likewise. The **mechanism** stands
  (`material_treated_fragment` really clamps into `colorRange`, byte-identical in three
  libraries), but the numbers are not Apple's.

All three are retained as-is because rebuilding the look would be a guess in the other
direction; their comments in `BackdropEngine.swift` now say **unsourced** instead of DECODED.

### 30.3 RETRACTION #2 — `layerPeriods` are a spring's stiffness and damping

The same mis-reading put `194 / 158 / 288` into pass 1 as rotation periods, citing slots
`0x1d0` / `0x1e0` / `0x1f0`. `0x1d0` and `0x1e0` are the two spring constructions above:
`194` is a **stiffness**, `24` its **damping**; `158` a stiffness, `25` its damping. And `288`
is not in the cluster at all — the values there are `465 / 300 / 194 / 158 / 416 / 500`.

**No rotation period has ever been read out of the binary.** The comment in `BackdropEngine.swift`
now says so. (An aside I caught on myself mid-round: I briefly decoded `0x4068400000000000` as
192.0 by dropping the `mov x8,#0x400000000000` half. It is 194.0. The doc's 194 stands.)

### 30.4 The pinch mesh is a `CAMeshTransform`

Classes referenced in the range include `CAMeshTransform`, used via

```
initWithVertexCount:vertices:faceCount:faces:depthNormalization:
subdividedMesh            vertexAtIndex:      vertexCount
faceCount                 faceAtIndex:
```

So `PinchRenderer.wideMesh` / `.compactMesh` are Core Animation **mesh transforms** built from a
vertex array plus a face list, then **subdivided** for smoothing. They are not Metal buffers,
which is why no vertex data was ever found in `__DATA` and why `VertexMap+UniqueMeshes.swift`
generates them.

### 30.5 The animation layer: property animators, springs and keyframes

```
UIViewPropertyAnimator            x6      initWithDuration:timingParameters:   x7
UISpringTimingParameters          x8      initWithMass:stiffness:damping:initialVelocity:
UICubicTimingParameters           x6      initWithControlPoint1:controlPoint2:
CAKeyframeAnimation               x1      values / stops / amplitudes / setKeyPath:
                                         addAnimations: / addCompletion: / startAnimationAfterDelay:
```

So the "goal" chasing is a **`UIViewPropertyAnimator` driven by spring timing parameters**, and
the slow drift rides a **`CAKeyframeAnimation` with explicit `values`, `stops` and `amplitudes`**.
That is the concrete mechanism behind `goalBlurRadius` / `goalWarpMix` / `lfoBlur`.

### 30.6 The audio path is two-stage

```
MPCAudioSpectrumObserver   addFrequencyBand: x3, unregisterObserver:
MRUWaveformData            numberOfBands, averagePowerOfFrequencyBandAtIndex:frequencyBand:,
                           powerLevel, setOnUpdate:
```

The bands are registered on an `MPCAudioSpectrumObserver` (20 / 300 / 3500 / 24000 Hz, ROUND 28)
and the values are then read per band from `MRUWaveformData`, whose `powerLevel` feeds the
`20*log10/120` law. Our engine's synthetic envelope skips both stages.

### 30.7 Other inventory worth having

* `MTLVertexDescriptor` with `layouts` / `setStride:` / `setFormat:` / `setOffset:` /
  `setBufferIndex:` — the vertex struct layout is declared, so it is readable.
* `setClearColor:` x3 — the clear colours (the `placeholderColor` question).
* `setPreferredFramesPerSecond:` x3 — the view's rate is set explicitly.
* `thermalState` x2, `isLowPowerModeEnabled` x2, `accessibilityContrast` x2, `processInfo` x4 —
  the degradation gates, confirmed in this range.
* `MTKTextureLoader` + `newTextureWithCGImage:options:` and `replaceRegion:mipmapLevel:withBytes:bytesPerRow:`
  — the artwork upload path.
* `newDefaultLibraryWithBundle:error:`, `newFunctionWithName:` x2, `supportsFamily:`,
  `setStorageMode:`, `setLoadAction:`, `setStoreAction:`.

### 30.8 Still unplaced

`(0.33, 0, 0.67, 1)` (ROUND 29) and the `(1, ?, 416)` spring: neither site is attributable yet.


---

## ROUND 31 — CORRECTING MY OWN RETRACTION (the digits were right, the labels were wrong)

### 31.1 What happened

ROUND 30 retracted `layerPeriods` on the grounds that the cluster's values are
`465 / 300 / 194 / 158 / 416 / 500` and that `288` is not in it. **That was wrong, and the
cause is my own scanner.** The `mov`/`movk` assembler ORs any same-register immediate within a
short window, so it picked up stray halves and produced `416`, `424`, `500/500`, `300/300`,
and `110` for `52`. Hand-decoding each site from the raw instructions, with the `mov` half
included, gives the table below — and it matches ROUND 25's digits **exactly**.

This is the third time this project has produced a false value by trusting an assembly step
instead of the instruction pair. The rule stands: decode each constant by hand from its
`mov`+`movk` pair, never from a scanner's total.

### 31.2 The eight springs, hand-decoded

```
0x8b0994  mass 1  stiffness 465  damping  21   -> cached in global 0xe1e1c0
0x8b09f4  mass 1  stiffness 300  damping  40   -> 0xe1e1c8
0x8b0a48  mass 1  stiffness 194  damping  24   -> 0xe1e1d0
0x8b0ae4  mass 1  stiffness 158  damping  25   -> 0xe1e1e0
0x8b0b80  mass 1  stiffness 288  damping  26.5 -> 0xe1e1f0
0x8b0bd4  mass 1  stiffness 300  damping  40   -> 0xe1e1f8
0x8b0c28  mass 2  stiffness 500  damping  40   -> 0xe1e200
0x8b0c7c  mass 1  stiffness 300  damping  40   -> 0xe1e208
```

`500/40` at mass 2, and `300/40` three times, are the wide/compact families; `194/24`,
`158/25`, `288/26.5` are one family of three. All eight are
`[[UISpringTimingParameters alloc] initWithMass:stiffness:damping:initialVelocity:]`
(slot `0xda2068`), whose `initialVelocity` is `(0, 0)` in every case.

### 31.3 What remains true from ROUND 30

* These are **timing parameters**, not geometry. The slot numbers used in ROUND 25
  (`0x1c0`-`0x200`) are the globals these objects are cached in, not a config table.
* So `layerPeriods = [194, 158, 288]` is still **unsourced as a rotation period**. Apple
  cannot be feeding a spring's stiffness into `models[].timeScale`; the digits are simply
  borrowed from a spring family. The rotation period is still unknown.
* The `saturation 0.35` / `blackScrim 0.25` / `treatmentColorRange (0.25, 1.0)` retraction
  (ROUND 30 §30.2) is **unaffected** — those really are `initWithControlPoints::::`
  arguments, and that reading was verified by selector, not by a scanner.

### 31.4 A new, unattributed cluster

Three tiny functions, each returning a pair of doubles:

```
0x8b0950  (38.0, 38.0)
0x8b0960  (38.0, 78.0)
0x8b0978  (52.0, 52.0)
```

(`0x4043000000000000` = 38.0, `0x4053800000000000` = 78.0, `0x404a000000000000` = 52.0 —
note the scanner reported `110.0` for the third.) They sit immediately before the spring
cluster and return two doubles each, so they are most likely three `CGSize`-valued properties
of the backdrop — possibly the wide/compact placeholder sizes. Not yet attributable.

### 31.5 Code state

The `layerPeriods` comment still says **unsourced**, which is correct, and now carries the
accurate eight-spring table instead of my mis-assembled one. `saturation`, `blackScrim` and
`treatmentColorRange` carry the ROUND 30 wording, which stands.


---

## ROUND 32 — `reverse/verify_constants.py`: every constant, mechanically re-checked

Three false values have entered this log through the same failure mode: `152.75`, then
`114048/128768`, then `416/424/500-500`. Each came from a scanner that assembled a number out
of "any same-register immediate nearby". That is guessing with extra steps, so the promise
"every constant" is now a running command rather than a claim:

```
python3 reverse/verify_constants.py      # exit 0 == every documented constant reproduces
```

### 32.1 What it does instead

For `fmov dN, xM` / `fmov sN, wM` it walks **backwards** and collects every write to `xM`,
stopping at the first `mov`/`movz` that establishes it (movz zeroes what it does not set), then
applies the collected writes in **program order**, `movk` merging its 16-bit field. If the
register is written any other way (`add`, `ldr`, `orr`, an `adrp`, a call boundary), it reports
**UNKNOWN** rather than emitting a number.

### 32.2 Result

**39 claims, all reproduce, exit 0.** Included: the `786.0f` blur divisor, the `1/60` tick, the
`4.0f` downsample, the four spectrum band edges, the `20` and `120` of the dB law, the three
pair-returning functions `(38,38)`/`(38,78)`/`(52,52)`, all eight springs, all three timing
functions' control points including the `(0.33, 0, 0.67, 1)` pair, and the seven `__TEXT`
constants (the `environment` pairs and the uniform tail rows).

### 32.3 The tool caught two bugs in ITSELF first

Worth recording, because it is the whole point of the exercise:

1. A leftover check named `width == 1` (intended as "source register is 32-bit") was actually
   testing the **float register index**, so every double parked in `d0` or `d1` was truncated to
   32 bits and reported as `0`. Eight springs read as `0` until this was fixed.
2. The `__TEXT` comparison used a `1e-9` tolerance on f32 data, so `2.4f` "failed" against `2.4`.

Both were mine, both were silent, and both would have looked like evidence that the *claims*
were wrong. A verifier that cannot be wrong is not a verifier.

### 32.4 Scope — what this does NOT cover

Stated plainly so the command is not over-read:

* **Shader constants.** `0.076` / `0.166` / `0.0075` / `0.1` / the mask constants come from
  the metallib's IR literal pools, not from `MusicApplication` instructions. They need a
  separate extractor against the AIR text, and are not checked here.
* **Selector-resolved names.** `_solveForInput:`, `initWithControlPoints::::`,
  `addFrequencyBand:`, `initWithMass:stiffness:damping:initialVelocity:`, `powerLevel` were
  verified by the ROUND 29 decoder; this tool does not re-check them.
* **Absence claims** (e.g. "no rotation period exists in the binary") are not provable by a
  verifier of positive claims.
* **The periods/radii label.** The digits are confirmed; their *meaning* is not something a
  constant checker can settle.


---

## ROUND 33 — THE SHADER HALF IS NOW VERIFIED TOO, AND IT COST US THE AUDIO SCALE

### 33.1 Scope gap closed

ROUND 32 declared that shader constants were not covered. They are now, in the same command:

```
python3 reverse/verify_constants.py      # 44 claims, exit 0
```

LLVM prints AIR float constants as hex in two forms — `float 0x3FE6E2EB20000000` where the
hex is the **double** bit pattern of the value, and a bare `0x3F7EB851E0000000` operand where
the type is elided. `half 0xH34CD` is a 16-bit half pattern. Both are decoded exactly.

### 33.2 Verified

| function | constants |
|---|---|
| `rotation_vertex` | `0.1`, **`0.33`**, `2*pi` (0x401921FB6) |
| `rotation_fragment` | `0.0075`, `0.076`, `0.166`, `0.5`, `-0.5`, `0.3000488` (half fallback), BT.709: `0.2126` `0.7152` `0.0722` `0.7873` `0.2848` `0.9278` |
| `mask_pinch_fragment` | `0.001`, `0.05`, `0.11`, `0.4`, `0.42`, `0.6` |
| `mask` kernel | `0.05`, `1/6`, `1.02`, `2*pi` |
| `material_treated_fragment` (app's own copy) | BT.709 set only |

So the treatment matrix, the mask constants, the per-layer scrim fold `0.0075`, the contrast
`0.076` and the saturate `0.166` all reproduce. The half literal `0xH34CD` is the null-texture
fallback colour: `0.3000488`.

### 33.3 The audio scale is 0.33, not 0.35 — and we shipped 0.35

`rotation_vertex`'s IR, verbatim:

```
%68 = tail call fast float @air.mix.f32(float %66, float %67, float 0x3FB99999A0000000)
%69 = fmul fast float %68, %68                      ; ^2
%70 = fmul fast float %69, 0x3FD51EB860000000       ; 0.33   <-- the scale
%71 = fadd fast float %70, 1.000000e+00
```

`0x3FD51EB860000000` = **0.33**. Our shader had `1.0 + 0.35 * sPow * sPow`.

This closes the loop on ROUND 30: `0.35` is the **control point of the
`CAMediaTimingFunction` at fw 0x8b0a9c** — the value that had been mis-read as a wash
"saturation" and that our shader also borrowed as the audio scale. It was never an audio
constant. Fixed to `0.33` in `BackdropShaders.metal` (value, both header comments, and a
citation block naming the IR lines), and the build succeeds.

What this means visually: the audio-reactive vertex pulse was 6% too strong
(0.35/0.33 = 1.061), on the one term that scales the whole field with the music.

### 33.4 Verifier coverage now

44 claims: 32 instruction-immediate constants, 7 `__TEXT` data constants, 5 shader functions.
Exit 0 means every one reproduces. Still outside its reach, unchanged: selector-resolved names,
absence claims, and the *meaning* of the spring digits.


---

## ROUND 34 — THE BLUR, WIRED TO THE DECODED LAW

Feedback that triggered this: crossfade and audio reactivity are now acceptable; **the blur
itself is the problem**. So the blur stops being a tuning value and becomes the decoded law.

### 34.1 The law, and why the scale cancels

```
blurRadiusFactor = calculator.+0x190 / 786.0f        [0x8c688c-0x8c689c, fdiv]
blurRadius       = factor * min(outW, outH)          [0x8c118c-0x8c11a0, fcmp/fcsel mi]
sigma            = blurRadius * displayScale / 4     [FUN_008bf79c: fVar7 / (4.0 / fVar8)]
MPSImageGaussianBlur(device, sigma:) encoded AFTER the 3-instance rotation draw
```

`drawableW`/`drawableH` in our engine are *already* the `/4` raster
(`max(48, (size.width + 3) / 4)`), so `displayScale` cancels exactly and the whole thing
reduces to a fraction of the short side:

```
sigma_px = (amount / 786) * min(rasterW, rasterH)
```

### 34.2 What changed numerically

| | before | after |
|---|---|---|
| radius source | `layerBlurRadii = [24, 25, 26.5]` pt — **retracted** (spring cluster) | `amount = 85` portrait / `120` landscape |
| sigma on the default 293x633 raster | `24 * 3 / 4` = **18 px** (6.1% of short side) | `(85/786) * 293` = **31.7 px** (10.8%) |
| per-layer | three different sigmas | **one** sigma for all three layers |

1.76x stronger, and the per-layer spread is gone: Apple applies a single blur at the renderer
level, so a single value is also the faithful shape. (Gaussian blur commutes with the rigid
rotations pass 1 applies, so blurring three near-identical copies at one sigma matches blurring
the composite once.)

### 34.3 The one input that is still inferred

`calculator.+0x190` is a **lerped, spring-driven** value — the ROUND 26 integrator smooths it
toward `goalBlurRadius`. Its seed is set from the configuration, and that seed is what we have
not read. The only magnitudes in the binary that fit the role are the orientation-selected
`environment` pair already extracted from `__TEXT`:

```
portrait  (2.0,  85.0)
landscape (2.4, 120.0)
```

`85/786 = 0.108` and `120/786 = 0.153` are the only plausible blur fractions found anywhere.
They are used here and labelled **INFERRED, not decoded**, in both the code and this log — this
is the one place in the current build where an input is chosen rather than read.

### 34.4 Device evidence

A log line now reports the actual numbers every build:

```
[BD-BLUR] raster=WxH amount=A norm=786 sigma=Spx (shortSide fraction F)
```

Build, sign, install and launch all returned clean (`DONE_0`).


## ROUND 34 — the rotation program, and what actually greyed the field

Trigger: "it was also gray because of the shit rotating youre doing it wrong."

### 1. `rotation_vertex` is a scene-graph matrix product (read, not fitted)

Full body is re/metallib-disasm.txt lines 111-305. Every load and every arithmetic op:

```
%8      = iid                                  ; models[] is indexed BY INSTANCE
%10-16  = models[iid].matrix[0..3]             ; the per-instance model matrix
%18     = models[iid].parent       (i16)       ; -1 = no parent  (<- the br at %34)
%20     = models[iid].period       (float)
%22     = uniforms[0]                          ; time
%24-30  = uniforms[2][0..3]                    ; the SHARED 4x4 rows
%32     = uniforms[13]                         ; spectrum
%33     = time * 2*pi                          ; fmultiply by 0x401921FB60000000

if (parent != -1) {                            ; %35
    %39 = %33 / models[parent].period
    %58 =  cos(p)*row0 - sin(p)*row1           ; parent spin on the SHARED rows
    %59 =  sin(p)*row0 + cos(p)*row1
} else { %58 = row0; %59 = row1; }             ; %57 phi

%60 = %33 / %20                                ; the node's OWN spin
%61,%63,%65 = sin, cos, -sin
%68 = mix(spectrum.x, spectrum.y, 0.1)
%71 = 1 + 0.33 * %68^2                         ; audioScale     (already verified ROUND 33)
%87/%98/%109/%120 = rows with (x,y) scaled by audioScale as a pair
pos = RotZ(self) * that * models[iid].matrix * vertex     ; %170..%187
pos.z = floor(instanceId / 3)                  ; %188 = udiv %6, 3
uv   = the VERTEX ATTRIBUTE, untouched         ; %192 = insertvalue ... %1, 1
```

So composition order (right to left applied) is
`v -> Model_i -> shared -> RotZ(parent) -> S(audioScale) -> RotZ(self)`:
**two** rotations per instance, one audio scale between them.

Two things this corrected:

- **Depth is by MESH GROUP, not by layer.** `udiv iid, 3` means instances 0-2 are plane 0,
  3-5 are plane 1, 6-8 are plane 2, i.e. 3 meshes x 3 layers = 9 instances. The code had
  `z = iid / 3.0` (0, 0.333, 0.667), which put the three LAYERS at three depths.
- **`uv` is passthrough.** It is the mesh's own vertex attribute (the
  `VertexMap+UniqueMeshes` meshes), not a coordinate we generate.

### 2. THE BUG — the depth test was never enabled

`grep -rn "MTLDepthStencilDescriptor|setDepthStencilState|makeDepthStencilState|depthCompareFunction"
AppleMusicReplica/` returned **zero hits**. Pass 1 attached a depth texture and set
`depthAttachmentPixelFormat`, but bound no depth-stencil state, so Metal's default apply:
compare `.always`, write enabled. Every instance passed, every instance wrote, and **the last
one drawn owned every pixel**. The comment claiming "the nearest instance (z = 0) wins
wherever it covers a pixel, and any pixel its rotated footprint misses falls through to the
next instance" described code that had never run.

That is why the backdrop was one blurred cover: it was one instance, the third one.

Fix: a real `MTLDepthStencilState` (`.less`, writes on) bound in `passOne`, which is the only
thing that makes `pos.z` mean anything.

### 3. The aspect "correction" was a shear, not a rotation

Old: `p = (q.x*aspect, q.y) * scale` then rotate, then `pos.x = pr.x / aspect`.
Rotating `(a*x, y)` and dividing back is `D^-1 R D`, whose singular values are not 1 — for
aspect 0.4621 it spans ~0.53..1.77, so the artwork was squashed as it turned. Apple's
rotations sit OUTSIDE the projection (they rotate rows 0-1 of a matrix that already emits clip
coordinates, and no projection matrix appears in the shader at all), i.e. a plain rotation in
clip space. Now: plain rotation.

### 4. Why it was GREY — arithmetic, not impression

Two unsourced numbers, in series, multiplied:

| stage | value | chroma out of (0.80, 0.30, 0.20) |
|---|---|---|
| pass-1 wash  | 0.35 | 0.60 -> 0.16 |
| pass-2 treatment | 0.35 | 0.16 -> 0.06 |
| then clamp(c, 0.25, 1.0) | — | any channel < 0.25 -> exactly 0.25 |

0.35 * 0.35 = **0.1225** of the chroma survives, and the per-channel floor is not a flattener
but a grey-maker: it lifts each channel independently, so a pixel with all three channels
below 0.25 becomes exactly (0.25, 0.25, 0.25) — neutral grey, hue gone. Dark artwork is most
of the field.

Both 0.35s are ROUND 30 retractions (one `CAMediaTimingFunction`'s control points), so both
are now the IDENTITY (1.0 = no invented desaturation), and the range is built from the
artwork's own mean — `mean*(1-r) .. mean*(1+r)` with `treatmentMapRange = 0.18` — which
flattens the field without destroying its hue. The artwork-derived mapping is OUR design, not
a decode; it is labelled as a judgement in the code, and it is the only knob.

### Open, unchanged
- `models[iid].matrix` is runtime-built and not statically recoverable (ROUND 30) — per-layer
  scale stays the identity, so the three layers differ only by rotation.
- `models[iid].period` is still the spring-cluster digits 194/158/288 (unsourced).
- `%18` (parent) is -1 wherever it can be read, so no parent node is modelled, and the parent
  rotation in the composition is therefore inert in our transcription.

## ROUND 36 — models[].matrix IS STATIC (the "runtime-built" conclusion was wrong)

**Correction of record.** Multiple earlier rounds (and the exhaustive aligned-affine
scan) concluded models[i].matrix was runtime-built and not statically recoverable.
Wrong twice over: the matrices are pure-scale DIAGONALS (no affine part, which is why
the affine scan missed them), and they live in a heap object written by a builder we
had already disassembled but mislabelled.

**The builder.** 0x8c1068 (labelled a "constants-table builder" in ROUND 31) writes:
- object+0x20..0x3f : shared matrix, cols = 0xb34e40 / 0xb34e50 / 0xb34e00 / 0xb34e10
- object+0x50..0x8f : models[0],   cols = 0xb34e60 / 0xb34e70 / 0xb34e00 / 0xb34e10
- object+0x90..0xcf : models[1],   cols = 0xb34e60 / 0xb34e70 / 0xb34e00 / 0xb34e10
- object+0xd0..0xdf : q0/q1 from 0xb34e40/0xb34e50 (first two cols written again)
Layout proof: Uniforms template zero-fill at 0x8c1d88 seeds block+0x10 (shared) from
0xe73f80, models at block+0x50 with 0x50 stride and parents at +0x44 (0x94/0xe4/0x134
= models[i]+0x44); matches calc+0x60 mapping for the 368-byte memmove block.
0xe73f80 is __DATA (bss, not file-backed) — it is the lazily-copied template, so the
static table above IS the seed. models[2] is not written by the builder: identity.

**The matrices, byte-verified from file:**
- shared   = diag(1.4, 1.4, 1, 1)   (1.4 = 0x3FB33333 at 0xb34e40/0xb34e50)
- models[0]= diag(0.7, 0.7, 1, 1)   (0.7 = 0x3F333333 at 0xb34e60/0xb34e70)
- models[1]= diag(0.7, 0.7, 1, 1)   (identical to models[0])
- models[2]= identity (template default)

**0xaf8820 is (3, 6)** — raw u32 pair in __TEXT literal pool, handed to the helper at
0xabca60 (stub -> 0xce4be0, not symbolicated). Current reading: instanceCount=3 and
a mesh/instance multiplier. NOT yet used in our engine; flagged, not applied.

**Net per-layer scale (what the code ships):** vertex chain is
S(audio) * RotZ(self) * rows * models[iid].matrix with shared folded into rows,
so net xy = models[i].scale * 1.4:  layers 0/1 = 0.7*1.4 = 0.98, layer 2 = 1.4.
layerZooms = [0.98, 0.98, 1.4] — replaces the unsourced [1.0, 1.0, 1.0] stand-in.

**Ship state:** built, signed, installed, launched DONE_0 (18:59). Both engine
comments (BackdropEngine.swift quad-extent block; BackdropShaders.metal vertex block)
updated to the new provenance.

**Still open:** who calls the builder (attribution of 0x8c1068's caller), whether
models[2] gets a matrix at runtime via a different path, the (3,6) pair's consumer,
rotation periods, parent link, goal-seed for blur, LFO layer, pinch vertex data.

## ROUND 37 — THE CHROMATIC BLOBS: pass 1 samples ONE texture, not three (AIR-proven)

User: "chromatic blobs that look out of place/too noticeable. investigate in the real
reverse." The blobs were OUR invention, and the AIR says so directly.

**The AIR fragment signature (re/metallib-disasm.txt line 447):**

    @rotation_fragment(<4 x float> %0, <2 x float> %1, <2 x float> %2, i32 %3,
                       Uniforms* %4, ColorReplacements* %5, %6,
                       texture2d* %7)   <- ONE texture argument. Full stop.

- The texture %7 is sampled once at %1 (the vertex-interpolated uv); null-check
  falls back to the 0xH34CD gray.
- The instance id %3 is used for NOTHING except the scrim fold:
      %20 = f32(%3);  %23 = %20 * 0.0075;  %24 = blackScrimAlpha + %23
  No texture indexing by instance. No per-layer centre. No per-layer zoom in the
  fragment at all (zoom lives entirely in the vertex's models[iid].matrix).
- The Uniforms struct (line 10) is `{ float, <2 x float>, matrix, [3 x Model],
  float, float, float, float, i16, i16, float, float, float, <4 x float> }` —
  [3 x Model] means THREE instances TOTAL, not 3 meshes x 3 layers = 9.
  pos.z = udiv(iid, 3) = 0 for iid in 0..2: every quad sits in ONE depth plane.
  With depth .less + writes, first-writer-wins: quad 0 (net 0.98) owns the
  centre, quad 1 shows in the ring quad 0 misses, quad 2 (1.4) fills the rest.
- Since ALL instances sample the same texture, the composite is seamless by
  construction — no colour can jump at a quad seam. The (3, 6) pair at 0xaf8820
  now reads naturally: instanceCount 3, indexCount 6 (a quad = 4 verts / 6 idx).

**What we shipped instead (the bug):** three INDEPENDENT Gaussian blurs bound as
an array<texture2d,3>, picked per instance; plus per-layer sample centres
(layerCenterA/B uniforms) that shifted each instance's window. Three
differently-coloured fields meeting at rotating quad seams = chromatic blobs.
The wash chain is identical to Apple's; the INPUT disagreement was the artefact.

**Changes shipped this round (provenance AIR, no tuned numbers):**
- BackdropShaders.metal: backdropLayerFragment takes ONE texture2d; backdropWash
  called with the instance index for the 0.0075 fold exactly as the AIR does.
- BackdropEngine.swift: buildBlurredTextures runs ONE MPS blur (three identical
  copies were pure waste; array carrier kept at 3x-same so store/swap plumbing
  is untouched); passOne binds textures[0] once for all instances.
- layerCenterA/B remain in the struct (layout parity) but are now write-only.
- layerCenters/drift knobs remain 0.5/0-amplitude: motion is per-instance
  rotation, matching the AIR (the vertex never reads a per-instance uv offset).

**Ship state:** built, signed, installed, launched DONE_0 (20:54).

**Still open:** who calls the constants-table builder (does models[2] get a
matrix another way), rotation periods, parent link, blur goal-seed, LFO layer,
pinch vertex data, placeholderColor.

## ROUND 38 — THE REDIRECT: the animated backdrop is PANACHE, not ShaderFallbackKit

Trigger: user reports (new build confirmed live via [BD-GEO] console line):
- "heatmap blobs" — one blue/green/yellow, one orange, one pink, then orange again
- a thin rotating line at the screen corners

**The blobs are OUR pipeline faithfully compositing three rotated copies of the
same blurred artwork with depth first-writer-wins.** With one texture the seams
can't be chromatic — but each copy's colour field is rotated differently, so the
piecewise composite still reads as coloured patches of a blurred cover. Apple's
backdrop shows no artwork structure at all. That contradiction forced a search
for a different renderer, and it was found:

**`reverse/Music.app/Panache_Panache.bundle/default.metallib` — the real engine.**

1. Panache is statically linked into Music: `_TtC7Panache11PanacheView`,
   `PanacheMetalViewDelegate`, `TimelinesDriver`, `BlendingTimelinesDriver`,
   and renderers `MultiGradientRender`, `LitSphereRenderer`, `CirclesRenderer`,
   `FourPointGradientRenderer`, `LatticeRenderer`, `RadCircleRenderer`,
   `RadialGradientRender`, `OffscreenHost`. The bundle string
   `Panache_Panache.bundle` + `resource_bundle_accessor.swift` confirm identity.
2. Its metallib (98,880 bytes) AIR-disassembled via metal-objdump →
   **re/panache-air.txt** (3,430 lines). Function set:
   - `gs4_vertex/gs4_fragment` — the composite; gs4_fragment calls, in order,
     `waveGradientLayer` → `heroSphereLayer` → `backgroundLayer` → `orbLayer`
   - `backgroundLayer` — animated multi-stop gradient (`bgcolor0-3`, `bgfrequency`,
     `bgoffset`, `bgspeed`, `bghighlight`/`bghighlightPower`)
   - `heroSphereLayer` + `sphereColor` — rim-lit soft spheres (THE blobs)
   - `orbLayer`, `gridSphere4`, `waveGradientLayer`, `Arc`
   - `oklab_mix` — **colour interpolation in OKLab perceptual space** (sRGB→LMS
     pow(1/3)→Lab mix→inverse). This is why Apple's gradient never goes muddy.
   - `corner_vertex/fragment`, `billb_vertex/billb_rad_fragment` (64× 1-D
     gradient textures), `lattice_vertex/fragment(_checker)`, `sphere_*`
   - **No texture2d artwork sampling anywhere.** The backdrop is procedural.
3. The FULL config schema, as Swift CodingKeys in Music (cluster at
   file 0xe58de2-0xe59020, i.e. vm 0x100e58de2+):
   `background | resolution | color | color0-4 | grain | topFade | topFadeOffset |
   topFadePower | saturation | contrast | sphere | scale | offset | softness |
   rimLight | rimLightSigma | rimLightPower | rimLightWidthStart/End |
   rimLightSpreadStart/End | colorDist0-5 | colorSigma0-5 | colorSpread0-5 |
   colorPower0-5 | amplitude | frequency | waveOffset | spread | power |
   bgcolor0-3 | bgamplitude | bgfrequency | bgoffset | bgspeed | bghighlight |
   bghighlightPower | backgroundBottom | blendFadedBackground`
   The decoder is `decode(Float, forKey:)` per key (0x100879040 region); numeric
   values ride a runtime payload — defaults assembled in closures at 0x10087c6fc+
   (first spotted default: 1.0).
4. Music names: `colorPalette`, `PaletteWash`, `setBackgroundConfiguration:` —
   the artwork feeds a PALETTE (the palette0-5 colours), not pixels.

**Consequence for the "why don't we match" thread:** ShaderFallbackKit — every
rotation period, every wash constant, the 786 blur law, the three-quad depth
composite — is the FALLBACK renderer (its name says as much). It runs when
Panache can't. The 1:1 target is Panache's procedural stack driven by the
artwork palette + this config schema. All ROUND 20-37 decode work remains valid
as a description of the fallback, and the decoder/verifier discipline built
there applies directly to the AIR in panache-air.txt.

**Next:** port the four-layer gs4 composite (background → wave → hero sphere →
orb) with oklab_mix, fed by artwork palette extraction (6 colours) and the
schema defaults as they are decoded from the closures/payload.

## ROUND 39 — PANACHE STAGE 1 SHIPPED: backgroundLayer + oklab_mix live on device

Ported verbatim from re/panache-air.txt:
- `oklab_mix` (linear sRGB <-> OKLab, the AIR's exact matrices; caught and fixed a
  row-major mix-up in my first M1^-1 transcription before it could ship).
- `backgroundLayer`: sine/cos domain warp (ampX/ampY from time*bgSpeed+uv.y with
  bgFrequency/bgAmplitude), triangle-parity fold of exp2(-2*w^2) into a [0,1]
  blend weight, TWO colour pairs Lab-mixed then cross-picked, topFade toward the
  AIR white constant (0.99986, 0.99994, 1.00033).
- Swift side: palette0-5 extracted per artwork (6 dominant colours; hue-bucket
  k-means-ish; method flagged as ours — exact Apple extractor unknown),
  PanacheUniforms struct (Metal+Swift stride-matched), fullscreen draw path that
  bypasses the fallback pipeline entirely when panacheEnabled.
- Schema values (bgspeed etc.) are DEFAULT-UNTIL-DECODED placeholders, labelled
  as such in BackdropTuning; only the AIR-forced constants are real.

Ship state: built, installed DONE_0 21:55. Launch blocked by lock screen —
device console will show [BD-PANACHE] live on first draw once unlocked.

Next: decode the schema values (payload/closures at 0x10087c6fc+), then stage 2
(hero sphere layer = the blobs, orbLayer, waveGradientLayer).

## ROUND 40 — WHITE-SCREEN BUG: topFade strength was applied inside the exp2

User: "fully white." My first backgroundLayer transcription folded the topFade
strength INSIDE the exponential: exp2(-strength * (1-y)^power), so the default
strength 0 gave exp2(0)=1 -> mix-to-white weight 1 -> white screen.

The AIR (%176-%182) multiplies the strength OUTSIDE:
    %179 = pow(1-y, %10)          %180 = %179 * (2^%10) * (-1)
    %181 = exp2(%180)             %182 = %181 * %9 (strength)
i.e. t = strength * 2^(-2^power * (1-y)^power). Strength 0 -> t=0 -> NO fade.
Also note the base is 2^power (a fixed scale), not the power itself.
Fixed in panacheBackgroundFragment; placeholders (topFade=0) now mean "off".
Deployed DONE_0 (22:0x). Lesson re-learned: transcribe the SHAPE of every
expression, not just its constants.

## ROUND 41 — "HALF BROWN, HALF PINK": corner assignment was four distinct hues

Stage-1 look: two colour halves. Cause: the four gradient corners got four
DIFFERENT extracted palette hues, and the cross-pair weight swings the whole
field between pair A and pair B — so the screen splits. The real backdrop
visibly stays in ONE hue family with lightness variation.

Payload status: the schema's numeric values were NOT found statically (no
bundled JSON/plist/tml; setBackgroundConfiguration: has no static caller in
music-disasm). Values most likely arrive via server config at runtime —
closures at 0x10087c6fc+ hold some defaults but the hunt is deferred.

INTERIM DESIGN (labelled in code, not a decode): corners = lightness ramp of
the DOMINANT palette colour (luma-scaled 0.72/1.06/0.88/1.18). Hue preserved,
no cross-hue split. Replaced when payload decodes.
Deployed DONE_0.

## ROUND 40 — DIRECT METALLIB: Apple's own compiled shaders run unmodified

User: "why cant you just copy the reverse directly we're never going to get this right".
Correct — transcription shipped two bugs (inverted topFade -> white screen; corner-hue
split -> brown/pink halves). So we stopped transcribing.

**Method.** `Panache_Panache.bundle/default.metallib` (98,880 bytes, sha dd065034…)
copied VERBATIM into the app bundle as Resources/Panache.metallib, loaded at runtime
with `device.makeLibrary(data:)`, and `gs4_vertex`/`gs4_fragment` are bound
UNMODIFIED as a render pipeline. `gs4_fragment` is a pure pass-through into the
fully-inlined `gridSphere4` composite (AIR lines 78-267: every load forwards into the
single tail call), so the composite math on screen is Apple's own GPU code. Nothing
left to mistranscribe.

**Inputs — byte-exact from Apple's own reflection metadata** (!24 in
re/panache-air.txt, reproduced in PanacheDirect.swift): `FullSphereUniforms`, 688
bytes, 96 named fields — time(0) background(16) resolution(32) color(48) color0-4
(64..128) grain(144) topFade(148) topFadeOffset(152) topFadePower(156) saturation(160)
contrast(164) sphere(168..212) colorDist/Sigma/Spread/Power0-5 (212..308) wave
amplitude/frequency/waveOffset/speed/spread/power (308..332) bgcolor0-3 (336..400)
bgamplitude/bgfrequency/bgoffset/bgspeed/bghighlight/bghighlightPower (400..424)
refinementColor(432) progress(448) startSigma/startPower/endSigma/endPower/fadePower
(452..472) palette0-5 (480..576) backgroundStart/End/Bottom (576..624) hero*
(624..656) blendWave/Orb/Hero/Background/FadedBackground/Refinement (656..680).
Written byte-level at those offsets (PanacheUniformBuffer) — no Swift struct-layout
assumptions. Layout cross-checked against TBAA !32 (!33 = float @ offset).

**Vertex input**: buffer(0) = float2[4] quad corners in CLIP SPACE (AIR: position =
v verbatim; uv = v*0.5+0.5 with y flipped). Corners bound BL, BR, TL, TR as strip.

**Values fed (all labelled in code)**: palette0-5 = artwork palette extractor (OURS:
extractor algorithm unknown); color/color0-4 + bgcolor0-3 = lightness ramp of the
dominant palette colour (OURS — the interim rule that fixed the hue split);
saturation/contrast = 1, grain/topFade = 0 (neutral, ROUND 39 lesson); blend weights:
blendBackground = 1, all other layers 0 (their params are zero-filled = inert) —
wave/orb/hero stay OFF until the runtime payload decodes; zero-fill is safe (no NaN).

**Not decoded yet**: the runtime Decodable payload with the real numeric values
(bgamplitude, bgspeed, colorSigma*, rimLight*, hero*…). Schema and shaders are now
exact; the payload decode is the only remaining gap.

Deployed: build 2026-09-16 ~23:01, sign-install EXIT_0, launched app.snow3181.lion5881.

## ROUND 42 — PAYLOAD DECODED: Apple's default FullSphereUniforms recovered from the Music binary

**Session route.** WireGuard-mode mitmproxy (free) captured the phone's traffic:
tunnel worked, CA trusted, but `amp-api.music.apple.com` / `fpinit.itunes.apple.com`
/ `xp.apple.com` / push + iCloud are CERT-PINNED on iOS 26 — the config payload,
if ever on the wire, is unreachable from a stock device. Zero schema keys in any
decrypted body. Network route closed with evidence; static route it is.

**Static decode (all in reverse/ghidra/out/dumpat-music{,2,3}.txt):**
- Ghidra imported the MAIN Music binary (20 MB, proj_app/Music.gpr, lang
  AARCH64:LE:64:AppleSilicon). The `-processor AppleArm64e` guess FAILS — let it
  auto-select. Decoder-region addresses from ROUND 38 are MAIN-BINARY addresses.
- `0x100879040` = `FullSphereUniforms.init(from: Decoder)` (extension in Panache).
  Decodes 95 keys UNCONDITIONALLY in schema order into the 688-byte block
  (`0x2b0` = 688 exactly, memcpy'd out by the wrapper at 0x100878444). NO inline
  defaults in the decoder — so a payload with missing keys still needs defaults
  from construction, which is where they live.
- The `encode(to:)` mirror at 0x100877334 gave the KEY<->OFFSET map
  (key 8 = grain @ 144 ... key 93 = blendBackground @ 672, key 94 =
  blendRefinement @ 676), confirmed against the metallib reflection layout.
- `Panache::Track::apply(FullSphereUniforms*, double, Track)` at 0x1008802ac:
  Apple ANIMATES the uniform block with keyframe Tracks. Keyframe stride 0x30:
  {double duration, easingId, curveTag byte, values}. `(time-start)/duration`
  -> evaluator FUN_100881b24 -> setter FUN_100882048 (swift_setAtWritableKeyPath,
  4 keypath types = scalar/vec/color families). Default Track duration = 1.0 s.
- **FUN_10087dac8 = the default-config constructor.** Builds the full 688-byte
  default block on the stack (SIMD4 constants loaded from a literal pool at
  0x100ee5a20+) and memcpys it into the config object (+0x10), plus timing tail
  (`CACurrentMediaTime`, empty tracks, `enabled = 1`).
- Reconstructed the final image by symbolic execution of the store list ->
  `reverse/decoded-default-uniforms.bin` (sha d7bb4784070421c0...). VALUES:
  color = white; color0-4 = (0.094,0.067,0.224) (0.326,0.267,0.569)
  (0.929,0.267,0.243) (0.502,0.553,0.855) (0.973,0.729,0.639);
  grain 0.25; topFade 1.0 offset 0.21 power 5; saturation 1; contrast 1;
  sphere 1; scale 0.5; offset 0.78; rimLight 1 sigma 0.47 power 0.36
  widthEnd 0.25 spread 0.267->0.8; colorDist0-5 = 0.06 0.462 0.798 1.304
  1.504 1.88; colorSigma0-5 = 0.375 0.532 0.604 0.583 0.484 0.6;
  colorSpread0-5 = 0.763 0.731 0.691 0.45 0.459 0.738; colorPower0-5 =
  2.673 4.846 5.232 7.028 4.298 8; wave amplitude 0.125 frequency 2
  waveOffset 0.325 speed 0.5 spread 0.5 power 1.25; bgcolor0-3 =
  (0.12,0.346,0.449) (0,0.509,0.398) (0.028,0.187,0.316) (0.057,0.242,0.516);
  bgamplitude 0.5 bgfrequency 1.5 bgoffset 0.25 bgspeed 0.5;
  palette0-5/backgroundStart/End/Bottom/hero*/blend* = 0 (runtime/Track-fed).

**Shipped.** BackdropEngine.swift now fills the uniform block from these DECODED
values (labels updated OURS -> DECODED). palette0-5 still from our artwork
extractor (OURS — Apple's palette extraction not yet decoded), but now riding
Apple's own default geometry/energy parameters. blendBackground = 1 as before
(Apple's default blend* are all 0; the runtime raises them — our one deliberate
deviation to show the background layer).

## ROUND 42G — THE BLACK SCREEN: a fade-curve GATE at zero (root cause, measured)

**Symptom.** Every build from 42 through 42e rendered the backdrop pure black —
including a byte-exact restore of ROUND 41's shipped block. Decoded palette,
colour ramps, stops, topFade, grain, blends: none of it mattered.

**Two process bugs found on the way (both fixed):**
1. *Unsigned installs.* `xcodebuild ... CODE_SIGNING_ALLOWED=NO` + `devicectl
   install` is REJECTED on this device (error 3002, "integrity could not be
   verified") and the phone keeps running the PREVIOUS build while launch still
   reports success — so several rounds of flag tests ran against a stale binary.
   Always deploy via `scripts/sign-install.sh` (signs with the Ms Ruoyu Ma
   profile). The script header warns about exactly this trap.
2. *Eyeball-only feedback.* "still black" cannot distinguish a value problem from
a compositing problem. Instrumented instead:

**Instrumentation now in the build (permanent, cheap):**
- `[BD-PANACHE-PROBE]` — renders the SAME pipeline + SAME uniform block into a
  64x64 offscreen target every 60th frame and reads it back: `meanRGB`,
  `meanA`, `nonBlack` fraction, plus the active override signature. This is the
  renderer health check; it removed the human from the loop.
- Live uniform overrides: the running app re-reads `Documents/amr-unif.txt`
  every frame (pushed from the Mac with `devicectl device copy to`), so fields
  can be swept WITHOUT relaunching (a relaunch would force the user to reopen
  the player view, which is what draws the backdrop at all).
- `reverse/panache_sweep.sh` drives the whole sweep and prints the table.

**What the probe measured.** Apple's `gs4` composite output for every
value-set we had been shipping: `meanRGB=(0.000,0.000,0.000) meanA=1.000
nonBlack=0.000` — deterministic black WITH alpha written, i.e. a ZERO
MULTIPLIER in the colour path (not NaN poisoning, not a dead pass).

**The gate.** Sweeping every field we ship as zero, the only ones that restore
the image are the fade curve between `progress` and `palette0`:

    0x1c4 startSigma | 0x1c8 startPower | 0x1cc endSigma | 0x1d0 endPower
    0x1d4 fadePower  | 0x1c0 progress

`startSigma` OR `endSigma` non-zero alone un-blacks the frame (the other fade
fields are inert while both sigmas are 0). Measured with the R41 base block:

    sigma 0.1 -> (0.049,0.259,0.412) all-pixels | 0.25 -> BLACK
    sigma 0.5 -> (0.049,0.270,0.405)            | 0.75 -> (0.048,0.286,0.410)
    sigma 1.0 -> (0.045,0.258,0.406)            | 2.0  -> (0.049,0.264,0.413)

A zero-crossing at 0.25 (black) between non-zero neighbours means the term is
not a smooth falloff — it is a periodic/fade-shaped function of sigma, which is
why the sigma pair must be treated as a curve, not a radius. With the gate open
the LAYERS all respond (measured): fade curve only -> dim teal; +progress 0.5 ->
teal; +blendFaded 1 -> bright cyan (0.087,0.563,0.808); +blendWave 1 -> lavender
(0.496,0.571,0.877); +blendHero+blendOrb 1 -> near-white (0.979,0.989,1.000).

**Why this was invisible in the decode.** `FUN_10087dac8`'s default block really
does ship these six fields as 0 (verified in reverse/decoded-default-uniforms.bin,
offsets 0x1c0-0x1d7 all zero), so a faithful "Apple's defaults" fill reproduces
Apple's EMPTY state — which composites to black by construction. The runtime
Track system fills the fade curve per track; that payload is the same one the
capture could not reach (amp-api pinned; see the ROUND 42 capture notes).
Labels for the shipped values must therefore stay OURS/SWEEP-FIT, never DECODED.

## ROUND 42H — WHICH FIELD COLOURS THE BACKDROP (and why it looked like "radio")

With the gate open the image rendered, but in Apple's TEAL family — and the user
identified the real problem unprompted: *"this seems like more of the background
they would use for the radio instead of an actual song."* That is precisely what
it was: Apple's default block ships a FIXED teal/green/blue `bgcolor0-3`
(0x150-0x18f, verified in reverse/decoded-default-uniforms.bin), i.e. the
generic/no-artwork state. The per-song backdrop is the runtime-filled version.

**Field test (live override channel + GPU probe, one push each):**

    bgcolor0-3 (0x150-0x18c) -> artwork hue ramp : screen turned BROWN  (match)
    backgroundStart/End/Bottom (0x240-0x26c)     : NO change to the output
    Apple's decoded teal bgcolor0-3              : screen BLUE  (mismatch)

So the four `bgcolor*` offsets are the visible background colour, and `palette0-5`
is not what colours the field. ROUND 41's earlier conclusion (that the STOPS were
the four gradient corners) was measuring a different part of the composite: with
the fade gate at zero nothing was visible at all, so the "corners" it saw were
the stops' contribution to a curve that has no visible output until the gate is
open. Both pairs exist; `bgcolor*` is the one the eye sees.

**Fixed.** `bgcolor0-3` now receives the single-hue lightness ramp of the
extracted dominant palette colour (luma-scaled 0.72/1.06/0.88/1.18 — the ROUND 41
shape, no cross-hue split), labelled OURS (runtime-role substitution): Apple's
per-track values live in the pinned `amp-api` payload we cannot read.

**Verified on device, no override file involved** — code values only:

    [BD-PANACHE-PROBE] meanRGB=(0.388,0.288,0.107) nonBlack=1.000
    [BD-PALETTE-PANACHE] dominant = (0.40,0.30,0.11)

the rendered field now matches the artwork's dominant hue, where before it was
Apple's teal. Also fixed here: the bisect clusters used to read UserDefaults
directly, so FILE-driven flags were silently ignored (a file-driven "r41" run
rendered the decoded block instead — the reason a supposed known-good control
was still black); they now read the merged launch-arg + live-file overrides.

## ROUND 42Q — brute-force refit against both references, per-track falloff DIRECTION

Two real Now Playing screenshots became the ground truth (`us.png` → red album,
`Frame 5.svg` embed → amber album; artwork pulled from the actual files in
`~/Downloads/16x29`). The only rows where the real backdrop is visible are the
"dead zones" — horizontal bands with no UI ink and no artwork (per-row std < 14):
7 bands per reference, at y 0.46-0.57, 0.61-0.75, 0.79-0.97.

**Direction is per track, not a constant.** Measured luma by height:

    REAL red    top 78  mid 109  bottom  97   (cover brighter downward)
    REAL amber  top 56  mid  55  bottom  43   (cover darker  downward)

Each backdrop follows its OWN COVER's vertical gradient. Our fill had a hardcoded
"darken the top", so any cover that is dark at the bottom rendered mirrored —
exactly the amber case. `BackdropEngine` now measures the cover's top-half vs
bottom-half luma at palette-extraction time and picks the direction per track:
downward-falling covers use a corner split (vTop 1.545 / vBot 0.460) with topFade
off, upward-falling ones use topFade (0.497 @ offset 0.322) plus vBot 0.935.
Apple has no bottom-fade uniform, so the downward case must be a corner split; the
bgcolor0/1 = top pair, 2/3 = bottom pair pairing is UNVERIFIED on Apple's shader
(the GPU probe's rowsTop/rowsBot is what confirms it).

**Colour fitted by brute force** — `reverse/fit_wash.py`: coarse grid, then
coordinate descent with a halving step that re-centres and shrinks/expands each
parameter's range (colour params shared by both albums, vertical params per album,
albums weighted equally so one could not starve the other):

    chroma kept   = 0.914 - 0.438 * coverSat      (clamped 0..2)
    brightness    = 0.700 - 0.256 * coverSat
    toneExp 1.075, chroma weights (R,G,B) = (0.997, 1.0, 0.947)

Rendered Mac output vs real dead-zone bands: **RMS 2.4/255 (red), 2.0/255 (amber)**
where the previous hand fit sat at 5-8/255. The chroma term is what fixes the red
reference reading grey-blue: a plain luma mix throws away its red (dB was +5).

**Noise/pixelation, two real causes.** The eye's grain hash multiplied `i` by a
constant and took bits 8..24 — a linear function of `i` mod 2^16, i.e. structured
sawtooth noise, not noise (measured row-step 0.64 vs the reference's 0.004/0.101
while the sigma matched). Replaced with a Wang-style mix. Second cause was unfair
resampling: the eye now renders at 3x (3510x7596, single pass — an earlier "no
context" panic was my own bug, a `let` reading `ss` before it was declared, not a
size limit) and the comparison box-downsamples it onto the screenshot's 1170x2532
grid. Measured now: noise 1.73/1.08 vs real 1.76/1.10.

**Black screen after the colour fit**: `extractPalette`'s failure path returns six
BLACK entries rather than an empty array, so the `palette.isEmpty` fallback never
fired and the fitted wash multiplied a zero dominant to (0,0,0). Guarded with a
luma floor.

Tooling left behind: `reverse/gradient_eye.swift` (Mac render of the fill, no
device), `reverse/make_compare_sheet.py` (dead-zone sheet + luma profile),
`reverse/fit_wash.py` (the fitter).

## ROUND 42S — why the phone went black: the drawable is NOT sRGB

Evidence, not theory. The always-on probe (ROUND 42R) pulled straight off the
device with `devicectl device copy from` while the player was open:

    [BD-PANACHE-PROBE] 64x64 meanRGB=(0.019,0.013,0.006) meanA=1.000 nonBlack=0.223
                       rowsTop=(0.022,0.015,0.007) rowsBot=(0.015,0.010,0.005)

`meanRGB` is ~5/255, and it is essentially EQUAL to the linear value the fill
hands the shader for a mid-dark cover (~0.019 linear). Recomputing the fill for a
representative dominant gives s2l(washD) = (0.0253, 0.0180, 0.0084) — i.e. the
shader's output IS the linear value we passed. It is not re-encoded anywhere:
`makeUIView` sets `view.colorPixelFormat = .bgra8Unorm` (NOT `_srgb`), and the
probe renders into the same non-sRGB format.

So the whole `s2l()` conversion added when the reference-fitted model landed was
darkening the backdrop ~4x on device. ROUND 41's fill passed DISPLAY values, which
is why the phone looked right then and why the Mac eye (s2l -> ... -> gamma, which
round-trips back to display) kept agreeing with the screenshots while the phone
went black. Fixed by keeping the fit in display space and baking each corner's
multiplier through the eye's own transform (multiply in linear light, then encode):
the phone and the verified render now perform the same operation rather than
merely similar ones.

topFade needed the same correction: 0.497 is a LINEAR-space fit, so in display
space the equivalent is 0.503^(1/2.4) = 0.751 -> strength 0.249.

Probe lines now carry the palette and saturation (`pal=(r,g,b) sat= flip=`), so a
measurement identifies the track that produced it.

## ROUND 42T — five albums, and the direction rule was an artifact

Three more real screenshots arrived (IMG_2538/2539/2540: a greyscale cover, a
saturated purple one, a pale tan one) with their audio files, so the fitter was
generalised to a manifest (`reverse/reference_manifest.json`) that pairs each
screenshot with the audio file carrying its cover; cover colour and falloff
direction are computed from the file, never hand-typed. Extractor:
`reverse/fit_refs.py`, direction test: `reverse/fit_direction.py`, single shared
model: `reverse/fit_shared.py`.

**The 42Q direction rule does not survive five albums.** Each album was fitted both
ways with the colour rule held fixed:

    album    coverMean  coverDelta   downRMS   upRMS   winner  margin
    red          146.0      +17.5      5.58    4.57   up       1.01
    amber         71.7       -6.1      2.08    9.00   down     6.92
    bw           138.8      -10.7      3.90   11.59   down     7.69
    purple        92.2      +43.8      4.10    8.67   down     4.58
    tan          185.4      -25.6      4.42   18.68   down    14.26

Four of five want DOWNWARD, decisively; only red prefers upward and only by 1.0.
Cover brightness, cover vertical delta and cover saturation each predict the winner
3/5 — chance. So "the backdrop follows its own cover's gradient" was two-point
overfitting, and the per-track predictor was removed: the falloff is now a constant
(downward, corner split vTop 1.150 / vBot 0.305, topFade OFF — adding the decoded
top fade on top double-counts the drop).

**The shared model (5 albums: amber, bw, purple, tan + red treated separately):**

    chromaKeep = 1.673 - 0.170 * coverSat
    brightness = 0.569 - 0.109 * coverSat
    toneExp 0.642        chroma weights (R,G,B) = (0.885, 1.0, 1.196)

Joint RMS 4.0/255, leave-one-ALBUM-out 5.2/255 (worst 7.1) — the rule transfers,
which is the test the earlier two-album fit could not pass (its saturation terms
collapsed once a third album was added).

**Open question about `us.png`.** Its backdrop is FLAT (band means 108, 114, 113,
112, 112, 112, 112 — bottom/top ratio 1.02) while all four others fall (0.60-0.80).
Its provenance is unknown (downloaded, not a fresh screenshot), so it is either a
different UI/iOS state or not a genuine capture. It is the single input pulling the
model toward "flat", and it is excluded from the shared fit above.

## ROUND 42U — the reference set had one of OUR OWN renders in it

`us.png` — the red-album reference this whole line of work started from, and the
file I compared every render against — **was produced by our own renderer**, not by
Apple Music (user: "us.png is made by us, apple.png is made by apple"). The genuine
capture of the same album is `apple.png`.

Measured side by side, same album, same dead-zone rows:

    us.png (OURS)  band luma 95.0 100.2 99.3 98.5 97.0 96.6 96.5   bottom/top 1.02
    apple.png      band luma 71.0  79.1 77.2 75.6 70.0 66.5 62.2   bottom/top 0.88

So the model had been fitted to its own output: our field was flat and ~30% too
bright, and the fit dutifully reproduced that. This is also why "red prefers an
UPWARD falloff" (ROUND 42T) looked like a real exception — it was our flat render
being fitted. With `apple.png` in place, **all five references fall DOWNWARD** and
the direction question closes completely.

Corrections applied:
* `reverse/reference_manifest.json` now points the red album at `apple.png` and
  carries a `rejected` block listing `us.png`, its copy `reference_red.png` and
  `apple2.png` with the reason, so a future refit cannot silently re-ingest them.
* `reverse/make_compare_sheet.py` compares against `apple.png`.
* Refit on the five genuine references (`reverse/fit_shared.py`):

      chromaKeep = 1.497 (constant)         brightness = 0.569 - 0.085 * coverSat
      toneExp 0.642                         chroma weights (R,G,B) = (0.853, 1.0, 1.217)
      vertical   vTop 1.064  vBot 0.341     topFade OFF, always downward

  Joint RMS 4.7/255; leave-one-album-out 5.2/255 (worst 6.9). Note a whole class of
  earlier "findings" came from the same bad reference and should be treated as
  suspect until re-derived: the fixed-luminance wash, the 0.20 saturation target, the
  0.72 top/bottom ratio, and the luma-ramp corner scheme.

## ROUND 43 — ARTWORK LUMINANCE ANALYSIS decoded (MediaCoreUI 4.8MB re-import; storage-casualty recovery)

Both Ghidra project databases were destroyed by the user's storage cleanup (only 28K
.prp shells left). Re-imported: MediaCoreUI.dylib (4.8MB, DONE) + Music main binary
(20MB, in flight). All prior dump text survived.

**The chain (all in MediaCoreUI, shared-cache addrs):**
- `FUN_1c5adf710` — the Artwork Luminance Analysis computation itself, the ONLY site
  of the Rec.601 weights. SUM over 16 unrolled samples of
  `sqrt(0.299*r^2 + 0.587*g^2 + 0.114*b^2)` (weighted magnitude, weights 0.299/0.587
  as immediates, 0.114 from DAT_1c5be72b8 — read as double = 0.114 exactly),
  channels /255 before squaring (decompile shows `(x/255)^2`). 16 samples = a 4x4
  grid (unrolled x16 in the IR). Result feeds the band curve:
  `max(0, |L - 0.65| - 0.05)` — dead band [0.6, 0.7], confirmed exactly.
- `FUN_1c5ae0100` wraps it in os_signpost ("Artwork Luminance Analysis");
  `FUN_1c5adf3fc` is the signpost-wrapped SAMPLER (the image -> 16 points step;
  real math dispatched through a Swift closure, opaque at this level).
- `FUN_1c5ae0520` assembles/dispatches the treatment; failure logs
  "calculated impossible luminance of %f" guard the curve above.

**LUT variant selector decoded** (the function referencing "BackdropLUT"):
per treatment variant it stores a params object {_, _, _, STRENGTH, TARGET} where
(STRENGTH, TARGET) = (0.4, 0.5) or (0.1, 0.7) — chosen by variant enum
(`(variant & 0xff) == 2` / `param_2 & 1` branches). These are the numeric inputs
to the LUT-based color adjustment (DAT_1c5bd6920=0.4, DAT_1c5bd4e90=0.1,
DAT_1c5bd3188=0.2 as a third-case value, targets 0x3fe000=0.5 / 0x3fe666=0.7).

**Method note**: decompiled Swift here is signpost-heavy; decompiles of the
wrapper functions (FUN_1c5ae0100/0520/adf3fc) are noisy — the load-bearing math
is in FUN_1c5adf710 (clean) + the variant selector. DumpFns.java now resolves
DAT_ constants inline (dumpfns-lum.txt).

**ROUND 43 addendum — where the thread stops this session:**
FUN_1c5ae0520 (the "derived treatment" site) assembles a params object through
indirect Swift dispatch (`FUN_1c596d0e0` + block); the luma->{saturation, scrim,
colorRange} mapping is inside that closure chain, not in any single decompilable
function. NEXT: decompile FUN_1c596d0e0 + the captured block; cross-check against
the LUT selector constants {0.4/0.1 strength, 0.5/0.7 target}. The measurement side
(16-sample luma + band curve) is DONE and is enough to port the luminance driver
verbatim; only the curve->parameters mapping remains.

## ROUND 42X — THE BREATHING, MEASURED (user's 3-min screen recording of Apple, amber album)
Pipeline: ffmpeg crop 110:2290:0:130 (left-edge strip, avoids UI) -> 8x64 rgb24 @6fps
-> 1276 frames -> per-frame mean + 8-band profile. Findings:
- PERIOD 40.3s (blue-channel periodogram 40.3s, saturation 40.7s — agree).
- The cycle is a CHROMA oscillation at near-constant luma: sat 0.319<->0.553 while
  luma swings only 42.9..48.9 (amp 6/255). Apple re-saturates the same field; it
  does not brighten/darken it.
- Endpoint states (median of extreme deciles):
  brown (56,46,36) sat .32 | amber (56,41,26) sat .55
- Vertical: amber state more saturated toward the bottom (bands .45->.57);
  brown state flattens (with a band-3 UI contamination spike, ignore).
- Mapped through our wash+LUT chain: chromaKeep 0.873 <-> 1.038 (center = 42W's
  0.947, amp 0.083, sin at 40.3s). Implemented behind coverSat>0.5 so approved
  albums are untouched. OUR model's amber blue was 16/255 post-LUT; Apple's
  measured blue lives at 26..38 — the oscillation covers this.
- TODO cross-check: 40.3s is close to a 40s constant — check Apple's payload
  keyframes (Track::apply) for a 40.0 duration once the Music decode lands;
  also whether the waveform is sine or eased-hold (harmonics in the video say).

## ROUND 44 — PANACHE RUNTIME ENGINE DECODED (Music binary re-import complete)
The re-import (both subprocess demanglers disabled — see method note below) preserved
Swift symbols. Decoded from live xrefs + decompiles:

- `BlendingTimelinesDriver.init` (0x10087c6fc/0x10087c784): TWO TimelinesDrivers
  (old @+0x10, new @+0x18), EACH seeded from FUN_10087dac8 (the default config);
  +0x20 = 1.0 (double, the crossfade duration), +0x28 = 0, +0x30 = true.
- `Track.update(time:uniforms:)` (0x10088299c -> tail-jumps Track::apply 0x1008802ac):
  keyframe array at track+0x40, count at +0x10, stride 0x30:
  {+0x00 accumulated-start? (double, consumed via -0x20 duration), -0x18 easingId
  (uint5), -0x10/-0x8 value pair, [0] tag byte (0xff = hold/terminal)}.
  Walks keyframes; when time in [start, start+duration]: t=(time-start)/duration ->
  evaluator FUN_100881b24(t, fromVals, toVals, easingId...) -> setter
  FUN_100882048 writes the uniform field. Past all keyframes: hold last values.
- Blend math (FUN_100878d84 + helper FUN_100878bd8): per-field LINEAR weighted
  sum — scale every field of config by scalar, fadd both configs. The easing is
  in the TIME input, the field mix itself is linear. (Confirms 42-era note: mix
  easing lives at fw 0x8c11a8 on the time axis.)
- NEXT: who FILLS Track keyframes at runtime (real durations — is the breathing
  a 40.0s keyframe?) + the blur/refinement key values. Query: refs to
  Track.update / TimelinesDriver payload setters.

**METHOD NOTE (the import saga, for the record):** Music (20MB) wedged Ghidra
three ways: (1) External Links analyzer hang, (2) GNU demangler stdin pipe
deadlock, (3) Swift demangler spawning one `swift-frontend` per mangled symbol
(10s each x hundreds of thousands = days). Disable ALL THREE via preScript
(DisableExtLinks.java: External Links + Demangler GNU + Demangler Swift = false)
and give -scriptPath ABSOLUTE (Ghidra 12 rejects "."). Program name is "Music"
(binary filename), NOT MusicApplication. Headless commits only at the END —
killing a wedged run discards the whole import.
