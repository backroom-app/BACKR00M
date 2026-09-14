#include <metal_stdlib>
using namespace metal;

// Apple Music's animated backdrop engine, decoded from the real
// ShaderFallbackKit default.metallib (iOS 26.1 23B85, iPhone14,5 rootfs).
// See reverse-engineering notes: re/SHADER_DECODED.md.
//
// Pipeline per pixel (matches Apple's shaders 1:1 where decoded):
//   rotation_vertex/fragment — 3 layers of the pre-blurred artwork, each
//       rotating at angle = time*2pi/timeScale (period in seconds), scaled by
//       the audio pulse 1 + 0.35*mix(spectrum.x, spectrum.y, 0.1)^2, washed:
//       darken by blackScrim + layer*0.01 -> contrast (1 + 0.07*whiteScrim)
//       pivot 0.5 -> BT.709 saturation matrix with +0.17*spectrum.z boost.
//   pan_fragment    — vertical-only drift (uv.y += pan.y).
//   blended_fragment— linear crossfade old->new backdrop on track change.
//
// Apple rotates model geometry (3 quads + view matrix); here each layer is a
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
};

struct VertOut {
    float4 pos [[position]];
    float2 uv;
};

vertex VertOut backdropVert(uint vid [[vertex_id]]) {
    float2 p[4] = { float2(-1.0, -1.0), float2(1.0, -1.0),
                    float2(-1.0,  1.0), float2(1.0,  1.0) };
    VertOut o;
    o.pos = float4(p[vid], 0.0, 1.0);
    // Clip +1 (top) -> uv.y 0 = texture top row (CGImage row order).
    o.uv = float2(p[vid].x * 0.5 + 0.5, 0.5 - p[vid].y * 0.5);
    return o;
}

// rotation_fragment wash — exact decoded math.
static inline float3 backdropWash(float3 c, float layerIndex, float sat,
                                  float white, float black) {
    c = mix(c, float3(0.0), saturate(black + layerIndex * 0.01));
    c = (c - 0.5) * (1.0 + 0.07 * white) + 0.5;
    float l = dot(c, float3(0.213, 0.715, 0.072));
    return l + sat * (c - l);
}

// One layer's rotated, panned, washed sample.
static inline float3 backdropLayer(texture2d<float> tex, sampler smp, float2 uv,
                                   float period, float zoom, float layerIndex,
                                   constant BackdropUniforms &u) {
    // rotation_vertex: audio-reactive scale 1 + 0.35 * mix(sx, sy, 0.1)^2
    float sPow  = mix(u.spectrum.x, u.spectrum.y, 0.1);
    float scale = zoom * (1.0 + 0.35 * sPow * sPow);
    float ang   = u.time * (2.0 * M_PI_F) / max(period, 1.0);
    float2 r    = float2(cos(ang), sin(ang));
    // Aspect-correct space (units of screen height) so the spin is a true
    // circle on screen, not a shear — Apple rotates geometry; the sampling
    // equivalent needs the same pixel-uniform rotation.
    float2 p    = float2((uv.x - 0.5) * u.aspect, uv.y - 0.5) / scale;
    float2 pr   = float2(r.x * p.x - r.y * p.y, r.x * p.y + r.y * p.x);
    float2 suv  = float2(0.5 + pr.x / u.aspect, 0.5 + pr.y);
    suv.y += u.pan.y;                                       // pan_fragment
    float3 c   = tex.sample(smp, suv).rgb;
    float  sat = u.saturation + u.spectrum.z * 0.17;        // audio saturation boost
    return backdropWash(c, layerIndex, sat, u.whiteScrim, u.blackScrim);
}

fragment float4 backdropFragment(VertOut in [[stage_in]],
                                 texture2d<float> texNew0 [[texture(0)]],
                                 texture2d<float> texNew1 [[texture(1)]],
                                 texture2d<float> texNew2 [[texture(2)]],
                                 texture2d<float> texOld0 [[texture(3)]],
                                 texture2d<float> texOld1 [[texture(4)]],
                                 texture2d<float> texOld2 [[texture(5)]],
                                 sampler smp [[sampler(0)]],
                                 constant BackdropUniforms &u [[buffer(0)]]) {
    // One blurred texture per layer (decoded radii 25/24/26.25pt); unrolled
    // because Metal lacks dynamically-indexed texture bindings here.
    float3 compNew =
          backdropLayer(texNew0, smp, in.uv, u.layerPeriod.x, u.layerZoom.x, 0.0, u) * u.layerWeight.x
        + backdropLayer(texNew1, smp, in.uv, u.layerPeriod.y, u.layerZoom.y, 1.0, u) * u.layerWeight.y
        + backdropLayer(texNew2, smp, in.uv, u.layerPeriod.z, u.layerZoom.z, 2.0, u) * u.layerWeight.z;
    float3 compOld =
          backdropLayer(texOld0, smp, in.uv, u.layerPeriod.x, u.layerZoom.x, 0.0, u) * u.layerWeight.x
        + backdropLayer(texOld1, smp, in.uv, u.layerPeriod.y, u.layerZoom.y, 1.0, u) * u.layerWeight.y
        + backdropLayer(texOld2, smp, in.uv, u.layerPeriod.z, u.layerZoom.z, 2.0, u) * u.layerWeight.z;
    // Composition: additive (compNew/compOld are raw weight sums that can
    // exceed 1 in overlap regions -> saturate = the "lighter areas") or
    // weighted average (weights sum to 1.0).
    float3 newC = u.addMode > 0.5 ? saturate(compNew) : compNew;
    float3 oldC = u.addMode > 0.5 ? saturate(compOld) : compOld;
    // blended_fragment: linear crossfade between the two rendered backdrops.
    float3 c = mix(oldC, newC, saturate(u.transition));
    // MEASURED from the real Music field (Bankroll screenshot, 2026-09-14):
    // a fixed screen-space fade — neutral through the top half, easing to
    // ~0.70x at the bottom (fit: 0.70 + 0.30*(1 - smoothstep(0.45, 0.95, sd))).
    float sd = 1.0 - in.uv.y;              // 0 = screen top, 1 = bottom
    float fade = 0.70 + 0.30 * (1.0 - smoothstep(0.45, 0.95, sd));
    return float4(c * fade, 1.0);
}


// MARK: - Pinch renderer (decoded verbatim from the metallib — wiring pending)
// Source: re/metallib-disasm.txt mask_pinch_fragment + _Z4maskDv2_f12MaskUniformsf.
// The lobed mask is time-animated but pinch-independent (all shape constants are
// compile-time); pinchMix drives the Swift-side renderer blending, not the mask.

/// Exact transcription of Apple's private mask() — polynomial smooth-min union of
/// the base circle with 6 wavy lobes, then smoothstep(0.001, 0.6).
static float backdropPinchMask(float2 p, float time, float aspect) {
    const float N      = 6.0;    // iterations
    const float F      = 0.5;    // feather (smooth-min k)
    const float w1     = 0.05 * time * (50.0 / 49.0);
    const float R0     = 0.5;    // base circle radius
    const float amp1   = 0.4;    // lobe radius addend
    const float phase  = 0.09;   // lobe radius modulation
    const float inner  = 0.05 * 1.0 * 1.0 + 0.42;  // t^2*0.05 + 0.42 (t == 1.0 in this build)
    const float amp2   = 1.0;    // theta modulation
    const float scale  = 0.5;    // normalization divisor
    const float edge0  = 0.001;
    const float edge1  = 0.6;

    // Apple passes (width, height) and does p * (w,h) — componentwise scale
    // by the pixel dims, then / 0.5. Equivalent here with uv (0..1): scale by
    // (aspect, 1) exactly matches p*(w,h)/w² normalization.
    float2 pn = float2(p.x * aspect, p.y) / scale;
    float d = length(pn) - R0;
    for (int i = 0; i < int(N); ++i) {
        float fi = float(i);
        float a  = fi * (2.0 * M_PI_F) / N + w1;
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
