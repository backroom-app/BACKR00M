import SwiftUI
import MetalKit
import MetalPerformanceShaders
import QuartzCore

extension BackdropRenderer {
    struct DrawFrame {
        let u: BackdropUniforms
        let pbuf: PanacheUniformBuffer
        let instrumenting: Bool
        let ovrSig: String
        let dom: SIMD4<Float>
        let coverSat: Float
        let new: [MTLTexture]
        let old: [MTLTexture]
    }

    func drawLocked(in view: MTKView, visible: Bool) -> DrawFrame? {
        // The reference app advances the engine clock by exactly 1/60 per frame.
        engineTime += BackdropTuning.fixedDt
        if transition < 1 {
            // DECODED rate: `mix = min(mix + 2*dt/crossfadeDuration, 1)`
            // (MusicApplication 0x8c11a8-0x8c11d8: `fadd s0,s8,s8` doubles dt before
            // the divide). Our previous ramp ran at half the reference speed.
            transition = min(1, transition +
                Float(2 * BackdropTuning.fixedDt / BackdropTuning.crossfadeDuration))
        }
        if playbackActive { playbackT += BackdropTuning.fixedDt }
        guard visible else {
            return nil
        }
        if !Self.didLogFirstDraw {
            Self.didLogFirstDraw = true
            print("[BD] first draw frame")
        }
        var u = BackdropUniforms()
        u.time = Float(engineTime)
        // No pan: the live MediaCoreUI engine has neither a pan uniform nor a
        // pan pass (see BackdropTuning.panDisabled).
        u.pan = SIMD2(0, 0)
        // Ease through `crossfadeTimingFunction` (see BackdropTuning).
        u.transition = BackdropTuning.crossfadeTimingFunction.eased(transition)
        u.saturation = BackdropTuning.saturation
        // Both straight from tuning. The swap branch used to hardcode blackScrim 0.25,
        // which silently overrode whatever tuning said — an invented number that survived
        // every "set it to zero" edit. Both defaults are 0.0 now (no scrim).
        u.whiteScrim = BackdropTuning.whiteScrim
        u.blackScrim = BackdropTuning.blackScrim
        u.spectrum = envelope?.powers(at: playbackT) ?? BackdropTuning.spectrumPower
        let periods = BackdropTuning.layerPeriods
        let zooms = BackdropTuning.layerZooms
        let weights = BackdropTuning.layerWeights
        u.layerPeriod = SIMD4(periods.count > 0 ? periods[0] : 152,
                              periods.count > 1 ? periods[1] : 180,
                              periods.count > 2 ? periods[2] : 288, 0)
        u.layerZoom = SIMD4(zooms.count > 0 ? zooms[0] : 1.5,
                            zooms.count > 1 ? zooms[1] : 1.7,
                            zooms.count > 2 ? zooms[2] : 1.9, 0)
        // Per-layer sample centres, each drifting vertically at its own phase:
        // the artwork regions the layers read slide through the cover over time.
        let centers = BackdropTuning.layerCenters
        let phases = BackdropTuning.layerDriftPhase
        func layerCenter(_ i: Int) -> SIMD2<Float> {
            let base = i < centers.count ? centers[i] : SIMD2<Float>(0.5, 0.5)
            let phase = i < phases.count ? phases[i] : 0
            let drift = BackdropTuning.layerDriftAmplitude *
                sin((Float(engineTime) / BackdropTuning.panPeriod + phase) * 2 * .pi)
            return SIMD2(base.x, base.y + drift)
        }
        let c0 = layerCenter(0), c1 = layerCenter(1), c2 = layerCenter(2)
        u.layerCenterA = SIMD4(c0.x, c0.y, c1.x, c1.y)
        u.layerCenterB = SIMD4(c2.x, c2.y, 0, 0)
        // Not read by the fragment any more (depth-ordered quads have no blend weight).
        // Zeroed rather than deleted so the Metal struct layout and its parity check stay
        // untouched.
        _ = weights
        u.layerWeight = SIMD4(0, 0, 0, 0)
        u.addMode = 0
        u.useLUT = BackdropTuning.useLUT ? 1 : 0
        // Pass 2 ramp (the live engine's `recentSamples`/`ramp` easing).
        treatmentIntensity += (treatmentTarget - treatmentIntensity) * BackdropTuning.treatmentRamp
        u.treatmentIntensity = BackdropTuning.treatmentEnabled ? treatmentIntensity : 0
        u.treatmentVibrancy = BackdropTuning.treatmentVibrancy
        u.treatmentCurve = BackdropTuning.treatmentCurve
        u.lighteningScrim = lighteningScrim
        u.darkeningScrim = darkeningScrim
        u.scrimVignette = BackdropTuning.scrimVignette
        u.artworkMean = artworkMean
        u.treatmentMonochrome = BackdropTuning.treatmentMonochrome
        u.treatmentMapRange = BackdropTuning.treatmentMapRange
        u.colorRangeLo = BackdropTuning.treatmentColorRange.x
        u.colorRangeHi = BackdropTuning.treatmentColorRange.y
        pinchMix += (pinchTarget - pinchMix) * 0.25
        u.pinchMix = pinchMix
        u.aspect = viewAspect
        // ---- ROUND 40: 688-byte FullSphereUniforms at the original shader's REFLECTED offsets
        // (PanacheDirect.PanacheField). All values labelled: decoded = from the
        // AIR/binary; OURS = judgement pending the runtime payload decode.
        var pbuf = PanacheUniformBuffer()
        // Override source = launch args PLUS the live file (Documents/amr-unif.txt,
        // re-read every frame, pushed from the Mac with devicectl device copy to),
        // file winning. Read HERE so the bisect clusters below can be driven from
        // the file too (a launch-arg-only channel forced a relaunch per test, and a
        // relaunch forces the user to reopen the player view that draws the
        // backdrop). Key syntax: AMR-<cluster> 1 | AMR-UNIF4-<hex> V |
        // AMR-UNIF-<hex> V | AMR-blend<Name> V.
        // PERF (ROUND 42I): this used to run EVERY frame — a file read plus a full
        // UserDefaults copy per frame, which is a real cost in a 120 Hz draw loop
        // and showed up as a laggy backdrop. The whole override channel (and the
        // GPU probe below) is now gated behind -AMR-instrument, so a normal run
        // pays nothing for it.
        #if DEBUG
        let instrumenting = LaunchHooks.flag("AMR-instrument")
        var ovr: [String: Any] = [:]
        if instrumenting { ovr = UserDefaults.standard.dictionaryRepresentation() }
        #else
        let instrumenting = false
        let ovr: [String: Any] = [:]
        #endif
        // LIVE OVERRIDE FILE, always available (ROUND 42V). It used to be gated behind
        // -AMR-instrument, so ANY live sweep required a console launch — and killing
        // that launch is what terminated the app and black-screened the phone. Re-read
        // only when the file's mtime changes (a stat every 30 frames is free), and only
        // honour it at all when the file says so itself: a stale file from an old sweep
        // must never quietly change a normal run (that footgun cost a whole round).
        #if DEBUG
        overrideTick += 1
        if overrideTick % 30 == 0 || !overrideSeen {
            if LaunchHooks.enabled, let uf = Self.unifOverrideFile,
               let attrs = try? FileManager.default.attributesOfItem(atPath: uf.path),
               let stamp = attrs[.modificationDate] as? Date, stamp != lastOverrideStamp {
                lastOverrideStamp = stamp
                var fileOvr: [String: String] = [:]
                if let txt = try? String(contentsOf: uf, encoding: .utf8) {
                    for line in txt.split(separator: "\n") {
                        let p = line.split(separator: " ", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
                        if p.count == 2 { fileOvr[p[0]] = p[1] }
                    }
                }
                let armed = fileOvr["AMR-live"] == "1" || fileOvr["AMR-live"]?.uppercased() == "YES"
                if armed {
                    for (k, v) in fileOvr { ovr[k] = v }
                    if !overrideSeen { print("[BD-OVR] live override file armed (\(fileOvr.count) keys)") }
                } else if !overrideSeen, !fileOvr.isEmpty {
                    print("[BD-OVR] override file present but NOT armed (needs 'AMR-live 1') — ignored")
                }
                overrideSeen = true
            }
        }
        #endif
        // time: raw monotonic seconds — the reference app feeds a timeline-driven value
        // (TimelinesDriver); raw time is the closest no-guess input.
        pbuf.set(Float(engineTime), PanacheField.time)
        // resolution: drawable size in PIXELS (shader does pos*0.5+0.5 itself).
        let pw = Float(view.drawableSize.width), ph = Float(view.drawableSize.height)
        pbuf.set(SIMD4<Float>(pw, ph, pw/max(ph, 1), ph/max(pw, 1)), PanacheField.resolution)
        // palette0-5 from the artwork (extractor already schema-shaped). OURS:
        // exact extractor algorithm unknown.
        let pal = palette.isEmpty
            ? (0..<6).map { _ in SIMD4<Float>(0.30, 0.30, 0.30, 1) } : palette
        for (i, c) in pal.prefix(6).enumerated() {
            pbuf.set(SIMD4<Float>(c.x, c.y, c.z, 1), PanacheField.palette0 + i * 16)
        }
        pbuf.set(SIMD4<Float>(pal[0].x, pal[0].y, pal[0].z, 1), PanacheField.backgroundStart)
        pbuf.set(SIMD4<Float>(pal[1].x, pal[1].y, pal[1].z, 1), PanacheField.backgroundEnd)
        pbuf.set(SIMD4<Float>(pal[2].x, pal[2].y, pal[2].z, 1), PanacheField.backgroundBottom)
        // ---- ROUND 42: DECODED DEFAULTS from the Music binary.
        // Source: FUN_10087dac8 (default FullSphereUniforms constructor),
        // reverse/ghidra/out/dumpat-music3.txt, reconstructed by symbolic
        // execution of its store list into reverse/decoded-default-uniforms.bin.
        // ROUND 45 — RE-ANCHORED byte-exact decode (supersedes the +1-shifted
        // reconstruction below it replaced). Raw ctor instructions, Music@0x10087dac8:
        //   10087dad8  movi v0.2D,#0x0          q0 = zeros
        //   10087dae4  fmov v1.4S,#0x3f800000   q1 = (1,1,1,1)
        //   10087dae8  stp q0,q1,[sp,#0x20]     sp+0x20=q0, sp+0x30=q1
        //   memcpy(x20+0x10, sp+0x00, 0x2b1) — verified: decompiler locals local_N =
        //   sp_new+(0x2E0−N) agree with the raw stores (auVar2=WHITE→sp0x30,
        //   a20→sp0x40, a40→sp0x60, a60→sp0x80).
        // ⇒ struct S ← sp(S−0x10): color@0x30 = q0 = (0,0,0,0), color0@0x40 = q1 =
        // WHITE, color1@0x50 = pool a20 … color4@0x80 = pool a50. The old decode
        // missed the two materialized immediates and slid every colour up one slot
        // (its "color4" was pool a60 — the grain/topFade scalar vec, not a colour).
        //
        // ROUND 45A — CRITICAL ROLE DECODE (gs4frag.ir): the LAST instruction of
        // gs4_fragment is `ret %249 * %5` where %5 = color: the ENTIRE output,
        // alpha included, is multiplied by `color`. The decoded default (0,0,0,0)
        // is the invisible SEED — the reference app's runtime payload fills it per track.
        // Writing the seed verbatim rendered a black screen (probe meanA=0.000,
        // 2026-09-24). So `color` gets the identity substitution (OURS, runtime
        // role): (1,1,1,1) = no tint, full alpha. The colour slots behind it keep
        // the decoded defaults.
        pbuf.set(SIMD4<Float>(1, 1, 1, 1), PanacheField.color)
        pbuf.set(SIMD4<Float>(1, 1, 1, 1), PanacheField.color0)
        pbuf.set(SIMD4<Float>(0.09412, 0.06667, 0.2235, 1), PanacheField.color1)
        pbuf.set(SIMD4<Float>(0.3255, 0.2667, 0.5686, 1), PanacheField.color2)
        pbuf.set(SIMD4<Float>(0.9294, 0.2667, 0.2431, 1), PanacheField.color3)
        pbuf.set(SIMD4<Float>(0.502, 0.5529, 0.8549, 1), PanacheField.color4)
        // bgcolor0-3: THE VISIBLE BACKGROUND HUE — runtime-role substitution
        // (OURS), replacing the reference app's fixed default teal family. VERIFIED LIVE
        // (ROUND 42H, GPU probe + screen): these four offsets are what colour
        // the backdrop. Feeding the artwork's dominant hue here turns the field
        // from the reference app's hardcoded teal into the track's own colour — the role the
        // runtime per-track config plays. The reference default block ships this teal
        // unconditionally (reverse/decoded-default-uniforms.bin 0x150-0x18f), and
        // that config is not decodable (amp-api is certificate-pinned; see the
        // ROUND 42 capture notes), so the mapping stays labelled OURS.
        // Shape: single-hue lightness ramp (luma-scaled), as ROUND 41 established
        // for the stops — deliberately NOT a cross-hue mix (that was the
        // brown/pink split).
        // BLACK-PALETTE GUARD (ROUND 42N): extractPalette returns SIX BLACK
        // ENTRIES — not an empty array — whenever the cover's histogram comes
        // back empty (ImpressionistPalette's failure path builds
        // `Array(repeating: [0,0,0], count:)`). The `palette.isEmpty` fallback
        // above therefore never fires for that case, and the fitted wash below
        // multiplies a zero dominant to (0,0,0) — the backdrop renders BLACK
        // for that track. Observed live 2026-09-17 immediately after the
        // reference-fitted model shipped ("its black again"). Fall back to the
        // same neutral grey the empty-palette path uses.
        let domRaw = pal[0]
        let domLuma: Float = 0.2126 * domRaw.x + 0.7152 * domRaw.y + 0.0722 * domRaw.z
        let dom = domLuma < 0.02 ? SIMD4<Float>(0.30, 0.30, 0.30, 1) : domRaw
        // FITTED MODEL (two real references, cross-checked in
        // reverse/gradient_eye.swift — this exact formula renders (65,51,32) and
        // (104,90,92) where the real screenshots measure (63,51,37) and
        // (113,90,90); RMS 4/255 per channel).
        //   input  = the RAW cover's dominant colour (what our extractor gives),
        //            NOT the artwork as Music draws it — that one is already
        //            treated and produced the wrong fits earlier;
        //   step 1 = desaturate 45% toward the cover's own display luma;
        //   step 2 = scale by (0.64 - 0.16 * coverSaturation): the louder the
        //            cover, the darker the reference wash;
        //   step 3 = convert to linear light for the shader.
        // Provenance: FITTED from measurement, not decoded — the reference app's runtime
        // treatment constants live in the pinned payload.
        let yd: Float = 0.2126 * dom.x + 0.7152 * dom.y + 0.0722 * dom.z
        let maxC = max(dom.x, max(dom.y, dom.z)), minC = min(dom.x, min(dom.y, dom.z))
        let coverSat = (maxC - minC) / max(maxC, 0.0001)
        // ROUND 42Q — REFITTED by brute force (reverse/fit_wash.py) against both
        // references' dead-zone bands, not hand-tuned:
        //   chroma kept     = 0.914 - 0.438 * coverSaturation
        //   brightness      = 0.700 - 0.256 * coverSaturation
        //   display gamma   = 1.075, per-channel chroma weights (R,G,B) = (0.997,1,0.947)
        // RMS over both albums' clean bands: 2.7/255 (red) and 1.9/255 (amber), where
        // the previous hand fit sat at 5-8/255. The chroma term is what makes the red
        // reference read red instead of grey-blue: a plain luma mix loses its red.
        // Provenance: FITTED to measurement (the reference app's own runtime treatment constants are
        // in the pinned payload), never claimed as decoded.
        // ROUND 42T — refitted on FIVE references (reverse/fit_shared.py). The two-album
        // fit that shipped in 42Q turned out to be a ridge: with more albums the
        // saturation-dependence terms collapse and the rule simplifies to this. Leave-one-
        // album-out error is 5.2/255 against 4.0 in-sample, i.e. it transfers.
        // ROUND 42U — refitted after the reference set was corrected. The album that
        // used to anchor "flat" was US.png, OUR OWN render (user: "us.png is made by us,
        // apple.png is made by apple"), so the model had been fitted to its own output.
        // With the genuine capture of the same album in its place, all five references
        // fall downward and the colour rule simplifies again (the chroma term is now a
        // constant: no saturation dependence survives).
        let coverScale = 0.569 - 0.085 * coverSat
        // ROUND 42W (verdict-driven single dial, user amber report "too amber ... black
        // and yellow, should be milk chocolate"): at coverSat 0.72 the constant
        // chromaKeep=1.497 drives blue negative (yd - (yd-dom.b)*1.497*1.217 < 0) and
        // the clamp crushes it to zero -> probe measured meanRGB b=0.000. Damp chroma
        // ONLY above coverSat 0.5 so the approved albums (b/w ~sat0, red) are unchanged:
        // amber 0.72 -> keep 0.947 (blue lands ~0.08 = chocolate), red/bw unchanged.
        var chromaKeep: Float = 1.497 - max(0, coverSat - 0.5) * 2.5
        // ROUND 45D RETRACTION of 42X: the dense video fit (reverse/fit45d.py,
        // 34 full frames x left/right strips + 8 clean centre runs) fitted the
        // breathing amplitude to A_b = 0.0 — the reference field is STATIC to within
        // 1-3/255 over 200 s (H264 noise floor). The 42X 40.3 s oscillation was
        // an artifact of fitting our old broken structure. Removed.
        let toneExp: Float = 0.642
        let base = SIMD3<Float>(max(yd + (dom.x - yd) * chromaKeep * 0.853, 0),
                                max(yd + (dom.y - yd) * chromaKeep, 0),
                                max(yd + (dom.z - yd) * chromaKeep * 1.217, 0))
        let washed = SIMD3<Float>(pow(base.x, toneExp), pow(base.y, toneExp), pow(base.z, toneExp))
        let washD = washed * coverScale
        // COLOUR SPACE, and this was a real bug (ROUND 42S): the drawable is
        // `.bgra8Unorm`, NOT `_srgb` (MTKView setup below), so whatever the shader
        // writes IS the display value — the shader does no encode and the render
        // target does not either. Feeding it LINEAR values shifted the whole
        // backdrop ~4x down (probe measured meanRGB=(0.019,0.013,0.006) against a
        // fitted target of ~(0.17,0.14,0.09)) — the "player is black" reports.
        // So: keep everything in display space. ROUND 45C: the corner values are
        // washD × slotMultiplier DIRECTLY (no linear detour) — that is the space
        // the refit below was solved in and the space the device probe validated.
        // ROUND 45B/45C — THE DECODED SLOT GEOMETRY (bglayer.ir, exact):
        //   gY = exp2(-4*yw^2)  mixes bgcolor0 <-> bgcolor1  (gY=1 at the warped
        //        screen CENTRE -> bgcolor1 there, bgcolor0 at the top/bottom edges)
        //   gX = exp2(-4*xw^2)  mixes that result <-> the bgcolor2/bg3 pair
        //        (gX=1 at centre; bgcolor2/bg3 take over at the left/right edges)
        //   highlight = exp2(-2^1.5*(1-uv.y)^1.5) * bghighlight mixes the field
        //        toward off-white; NEGATIVE values extrapolate and DARKEN the
        //        bottom. uv.y = 0 at the screen top (gs4_vertex decoded:
        //        uv = pos*0.5+0.5 with y flipped), confirmed by the device probe.
        // The old ramp assigned bgcolor0/1 = top pair, bgcolor2/3 = bottom pair —
        // scrambled relative to the real roles (dark bottom colours were landing
        // on the LEFT/RIGHT edges) — that plus a +0.5 bottom white-lift is what
        // read as "wrong colours".
        //
        // ROUND 45C FIT (reverse/fit45c.py + fit45.py): slot multipliers shared
        // across all 5 genuine reference screenshots + the amber video's left-edge
        // strip (full vertical profile over the 40.3 s breathing period). Shared
        // RMS 3.8-6.7/255 per album; strip rows/cols tracked (bright top -> dark
        // bottom, flat left flank). bghighlight fitted at -0.178: with the decoded
        // +0.5 the bottom edge has a display floor of ~(89,71,89) but the reference strip
        // measures (41,31,22) — below the floor — so the payload runs it negative.
        // ROUND 45D per-slot per-channel multipliers (reverse/fit45d.py, 19-param
        // dense fit: 34 full video frames x left/right strips + 8 clean centre runs
        // + 5 reference screenshots; RMS 8.7/255, acc@8 72%). Layout per slot:
        // (mR, mG, mB) multiplying washD directly (display space, no enc detour).
        // bg1 (centre) 1.43-1.49x, bg0 (top/bottom edges) ~0.9x, bg2/bg3 (left/
        // right) 0.85-0.97x. Channel splits stayed within ±5% of scalars — the
        // payload's four colours are near-neutral scalings of one hue in this fit.
        let slotMul: [[Float]] = [
            [0.888, 0.739, 0.920],   // bgcolor0: top/bottom edges
            [1.016, 0.772, 0.656],   // bgcolor1: warped centre (brightest)
            [0.887, 0.767, 1.022],   // bgcolor2: left flank
            [0.979, 0.835, 0.970],   // bgcolor3: right flank
        ]
        for (i, k) in slotMul.enumerated() {
            pbuf.set(SIMD4<Float>(washD.x * k[0], washD.y * k[1], washD.z * k[2], 1),
                     PanacheField.bgcolor0 + i * 16)
        }
        // (45B/45C comment block removed — the decoded slot geometry is documented
        // above the slotMul writes.)
        // Scalar knobs — ROUND 45 DECODED, struct 0x90-0xd3 ← pool a60/aa0:
        //   a60=(0.9725,0.7294,0.6392,1) → grain/topFade/topFadeOffset/topFadePower
        //   a70=(0.25,1,0.21,5)          → saturation/contrast/sphere/scale
        //   a80=(1,1,1,0.5)              → offset/softness/rimLight/rimLightSigma
        //   a90=(0.78,0,1,0.47)          → rimLightPower/widthStart/widthEnd/spreadStart
        //   aa0 first float 0.36         → rimLightSpreadEnd
        // softness=1 + these rim params ARE the reference field softness (blur) constants;
        // the old zeros here were the fit-era placeholders, not the reference app's.
        // ROUND 45D fitted grading (was: grain 0.9725 = the visible-grain bug;
        // saturation identity; contrast identity). The dither the grain uniform
        // gates is a time-animated hash (fract(sin(dot(uv*res,(12.9898,78.233)))
        // *43758.5+t)); at 0.9725 it multiplied the field by 0.75..0.95 — the
        // "grain on the blur" the user saw. Fitted 0.141 = ±1% dither.
        // ROUND 45M2: grain re-scanned on the CLEAN metric (UI-masked) with the
        // 45M constants — peak at 0.20-0.25 (meanErr 4.750 @ 0.22 vs 4.767 @ 0.30;
        // g=0 is worst at 4.872: our dither matches the video's noise floor).
        pbuf.set(0.22, PanacheField.grain)
        pbuf.set(0.7294, PanacheField.topFade)
        pbuf.set(0.6392, PanacheField.topFadeOffset)
        pbuf.set(1, PanacheField.topFadePower)
        // saturation / contrast — ROUND 45D FITTED (were identity 1/1). The video
        // wants the composite over-saturated (1.54) at slightly reduced contrast
        // (0.886) — the luma-mix matrix (0.3086/0.6094/0.0820) and the 0.5-pivot
        // gain are DECODED; only the two scalars are fitted stand-ins for the
        // payload's own colour choices.
        pbuf.set(0.725, PanacheField.saturation)
        pbuf.set(0.900, PanacheField.contrast)
        pbuf.set(0.21, PanacheField.sphere)
        pbuf.set(5, PanacheField.scale)
        pbuf.set(1, PanacheField.offset)
        pbuf.set(1, PanacheField.softness)
        pbuf.set(1, PanacheField.rimLight)
        pbuf.set(0.5, PanacheField.rimLightSigma)
        pbuf.set(0.78, PanacheField.rimLightPower)
        pbuf.set(0, PanacheField.rimLightWidthStart)
        pbuf.set(1, PanacheField.rimLightWidthEnd)
        pbuf.set(0.47, PanacheField.rimLightSpreadStart)
        pbuf.set(0.36, PanacheField.rimLightSpreadEnd)
        // Blob field: dist/sigma/spread/power for the 6 palette colours —
        // ROUND 45 DECODED (struct 0xd0-0x13f ← pools aa0..b00). The old arrays were
        // shifted +1 slot: slot0 (Dist 0 / Sigma 0.25 / Spread 0.267 / Power 0.8 —
        // pool aa0.zw + ab0.x) was dropped and the wave params (amplitude/frequency/
        // waveOffset/speed) leaked into slot 5. colorSigma* is the per-blob blur.
        // Revert flag = R41 zeros (bisect only; default flag false = decoded).
        let inertLayerParams = BackdropTuning.panacheZeroInertLayerParams
        let dists: [Float] = inertLayerParams ? [0, 0, 0, 0, 0, 0] : [0, 0.06, 0.462, 0.798, 1.304, 1.504]
        let sigmas: [Float] = inertLayerParams ? [0, 0, 0, 0, 0, 0] : [0.25, 0.375, 0.532, 0.604, 0.583, 0.484]
        let spreads: [Float] = inertLayerParams ? [0, 0, 0, 0, 0, 0] : [0.267, 0.763, 0.731, 0.691, 0.45, 0.459]
        let powers: [Float] = inertLayerParams ? [0, 0, 0, 0, 0, 0] : [0.8, 2.673, 4.846, 5.232, 7.028, 4.298]
        for i in 0..<6 {
            pbuf.set(dists[i], PanacheField.colorDist0 + i * 16)
            pbuf.set(sigmas[i], PanacheField.colorSigma0 + i * 16)
            pbuf.set(spreads[i], PanacheField.colorSpread0 + i * 16)
            pbuf.set(powers[i], PanacheField.colorPower0 + i * 16)
        }
        if inertLayerParams {
            // R41 REVERT PATH (bisect only; default flag false = decoded). Zeros the
            // sphere/rimLight family exactly as R41 fed it.
            pbuf.set(0, PanacheField.sphere)
            pbuf.set(0, PanacheField.scale)
            pbuf.set(0, PanacheField.offset)
            pbuf.set(0, PanacheField.softness)
            pbuf.set(0, PanacheField.rimLight)
            pbuf.set(0, PanacheField.rimLightSigma)
            pbuf.set(0, PanacheField.rimLightPower)
            pbuf.set(0, PanacheField.rimLightWidthStart)
            pbuf.set(0, PanacheField.rimLightWidthEnd)
            pbuf.set(0, PanacheField.rimLightSpreadStart)
            pbuf.set(0, PanacheField.rimLightSpreadEnd)
            // Wave params: inert at blendWave 0 (keep bg params — background IS live).
            pbuf.set(0, PanacheField.amplitude)
            pbuf.set(0, PanacheField.frequency)
            pbuf.set(0, PanacheField.waveOffset)
            pbuf.set(0, PanacheField.speed)
            pbuf.set(0, PanacheField.spread)
            pbuf.set(0, PanacheField.power)
        }
        // Wave params — ROUND 45 DECODED (struct 0x134-0x14b ← pools b00/b10),
        // live at the reference defaults; inert only via blendWave = 0 below.
        pbuf.set(1.88, PanacheField.amplitude)
        pbuf.set(0.6, PanacheField.frequency)
        pbuf.set(0.738, PanacheField.waveOffset)
        pbuf.set(8, PanacheField.speed)
        pbuf.set(0.125, PanacheField.spread)
        pbuf.set(2, PanacheField.power)
        // Background animation — ROUND 45 DECODED (struct 0x190-0x1a7 ← pools b50/b60).
        // The old (0.5,1.5,0.25,0.5) was pool b60 = bghighlight/bghighlightPower +
        // pads, shifted into the bg* slots by the movi-hole miss.
        pbuf.set(0.0571015, PanacheField.bgamplitude)
        pbuf.set(0.24229, PanacheField.bgfrequency)
        pbuf.set(0.516072, PanacheField.bgoffset)
        pbuf.set(1, PanacheField.bgspeed)
        // bghighlight — ROUND 45D FITTED (-0.416; was -0.178 in 45C, +0.5 decode).
        // Negative = bottom DARKENING through the cbrt-space extrapolation; the
        // strip floor argument still holds (the reference bottom edge (41,31,22) is
        // unreachable with any positive highlight).
        pbuf.set(-0.333, PanacheField.bghighlight)
        // ROUND 45M: bghighlightPower is a LIVE uniform in the original gs4 shader
        // (we bind Panache.metallib unmodified — ROUND 40) and the video fits it
        // at 1.019, NOT the 1.5 default block. With h negative the top weight
        // 2^(-2^p) rises from 0.141 (p=1.5) to 0.245 (p=1.02): a wider, gentler
        // falloff. Fixed the vertical profile across ALL albums (ref RMS:
        // purple 9.1->2.5, bw 7.3->4.4, red 5.1->3.5) — that part stands.
        // RETRACTED (45Q): the zone claim that followed ("mid 3.9->1.8, bottom
        // 4.7->1.7 — below the video's own H264 self-noise 3.17") was measured
        // with a stale parameter file. Re-measured with the shipped 45M params:
        // top 7.48, margins 6.39, below-artwork 4.07, mid 3.79, bottom 4.66, vs
        // the video's own frame-to-frame noise 3.17. The top-zone signed bias is
        // near zero ((-1.7,-1.0,-2.2)) — the residual there is variance, not
        // bias. The power fix's real gain is modest: clean-metric meanErr
        // 4.826 -> 4.767. No zone is below the noise floor.
        pbuf.set(1.019, PanacheField.bghighlightPower)
        // Refinement — ROUND 45 DECODED (struct 0x1b0 ← pool b70); inert at
        // blendRefinement = 0.
        pbuf.set(SIMD4<Float>(1, 0.1, 0.475, 1.25), PanacheField.refinementColor)
        // ---- ROUND 45: THE FADE GATE — DECODED (struct 0x1c0-0x1d7 ← pools b80/b90).
        // The 42G "all six are zero" claim came from the +1-shifted tail: with the
        // movi hole unmapped, every tail read landed one slot early and the last
        // slots (which hold these) read past the pool as zeros. The real defaults:
        //   b80=(0.0726973,0.0333582,0.168143,1) → progress/startSigma/startPower/endSigma
        //   b90=(0.549383,0.318252,…)           → endPower/fadePower
        // progress/startSigma/startPower are ANIMATED by the Track system at runtime
        // (the decode of Track.update); these are their seed values.
        pbuf.set(0.0726973, PanacheField.progress)
        pbuf.set(0.0333582, PanacheField.startSigma)
        pbuf.set(0.168143, PanacheField.startPower)
        pbuf.set(1, PanacheField.endSigma)
        pbuf.set(0.549383, PanacheField.endPower)
        pbuf.set(0.318252, PanacheField.fadePower)
        // backgroundStart/End/Bottom: the reference app's decoded defaults are NON-zero
        // (struct 0x240-0x26f ← pools c00/c10/c20 — the 42-era "zero" claim came
        // from the same +1-shifted tail). We keep substituting the per-track
        // palette (runtime-role substitution, OURS) — the reference app's Track system fills
        // them per artwork from the payload; the defaults are its no-data seed.
        // Blend weights: background only — the reference default block also ships all
        // blend* = 0 (decoded); the runtime per-track config raises them. Wave/
        // orb/hero params above are now DECODED, so enabling a layer is a
        // one-line blend-weight flip with real numbers behind it.
        // Hero sphere — ROUND 45 DECODED (struct 0x270-0x287 ← pools c30/c40);
        // inert at blendHero = 0 below, present for parity with the reference defaults.
        pbuf.set(1, PanacheField.heroSphere)
        pbuf.set(1, PanacheField.heroScale)
        pbuf.set(1, PanacheField.heroOffset)
        pbuf.set(0, PanacheField.heroRimLight)
        pbuf.set(0.325, PanacheField.heroRimPower)
        pbuf.set(2, PanacheField.heroHalo)
        pbuf.set(0.5, PanacheField.heroSigma)
        pbuf.set(2, PanacheField.heroPower)
        pbuf.set(1, PanacheField.blendBackground)
        pbuf.set(0, PanacheField.blendWave)
        pbuf.set(0, PanacheField.blendOrb)
        pbuf.set(0, PanacheField.blendHero)
        pbuf.set(0, PanacheField.blendFadedBackground)
        pbuf.set(0, PanacheField.blendRefinement)
        // ---- ROUND 42 BISECT HARNESS: launch args (-AMR-<cluster> YES) revert
        // clusters to their ROUND-41-safe values without rebuilding. Control:
        // ALL flags on must reproduce the R41 (pre-decode) visual. Halve to
        // find the poisoning cluster. No flag = decoded value stays.        // R41 GROUND TRUTH (re/SHADER_DECODED.md ROUND 41 "Values fed"):
        // color/color0-4, bgcolor0-3 and the three background stops were the
        // LIGHTNESS RAMP of the dominant palette colour (luma-scaled
        // 0.72/1.06/0.88/1.18, hue preserved); saturation/contrast = 1;
        // grain/topFade and every layer param = 0; blendBackground = 1.
        // So a revert means RESTORING THE RAMP — never zeros (zeros in the
        // stops is build 42a's proven-black state).
        // Reads the MERGED overrides (launch args + live file). The earlier
        // version read UserDefaults directly, so file-driven flags were silently
        // ignored — which is how a "r41" run rendered the reference app's decoded teal block.
        let bisect = { (name: String) -> Bool in
            guard let v = ovr["AMR-" + name] as? String else { return false }
            return v == "1" || v.uppercased() == "YES" || v.uppercased() == "TRUE"
        }
        let r41dom = pal[0]
        let scaled: (Float) -> SIMD4<Float> = { k in SIMD4<Float>(r41dom.x * k, r41dom.y * k, r41dom.z * k, 1) }
        let ramp: [Float] = [0.72, 1.06, 0.88, 1.18]
        let r41 = bisect("r41")
        if r41 || bisect("colors") {
            pbuf.set(scaled(1.0), PanacheField.color)
            for (i, k) in ([Float(1.0)] + ramp).enumerated() {
                pbuf.set(scaled(k), PanacheField.color0 + i * 16)
            }
        }
        if r41 || bisect("bgcolors") {
            for (i, k) in ramp.enumerated() { pbuf.set(scaled(k), PanacheField.bgcolor0 + i * 16) }
        }
        if r41 || bisect("bgstops") {
            pbuf.set(scaled(ramp[0]), PanacheField.backgroundStart)
            pbuf.set(scaled(ramp[1]), PanacheField.backgroundEnd)
            pbuf.set(scaled(ramp[2]), PanacheField.backgroundBottom)
        }
        if r41 || bisect("grain") { pbuf.set(0, PanacheField.grain) }
        if r41 || bisect("satcon") { pbuf.set(1, PanacheField.saturation); pbuf.set(1, PanacheField.contrast) }
        if r41 || bisect("topfade") {
            // R41's real values, still present in BackdropTuning.
            pbuf.set(BackdropTuning.panacheTopFade, PanacheField.topFade)
            pbuf.set(BackdropTuning.panacheTopFadeOffset, PanacheField.topFadeOffset)
            pbuf.set(BackdropTuning.panacheTopFadePower, PanacheField.topFadePower)
        }
        if r41 || bisect("spherefam") {
            pbuf.set(0, PanacheField.sphere)
            pbuf.set(0, PanacheField.scale)
            pbuf.set(0, PanacheField.offset)
            pbuf.set(0, PanacheField.softness)
            pbuf.set(0, PanacheField.rimLight)
            pbuf.set(0, PanacheField.rimLightSigma)
            pbuf.set(0, PanacheField.rimLightPower)
            pbuf.set(0, PanacheField.rimLightWidthStart)
            pbuf.set(0, PanacheField.rimLightWidthEnd)
            pbuf.set(0, PanacheField.rimLightSpreadStart)
            pbuf.set(0, PanacheField.rimLightSpreadEnd)
        }
        if r41 || bisect("blobs") {
            for i in 0..<6 {
                pbuf.set(0, PanacheField.colorDist0 + i * 16)
                pbuf.set(0, PanacheField.colorSigma0 + i * 16)
                pbuf.set(0, PanacheField.colorSpread0 + i * 16)
                pbuf.set(0, PanacheField.colorPower0 + i * 16)
            }
        }
        if r41 || bisect("wave") {
            pbuf.set(0, PanacheField.amplitude)
            pbuf.set(0, PanacheField.frequency)
            pbuf.set(0, PanacheField.waveOffset)
            pbuf.set(0, PanacheField.speed)
            pbuf.set(0, PanacheField.spread)
            pbuf.set(0, PanacheField.power)
        }
        if r41 || bisect("bganim") {
            // R41 fed these from BackdropTuning (0.35 / 1.0 / 0.0 / 0.10) — NOT
            // zeros. Reverting to zeros would be a state R41 never had.
            pbuf.set(BackdropTuning.panacheBgAmplitude, PanacheField.bgamplitude)
            pbuf.set(BackdropTuning.panacheBgFrequency, PanacheField.bgfrequency)
            pbuf.set(BackdropTuning.panacheBgOffset, PanacheField.bgoffset)
            pbuf.set(BackdropTuning.panacheBgSpeed, PanacheField.bgspeed)
        }
        if r41 || bisect("fadegate") {
            // ROUND 45 A/B: the 42G sweep-fitted gate (the values that RENDERED
            // before the decoded gate replaced them). Offsets 0x1c0-0x1d4.
            pbuf.set(0.35, PanacheField.progress)
            pbuf.set(0.5, PanacheField.startSigma)
            pbuf.set(1, PanacheField.startPower)
            pbuf.set(0.5, PanacheField.endSigma)
            pbuf.set(1, PanacheField.endPower)
            pbuf.set(1, PanacheField.fadePower)
        }
        // ---- ROUND 42F AUTONOMOUS SWEEP: set ANY uniform field by OFFSET from
        // launch args, so the 64x64 GPU probe — not a human eye — can find which
        // field is the zero that kills the composite. Keys:
        //   -AMR-UNIF4-<hexoff> V   write SIMD4(V,V,V,V) at byte offset
        //   -AMR-UNIF-<hexoff>  V   write float V at byte offset
        //   -AMR-blendWave      V   blend weight override (Wave/Orb/Hero/
        //                            Background/Faded/Refinement)
        // Overrides were read at the top of the fill (launch args + live file).
        #if DEBUG
        let ovrKeys = ovr.keys.filter { $0.hasPrefix("AMR-") }.sorted()
        let ovrSig = ovrKeys.isEmpty ? "none"
            : ovrKeys.map { "\($0)=\(ovr[$0] as? String ?? "?")" }.joined(separator: " ")
        for (key, obj) in ovr {
            guard key.hasPrefix("AMR-UNIF4-"), let s = obj as? String, let f = Float(s),
                  let off = Int(key.dropFirst("AMR-UNIF4-".count), radix: 16),
                  off >= 0, off + 16 <= PanacheUniformBuffer.size else { continue }
            pbuf.set(SIMD4<Float>(f, f, f, f), off)
        }
        for (key, obj) in ovr {
            guard key.hasPrefix("AMR-UNIF-"), let s = obj as? String, let f = Float(s),
                  let off = Int(key.dropFirst("AMR-UNIF-".count), radix: 16),
                  off >= 0, off + 4 <= PanacheUniformBuffer.size else { continue }
            pbuf.set(f, off)
        }
        for (key, obj) in ovr {
            guard key.hasPrefix("AMR-blend"), let s = obj as? String, let f = Float(s) else { continue }
            let blendMap: [String: Int] = ["Wave": PanacheField.blendWave,
                                          "Orb": PanacheField.blendOrb,
                                          "Hero": PanacheField.blendHero,
                                          "Background": PanacheField.blendBackground,
                                          "Faded": PanacheField.blendFadedBackground,
                                          "Refinement": PanacheField.blendRefinement]
            if let off = blendMap[String(key.dropFirst("AMR-blend".count))] { pbuf.set(f, off) }
        }
        #else
        let ovrSig = "none"
        #endif
        if !Self.didLogPanacheDraw {
            Self.didLogPanacheDraw = true
            pbuf.withBlockBytes { raw in
                var sha: UInt64 = 1469598103934665603
                for b in raw { sha = (sha ^ UInt64(b)) &* 1099511628211 }
                let active = ["r41", "colors", "bgcolors", "bgstops", "grain", "satcon", "topfade", "spherefam", "blobs", "wave", "bganim", "fadegate"].filter({ key in
                    guard let v = ovr["AMR-" + key] as? String else { return false }
                    return v == "1" || v.uppercased() == "YES" || v.uppercased() == "TRUE"
                })
                print("[BD-PANACHE-DIRECT] live: Apple gs4 shaders (verbatim metallib), palette0-2=\(Array(pal.prefix(3))), block=\(PanacheUniformBuffer.size)B fnv=\(String(format: "%016x", sha)) inertZero=\(BackdropTuning.panacheZeroInertLayerParams) reverted=\(active.isEmpty ? "none" : active.joined(separator: ",")) vgrad=\(String(format: "%.3f", artworkVerticalDelta))")
            }
        }
        let new = texNew.isEmpty ? [grayTexture, grayTexture, grayTexture] : texNew
        let old = texOld.isEmpty ? [grayTexture, grayTexture, grayTexture] : texOld
        return DrawFrame(u: u, pbuf: pbuf, instrumenting: instrumenting, ovrSig: ovrSig, dom: dom, coverSat: coverSat, new: new, old: old)
    }
}
