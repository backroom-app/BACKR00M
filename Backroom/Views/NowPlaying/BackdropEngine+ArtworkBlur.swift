import SwiftUI
import MetalKit
import MetalPerformanceShaders
import QuartzCore

extension BackdropRenderer {
    /// Top-half vs bottom-half luma of a cover. Row 0 of the bitmap is the TOP
    /// row (same orientation the Mac eye writes), so y < h/2 is the top half.
    private static func verticalDelta(from image: UIImage?) -> Float {
        guard let cg = image?.cgImage else { return 0 }
        let w = 32, h = 32
        var buf = [UInt8](repeating: 0, count: w * h * 4)
        let cs = CGColorSpaceCreateDeviceRGB()
        let drawn = buf.withUnsafeMutableBytes { bytes -> Bool in
            guard let ctx = CGContext(data: bytes.baseAddress, width: w, height: h, bitsPerComponent: 8,
                                      bytesPerRow: w * 4, space: cs,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        guard drawn else { return 0 }
        var top: Float = 0, bot: Float = 0
        for y in 0..<h {
            for x in 0..<w {
                let o = (y * w + x) * 4
                let l = 0.2126 * Float(buf[o]) + 0.7152 * Float(buf[o + 1]) + 0.0722 * Float(buf[o + 2])
                if y < h / 2 { top += l } else { bot += l }
            }
        }
        let n = Float(w * h / 2) * 255
        return bot / n - top / n
    }

    /// Swap to `key`'s backdrop. Reuses a cached texture when possible,
    /// otherwise downsamples + blurs off-main (reference app: downsample 4x, blur
    /// pre-baked — transform-only per frame afterwards).
    func prepareArtwork(key: String, image: UIImage?) {
        print("[BD] prepareArtwork key=\(key.prefix(40)) image=\(image != nil ? "ok" : "NIL")")
        lock.withLock { _ in requestedKey = key }
        if let cached = BackdropTextures.cached(key) {
            // Restore the target for a cached artwork, or pass 2 would stay off
            // on every return to a track whose textures are still in the store.
            let restored: Bool = lock.withLock { _ in
                guard let p = paletteByKey.value(key), let v = verticalDeltaByKey.value(key),
                      let lum = luminanceByKey.value(key), let m = meanByKey.value(key) else { return false }
                palette = p
                artworkVerticalDelta = v
                artworkLuminance = lum
                treatmentTarget = BackdropTuning.treatmentIntensityTarget(forLuminance: lum)
                let s = BackdropTuning.scrimOpacities(forLuminance: lum)
                lighteningScrim = s.lighten
                darkeningScrim = s.darken
                artworkMean = m
                return true
            }
            if restored {
                swapTextures(new: cached, for: key)
                return
            }
        }
        Work.later(.high) { [weak self] in
            guard let self else { return }
            let texs = self.buildBlurredTextures(image: image, key: key)
            print("[BD] blurredTextures result=\(texs != nil ? "ok(3)" : "NIL")")
            if let texs { BackdropTextures.put(texs, for: key) }
            let pal = Self.extractPalette(from: image)
            let vd = Self.verticalDelta(from: image)
            self.storeArtworkAnalysis(key: key, palette: pal, verticalDelta: vd)
            self.swapTextures(new: texs ?? [self.grayTexture, self.grayTexture, self.grayTexture], for: key)
        }
    }

    private func storeArtworkAnalysis(key: String, palette pal: [SIMD4<Float>], verticalDelta vd: Float) {
        lock.withLock { _ in
            if requestedKey == key {
                palette = pal
                artworkVerticalDelta = vd
            }
            paletteByKey.put(pal, for: key)
            verticalDeltaByKey.put(vd, for: key)
        }
    }

    private func clearTreatment(for key: String) {
        lock.withLock { _ in
            guard requestedKey == key else { return }
            artworkLuminance = 0
            treatmentTarget = 0
            lighteningScrim = 0
            darkeningScrim = 0
            artworkMean = SIMD4<Float>(0.3, 0.3, 0.3, 0)
        }
    }

    private func swapTextures(new: [MTLTexture], for key: String) {
        lock.withLock { _ in
            guard requestedKey == key else { return }
            if texNew.first !== new.first {
                texOld = texNew.isEmpty ? [grayTexture, grayTexture, grayTexture] : texNew
                texNew = new
                transition = 0  // blended_fragment fades old -> new
            }
        }
    }

    /// Downsample + pre-blur once — the reference app's exact pipeline: artwork rastered
    /// at drawable/4 (Uniforms.downsample == 4.0, decoded), then ONE real
    /// Gaussian via MPSImageGaussianBlur (decoded class). ROUND 37: the AIR
    /// fragment has a single texture argument, so one blurred texture feeds all
    /// three instances; the returned array is 3x the same texture (carrier only).
    private func buildBlurredTextures(image: UIImage?, key: String) -> [MTLTexture]? {
        let (w, h) = lock.withLock { _ in (drawableW, drawableH) }
        guard let image, let cg = image.cgImage else {
            // Same branch, same wording as the live engine's analysis.
            print("[BD-TREAT] failed to update treatment: \(BackdropTuning.BackdropTreatmentError.noImage)")
            clearTreatment(for: key)
            return nil
        }
        let bytesPerRow = w * 4
        var pixels = [UInt8](repeating: 0, count: h * bytesPerRow)
        let iw = CGFloat(cg.width), ih = CGFloat(cg.height)
        guard iw > 0, ih > 0 else {
            print("[BD-TREAT] failed to update treatment: "
                  + "\(BackdropTuning.BackdropTreatmentError.invalidImageSize(width: cg.width, height: cg.height))")
            clearTreatment(for: key)
            return nil
        }
        let scale = max(CGFloat(w) / iw, CGFloat(h) / ih)
        let cw = iw * scale, ch = ih * scale
        pixels.withUnsafeMutableBytes { raw in
            guard let ctx = CGContext(data: raw.baseAddress, width: w,
                                      height: h, bitsPerComponent: 8,
                                      bytesPerRow: bytesPerRow,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return }
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: CGRect(x: (CGFloat(w) - cw) / 2,
                                    y: (CGFloat(h) - ch) / 2, width: cw, height: ch))
        }
        let sdesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: false)
        sdesc.usage = [.shaderRead, .shaderWrite]
        // .shared: replace() is illegal on .private (Metal validation trap =
        // the signal-11 crash); MPS reads shared textures fine on iOS.
        sdesc.storageMode = .shared
        guard let src = device.makeTexture(descriptor: sdesc) else { return nil }
        pixels.withUnsafeBytes { raw in
            src.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0,
                        withBytes: raw.baseAddress!, bytesPerRow: bytesPerRow)
        }
        // "Artwork Luminance Analysis": pass 2 is derived from the artwork's
        // average luminance, so it adapts per track. Measured on the raster we
        // just produced (cheap: one pass over w*h pixels, off the main thread).
        // The reference app's "Artwork Luminance Analysis". This is NOT the linear BT.709 luma
        // the wash uses. Decoded from MediaCoreUI at 0x1c5adf8f4, per pixel:
        //
        //     ldur b0, [x20, #0x20]      ; r
        //     mov  x11, #0xe00000000000
        //     movk x11, #0x406f, lsl #48 ; -> 0x406FE00000000000 = 255.0
        //     fdiv d1, d0, d1            ; r / 255
        //     ldr  d0, [0x1c5be72a8]     ; 0.299   (then 0x2b0 = 0.587, 0x2b8 = 0.114)
        //     fmul d4, d1, d0
        //     fmul d1, d1, d4            ; 0.299 * r^2
        //     ... same for g and b ...
        //     fadd d1, d1, d3
        //     fsqrt d1, d1               ; sqrt(sum)
        //
        // i.e. a weighted ROOT-MEAN-SQUARE with BT.601 weights, accumulated over
        // the pixels (the name `impossibleAverageLuminance` confirms it averages).
        // The two disagree sharply on saturated artwork, which is exactly what
        // drives the treatment hardest: pure red is 0.5468 under the reference formula
        // but 0.299 under a linear BT.601 luma (and 0.2126 under BT.709).
        var lumaSum: Double = 0, rSum: Double = 0, gSum: Double = 0, bSum: Double = 0
        var chromaSum: Double = 0   // mean per-pixel saturation of the ARTWORK
        // Chroma buckets for the palette swatch (see the palette anchor below).
        // 8 buckets of 0.125 chroma; RGB is summed per bucket, so the winning
        // bucket yields a COLOUR (mean of its pixels), not just a saturation level.
        var swatchR = [Double](repeating: 0, count: 8)
        var swatchG = [Double](repeating: 0, count: 8)
        var swatchB = [Double](repeating: 0, count: 8)
        var swatchCount = [Int](repeating: 0, count: 8)
        var pixelCount = 0
        for i in stride(from: 0, to: pixels.count - 3, by: 4) {
            let r = Double(pixels[i]), g = Double(pixels[i + 1]), b = Double(pixels[i + 2])
            rSum += r; gSum += g; bSum += b
            let rn = r / 255.0, gn = g / 255.0, bn = b / 255.0
            lumaSum += (0.299 * rn * rn + 0.587 * gn * gn + 0.114 * bn * bn).squareRoot()
            let ch = max(rn, max(gn, bn)) - min(rn, min(gn, bn))
            chromaSum += ch
            let bucket = min(7, Int(ch * 8.0))
            swatchR[bucket] += rn; swatchG[bucket] += gn; swatchB[bucket] += bn
            swatchCount[bucket] += 1
            pixelCount += 1
        }
        let n = Double(max(1, w * h))
        // Per-pixel values are already normalised, so only the pixel count remains.
        let rawLum = lumaSum / n
        // Reject exactly what the live engine rejects (see BackdropTreatmentError).
        // On rejection the treatment stays OFF for this artwork: the engine's own
        // wording for that path is "ArtworkTreatment [%s] cancelled".
        let lum: Float
        let analysisOK: Bool
        do {
            lum = try BackdropTuning.validateArtworkAnalysis(width: w, height: h,
                                                             luminance: rawLum)
            analysisOK = true
        } catch {
            print("[BD-TREAT] failed to update treatment: \(error)")
            lum = 0
            analysisOK = false
        }
        // THE PALETTE ANCHOR -- this colour IS the backdrop's colour.
        //
        // The treatment destroys the artwork's chroma and rebuilds colour from this
        // anchor, so whatever we put here is what the user sees. It used to be the
        // plain arithmetic mean, which is exactly what MUDDIES a cover: averaging
        // mixes complementary hues together and pulls the result toward grey, so a
        // vivid cover came out brown.
        //
        // MediaCoreUI does not use an average: it names `colorPalette`,
        // `ColorReplacements` and `WaveformColorPalette`, and it feeds monochrome an
        // `_kCAFilterInputColor` (that symbol is in its `nm -u`). The live treatment
        // is literally named "Reflect, saturate + scrim treatment" (string
        // @1c5bfa980), so the anchor is a PALETTE colour and there IS a saturate
        // stage. Our first attempt (re-lift the mean's own chroma) could not work,
        // and the device log proved it: restore came out 1.11, because the plain
        // mean of the cover already carried nearly all the chroma its average pixel
        // has. A mean is still not a palette colour — it mixes complementary hues
        // into mud — so take the most chromatic SIGNIFICANT cluster instead.
        let meanR = Float(rSum / n / 255.0)
        let meanG = Float(gSum / n / 255.0)
        let meanB = Float(bSum / n / 255.0)
        let meanRGB = SIMD3<Float>(meanR, meanG, meanB)
        let chromaMean = Float(chromaSum / n)
        var swatch = meanRGB
        var swatchBucket = -1
        let minPixels = Int(Double(pixelCount) * BackdropTuning.paletteMinShare)
        for b in stride(from: 7, through: 0, by: -1) where swatchCount[b] >= minPixels {
            let cn = Float(max(1, swatchCount[b]))
            swatch = SIMD3<Float>(Float(swatchR[b]) / cn,
                                  Float(swatchG[b]) / cn,
                                  Float(swatchB[b]) / cn)
            swatchBucket = b
            break
        }
        var anchor3 = meanRGB + BackdropTuning.paletteVividMix * (swatch - meanRGB)
        let anchorY = 0.2126 * anchor3.x + 0.7152 * anchor3.y + 0.0722 * anchor3.z
        var anchorChroma = max(anchor3.x, max(anchor3.y, anchor3.z))
                         - min(anchor3.x, min(anchor3.y, anchor3.z))
        let preSaturate = anchorChroma
        // The saturate stage: luma-preserving, and self-limiting — an anchor that
        // already carries the floor chroma is left exactly alone.
        var chromaScale: Float = 1
        if anchorChroma > 0.02 {
            chromaScale = min(BackdropTuning.paletteChromaMaxBoost,
                              max(1, BackdropTuning.paletteChromaFloor / anchorChroma))
            anchor3 = SIMD3<Float>(anchorY) + chromaScale * (anchor3 - SIMD3<Float>(anchorY))
            anchorChroma = max(anchor3.x, max(anchor3.y, anchor3.z))
                         - min(anchor3.x, min(anchor3.y, anchor3.z))
        }
        // ROUND 46: `u.artworkMean` is the artwork's PLAIN mean, not the chroma-boosted
        // `anchor3` above. The reference app's own backdrop tracks the plain mean almost exactly:
        // least squares over the three real recordings gives
        //     out = 0.5986 * luma(mean) + 0.4199 * (mean - luma(mean))
        // with no swatch blending and no chroma boost in the input (RMS 5.7/255 over
        // 15 measured bands, max 9.8/255). Feeding a boosted anchor here instead put
        // extra chroma into `colorRange` and therefore biased the clamp band itself,
        // which is a hue error with no sign of a compensating term.
        // `anchor3` is still computed and logged above, because it is the useful
        // diagnostic for "the cover is muddy" — it just no longer drives the wash.
        let mean = SIMD4<Float>(min(max(meanRGB.x, 0), 1), min(max(meanRGB.y, 0), 1),
                                min(max(meanRGB.z, 0), 1), 0)
        print(String(format: "[BD-PALETTE] mean=(%.3f,%.3f,%.3f) swatch=(%.3f,%.3f,%.3f) band=%d artworkChroma=%.3f saturate %.3f->%.3f x%.2f anchor=(%.3f,%.3f,%.3f)",
              meanR, meanG, meanB, swatch.x, swatch.y, swatch.z, swatchBucket,
              chromaMean, preSaturate, anchorChroma, chromaScale,
              mean.x, mean.y, mean.z))
        let target = analysisOK
            ? BackdropTuning.treatmentIntensityTarget(forLuminance: lum) : 0
        let scrim = analysisOK
            ? BackdropTuning.scrimOpacities(forLuminance: lum)
            : (lighten: Float(0), darken: Float(0))
        lock.withLock { _ in
            if requestedKey == key {
                artworkLuminance = lum
                treatmentTarget = target
                lighteningScrim = scrim.lighten
                darkeningScrim = scrim.darken
                artworkMean = mean
            }
            // Cache only ACCEPTED analyses. The texture-store hit path derives the
            // treatment target straight from the cached value, so caching a rejected
            // artwork (lum 0) would later restore it as a maximal treatment.
            if analysisOK {
                luminanceByKey.put(lum, for: key)
                meanByKey.put(mean, for: key)
            } else {
                luminanceByKey.remove(key)
                meanByKey.remove(key)
            }
        }
        print("[BD-TREAT] artwork luminance=\(String(format: "%.3f", lum)) "
              + "intensityTarget=\(String(format: "%.3f", target)) "
              + "treatSat=\(BackdropTuning.treatmentVibrancy) "
              + "treatScrim=\(BackdropTuning.treatmentCurve) "
              // ROUND 34: the fragment no longer reads the fixed pair, so printing it as
              // "colorRange" here reported a value that had no effect on screen. Report the
              // range actually in use: per-channel, mean-derived (see backdropTreatment).
              + "range=mean*(1+-\(BackdropTuning.treatmentMapRange)) -> lo=("
              + "\(String(format: "%.2f", mean.x * (1 - BackdropTuning.treatmentMapRange))),"
              + "\(String(format: "%.2f", mean.y * (1 - BackdropTuning.treatmentMapRange))),"
              + "\(String(format: "%.2f", mean.z * (1 - BackdropTuning.treatmentMapRange)))) hi=("
              + "\(String(format: "%.2f", mean.x * (1 + BackdropTuning.treatmentMapRange))),"
              + "\(String(format: "%.2f", mean.y * (1 + BackdropTuning.treatmentMapRange))),"
              + "\(String(format: "%.2f", mean.z * (1 + BackdropTuning.treatmentMapRange)))) "
              + "scrims lighten=\(String(format: "%.3f", scrim.lighten)) "
              + "darken=\(String(format: "%.3f", scrim.darken)) "
              + "mean=(\(String(format: "%.2f", mean.x)),"
              + "\(String(format: "%.2f", mean.y)),"
              + "\(String(format: "%.2f", mean.z))) "
              + "monochrome=\(BackdropTuning.treatmentMonochrome)")
        guard let cmd = queue.makeCommandBuffer() else { return nil }
        var outs: [MTLTexture] = []
        // ONE sigma for all three layers, from the decoded law (see BackdropTuning).
        // The old path used three slightly different radii (24/25/26.5pt) whose source
        // was the spring cluster and has been retracted; the reference app applies a single blur at
        // the renderer level, so a single value is also the faithful shape.
        // In raster pixels for the iPhone 13 portrait default (293x633):
        //     sigma = (85/786) * 293 = 31.7px   (was 24 * 3 / 4 = 18px, i.e. 1.76x weaker)
        let sigmaAll = BackdropTuning.blurSigma(rasterWidth: w, rasterHeight: h)
        print(String(format: "[BD-BLUR] raster=%dx%d amount=%.0f norm=%.0f sigma=%.2fpx (shortSide fraction %.3f)",
                     w, h,
                     Double(w > h ? BackdropTuning.blurAmountLandscape : BackdropTuning.blurAmountPortrait),
                     Double(BackdropTuning.blurNorm), Double(sigmaAll),
                     Double(sigmaAll) / Double(min(w, h))))
        // ROUND 37: ONE blur pass, not one per layer. Three independent blurs of
        // the same source are pixel-identical, so layers 1/2 were wasting GPU and
        // (via per-instance texture picking) causing the chromatic seams.
        guard let dst = makeOffscreen([.shaderRead, .shaderWrite], w: w, h: h)
        else { return nil }
        do {
            let sigma = sigmaAll
            let mps = MPSImageGaussianBlur(device: device, sigma: sigma)
            mps.edgeMode = .clamp   // zero-pad outside edges darkened the field
            mps.encode(commandBuffer: cmd, sourceTexture: src, destinationTexture: dst)

            var didComposeMasked = false
            // Variable blur: the reference engine names a base `blurredTexture` PLUS mask-driven
            // blur layers, so add a second blur and cross-fade through the mask.
            // Mask 0 => base blur (never a sharp backdrop), mask 1 => more radius.
            if BackdropTuning.blurMaskEnabled, BackdropTuning.variableBlurExtraScale != 1, let maskedBlurPipeline, let maskTexture,
               let extra = makeOffscreen([.shaderRead, .shaderWrite], w: w, h: h),
               let composed = makeOffscreen([.shaderRead, .renderTarget], w: w, h: h) {
                // Blur from `src` with a genuinely larger radius. Reusing `mps`
                // here (blurring the already-blurred `dst` at the same sigma) gave
                // only sqrt(2) x the base radius, so the mask could not vary the
                // blur meaningfully and never smoothed the bottom of the field.
                let extraSigma = sigma * BackdropTuning.variableBlurExtraScale
                let mpsExtra = MPSImageGaussianBlur(device: device, sigma: extraSigma)
                mpsExtra.edgeMode = .clamp
                mpsExtra.encode(commandBuffer: cmd, sourceTexture: src,
                                destinationTexture: extra)
                let rp = MTLRenderPassDescriptor()
                rp.colorAttachments[0].texture = composed
                rp.colorAttachments[0].loadAction = .dontCare
                rp.colorAttachments[0].storeAction = .store
                if let enc = cmd.makeRenderCommandEncoder(descriptor: rp) {
                    enc.setRenderPipelineState(maskedBlurPipeline)
                    enc.setFragmentTexture(dst, index: 0)
                    enc.setFragmentTexture(extra, index: 1)
                    enc.setFragmentTexture(maskTexture, index: 2)
                    enc.setFragmentSamplerState(sampler, index: 0)
                    var mp = MaskedBlurParams(
                        invert: BackdropTuning.blurMaskInverted ? 1 : 0,
                        mixScale: BackdropTuning.blurMaskMixScale)
                    enc.setFragmentBytes(&mp,
                                         length: MemoryLayout<MaskedBlurParams>.stride,
                                         index: 0)
                    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    enc.endEncoding()
                    outs.append(composed)
                    didComposeMasked = true
                }
            }
            if !didComposeMasked { outs.append(dst) }
        }
        // Carrier parity: callers/store treat the payload as a 3-slot array (only
        // slot 0 is ever bound — see the setFragmentTexture note in draw()).
        while outs.count < 3, let first = outs.first { outs.append(first) }
        cmd.commit()
        cmd.waitUntilCompleted()
        return outs
    }
}
