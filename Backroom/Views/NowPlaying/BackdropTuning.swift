import Foundation

// The reference app's animated backdrop, rebuilt from the reverse-engineered
// ShaderFallbackKit engine (see re/SHADER_DECODED.md for the decoded
// metallib + driver findings). The shader math in BackdropShaders.metal is
// the reference app's verbatim; the numbers below are the constants extracted from the
// real MusicApplication.framework, with the few label ambiguities called out.
enum BackdropTuning {
    // MARK: Panache (the REAL engine) — ROUND 38/39. Schema keys decoded from the
    // CodingKeys cluster in Music (0x100e58de2..0x100e59020). Numeric values are
    // NOT decoded yet (they ride a runtime payload) — everything below is flagged
    // DEFAULT-UNTIL-DECODED and sourced only where the AIR forces a value.
    // AIR-forced: the oklab matrices and the white fade target
    // (0x3FEFFF2AE/0x3FEFFFDFC/0x3FF001B6E ≈ (0.99986, 0.99994, 1.00033)).
    nonisolated(unsafe) static var panacheEnabled = true
    // ROUND 42 A/B: zero the params of layers whose blend weight is 0 (the reference app
    // fills weight+params together at runtime; params alone can NaN-poison).
    nonisolated(unsafe) static var panacheZeroInertLayerParams = false
    nonisolated(unsafe) static var panacheBgSpeed: Float = 0.10          // DEFAULT-UNTIL-DECODED
    nonisolated(unsafe) static var panacheBgFrequency: Float = 1.0       // DEFAULT-UNTIL-DECODED
    nonisolated(unsafe) static var panacheBgAmplitude: Float = 0.35      // DEFAULT-UNTIL-DECODED
    nonisolated(unsafe) static var panacheBgOffset: Float = 0.0          // DEFAULT-UNTIL-DECODED
    nonisolated(unsafe) static var panacheTopFade: Float = 0.0           // off until decoded
    nonisolated(unsafe) static var panacheTopFadeOffset: Float = 1.0     // pairs with topFade
    nonisolated(unsafe) static var panacheTopFadePower: Float = 2.0      // pairs with topFade
    // Seconds per revolution per layer.
    //
    // **PROVENANCE RETRACTED (ROUND 30).** These three numbers were read out of what
    // was called "the static config table" at 0x1d0 / 0x1e0 / 0x1f0. Those globals are
    // not a config table: each one is a lazily-built **timing parameter**, and the
    // doubles are the arguments of
    //     [[UISpringTimingParameters alloc] initWithMass:stiffness:damping:initialVelocity:]
    // (selector slot 0xda2068, verified). Eight such springs, hand-decoded from the
    // mov/movk+fmov pairs, with the global each is cached in:
    //     0x1c0 (1, 465, 21)   0x1c8 (1, 300, 40)    0x1d0 (1, 194, 24)
    //     0x1e0 (1, 158, 25)   0x1f0 (1, 288, 26.5)  0x1f8 (1, 300, 40)
    //     0x200 (2, 500, 40)   0x208 (1, 300, 40)
    // plus three CAMediaTimingFunctions (0.35,0,0.25,1), (1,0,0.35,1), (0,0,0.3,1)
    // So 194 / 158 are a spring's STIFFNESS and 24 / 25 its DAMPING, not rotation
    // periods. No rotation period has ever been read out of the binary. These three
    // values are retained only because the current build's motion is tuned around them:
    // **unsourced**, do not cite them.
    nonisolated(unsafe) static var layerPeriods: [Float] = [194.0, 158.0, 288.0]
    // Coverage zooms. The reference engine scales model geometry; equivalent UV zoom here.
    //
    // NOT DECODED — these are unfitted placeholders. Do not cite a source for
    // them.
    //
    // Earlier revisions carried the comment "quad widths 448/464/500pt" and
    // derived 1.149/1.190/1.282 from it (448/390 etc). That basis is FALSE: a
    // scan for float32 448.0 / 464.0 / 500.0 at 4-byte alignment finds ZERO
    // occurrences in MediaCoreUI.dylib, in MusicApplication or in Music. The
    // original "hit" was an unaligned read across dyld chained-fixup data
    // (bytes 00 00 e0 43 spanning an int and a pointer). There is no static
    // QUAD EXTENT — RESOLVED ROUND 36. Earlier rounds concluded models[i].matrix was
    // "runtime-built and NOT statically recoverable" because the exhaustive scan of
    // aligned affine 4x4s found only the identity. That scan had the wrong shape:
    // the matrices are PURE-SCALE diagonals, and they live in a heap object written
    // by the constants-table builder at fw 0x8c1068 (shared diag(1.4,1.4,1,1),
    // models[0] = models[1] = diag(0.7,0.7,1,1), models[2] absent = identity).
    // The quad extent itself is the [-1,1] clip-space triangle strip, exactly as the
    // IR's insertvalue shows; there is no quad-width table to read.
    // Per-layer scale — DECODED ROUND 36 (no longer 1.0-standin). The constants-table
    // builder at fw 0x8c1068 writes THREE matrices into the Uniforms template object:
    //   shared   = diag(1.4, 1.4, 1, 1)   (cols from fw 0xb34e40/0xb34e50/0xb34e00/0xb34e10)
    //   models[0]= diag(0.7, 0.7, 1, 1)   (cols from fw 0xb34e60/0xb34e70, col3 shared)
    //   models[1]= diag(0.7, 0.7, 1, 1)   (identical to models[0] in the table)
    //   models[2]: NOT WRITTEN by the builder -> identity via the 0x8c1d88 zero-fill.
    // The vertex chain is S(audio) * RotZ(self) * rows * models[iid].matrix, and the
    // SHARED matrix is folded into rows, so the net xy scale per layer is
    // models[i].scale * 1.4:  0.7*1.4 = 0.98 for layers 0/1, 1.4 for layer 2.
    // Layer 2 is the 1.4x screen-filling backdrop; layers 0/1 sit just under screen size.
    // (models[2]'s identity is the template default, not a separate constant table.)
    nonisolated(unsafe) static var layerZooms: [Float] = [0.98, 0.98, 1.4]
    // Composite weights: GONE from the live path. rotation_fragment returns alpha = 1.0
    // and rotation_vertex writes pos.z = instanceId/3, so the quads are opaque and
    // depth-ordered: nearest covering layer wins and there is no weight to invent.
    // Kept in the struct for LAYOUT ONLY; the fragment does not read it.
    nonisolated(unsafe) static var layerWeights: [Float] = [1.0, 0.0, 0.0]  // NOT READ
    // **PROVENANCE RETRACTED (ROUND 30).** This value was cited to fw 0x8b0a9c-b0 /
    // 0x8b0b38 as a wash tuple "(0.35, 0.0, 0.25, 1.0)". Those instructions are not a
    // uniform write at all — they are the arguments of
    //     [[CAMediaTimingFunction alloc] initWithControlPoints::::]
    // (selector slot 0xd9dec0, verified by the selector decoder): control points
    // (0.35, 0.0, 0.25, 1.0) at 0x8b0a9c, and (1.0, 0.0, 0.35, 1.0) at 0x8b0b38.
    // So 0.35 is NOT decoded as a saturation. It is retained only because it is the
    // value the current build is tuned around; treat it as unsourced, not as the reference app's.
    //
    // ROUND 34 — set to the IDENTITY, because a retracted number is not evidence and the
    // wash's saturate stage is the first of the two stages that were eating the colour.
    // `luma + sat * (c - luma)` at 0.35 keeps 35% of the chroma; at 1.0 it keeps all of
    // it. The decoded `+ spectrum.z * 0.166` term still rides on top of this value.
    nonisolated(unsafe) static var saturation: Float = 1.0
    // Tuple (0.35, 0.0, 0.25, 1.0) @0x8b0a9c-b0: field order to uniforms is not
    // pinned by the reader (self-copying animation fns). Two readings:
    //   B: (sat, black=0.0, white=0.25) -> no darkening, slight contrast  [default]
    //   A: (sat, white=0.0, black=0.25) -> 25% darken                     [toggle]
    // B matches the real app's luminous (not darkened) field + pinch's white use.
    // 0.0, not the 0.25 pair-reading. whiteScrimAlpha is consumed ONLY by the pinch
    // pass (ROUND 23 decoded both of its call sites) and the pinch is not on the steady
    // path, so the non-invented value is "none".
    nonisolated(unsafe) static var whiteScrim: Float = 0.0
    nonisolated(unsafe) static var blackScrim: Float = 0.25
    // Both scrims measured active (black darkens, white adds the slight
    // contrast): the config tuple's labels stay ambiguous but this pair
    // matches the screenshot.
    nonisolated(unsafe) static var useSwappedWashReading: Bool = true
    // Alpha is hardcoded 1.0 in the decoded fragment, yet setBlendingEnabled:
    // exists in the engine — consistent with ADDITIVE composition (overlap
    // regions of the rotating quads sum and clamp = the "lighter areas").
    // true: saturate(sum of raw-weighted layers, weights sum > 1).
    // false: weighted average (current look).
    nonisolated(unsafe) static var additiveComposite: Bool = false
    nonisolated(unsafe) static var additiveWeights: [Float] = [0.6, 0.5, 0.4]
    // RE'd exact: engine clock advances 1/60 per frame; textures pre-shrunk 4x.
    nonisolated(unsafe) static var fixedDt: Double = 1.0 / 60.0
    nonisolated(unsafe) static var downsample: Float = 4.0
    // Gaussian sigma at texture resolution (config N ~24-26 reads as blur
    // radius; on-screen effective = sigma * screenScale/textureScale * zoom).
    // MARK: The blur (ROUND 26 decode, ROUND 34 wiring)
    //
    // `MusicApplication` `draw()` computes
    //     blurRadiusFactor = calculator.+0x190 / 786.0f    [0x8c688c-0x8c689c]
    // then the frame tick scales it by the SHORTER render dimension
    //     blurRadius = factor * min(outW, outH)            [0x8c118c-0x8c11a0, fcsel mi]
    // and the MPS blur is built as
    //     sigma = blurRadius * displayScale / 4            [FUN_008bf79c]
    // and encoded AFTER the 3-instance rotation draw, inside the rotating-artwork pass.
    //
    // `drawableW`/`drawableH` on this side ARE the /4 raster, so the display scale
    // cancels exactly:
    //     sigma_px = (amount / 786) * min(rasterW, rasterH)
    //
    // WHAT IS NOT DECODED: `calculator.+0x190` itself. It is a lerped (spring-driven)
    // value whose seed comes from the configuration, and we have not read that seed.
    // The only magnitudes in the binary that fit the role are the orientation-selected
    // `environment` pair already extracted from `__TEXT`: (2.0, 85.0) portrait and
    // (2.4, 120.0) landscape. 85/786 = 0.108 and 120/786 = 0.153 are the only
    // plausible blur fractions found. **INFERRED, not decoded** — flagged as such.
    nonisolated(unsafe) static var blurAmountPortrait: Float = 85
    nonisolated(unsafe) static var blurAmountLandscape: Float = 120
    nonisolated(unsafe) static var blurNorm: Float = 786
    /// The reference app's law, in raster pixels. Landscape uses the wide `environment` variant.
    static func blurSigma(rasterWidth: Int, rasterHeight: Int) -> Float {
        let amount = rasterWidth > rasterHeight ? blurAmountLandscape : blurAmountPortrait
        return (amount / blurNorm) * Float(min(rasterWidth, rasterHeight))
    }
    /// Kept only so the old per-layer knob is still readable in diffs; NOT used.
    nonisolated(unsafe) static var layerBlurRadii: [Float] = [24, 25, 26.5]  // RETRACTED source (ROUND 30)
    // Crossfade length (shader mixes linearly; duration is Swift-side).
    nonisolated(unsafe) static var crossfadeDuration: Double = 0.5
    // TexturePan drift.
    nonisolated(unsafe) static var panPeriod: Float = 60
    // PAN IS DEAD ON THE LIVE PATH — do not reintroduce it casually.
    // `pan_fragment` (uv.y += pan.y), the Calculator's XPanAmount/YPanAmount +
    // deltaTimeForPan/totalTimeElapsedForPan/speedForPan, and ShaderFallback.Configuration's
    // `speed`/`ySpeed`/`xSpeed` all belong to the OLD ShaderFallbackKit copy embedded
    // in MusicApplication.framework. The engine iOS 26 actually runs is
    // MediaCoreUI.Backdrop.* (extracted from the dyld shared cache), and it has:
    //   - NO TexturePan class at all (0 symbol hits in MediaCoreUI)
    //   - NO `pan` field in its Uniforms AIR:
    //     { float time, matrix viewMatrix, [3 x Model] models, float textureTransitionMix,
    //       float warpMix, float pinchMix, float downsample, i16 width, i16 height,
    //       float saturation, float whiteScrimAlpha, float blackScrimAlpha, float4 spectrumPower }
    //   - NO pan_fragment in its metallib
    // So a pan value cannot even reach the live shaders. Kept at zero; the shader
    // line stays only to document the old path.
    nonisolated(unsafe) static let panDisabled = true

    /// ROUND 45U — bleed reference capture. Replaces the Panache field with a
    /// flat opaque black so the artwork-bleed underlay can be measured on its
    /// own. ROUND 45T could not separate the bleed from the backdrop model's
    /// own residual in the ~100px band (band RMS 39.9 vs 40.9) and named the
    /// missing ingredient exactly: "a device capture with the backdrop
    /// disabled". This is that capture mode.
    ///
    /// Black is deliberate, not neutral. The underlay composites with
    /// `.opacity(0.9)`, so on black it emits 0.9·art + 0.0·backdrop, and over
    /// the real field it emits 0.9·art + 0.1·backdrop. The 0.1·backdrop term
    /// is recoverable from a normal (backdrop-on) capture, so a black capture
    /// isolates the bleed term without contaminating it.
    ///
    /// Driven by an ENVIRONMENT VARIABLE, not a build setting, so one binary
    /// serves both halves of the A/B pair and the shipped app is unchanged.
    /// `devicectl` mis-parses a leading-dash launch argument (it swallows
    /// `-bleedReferenceFill` as its own `-l <path>` option), so use the
    /// documented child-env channel instead:
    ///
    ///     DEVICECTL_CHILD_AMR_BLEED_REFERENCE_FILL=1 \
    ///     xcrun devicectl device process launch --device <id> \
    ///         app.snow3181.lion5881
    ///
    /// Default off. Remove once 45U has a fitted answer.
    nonisolated(unsafe) static let bleedReferenceFill: Bool = {
        guard LaunchHooks.enabled else { return false }
        #if DEBUG
        if let v = ProcessInfo.processInfo.environment["AMR_BLEED_REFERENCE_FILL"] {
            return v != "0" && v.lowercased() != "no" && v.lowercased() != "false"
        }
        #endif
        return UserDefaults.standard.bool(forKey: "bleedReferenceFill")
    }()
    // Per-layer artwork-UV sample centres.
    //
    // These used to be offset by 0.12 (0.38 / 0.62) on the theory that "three
    // co-centred full-frame samples sum back into one blurred whole cover". That
    // theory produced the blob collage: a 0.12 UV offset is a 12%-of-the-cover
    // shift of the window's centre, and combined with the 1.45+ zoom each layer
    // landed on a genuinely different part of the artwork with its own dominant
    // colour. The observed live look is one dominant colour with only minor
    // variation, so the layers must be effectively co-centred; the remaining
    // interest comes from the three different rotation rates and the small zoom
    // spread (1.149/1.190/1.282) sampling very slightly different scales of the
    // same cover. Tiny residual offsets keep the three windows from being exactly
    // degenerate.
    nonisolated(unsafe) static var layerCenters: [SIMD2<Float>] = [
        SIMD2(0.50, 0.50), SIMD2(0.50, 0.50), SIMD2(0.50, 0.50)]
    // Per-layer drift phase (fraction of panPeriod) + amplitude (artwork UV).
    // Amplitude cut 0.14 -> 0.02: it was there to sweep distinct colour regions
    // across the screen, which is the behaviour we now know is wrong.
    // Drift OFF. The offsets and phases were invented to break the degeneracy of three
    // co-centred windows; in the decoded model the motion comes from each quad's own
    // rotation in models[i].matrix, not from a translate we made up.
    nonisolated(unsafe) static var layerDriftPhase: [Float] = [0.0, 0.0, 0.0]
    nonisolated(unsafe) static var layerDriftAmplitude: Float = 0.0
    // Backdrop texture resolution (square: ideal for continuous rotation).
    // NO textureWidth knob. The pass-1 raster is drawable/4, which is the DECODED
    // 4x pre-shrink (Uniforms.downsample == 4.0), so there is no texture size to pick:
    // it follows the drawable, and `sigma = radius_pt * displayScale / 4` is the
    // faithful conversion of a point radius to that raster. A fixed size here would
    // have been an invention that also changed the blur's relative strength.

    nonisolated(unsafe) static var spectrumPower: SIMD4<Float> = .zero  // hook for a future audio tap

    // OFF, and the reason is now measured rather than assumed (ROUND 21).
    //
    // ROUND 6 assumed rotation_fragment samples the 32^3 "BackdropLUT" cube behind a
    // `bool useLUT`. Its actual AIR signature disproves that: rotation_fragment takes
    // exactly `<4 x float>, <2 x float>, <2 x float>, i32, Uniforms*, ColorReplacements*,
    // ColorReplacements*, texture2d<float>` — NO texture3d, NO bool, and its op list is
    // `air.sample_texture_2d.v4f16 / air.mix.v3f16 / air.convert` only. The cube belongs
    // to `pinch_fragment` (the only shader in the library with air.sample_texture_3d),
    // i.e. it grades the PINCH pass, not the steady backdrop.
    //
    // Applying it in the layer path (as we did, default ON) therefore put the reference engine's own
    // cube in a place that engine never puts it, which shifts every colour in the field. The
    // asset and the loader decode stay in BackdropLUT.swift; this flag is the A/B.
    nonisolated(unsafe) static var useLUT: Bool = false

    // MARK: Variable (masked) blur — copied from the live engine's named state
    // The live engine's reflection table names `blur`, `blurredTexture`,
    // `blurRadius`, `blurLayer`, `topBlurLayer`/`topBlurMask`,
    // `bottomBlurLayer`/`bottomBlurMask`, `firstBlur*`/`secondBlur*`, plus
    // `isBlurEnabled`, `_isTopGradientMaskVisible` and `showGradientMasks`, and it
    // ships the 196x241 `variable-blur-mask` asset used by the private
    // `effectWithVariableBlurRadius:imageMask:scale:`.
    // So the blur is a base `blurredTexture` PLUS blur composited through masks,
    // not one uniform radius. We now mix the base blur with a further-blurred copy
    // through MediaCoreUI's own mask (BackdropBlurMask.swift).
    nonisolated(unsafe) static var blurMaskEnabled: Bool = true
    /// `imageMask` supplies the *radius* multiplier, so mask alpha is the amount of
    /// extra blur. The asset is 0 at the top rising to 255 by y ~= 165/241; flip
    /// this if that reads inverted against the real app.
    nonisolated(unsafe) static var blurMaskInverted: Bool = false
    /// Scales the mask's effect on the extra blur (1 = mask used as authored).
    nonisolated(unsafe) static var blurMaskMixScale: Float = 1.0
    /// Radius of the mask-driven "extra" blur, as a multiple of the base per-layer
    /// sigma. NOT DECODED — but the previous behaviour was a defect rather than a
    /// value: `extra` was produced by blurring the already-blurred texture with the
    /// SAME sigma, so it was only sqrt(2) x the base radius and the mask could not
    /// change the blur by more than ~41%. A variable blur with that little range is
    /// indistinguishable from a constant blur, which is why the mask never visibly
    /// smoothed the field. The system's `_kCAFilterVariableBlur` with an `imageMask`
    /// varies the radius across the filter's range, so this is a genuinely larger
    /// blur. Only the multiplier is a guess; the mechanism is not.
    // 1.0, not the 3.0 multiplier. The MECHANISM is decoded (a variable-radius blur
    // driven by the mask asset, whose own profile is 0 at the top rising to 255 by
    // y ~= 165/241); the filter's radius RANGE is not, so 3.0 was a number chosen to
    // make the ramp visible. 1.0 = the mask modulates within the one radius we can
    // source and adds nothing we invented.
    nonisolated(unsafe) static var variableBlurExtraScale: Float = 1.0
    /// Palette anchor — the colour the whole field is rebuilt from.
    ///
    /// The mean of a cover mixes complementary hues toward grey, so a vivid cover
    /// came out muddy. MediaCoreUI names `colorPalette` / `ColorReplacements` /
    /// `_kCAFilterInputColor`, and the live treatment is named "Reflect, saturate
    /// + scrim treatment", so the anchor is a PALETTE colour plus a saturate
    /// stage — not an average.
    ///
    /// Smallest share of the artwork's pixels a chroma bucket needs before it may
    /// become the anchor, so one stray saturated pixel cannot own the background.
    nonisolated(unsafe) static var paletteMinShare: Double = 0.02
    /// How far the anchor is pulled from the plain mean toward the palette swatch.
    /// 0 = pure mean, 1 = pure swatch.
    ///
    /// 0.0 = OFF, deliberately. The swatch rule ("highest chroma bucket holding
    /// >= paletteMinShare of the pixels") was invented by me, not decoded, and on
    /// device it pulled a warm-brown cover to (0.581,0.421,0.095) - a bright gold
    /// the real thing does not show. Inventing a hue is worse than keeping the
    /// verified-good mean, so the swatch machinery below stays wired and logged
    /// but neutral until the anchor rule is actually read out of the binary.
    nonisolated(unsafe) static var paletteVividMix: Float = 0.0
    /// Chroma the saturate stage lifts a muted anchor to. Luma-preserving and
    /// self-limiting: an anchor already at or above this is left exactly alone.
    ///
    /// 0.0 = OFF, same reason as paletteVividMix: the 0.35 floor was a guess and
    /// it re-saturated the mean even when the swatch was disabled.
    nonisolated(unsafe) static var paletteChromaFloor: Float = 0.0
    /// Cap on the saturate stage's chroma multiplier (pathological near-grey art).
    nonisolated(unsafe) static var paletteChromaMaxBoost: Float = 3.0

    // MARK: Pass 2 — the Treatment Pipeline (newly added)
    // The live backdrop is THREE passes (named in MediaCoreUI): "Offscreen
    // Rotation and Blur Pipeline", "Treatment Pipeline", "Display Buffer Pinch
    // Mesh Pipeline". We only ever had the first. Pass 2's stages are named
    // after the CA filters at MediaCoreUI 0x48be6e: ColorSaturate,
    // ColorMonochrome, LuminanceCurveMap, VibrantColorMatrix. Monochrome +
    // vibrant colour matrix is vibrancy, and vibrancy is what turns a blurred
    // cover into one adaptive field. See backdropTreatment() in the shader.
    nonisolated(unsafe) static var treatmentEnabled: Bool = true
    /// A/B amount for the treatment stage: the fragment applies it as
    /// `mix(composite, treated, treatmentIntensity)`. 1.0 = fully applied, 0 = off.
    nonisolated(unsafe) static var treatmentIntensity: Float = 1.0

    // The three knobs below now map onto the REAL uniform set of
    // `material_treated_fragment`, which ROUND 21 decoded exactly:
    //     MaterialUniforms { float saturation; float scrim; float2 colorRange; }
    //     c = M(saturation) * c;  c = clamp(c, colorRange.x, colorRange.y);
    //     c = mix(c, 0, scrim);
    // Their PREVIOUS meanings (vibrancy / luminance-curve shape) belonged to an
    // invented body - a smoothstep curve, a duotone map off artworkMean, and a
    // monochrome+vibrancy pair - none of which exists in the real shader.

    /// The treatment's `saturation`: the blend between full BT.709 luma (0) and the
    /// artwork untouched (1). It is a matrix `luma + saturation*(c - luma)`.
    ///
    /// 1.0 = identity.
    ///
    /// ROUND 34: it was 0.35, and so was the per-layer wash saturation — and this comment
    /// used to claim the wash's 0.35 was decoded. It is not. ROUND 30 proved both numbers
    /// came from the same mis-attributed tuple (a `CAMediaTimingFunction`'s control
    /// points), so what was actually shipping was two UNSOURCED desaturations in series.
    /// Measured, on c = (0.80, 0.30, 0.20):
    ///   pass-1 wash 0.35  -> (0.40, 0.27, 0.25)   chroma 0.60 -> 0.16
    ///   pass-2 0.35 again -> (0.34, 0.29, 0.28)   chroma      -> 0.06
    /// i.e. 0.35 * 0.35 = 0.1225 of the chroma survives. That is the grey. A retracted
    /// number is not evidence, so both stages now sit at the identity, which is the only
    /// value that is not an invention. The `+ spectrum.z * 0.166` term in the wash IS
    /// decoded (AIR literal) and still applies.
    ///
    /// ROUND 46 — MEASURED. The reference app's own `saturation` uniform is less than 1: the
    /// backdrop's chroma is *reduced* relative to its luma, on every album measured.
    /// Least squares over the three recordings gives a post-scrim chroma gain of
    /// 0.4199 against a post-scrim luma gain of 0.5986, and the decoded stage order
    /// is saturation -> clamp -> scrim, so
    ///     saturation = chromaGain / lumaGain = 0.4199 / 0.5986.
    /// At 1.0 we were shipping the artwork's chroma untouched, roughly 2.4x the reference
    /// chroma gain — the "colour is very off" complaint, and worst on saturated art
    /// (whole lotta red v2, sat 0.985) exactly as expected.
    nonisolated(unsafe) static var treatmentVibrancy: Float = 0.7014
    /// The treatment's `scrim`: `mix(result, black, scrim)` after the clamp.
    ///
    /// 0.0 = none.
    ///
    /// ROUND 46 — MEASURED, no longer an invention. This maps to the decoded
    /// `scrim` uniform of `material_treated_fragment` (`mix(c, 0, scrim)`), and it
    /// was the single largest error on the live path: with it at 0.0 *and*
    /// `scrimMaxOpacity` at 0.0, nothing darkened the backdrop at all, so we were
    /// drawing the blurred artwork at essentially full brightness.
    ///
    /// Derived from three real reference recordings, not from a fit to our own render
    /// (`reverse/measure_apple_backdrop.py` -> `measurements/apple_backdrop.json`).
    /// The reference backdrop luma over the artwork's own mean luma, in the uv.y 0.20-0.40
    /// band, for three albums spanning sat 0.000 / 0.370 / 0.775:
    ///     amber 0.604 · red 0.486 · d0ctor 0.539   -> mean 0.543
    /// Corrected for the axial scrim already present at that height
    /// (1 - 0.310 * 0.30 = 0.907) this gives a pre-scrim gain of 0.5986, so the
    /// scrim is 1 - 0.5986.
    nonisolated(unsafe) static var treatmentCurve: Float = 0.4014
    /// Per-frame easing of the intensity toward its target. The live engine
    /// names this ramp explicitly in its reflection table:
    /// `unprocessed` -> `target` -> `recentSamples` -> `ramp`.
    nonisolated(unsafe) static var treatmentRamp: Float = 0.05

    /// "Artwork Luminance Analysis" (a real stage name in MediaCoreUI) derives
    /// the treatment from the artwork's average luminance, which is why the
    /// backdrop adapts per track.
    ///
    /// NOT DECODED — and flagged as such deliberately: the numeric mapping from
    /// luminance to treatment values lives in the reference app's luminance-curve table,
    /// which we do not have. This is a *stated hypothesis*, not a decode:
    /// brighter artwork gets less treatment (it already carries its own light),
    /// darker artwork gets more (the field needs lifting). Flip the sign here if
    /// it reads wrong against the real app.
    static func treatmentIntensityTarget(forLuminance lum: Float) -> Float {
        let f = 1.15 - 0.6 * max(0, min(1, lum))
        return max(0, min(1, treatmentIntensity * f))
    }

    // MARK: Crossfade easing
    // The live backdrop type's stored fields (read out of MediaCoreUI's Swift
    // field table) include, verbatim:
    //     crossfadeDuration, crofadeTimingFunction, modeTimingFunction,
    //     warpTimingFunction, warpTimingSpeed, textureTransitionMix, pinchMix,
    //     uniforms, spectrumAnalysis, aspectRatio, renderers
    // so the crossfade is driven by a *timing function*, not a straight ramp.
    // Ours was linear, which reaches its midpoint on a line where the reference app eases.
    // The dylib references the standard CA presets
    // (_kCAMediaTimingFunctionLinear / EaseIn / EaseOut / EaseInEaseOut).
    /// **DECODED** — and it is the one thing that *is* a CA bezier.
    ///
    /// `MusicApplication` 0x8bbab8-0x8bbae0 allocates `CAMediaTimingFunction` and calls
    /// the four-float control-point constructor with `(0.0, 0.0, 0.3, 1.0)`:
    ///     mov  w8, #0x999a ; movk w8, #0x3e99, lsl #16   ; 0.3f
    ///     movi d0, #0 ; movi d1, #0 ; fmov s3, #1.0
    ///     bl   [CAMediaTimingFunction functionWithControlPoints::::]
    ///     str  x0, [x19, x20]                            ; slot 0xac0
    /// and `draw` then reads that exact slot to produce a uniform:
    ///     uniforms.+0x140 = objc_msgSend(calculator[0xac0], <solveCurve>, mix)
    /// so this is the *curve applied to the crossfade mix*, stored as a property
    /// (`crossfadeTimingFunction` in the field table).
    ///
    /// Separate from this, the calculator's goal-lerps use a smoothstep
    /// (0x8c7408-0x8c7418) — see `BackdropTimingFunction.smoothstep`, which is what
    /// `field += (goal - field) * alpha` is eased with.
    nonisolated(unsafe) static var crossfadeTimingFunction: BackdropTimingFunction = .custom

    // MARK: Scrims (`_kCAGradientLayerAxial` / `_kCAGradientLayerRadial`)
    // The live treatment exposes `lighteningScrimOpacity` and
    // `darkeningScrimOpacity` (its own `description` prints those two names),
    // and its scrims are CA gradient layers rather than a flat fill. We render
    // both as gradients.
    /// Peak opacity of the axial darkening scrim.
    ///
    /// ROUND 46 — MEASURED, and the luminance->opacity map is now DISPROVEN rather
    /// than merely undecoded. The reference app darkens the backdrop steadily from top to bottom
    /// by the same factor on all three recordings, regardless of artwork luminance:
    ///     amber  top/bottom 1.429   (art luma 0.282)
    ///     red    top/bottom 1.461   (art luma 0.573)
    ///     d0ctor top/bottom 1.472   (art luma 0.544)
    /// Amber is far below mid grey and still darkens by essentially the same ratio as
    /// the two bright albums, so `scrimOpacities(forLuminance:)` gating this on
    /// `max(0, lum - 0.5) * 2` cannot be right — it would give amber zero and
    /// red/d0ctor roughly a fifth of this. D = 1 - 1/1.45.
    nonisolated(unsafe) static var scrimMaxOpacity: Float = 0.310
    /// Whether dark artwork gets a lightening scrim at the top. The measured reference
    /// top band is its BRIGHTEST on all three albums, including the dark amber one,
    /// and that is fully accounted for by the constant darkening above. No
    /// lightening term is supported by the data, so it stays off rather than guessed.
    /// How strongly the radial scrim contributes (0 disables it).
    nonisolated(unsafe) static var scrimVignette: Float = 0.0
    /// Which way the two scrims are assigned.
    ///
    /// ROUND 46: the luminance-driven half of this hypothesis is now DISPROVEN by
    /// measurement, not merely undecoded — the reference app darkens top-to-bottom by the same
    /// 1.45x on a 0.282-luma album and a 0.573-luma one alike, which the
    /// `excess`/`deficit` gating could not produce. `scrimOpacities(forLuminance:)`
    /// now returns a flat `scrimMaxOpacity` and ignores its argument, so this flag
    /// only decides whether a *lightening* scrim is ever added; no album measured
    /// shows one, so it stays off rather than guessed.
    nonisolated(unsafe) static var scrimLightensDarkArtwork: Bool = false

    /// `_kCAFilterColorMonochrome`'s input amount.
    ///
    /// MediaCoreUI references that symbol directly -- along with
    /// `_kCAFilterInputAmount`, `_kCAFilterColorSaturate`,
    /// `_kCAFilterVibrantColorMatrix`, `_kCAFilterLuminanceCurveMap`,
    /// `_kCAFilterVariableBlur`, plus `CAFilter`, `CABackdropLayer` and
    /// `UIVisualEffectView` (verified with `nm -u`) -- so pass 2 really is a Core
    /// Animation filter stack, and monochrome has an amount.
    ///
    /// The stage ORDER is the whole point: monochrome runs FIRST and destroys the
    /// artwork's chroma; the vibrant matrix then rebuilds colour from luminance
    /// alone. The artwork therefore contributes only its LUMINANCE, and none of its
    /// spatial chroma reaches the screen. That is why the real backdrop reads as a
    /// single adaptive colour with a vertical ramp, not as the cover.
    ///
    /// This was a 0.45 blend toward a chroma-PRESERVING reading, so 55% of the
    /// cover's own colour survived -- i.e. we deliberately kept the one thing the
    /// live stack deletes, which is why our build looked like a blurred album.
    /// 1.0 = monochrome at full amount, matching the decoded order. Treat it as
    /// structure, not a tuning knob.
    nonisolated(unsafe) static var treatmentMonochrome: Float = 1.0

    /// Half-width of the luminance->colour map, as a fraction of `artworkMean`.
    ///
    /// The map is `mean*(1-r) -> mean*(1+r)`, so this controls how much of the
    /// blurred cover's residual detail is allowed to become colour.
    ///
    /// 0.18, not "most of the dynamic range". The earlier map ran
    /// `mean*0.30 -> mix(mean, white, 0.55)`, which turned every luminance detail
    /// of the three-layer composite into a visible colour swing -- a large part of
    /// why the field never read as one colour. The real field is essentially solid
    /// locally (measured local std ~1/255 in the earlier Bankroll calibration) and
    /// takes its vertical variation from the ramp and the scrims instead, so the
    /// per-pixel map has to be narrow. Raise it only to add back colour variation.
    /// ROUND 34 — switched back ON, and this is a JUDGEMENT, not a decode.
    ///
    /// At 0.0 the shader used the fixed pair (0.25, 1.0) directly, and that clamp is a
    /// grey-maker rather than a flattener: a per-channel clamp lifts channels
    /// independently, so any pixel whose three channels are all below 0.25 lands on
    /// exactly (0.25, 0.25, 0.25) — neutral grey, hue destroyed. Dark artwork is most of
    /// the field, so most of the field went grey. Scaling the whole colour instead
    /// (mean*(1-r) .. mean*(1+r), same RGB direction throughout) flattens the field while
    /// keeping it that colour.
    ///
    /// The `colorRange` endpoints it replaces are retracted numbers, so nothing decoded is
    /// being overridden — but the artwork-derived mapping is our own design, and 0.18 is
    /// the value the uniform struct already carried. It is tunable and labelled as such.
    nonisolated(unsafe) static var treatmentMapRange: Float = 0.18

    /// The treatment's `colorRange` — **MECHANISM DECODED, VALUE UNSOURCED.**
    /// `material_treated_fragment` really does `clamp(c, colorRange.x, colorRange.y)`
    /// (byte-identical IR in three libraries), and that clamp is what turns pass 1's
    /// blurred artwork into a field. But the numbers `(0.25, 1.0)` came from the same
    /// mis-attributed tuple as `saturation` above — ROUND 30 proved that tuple is a
    /// `CAMediaTimingFunction`'s control points. Kept as tuning; not the reference app's values.
    ///
    /// ROUND 34: the fragment no longer reads these two scalars — it builds its range from
    /// `artworkMean` x `treatmentMapRange` (see backdropTreatment). Retained so the
    /// Swift/Metal struct layout and its parity check stay untouched.
    nonisolated(unsafe) static var treatmentColorRange: SIMD2<Float> = SIMD2(0.25, 1.0)

    static func scrimOpacities(forLuminance lum: Float) -> (lighten: Float, darken: Float) {
        // ROUND 46: the luminance parameter is now unused. The reference app applies the same
        // top-to-bottom darkening to all three measured albums regardless of their
        // luminance (top/bottom 1.429 / 1.461 / 1.472 for art luma 0.282 / 0.573 /
        // 0.544), so the old `excess`/`deficit` gating was an invention that would
        // have produced ZERO scrim on the dark amber album. Measured, not guessed:
        // a flat `scrimMaxOpacity`. The signature is kept so callers need not change.
        let darken = scrimMaxOpacity
        let lighten: Float = 0
        return (lighten, darken)
    }

    // MARK: Artwork-analysis validation
    //
    // The live engine does NOT derive a treatment from any artwork it is handed.
    // The function behind "Artwork Luminance Analysis" (MediaCoreUI FUN_1c5adf710)
    // carries its own rejection branches -- these are its log strings, verbatim:
    //     "failed to update treatment: no CGImage available"
    //     "failed to update treatment: image has invalid size %s"
    //     "failed to update treatment: calculated impossible luminance of %f"
    // and its error type is `WaveformTheme.ArtworkTreatment.CalculationError`,
    // whose case is literally `impossibleAverageLuminance`. ROUND 16 also shows the
    // higher-level "ArtworkTreatment [%s] cancelled".
    //
    // We skipped all three checks, so a zero-area artwork or a non-finite mean
    // could drive the treatment with a meaningless value. Rejecting means the
    // treatment stays OFF for that artwork rather than being applied wrong.
    enum BackdropTreatmentError: Error, CustomStringConvertible {
        case noImage
        case invalidImageSize(width: Int, height: Int)
        case impossibleAverageLuminance(Double)

        /// Mirrors the live engine's wording so device logs are comparable.
        var description: String {
            switch self {
            case .noImage:
                return "no CGImage available"
            case .invalidImageSize(let w, let h):
                return "image has invalid size \(w)x\(h)"
            case .impossibleAverageLuminance(let v):
                return String(format: "calculated impossible luminance of %f", v)
            }
        }
    }

    /// Applies the three rejections above and returns the accepted luminance.
    static func validateArtworkAnalysis(width: Int, height: Int,
                                        luminance: Double) throws -> Float {
        guard width > 0, height > 0 else {
            throw BackdropTreatmentError.invalidImageSize(width: width, height: height)
        }
        guard luminance.isFinite, luminance >= 0, luminance <= 1 else {
            throw BackdropTreatmentError.impossibleAverageLuminance(luminance)
        }
        return Float(luminance)
    }
}
