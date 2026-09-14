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
  color = tex.rgb (fallback 0.3 gray if no texture)
  color = mix(color, 0, blackScrimAlpha + layerIndex*0.01)
  color = (color - 0.5) * (1 + 0.07*whiteScrimAlpha) + 0.5          // contrast, pivot 0.5
  color = BT.709 saturationMatrix(color, saturation + spectrumPower.z*0.17)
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
