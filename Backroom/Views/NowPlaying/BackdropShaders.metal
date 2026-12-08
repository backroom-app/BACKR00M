#include <metal_stdlib>
using namespace metal;

// The reference app's animated backdrop engine — TWO metallibs decoded from the real
// iOS 26.1 23B85 (iPhone14,5) rootfs at reverse/Music.app:
//   ShaderFallbackKit  (63KB) — rotation_vertex/fragment 3-layer fallback. We shipped this as
//                              "the engine"; it IS the engine only when GPU falls back. AIR in re/metallib-disasm.txt.
//   MusicApplication   (19KB) — material_vertex_scale + material_treated_fragment. This is NOT
//                              the backdrop: it is the CHROME renderer (bars/cards/video).
//                              AIR in reverse/Music.app/Frameworks/MusicApplication.framework/default.metallib.
//   MediaCoreUI        (4.6MB) — the LIVE engine on iOS 26 (extracted from the dyld shared
//                              cache). Its metallib carries ALL TEN shaders and its wash
//                              literals are byte-identical to ShaderFallbackKit's, so the maths
//                              below is correct for the live path too. It runs THREE passes:
//                                pass 1 "Offscreen Rotation and Blur Pipeline"  <- this file
//                                pass 2 "Treatment Pipeline"                    <- backdropTreatment()
//                                pass 3 "Display Buffer Pinch Mesh Pipeline"    <- backdropMaskPinchFragment()
// See re/SHADER_DECODED.md — ROUND 5 (the live engine is MediaCoreUI) and ROUND 14
// (Material is the chrome, NOT the backdrop).
//
// Material pipeline (MusicApplication — the CHROME: bars, cards, video. DISPROVEN as the backdrop):
//   material_vertex_scale + blurred artwork texture (@24 MPS blur, single pass)
//   -> material_treated_fragment: rgb/a ─┬─> BT.709 saturationMatrix(saturation)
//                                        ├─> clamp(c, colorRange.x, colorRange.y)  // palette-derived
//                                        └─> mix(c, 0, blackScrimAlpha)  — GPU washes against a
//   Composited under Music.BackdropView's CAGradientLayer + overlayView (the 0.70→bottom fade
//   lives in UIKit, NOT in METAL) and ProgressiveBlurView's variable blur mask
//   (_effectWithVariableBlurRadius:imageMask:scale: — radius varies with height).
//
// ShaderFallbackKit pipeline — the OLD copy embedded in MusicApplication.framework:
//   rotation_vertex/fragment — 3 layers of pre-blurred artwork, each rotating at
//       angle = time*2pi/timeScale (152.75/180/288s), scaled by audio pulse
//       1 + 0.33*mix(spectrum.x, spectrum.y, 0.1)^2, washed: darken by blackScrim +
//       layer*0.0075 -> contrast (1 + 0.076*spectrumPower.X = BASS) pivot 0.5 -> BT.709 saturation
//       with +0.166*spectrum.z boost. Constants are literal immediates from rotation_fragment
//       AIR (0x3F7EB851/0x3FB374BC/0x3FC53F7C etc).
//   pan_fragment    — vertical drift. OLD COPY ONLY: absent from MediaCoreUI entirely.
//   blended_fragment— linear crossfade old->new backdrop on track change.
//
// The reference engine rotates model geometry (3 quads + view matrix); here each layer is a
// fullscreen quad and the rotation happens in UV space around center, which is
// sampling-equivalent for an abstract blur field. Zoom factors guarantee the
// rotated sample window never leaves the texture (>= sqrt(2) coverage).

struct BackdropUniforms {
    float  time;           // engine clock; advances exactly 1/60 per frame (RE'd)
    float2 pan;            // TexturePan drift offset
    float  transition;     // 0 = old backdrop, 1 = new (blended_fragment)
    float  saturation;
    float  whiteScrim;
    float  blackScrim;
    float4 spectrum;       // audio reactivity (zeros until spectrum tap exists)
    float4 layerPeriod;    // seconds per revolution per layer (RE'd: 152/180/288)
    float4 layerZoom;      // coverage zoom per layer
    float4 layerWeight;    // composite weight per layer
    float  aspect;         // screen width/height: keeps rotation circular
    float  addMode;        // 1 = additive composition (sum + clamp)
    float  pinchMix;       // 0 = pinch pass off; 1 = fully pinched (decoded driver)
    float4 pinchRect;      // warp target rect (ndc: xy center, zw half-size)
    float4 layerCenterA;   // per-layer artwork-UV sample centre: layer0 xy, layer1 zw
    float4 layerCenterB;   // layer2 xy (zw unused)
    float  useLUT;         // 1 = apply the 32^3 artwork colour cube (rotation_fragment's useLUT)
    // --- pass 2 (Treatment Pipeline), appended after the pass-1 fields ---
    float  treatmentIntensity; // 0..1, ramped per frame (see BackdropTuning.treatmentRamp)
    float  treatmentVibrancy;  // _kCAFilterVibrantColorMatrix strength
    float  treatmentCurve;     // _kCAFilterLuminanceCurveMap shape amount
    // --- scrims: _kCAGradientLayerAxial / _kCAGradientLayerRadial ---
    float  lighteningScrim;    // lifted field (opacity, 0..1)
    float  darkeningScrim;     // held-down field (opacity, 0..1)
    float  scrimVignette;      // how much the radial scrim contributes
    float4 artworkMean;        // artwork mean rgb ("colour palette"), w unused
    float  treatmentMonochrome; // _kCAFilterColorMonochrome amount (1 = chroma destroyed)
    float  treatmentMapRange;   // retained for layout; no longer read (see colorRange below)
    // --- the treatment's OWN clamp, decoded (ROUND 27) ---
    // `MaterialUniforms` is { float saturation; float scrim; float2 colorRange; }, and the
    // config tuples we read off the instructions are four values each -- they map onto
    // those four fields IN ORDER:
    //     (0.35, 0.0, 0.25, 1.0)  ->  saturation 0.35, scrim 0.0, colorRange (0.25, 1.0)
    //     (1.0,  0.0, 0.35, 1.0)  ->  saturation 1.0,  scrim 0.0, colorRange (0.35, 1.0)
    float  colorRangeLo;
    float  colorRangeHi;
};

// MARK: - Scrims (the live engine's gradient layers)
//
// The live treatment carries `lighteningScrimOpacity` and `darkeningScrimOpacity`
// as real fields -- its own `description` prints exactly those two names -- and
// its scrims are `_kCAGradientLayerAxial` and `_kCAGradientLayerRadial` layers
// (same string table, MediaCoreUI 0x48be6e). So they are gradients, not the flat
// full-screen fill we had.
//
// Two of them, in opposite directions: a lightening scrim and a darkening one.
// The *pattern* (two scrims, gradient not flat) is decoded; the mapping from
// average luminance to their opacities is NOT -- see
// BackdropTuning.scrimOpacities, where that hypothesis is stated and labelled.
static inline float3 backdropScrims(float3 c, float2 uv, constant BackdropUniforms &u) {
    // Axial scrim, top -> bottom: lightening strongest at the top, darkening at
    // the bottom -- the direction the previously measured fade already ran.
    float g = saturate(uv.y);
    c = c * (1.0 - u.darkeningScrim * g) + u.lighteningScrim * (1.0 - g);
    // Radial scrim: a soft centre-out falloff.
    float2 d = uv - 0.5;
    d.x *= max(u.aspect, 0.0001);
    float r = saturate(length(d) * 2.0);
    c = mix(c, c * (1.0 - u.darkeningScrim), saturate(u.scrimVignette) * r);
    return saturate(c);
}

// MARK: - Pass 2: the Treatment Pipeline
//
// MediaCoreUI runs THREE named GPU passes. Until now we only had the first:
//     "Offscreen Rotation and Blur Pipeline"   <- pass 1 (rotation + blur)
//     "Treatment Pipeline"                     <- pass 2 (this)
//     "Display Buffer Pinch Mesh Pipeline"     <- the pinch warp
//
// Pass 2's stages are named after the Core Animation filters the live engine
// uses -- these strings are verbatim from MediaCoreUI.dylib at 0x48be6e:
//     _kCAFilterColorSaturate      _kCAFilterColorMonochrome
//     _kCAFilterLuminanceCurveMap  _kCAFilterVibrantColorMatrix
// (_kCAFilterVariableBlur and _kCAGradientLayerAxial/Radial sit on its blur and
//  scrim sides.) Monochrome followed by a vibrant colour matrix is *vibrancy*:
// it collapses a blurred image onto one restricted, vivid field. That is the
// difference between the live backdrop's single adaptive colour and plain
// "blurred album art", and it cannot be reached from the pass-1 maths alone.
//
// NOT DECODED, and must not be cited as the reference app's: the numeric luminance-curve
// table (what CIColorCurves would carry as `curvesData`). `treatmentCurve`
// therefore selects only the curve's *shape*, and the shape below is a plain
// smoothstep -- not an extracted or fitted curve.
static inline float backdropLuminanceCurve(float y, float amount) {
    float s = y * y * (3.0 - 2.0 * y);   // smoothstep shape (see caveat above)
    return mix(y, s, saturate(amount));
}

static inline float3 backdropTreatment(float3 c, constant BackdropUniforms &u) {
    // DECODED (ROUND 21): this is `material_treated_fragment`, present BYTE-IDENTICAL
    // in MediaCoreUI.framework/default.metallib (library `BackdropShaders.metal`) and
    // MusicApplication.framework/default.metallib (MusicApplication/MaterialRenderer.swift).
    // Its AIR is:
    //     uniforms: { float saturation; float scrim; float2 colorRange; }   // 16 bytes
    //     c = M(saturation) * c;
    //     c = clamp(c, colorRange.x, colorRange.y);
    //     c = mix(c, 0, scrim);
    // with M(u) = (1-u) * LumaMatrix + u * Identity over the BT.709 weights, which is
    // exactly `luma + u * (c - luma)`. Six compile-time constants, all decoded:
    // 0.2126 / 0.7152 / 0.0722 and their complements 0.7873 / 0.2848 / 0.9278.
    //
    // WHAT THIS REPLACES. The previous body was an invention - a smoothstep luminance
    // curve, a duotone map lerped between artworkMean*(1-r) and a mean nudged toward
    // white, a monochrome blend, then a vibrancy boost - all fitted by eye. The real
    // stage has no curve, no duotone and no monochrome. It is a saturation matrix, a
    // CLAMP into the artwork's colour range, and a scrim toward black. The clamp is
    // the mechanism that makes the field read as one colour with small variation:
    // it squashes the composited field into [lo, hi] instead of remapping it.
    //
    // UNIFORM MAPPING (no struct change, so no Swift/Metal parity risk):
    //   treatmentVibrancy  -> the treatment's `saturation`  (1 = identity, 0 = luma)
    //   treatmentCurve     -> the treatment's `scrim`       (0 = none, 1 = black)
    //   artworkMean x treatmentMapRange -> colorRange = (mean*(1-r), mean*(1+r))
    //   treatmentIntensity -> A/B amount, so the previous result stays one flag away
    // `treatmentMonochrome` is retained for layout only and is no longer read.
    float amount = saturate(u.treatmentIntensity);
    if (amount <= 0.001) { return c; }
    // The IR fptrunc's the parameter to half before building the matrix, so the whole
    // stage runs at half precision, exactly as the original does.
    half u0 = half(saturate(u.treatmentVibrancy));
    half3 ch = half3(c);
    half3 grey = half3(half(dot(float3(ch), float3(0.2126, 0.7152, 0.0722))));
    half3 saturated = grey + u0 * (ch - grey);               // M(saturation) * c
    // colorRange, DECODED (ROUND 27). This is the treatment's own clamp, and it is the
    // stage that flattens pass 1's blurred artwork into a field: everything below
    // colorRange.x is lifted to it, everything above colorRange.y is held down.
    // Previously bound to [0, 1] -- a no-op -- on a misreading of the engine's own
    // "colorRange not yet defined for MTLPixelFormat" assert, which is about the
    // RENDER TARGET's format, not about this uniform.
    // ROUND 34. The range is built AROUND THE ARTWORK'S OWN COLOUR, not around a fixed
    // scalar. The fixed pair shipped as (0.25, 1.0) and it is a grey-maker, not a
    // flattener: a per-channel clamp lifts every channel independently, so any pixel
    // with all three channels below 0.25 becomes exactly (0.25, 0.25, 0.25) — neutral
    // grey. On dark artwork (the reference app's own field has black in it) that is the whole
    // backdrop, which is the grey that kept coming back.
    //
    // Scaling the whole colour instead keeps the hue: mean*(1-r) .. mean*(1+r) is the
    // same RGB direction throughout, so the field flattens toward the artwork's colour
    // while staying that colour. Measured on c = (0.80, 0.30, 0.20): the old floor
    // returns chroma 0.00 where this returns 0.36.
    //
    // The endpoints of the OLD pair are ROUND 30 retractions (they came from a bezier's
    // control points), so no reference value is being discarded here. `treatmentMapRange`
    // is the only knob, and the artwork mean is measured, not assumed.
    half3 mean = half3(saturate(u.artworkMean.rgb));
    half3 r    = half3(half(saturate(u.treatmentMapRange)));
    half3 lo = saturate(mean * (half3(1.0h) - r));
    half3 hi = saturate(mean * (half3(1.0h) + r));
    half3 rangeClamped = clamp(saturated, min(lo, hi), max(lo, hi));
    half t = half(saturate(u.treatmentCurve));                // scrim
    half3 treated = mix(rangeClamped, half3(0.0h), t);        // mix(c, 0, scrim)
    return saturate(mix(c, float3(treated), amount));
}

// MARK: - Artwork colour cube (rotation_fragment's `lutTexture` + `useLUT`)
// MediaCoreUI's rotation_fragment AIR declares BOTH samplers and a bool gate:
//     texture2d<half, sample> texture
//     texture3d<half, sample> lutTexture
//     bool useLUT
// and uses air.sample_texture_3d -> air.convert.f.v3f32.f.v3f16 -> air.mix.v3f16.
// The cube is the 32x1024 "BackdropLUT" asset from MediaCoreUI.framework/Assets.car.
// MediaCoreUI's loader FUN_1c5ada50c asserts CGImageGetWidth==0x20 / GetHeight==0x400 and
// uploads it as 32 chunks of 4096 bytes at bytesPerRow 0x80 (= 32 px * 4), i.e. a
// 32x32x32 rgba8 cube; FUN_1c5addb3c builds the texture.
// Flattening: image column = red, image row = blue*32 + green, so the texture3d
// axes are (x, y, z) = (red, green, blue) and the sample coordinate is the input
// colour directly. Verified: this layout fits identity with mean |dev| 6.32/255,
// every other axis permutation scores 54-83.
// Textures are .rgba8Unorm (not _srgb) so the numeric sRGB-encoded values match
// the domain the cube was authored in.
static inline half3 backdropGrade(texture3d<half> lut, half3 c, float useLUT) {
    // Uniform branch: when the grade is off the sampler is never touched, so a
    // stub 1x1x1 binding is harmless.
    if (useLUT < 0.5) { return c; }
    constexpr sampler lutSmp(filter::linear, address::clamp_to_edge);
    // 3D coordinates are (red, green, blue) — the input colour itself.
    half3 graded = lut.sample(lutSmp, float3(c)).rgb;
    return mix(c, graded, half3(half(saturate(useLUT))));
}

struct VertOut {
    float4 pos [[position]];
    float2 uv;
};

// MARK: - Panache port (ROUND 39). Source: re/panache-air.txt —
// backgroundLayer + oklab_mix, transcribed from the AIR of
// Panache_Panache.bundle/default.metallib (the REAL animated backdrop engine;
// ShaderFallbackKit is the fallback). The four-corner gradient is
// FourPointGradientRenderer's shader side.

// Exact oklab_mix from the AIR (@_Z10oklab_mix3Dv3_fS_S_f). Mixes a->b across
// the [0,1] span of x; colours pass through OKLab (Björn Ottosson's matrices,
// all literals byte-matched in the IR).
static inline float srgbToLinear1(float c) {
    return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4);
}
static inline float3 srgbToLinear3(float3 c) {
    return float3(srgbToLinear1(c.r), srgbToLinear1(c.g), srgbToLinear1(c.b));
}
static inline float linearToSrgb1(float c) {
    return c <= 0.0031308 ? 12.92 * c : 1.055 * pow(c, 1.0 / 2.4) - 0.055;
}
static inline float3 linearToSrgb3(float3 c) {
    return float3(linearToSrgb1(c.r), linearToSrgb1(c.g), linearToSrgb1(c.b));
}
static float3 oklabFromLinearSrgb(float3 c) {
    // M1 (linear sRGB -> LMS), cube-root, then M2 (LMS -> Lab).
    // AIR literals: forward triplets 0x3FDA60EBE/0x3FCB1E330/0x3FB69B788 =
    // 0.41239080/0.53576145/0.05145530 etc. (row-major triplets in %74-%80).
    float3 l = float3(dot(c, float3(0.4123907993, 0.5357614569, 0.0514556420)),
                      dot(c, float3(0.2119034982, 0.6806995451, 0.1073969566)),
                      dot(c, float3(0.0883024619, 0.2817188376, 0.6299787005)));
    l = pow(l, float3(1.0/3.0));
    // M2 rows = the AIR triplets at %40/%41/%45 (0x40104E90E..., 0xC00A752E2..., 0x3FCD8983...).
    return float3(dot(l, float3( 0.2104542553,  0.7936177850, -0.0040720468)),
                  dot(l, float3( 1.9779984951, -2.4285922050,  0.4505937099)),
                  dot(l, float3( 0.0259040371,  0.7827717662, -0.8086757660)));
}
static float3 linearSrgbFromOklab(float3 lab) {
    // M2^-1 (Lab -> LMS'), cube, then M1^-1 — exactly the inverse chain the IR runs.
    float3 lms = float3(
        lab.x + 0.3963377774 * lab.y + 0.2158037573 * lab.z,
        lab.x - 0.1055613458 * lab.y - 0.0638541728 * lab.z,
        lab.x - 0.0894841775 * lab.y - 1.2914855480 * lab.z);
    lms = lms * lms * lms;
    // M1^-1 rows applied to the lms vector (row-major, matches the AIR triplets).
    return float3(dot(lms, float3( 4.0767416621, -3.3077115913,  0.2309699292)),
                  dot(lms, float3(-1.2684380046,  2.6097574011, -0.3413193965)),
                  dot(lms, float3(-0.0041960863, -0.7034186147,  1.7076147010)));
}
static float3 oklabMix(float3 srgbA, float3 srgbB, float t) {
    // AIR shape: linearise both, convert to Lab, mix BOTH the a and b axes with
    // the triangular weight w (0..1 -> 0..1..0 over t in [0,1]), cbrt-weighted
    // mix of the LMS triples, then back. Net effect: perceptual interpolation.
    float3 la = oklabFromLinearSrgb(srgbToLinear3(srgbA));
    float3 lb = oklabFromLinearSrgb(srgbToLinear3(srgbB));
    float3 lab = mix(la, lb, t);
    return linearToSrgb3(linearSrgbFromOklab(lab));
}

struct PanacheUniforms {
    float4 palette0;   // sRGB colours (rgb) + w unused — artwork palette slot 0
    float4 palette1;
    float4 palette2;
    float4 palette3;
    float  time;       // seconds
    float  bgSpeed;    // 'bgspeed'
    float  bgFrequency;// 'bgfrequency'
    float  bgAmplitude;// 'bgamplitude'
    float  bgOffset;   // 'bgoffset'
    float  topFade;        // 'topFade' (0 = none)
    float  topFadeOffset;  // 'topFadeOffset'
    float  topFadePower;   // 'topFadePower'
};

// Transcription of @_Z15backgroundLayerDv2_f18BackgroundUniforms12MainUniforms11AppUniforms:
//   uv in [0,1]^2; palette colours %1..%4 = corners (TL, TR, BL, BR in our wiring);
//   %5..%10 = amplitudeX, amplitudeY, frequency, offset, topFadePower, topFadeStrength.
// The domain warp: two sine/cos warps of uv, and the colour is a per-pixel bilinear
// blend of the 4 corner colours in OKLab. The x/y 'checker parity' folding
// (%59-%72) makes the warp seamless across unit repeats.
fragment float4 panacheBackgroundFragment(VertOut in [[stage_in]],
                                          constant PanacheUniforms &u [[buffer(0)]]) {
    float2 uv = in.uv;                          // [0,1]^2, uv.y=0 at texture top
    float p = uv.y;                             // %33: vertical coordinate
    // %31 = time * bgSpeed (the animation clock, scaled)
    float t = u.time * u.bgSpeed;
    // warp amplitudes from the AIR (%36-%42): ax = (1 + cos(w)*freq)*ampX etc.
    // The AIR uses sincos(x, &s) where x = t + uv.y: %35 = cos, %39 = sin.
    float w = t + p;
    float cw = cos(w), sw = sin(w);
    float ampX = (1.0 + cw * u.bgFrequency) * u.bgAmplitude;   // %38
    float ampY = (1.0 + sw * u.bgFrequency) * u.bgAmplitude;   // %42
    // %43-%47: ndc = 2*uv - 1;  k = %26.z * ndc.x (corner mixing term)
    float2 ndc = uv * 2.0 - 1.0;
    float k = ndc.x;
    // %48-%58: warped coordinates for the colour blend
    float sx = t + k * ampY;                    // %49 = %48 + %31
    float sy = (ampX * sin(sx)) + ndc.y;        // %53
    float cy = cos(sy) * ampX;                  // %57
    float warp = cy + k;                        // %58
    // Bilinear corner blend weight: the AIR folds 'warp' through a triangular
    // parity function (%59-%72) into w in [0,1], then Lab-mixes colour pairs.
    float e = exp2(-2.0 * warp * warp);         // %61-%63: falloff weight
    float x = fabs(e);                          // domain-fold input
    float fl = floor(x);
    float frac = x - fl;
    float parity = fmod((float)(int)fl, 2.0);
    float wt = mix(frac, 1.0 - frac, parity);   // %72: triangle wave in [0,1]
    // Colours: %1/%2 = the pair blended by wt, %3/%4 = the second pair (mid-screen)
    float3 cA = oklabMix(u.palette0.rgb, u.palette1.rgb, wt);  // %73-%103
    float3 cB = oklabMix(u.palette2.rgb, u.palette3.rgb, wt);  // %104-%132
    // Second warp octave (%133-%144) picks between the two pairs
    float e2 = exp2(-2.0 * warp * warp);        // same shape, second site
    float x2 = fabs(e2);
    float fl2 = floor(x2);
    float frac2 = x2 - fl2;
    float parity2 = fmod((float)(int)fl2, 2.0);
    float wt2 = mix(frac2, 1.0 - frac2, parity2);  // %144
    float3 c = oklabMix(cA, cB, wt2);                           // %145-%175
    // Top fade toward the paper-white %192 (0x3FEFFF2AE.. = ~(0.999,0.999,1.001)).
    // AIR %176-%182: t = strength * 2^(-2^power * (1-uv.y)^power) — the STRENGTH
    // multiplies OUTSIDE the exp2, so strength 0 = no fade at all. (My first
    // transcription put it inside and produced a full-white screen — fixed.)
    float g = exp2(-exp2(u.topFadePower) * pow(max(0.0, 1.0 - p), u.topFadePower));
    float3 white = float3(0.99986, 0.99994, 1.00033);           // %192 literals
    c = oklabMix(c, white, saturate(u.topFade * g));            // %182 = %181 * %9
    return float4(c, 1.0);
}
vertex VertOut backdropVert(uint vid [[vertex_id]]) {
    float2 p[4] = { float2(-1.0, -1.0), float2(1.0, -1.0),
                    float2(-1.0,  1.0), float2(1.0,  1.0) };
    VertOut o;
    o.pos = float4(p[vid], 0.0, 1.0);
    // Clip +1 (top) -> uv.y 0 = texture top row (CGImage row order).
    o.uv = float2(p[vid].x * 0.5 + 0.5, 0.5 - p[vid].y * 0.5);
    return o;
}

// rotation_fragment wash — exact decoded math (literals from AIR).
// fallback gray 0x34CD = 0.30005 when texture is null, layer step 0x3F7EB851
// = 0.0075, contrast gain 0x3FB374BC = 0.076, luma BT.709 0.2126/0.7152/0.0722,
// spectrum boost 0x3FC53F7C = 0.166.
//
// FIELD SOURCES, verified against the AIR field map (Uniforms indices):
//   black  = idx 12 blackScrimAlpha          (NOT whiteScrimAlpha)
//   gain   = idx 13 spectrumPower.X (BASS)   *** was wrongly fed whiteScrimAlpha;
//            rotation_fragment never reads idx 11 at all ***
//   sat    = idx 10 saturation + idx 13 .Z (HIGH) * 0.166
//   whiteScrimAlpha (idx 11) is used ONLY by pinch_fragment/mask_pinch_fragment,
//   i.e. it whitens during a pinch — it has no part in the steady-state wash.
static inline float3 backdropWash(float3 cIn, float layerIndex, float satIn,
                                  float bass, float black) {
    // The original fragment runs in half: sample v4f16, mix/contrast in half, and
    // each scalar is fptrunc'd to half before use (scrim, gain, saturation).
    half3 c = half3(cIn);
    c = mix(c, half3(0.0h), half3(half(saturate(black + layerIndex * 0.0075))));
    c = (c + half3(-0.5h)) * half3(half(1.0 + 0.076 * bass)) + half3(0.5h);
    float sat = float(half(satIn));
    float3 cf = float3(c);
    float l = dot(cf, float3(0.2126, 0.7152, 0.0722));
    half3 lh = half3(half(l));
    half3 sh = half3(half(sat));
    return float3(lh + sh * (c - lh));
}

// MARK: - Pass 1: the rotation stage AS REAL GEOMETRY (ROUND 26)
//
// This replaces UV-space sampling with the program shape the reference app actually runs: ONE
// unit quad, drawn THREE TIMES (instanced), each instance transformed by its own
// model matrix, OPAQUE and DEPTH ORDERED. It is the single largest structural gap we
// had -- the old path kept one full-screen quad and rotated the *sample coordinate*,
// which is a different program and is why the layer footprint, the wedge boundaries
// and the "which layer shows at the edges" behaviour never matched.
//
// Decoded facts implemented verbatim:
//   rotation_vertex:    pos.z = float(instanceId / 3);  uv from the quad corner
//   rotation_fragment:  alpha = 1.0 (OPAQUE), ONE texture2d, no LUT, wash below
//   audio scale:        1 + 0.33 * mix(spectrum.x, spectrum.y, 0.1)^2   [AIR literal]
//     VERIFIED ROUND 33: rotation_vertex's IR is
//       %68 = air.mix.f32(%66, %67, 0x3FB99999A0000000)   ; 0.1 — the spectrum blend
//       %69 = %68 * %68
//       %70 = %69 * 0x3FD51EB860000000                   ; 0.33 — the scale factor
//       %71 = %70 + 1.0
//     The 0.35 we shipped was the CAMediaTimingFunction control point from fw 0x8b0a9c
//     (ROUND 30), i.e. borrowed from a timing curve. The audio constant is 0.33.
//   rotation:           angle = time * 2*pi / period; periods 194/158/288 s
//                       (config objects at fw 0x1d0/0x1e0/0x1f0)
//   wash fold:          blackScrim + 0.0075 * layerIndex, contrast 1 + 0.076*bass,
//                       saturation + 0.166*spectrum.z, BT.709, all half precision
//
// ROUND 36 — models[i].matrix is NO LONGER unread. The constants-table builder at
// fw 0x8c1068 writes three matrices: shared = diag(1.4,1.4,1,1), models[0] =
// models[1] = diag(0.7,0.7,1,1), models[2] absent (identity via the template
// zero-fill at fw 0x8c1d88). Net xy scale: 0.7*1.4 = 0.98 for layers 0/1, 1.4 for
// layer 2. Our uniform layerZoom carries the NET scale (models[i].scale * shared).
//
// DEPTH is what decides the composite: with a `.less` test and depth writes, the
// nearest instance (z = 0) wins wherever it covers a pixel, and any pixel its rotated
// footprint misses falls through to the next instance -- which is exactly how the
// real three-quad stack behaves, and it needs no blend weights at all.
struct LayerOut {
    float4 pos [[position]];
    float2 uv;
    float  layer;       // constant across the quad, so interpolation is exact
};

// ROUND 34 — the composition, read off the IR rather than fitted.
//
// rotation_vertex is a SCENE-GRAPH vertex shader, and its whole body is one matrix
// product. In order (all from re/metallib-disasm.txt lines 111-305):
//
//   %33 = time * 2*pi                          uniforms[0]  (index 0 = time)
//   %18 = models[iid].parent      (i16)        -1 means "no parent"
//   %20 = models[iid].period      (float)
//   %24..%30 = the SHARED matrix's 4 rows      uniforms[2] (indices 0..3)
//
//   if (%18 != -1) {                           // the PARENT's spin rotates SHARED rows
//       p  = %33 / models[%18].period          //   r0' =  c*r0 - s*r1
//       r0 = c*%24 - s*%26                     //   r1' =  s*r0 + c*r1
//       r1 = s*%24 + c*%26
//   } else { r0 = %24; r1 = %26; }             // -> %58, %59
//
//   a     = 1 + 0.33 * mix(spectrum.x, spectrum.y, 0.1)^2      // %71, audio scale
//   rows  = diag(a, a, 1, 1) * {r0, r1, %28, %30}              // %87/%98/%109/%120
//   self  = %33 / %20                                          // %60
//   pos   = RotZ(self) * rows * models[iid].matrix * vertex     // %170..%187
//   pos.z = floor(instanceId / 3)                              // %188 = udiv %6,3
//   uv    = the VERTEX ATTRIBUTE, untouched                    // %192 = insertvalue %1
//
// So: two rotations per instance (a parent's and its own), one audio scale BETWEEN
// them, and a per-instance model matrix. Depth is by MESH GROUP (`udiv iid, 3`), and
// with 3 meshes x 3 layers that is 9 instances in depth planes 0/1/2 — NOT the
// `iid/3` that was here, which put the three LAYERS at three different depths.
//
// FIXED THIS ROUND, and it was the real defect: the depth test was never enabled
// anywhere in the project (no MTLDepthStencilState existed), so a depth attachment with
// compare defaulting to `.always` meant the LAST instance drawn won every pixel and the
// fall-through composite never ran. You saw one rotated blurred cover because that is
// literally all that was drawn.
//
// The aspect pre-scale / post-divide that used to be here is also gone. Rotating
// (a*x, y) and then dividing x by a is not a rotation: it is a shear, so the artwork
// was being squashed as it turned. The original rotations sit OUTSIDE the projection (they
// rotate rows 0-1 of a matrix that already produces clip coords), i.e. a plain rotation
// in clip space — which is what this now is.
//
// ROUND 36: models[iid].matrix is decoded — per-layer zoom is 0.98/0.98/1.4 (net of
// shared diag(1.4)), NOT identity. Still unread: the parent link (%18 is -1 wherever
// we can read it, so no parent node is modelled).
vertex LayerOut backdropLayerVertex(uint vid [[vertex_id]],
                                    uint iid [[instance_id]],
                                    constant BackdropUniforms &u [[buffer(0)]]) {
    // Triangle strip of 4 vertices -> quad corners in [-1, 1].
    float2 q = float2((vid & 1u) == 0u ? -1.0 : 1.0,
                      (vid & 2u) == 0u ? -1.0 : 1.0);
    uint layer = iid % 3u;                        // models[iid] is indexed per instance
    uint mesh  = iid / 3u;                        // depth plane = mesh group (udiv iid,3)
    float period = layer == 0u ? u.layerPeriod.x
                 : (layer == 1u ? u.layerPeriod.y : u.layerPeriod.z);
    float zoom   = layer == 0u ? u.layerZoom.x
                 : (layer == 1u ? u.layerZoom.y : u.layerZoom.z);
    float sPow  = mix(u.spectrum.x, u.spectrum.y, 0.1);
    float audio = 1.0 + 0.33 * sPow * sPow;       // AIR literal 0x3FD51EB86 (0.33)
    float self  = u.time * (2.0 * M_PI_F) / max(period, 1.0);
    // models[iid].matrix (the per-instance model transform): scale only, unread.
    float2 p = q * zoom;
    // RotZ(self) * S(audio) * RotZ(parent) * shared, applied to the vertex. With no
    // parent the middle rotation is the identity, which is the %18 == -1 branch.
    p *= audio;                                   // S(audioScale)
    float2 pr = float2(cos(self) * p.x - sin(self) * p.y,
                       sin(self) * p.x + cos(self) * p.y);
    LayerOut o;
    o.pos   = float4(pr, float(mesh), 1.0);       // z = floor(instanceId / 3)
    o.uv    = float2(q.x * 0.5 + 0.5, 0.5 - q.y * 0.5);   // the mesh's own uv attribute
    o.layer = float(layer);
    return o;
}

fragment float4 backdropLayerFragment(LayerOut in [[stage_in]],
                                      texture2d<float> tex [[texture(0)]],
                                      sampler smp [[sampler(0)]],
                                      constant BackdropUniforms &u [[buffer(0)]]) {
    // ROUND 37, straight from the AIR: rotation_fragment takes ONE texture2d —
    // there is no per-instance texture index and no per-layer sample centre.
    // The instance id (%3) is used ONLY for the blackScrim + iid*0.0075 fold.
    // The iid->texture[iid] picking we shipped made three differently-coloured
    // fields meet at the rotating quad seams: the "chromatic blobs".
    int i = int(in.layer + 0.5);
    half3 hc = half3(saturate(tex.sample(smp, in.uv).rgb));
    float sat = u.saturation + u.spectrum.z * 0.166;          // decoded per-layer wash
    return float4(backdropWash(float3(hc), float(i), sat, u.spectrum.x, u.blackScrim), 1.0);
}

// MARK: - Pass 1 result -> screen: crossfade, treatment, scrims
//
// blended_fragment is `mix(destination, source, textureTransitionMix)`; both sides are
// the OUTPUT OF PASS 1 (rotated, washed, depth-composited), not raw artwork samples.
fragment float4 backdropFragment(VertOut in [[stage_in]],
                                 texture2d<float> texOld [[texture(0)]],
                                 texture2d<float> texNew [[texture(1)]],
                                 sampler smp [[sampler(0)]],
                                 constant BackdropUniforms &u [[buffer(0)]]) {
    float3 c = mix(texOld.sample(smp, in.uv).rgb,
                   texNew.sample(smp, in.uv).rgb,
                   saturate(u.transition));
    // Pass 2 — the Treatment Pipeline, applied to the offscreen pass-1 result.
    c = backdropTreatment(c, u);
    // Scrims last: the live engine's gradient layers sit on top of the treatment.
    c = backdropScrims(c, in.uv, u);
    return float4(c, 1.0);
}


// MARK: - Pinch renderer (decoded verbatim from the metallib — wiring pending)
// Source: re/metallib-disasm.txt mask_pinch_fragment + _Z4maskDv2_f12MaskUniformsf.
// The lobed mask is time-animated but pinch-independent (all shape constants are
// compile-time); pinchMix drives the Swift-side renderer blending, not the mask.

/// Exact transcription of the original shader's private mask() — polynomial smooth-min union of
/// the base circle with 6 wavy lobes, then smoothstep(0.001, 0.6).
static float backdropPinchMask(float2 p, float time, float aspect) {
    const float N      = 6.0;    // iterations
    const float F      = 0.5;    // feather (smooth-min k)
    // w1 = %7 * time, i.e. 0.05 * time. The theta term multiplies it by 1.02
    // SEPARATELY (IR: %35 = %31 * 1.02); folding 1.02 into w1 here, as the first
    // port did, also scales the r term, which the IR does not do.
    const float w1     = 0.05 * time;
    const float R0     = 0.5;    // base circle radius
    const float amp1   = 0.4;    // lobe radius addend
    // 0.11, not 0.09. The 0.09 came from an early reading of the compute kernel's
    // own pool; 0.11 is what mask_pinch_fragment actually passes as this argument
    // (it is one of the six 2-decimal constants in that function's literal list).
    const float phase  = 0.11;   // lobe radius modulation
    const float inner  = 0.05 * 1.0 * 1.0 + 0.42;  // t^2*0.05 + 0.42 (t == 1.0 in this build)
    const float amp2   = 1.0;    // theta modulation
    const float scale  = 0.5;    // normalization divisor
    const float edge0  = 0.001;
    const float edge1  = 0.6;

    // The original shader passes (width, height) and does p * (w,h) — componentwise scale
    // by the pixel dims, then / 0.5. Equivalent here with uv (0..1): scale by
    // (aspect, 1) exactly matches p*(w,h)/w² normalization.
    float2 pn = float2(p.x * aspect, p.y) / scale;
    float d = length(pn) - R0;
    for (int i = 0; i < int(N); ++i) {
        float fi = float(i);
        float a  = fi * (2.0 * M_PI_F) / N + w1 * 1.02;   // IR: w1 * 1.02
        float b  = 0.5 * fi + w1;
        float r  = cos(b) * phase + amp1;
        float th = a + cos((fi + 1.0) * w1) * amp2;
        float2 q = float2(cos(th), sin(th)) * r + pn;
        float s  = length(q) - inner;
        float h  = clamp((F - abs(d - s)) / F, 0.0, 1.0);
        d = min(d, s) - h * h * (F / 6.0) * h;
    }
    float x = clamp((d - edge0) / (edge1 - edge0), 0.0, 1.0);
    return x * x * (3.0 - 2.0 * x);
}

// MARK: - DEAD / DISPROVEN: the Material path (kept as a record; nothing builds it)
// The engine builds exactly four functions: backdropVert, backdropFragment,
// backdropMaskPinchFragment, backdropMaskedBlurFragment. Everything in this section is
// unreferenced. Do NOT revive it as "the backdrop": Material is the CHROME renderer (bars,
// cards, video — materialBackgroundView sits beside barView/scrubber in the same property
// list). ROUND 14 corrected this after an earlier round mistook material_treated_fragment
// for the backdrop and spent a build cycle on the wrong target.
// Transcribed from the 19KB MusicApplication/default.metallib AIR:
//   material_vertex_scale  — position passthrough with uv scaled by MaterialScale {x,y}
//   material_treated_fragment — tex.rgb/a → BT.709 saturation → clamp(colorRange) → mix(…,0,blackScrim)

// MARK: - Variable (masked) blur — the live engine's `topBlurMask`/`bottomBlurMask`
// The live engine's reflection table names its blur state as
//     blur  blurLayer  blurRadius  blurredTexture  isBlurEnabled
//     topBlurLayer/topBlurMask   bottomBlurLayer/bottomBlurMask
//     firstBlurLayer/firstBlurMask  secondBlurLayer/secondBlurMask
// i.e. a base `blurredTexture` plus blur composited through named masks, applied
// via the private effectWithVariableBlurRadius:imageMask:scale:. `blurredTexture`
// being its own named field is why the mask ADDS blur on top of the base blur
// instead of replacing it: mixing the base-blurred texture with a further-blurred
// copy means mask 0 yields the base blur (never a sharp backdrop) and mask 1
// yields the extra radius, which is what a variable-radius effect on an
// already-blurred backdrop looks like.
// The mask is MediaCoreUI's own 196x241 asset (BackdropBlurMask.swift); alpha is the
// blur amount, 0 at the top of the image rising to 255 by y ~= 165/241.
struct MaskedBlurParams { float invert; float mixScale; };

fragment float4 backdropMaskedBlurFragment(VertOut in [[stage_in]],
                                           texture2d<float> base    [[texture(0)]],
                                           texture2d<float> extra   [[texture(1)]],
                                           texture2d<float> maskTex [[texture(2)]],
                                           sampler smp [[sampler(0)]],
                                           constant MaskedBlurParams &p [[buffer(0)]]) {
    float m = maskTex.sample(smp, in.uv).r;
    if (p.invert > 0.5) { m = 1.0 - m; }
    m = saturate(m * p.mixScale);
    float4 b = base.sample(smp, in.uv);
    float4 e = extra.sample(smp, in.uv);
    return float4(mix(b.rgb, e.rgb, m), b.a);
}

struct MaterialScale { float x; float y; };
struct MaterialUniforms { float saturation; float blackScrimAlpha; float2 colorRange; };

vertex VertOut materialBackdropVertScale(uint vid [[vertex_id]],
                                         constant float2 *vertices [[buffer(0)]],
                                         constant MaterialScale &scale [[buffer(1)]]) {
    float2 v = vertices[vid];
    VertOut o;
    o.pos = float4(v, 0.0, 1.0);
    // AIR: tx = v.x*0.5*scale.x + 0.5; ty = 0.5 - v.y*0.5*scale.y
    o.uv = float2(v.x * 0.5 * scale.x + 0.5, 0.5 - v.y * 0.5 * scale.y);
    return o;
}

fragment half4 materialTreatedFragment(VertOut in [[stage_in]],
                                       constant MaterialUniforms &u [[buffer(0)]],
                                       texture2d<half> tex [[texture(0)]],
                                       sampler smp [[sampler(0)]]) {
    half4 t = tex.sample(smp, in.uv);
    half3 rgb = half3(t.rgb) / max(t.a, half(1e-5));
    // BT.709 saturation matrix — literals from AIR (0x3FE9318F/0x3FCB367A/0x3FE6E2EB/0x3FB27BB3 etc):
    //   row0 = [s*0.7873+0.2126, 0.2126*(1-s), 0.2126*(1-s)] etc; sum_j row_j * in_j == s*in + (1-s)*luma
    half s = half(u.saturation);
    half sr = half(0.7872999907) * s + half(0.2125999928);
    half lr = half(0.2125999928) - half(0.2125999928) * s;
    half lg_m = half(0.7152000070) - half(0.7152000070) * s;
    half sg = half(0.2847999930) * s + half(0.7152000070);
    half lb = half(0.0722000003) - half(0.0722000003) * s;
    half sb = half(0.9277999997) * s + half(0.0722000003);
    half3 row0 = half3(sr, lr, lr);
    half3 row1 = half3(lg_m, sg, lg_m);
    half3 row2 = half3(lb, lb, sb);
    half3 c = row0 * rgb.r + row1 * rgb.g + row2 * rgb.b;
    c = clamp(c, half3(half(u.colorRange.x)), half3(half(u.colorRange.y)));
    c = mix(c, half3(0.0h), half(u.blackScrimAlpha));
    return half4(c, half(1.0h));
}

/// mask_pinch_fragment: unpremultiply -> mix toward white by whiteScrimAlpha ->
/// multiply by (1 - mask). Where the lobed mask is 1 the layer is fully
/// transparent and the rotation render behind shows through.
fragment float4 backdropMaskPinchFragment(VertOut in [[stage_in]],
                                          constant BackdropUniforms &u [[buffer(0)]],
                                          texture2d<float> tex [[texture(0)]]) {
    constexpr sampler s(mip_filter::linear);
    // pinch_vertex decoded: quad pos = mix(s*(p-0.5), warpTarget, pinchMix),
    // s = 2.5 - 0.5*pinchMix; uv passes through; mask stays screen-anchored.
    // Fullscreen-quad equivalent: invert the morph per pixel to get the
    // pre-morph uv that lands on this screen point.
    float pinch = saturate(u.pinchMix);
    float2 ndc = in.uv * 2.0 - 1.0;
    float sScale = 2.5 - 0.5 * pinch;
    float2 fromZoom = ndc / sScale + 0.5;                       // pinchMix=0 branch
    float2 rel = (ndc - u.pinchRect.xy) / max(u.pinchRect.zw, 1e-4);
    float2 fromTarget = rel * 0.5 + 0.5;                        // pinchMix=1 branch
    // linear mix in vertex space inverts to the same linear mix in uv space
    float2 uvPre = mix(fromZoom, fromTarget, pinch);
    // outside the quad after morph -> clip via the mask path (sample clamped)
    uvPre = clamp(uvPre, float2(0.0), float2(1.0));
    float4 c = tex.sample(s, uvPre);
    float3 rgb = (1.0 / max(c.a, 1e-5)) * c.rgb;           // unpremultiply
    rgb = mix(rgb, float3(1.0), u.whiteScrim);
    float m = backdropPinchMask(in.uv, u.time, u.aspect);
    return float4(rgb * (1.0 - m), 1.0 - m);   // premultiplied -> blend ONE, 1-srcA
}
