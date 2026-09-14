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
    return float4(c, 1.0);
}
