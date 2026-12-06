import SwiftUI
import MetalKit
import MetalPerformanceShaders
import QuartzCore

/// Mirrors MaskedBlurParams in BackdropShaders.metal — keep in sync.
private struct MaskedBlurParams {
    var invert: Float = 0
    var mixScale: Float = 1
}

// Mirrors BackdropUniforms in BackdropShaders.metal — keep in sync.
private struct BackdropUniforms {
    var time: Float = 0
    var pan: SIMD2<Float> = .zero
    var transition: Float = 1
    var saturation: Float = 0
    var whiteScrim: Float = 0
    var blackScrim: Float = 0
    var spectrum: SIMD4<Float> = .zero
    var layerPeriod: SIMD4<Float> = .zero
    var layerZoom: SIMD4<Float> = .zero
    var layerWeight: SIMD4<Float> = .zero
    var aspect: Float = 0.4621
    var addMode: Float = 0
    var pinchMix: Float = 0
    var pinchRect: SIMD4<Float> = SIMD4(0, 0.2536, 0.6393, 0.2954) // traced 249.33pt art
    var layerCenterA: SIMD4<Float> = SIMD4(0.5, 0.5, 0.5, 0.5)
    var layerCenterB: SIMD4<Float> = SIMD4(0.5, 0.5, 0, 0)
    var useLUT: Float = 0
    // Pass 2 — appended after the pass-1 fields; order must match the shader.
    var treatmentIntensity: Float = 0
    var treatmentVibrancy: Float = 1
    var treatmentCurve: Float = 0.35
    // Scrims — appended after the treatment fields; order must match the shader.
    var lighteningScrim: Float = 0
    var darkeningScrim: Float = 0
    var scrimVignette: Float = 0.35
    // Appended after the scrim fields; order must match the shader.
    var artworkMean: SIMD4<Float> = SIMD4(0.3, 0.3, 0.3, 0)
    var treatmentMonochrome: Float = 1.0
    var treatmentMapRange: Float = 0.18
    // The treatment's own clamp (ROUND 27), decoded from the config tuple.
    var colorRangeLo: Float = 0.25
    var colorRangeHi: Float = 1.0
}

/// Draws the backdrop into an MTKView: three rotating washed layers of the
/// pre-blurred artwork, crossfading on track change. State is lock-guarded
/// because MTKViewDelegate draws on the render queue while SwiftUI mutates
/// from the main actor.
final class BackdropRenderer: NSObject, MTKViewDelegate, @unchecked Sendable {
    private let device: MTLDevice
    private let queue: MTLCommandQueue
    private let pipeline: MTLRenderPipelineState
    private let sampler: MTLSamplerState
    /// Apple's shader samples 0.3 gray when no texture exists — same fallback.
    private let grayTexture: MTLTexture
    /// Apple's 196x241 variable-blur mask (nil if the blob is unusable).
    private let maskTexture: MTLTexture?
    private var maskedBlurPipeline: MTLRenderPipelineState?
    /// Pass 1 as REAL GEOMETRY: one unit quad instanced 3x, opaque, depth ordered.
    private var layerPipeline: MTLRenderPipelineState?
    /// ROUND 34: this did not exist. Pass 1 attached a depth texture but bound NO depth
    /// stencil state, and Metal's default compare is `.always` — so every instance passed,
    /// every instance wrote depth, and the LAST one drawn owned every pixel it covered.
    /// The depth ordering the comments describe ("nearest instance wins, later layers fall
    /// through") had never run. `pos.z = floor(iid/3)` is decoded and only means anything
    /// with a `.less` compare, which is what this state supplies.
    private var layerDepthState: MTLDepthStencilState?
    /// Offscreen pass-1 targets (old backdrop / new backdrop) and shared depth.
    private var rtOld: MTLTexture?
    private var rtNew: MTLTexture?
    private var rtDepth: MTLTexture?
    private var rtW = 0
    private var rtH = 0

    private let lock = Locked(())
    private var viewAspect: Float = 0.4621  // iPhone 13 portrait default
    private var drawableW: Int = 293
    private var drawableH: Int = 633
    private let displayScale: Float
    private var engineTime: Double = 0
    private var transition: Float = 1
    private var texNew: [MTLTexture] = []
    private var envelope: AudioEnvelope?
    private var playbackT: Double = 0
    private var playbackActive = false
    private var pinchMix: Float = 0
    private var pinchTarget: Float = 0
    private var pinchPipeline: MTLRenderPipelineState?
    /// ROUND 40: pipeline running APPLE'S OWN COMPILED Panache shaders
    /// (gs4_vertex/gs4_fragment from the verbatim metallib) — no transcribed
    /// math on this path at all.
    private var panacheDirectPipeline: MTLRenderPipelineState?
    /// ROUND 42F: frames drawn before the next 64x64 GPU probe fires (repeats).
    private var panacheProbeFrames = 0
    /// ROUND 46: live-path probe state. Reads back what the VISIBLE pass actually
    /// produced, so our backdrop can be compared numerically against the three
    /// real Apple recordings without a screenshot in the measurement.
    private var liveProbeFrames = 0
    private var liveProbeLines = 0
    private var liveProbeTex: MTLTexture?
    /// ROUND 42R: probe lines written this launch (the probe is always on in DEBUG,
    /// so it is capped and rate-limited rather than gated behind instrumentation).
    private var probeLinesWritten = 0
    /// ROUND 42V: live override file handling (mtime-gated, must be armed by the file).
    private var overrideTick = 0
    private var overrideSeen = false
    private var lastOverrideStamp: Date?
    /// ROUND 42F: LIVE override file in the app's Documents dir. A sweep can
    /// rewrite it (devicectl device copy to) and the running app picks the new
    /// values up on the next frame — no relaunch, so the player view the user
    /// opened by hand stays put between measurements.
    private static let unifOverrideFile = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask).first?
        .appendingPathComponent("amr-unif.txt")
    /// ROUND 42N: every probe line ALSO lands in a file in the app container, so
    /// a measurement no longer needs a `--console` launch. That mattered: a
    /// console launch holds the process open and the app is terminated when the
    /// CLI dies, which is how the phone ended up on a black screen mid-sweep.
    private static let probeLogFile = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask).first?
        .appendingPathComponent("amr-probe.log")
    private static func appendProbeLine(_ s: String) {
        guard let f = probeLogFile else { return }
        let data = Data((s + "\n").utf8)
        if let h = try? FileHandle(forWritingTo: f) {
            defer { try? h.close() }
            _ = try? h.seekToEnd()
            try? h.write(contentsOf: data)
        } else {
            try? data.write(to: f)
        }
    }
    /// Artwork palette: 6 dominant colours (schema palette0-5). Slots 0-3 feed the
    /// background gradient corners; 0-5 will feed the blob layers in stage 2.
    private var palette: [SIMD4<Float>] = []
    private var paletteByKey: [String: [SIMD4<Float>]] = [:]
    /// ROUND 42N: bottom-half luma MINUS top-half luma of the RAW cover (display
    /// units, ~ +-1). The real backdrops follow their own cover's vertical
    /// gradient — measured on two references: the amber cover is darker toward
    /// the bottom and its backdrop falls off downward too, while the red cover is
    /// brighter downward and its backdrop rises. Our falloff used to be a
    /// constant "darken the top", which mirrors any cover that is dark at the
    /// bottom (that is exactly what the amber comparison showed).
    private var artworkVerticalDelta: Float = 0
    private var verticalDeltaByKey: [String: Float] = [:]
    private var requestedKey = ""

    /// Top-half vs bottom-half luma of a cover. Row 0 of the bitmap is the TOP
    /// row (same orientation the Mac eye writes), so y < h/2 is the top half.
    private static func verticalDelta(from image: UIImage?) -> Float {
        guard let cg = image?.cgImage else { return 0 }
        let w = 32, h = 32
        var buf = [UInt8](repeating: 0, count: w * h * 4)
        let cs = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: &buf, width: w, height: h, bitsPerComponent: 8,
                                  bytesPerRow: w * 4, space: cs,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return 0 }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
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
    private var texOld: [MTLTexture] = []
    /// Artwork average luminance ("Artwork Luminance Analysis"), 0..1.
    private var artworkLuminance: Float = 0.5
    /// Pass-2 strength and the value it ramps toward (`target` in the live
    /// engine's own naming). Starts at 0 so pass 2 eases in on first artwork.
    private var treatmentIntensity: Float = 0
    private var treatmentTarget: Float = 0
    /// Per-artwork luminance, so a cached-texture hit can restore the pass-2
    /// target without re-analysing the image. Bounded alongside the texture
    /// store (which holds 12 keys).
    private var luminanceByKey: [String: Float] = [:]
    /// Derived scrim opacities for the current artwork.
    private var lighteningScrim: Float = 0
    private var darkeningScrim: Float = 0
    /// Artwork mean colour ("colour palette"), used as the two ends of pass 2's
    /// gradient map so the flattening stays in the track's own hue.
    private var artworkMean: SIMD4<Float> = SIMD4(0.3, 0.3, 0.3, 0)
    /// Cached per artwork key, like luminance, so a texture-store hit restores it.
    private var meanByKey: [String: SIMD4<Float>] = [:]

    nonisolated(unsafe) private static var didLogFirstDraw = false
    nonisolated(unsafe) private static var didLogFirstGeometryDraw = false
    nonisolated(unsafe) private static var didLogPanacheDraw = false

    /// Builds every Metal resource (metallibs, five pipeline states, LUT/mask
    /// textures) from plain values instead of an `MTKView`, so the whole thing
    /// can run on a background queue. `AppleBackdropView` snapshots the view's
    /// device/pixel-format/scale on the main actor and hands them here; the
    /// view starts paused and is unpaused once the renderer lands. Building
    /// this synchronously on the main actor was the first-track / popup-open
    /// hitch (MTLCompiler + a 100 KB metallib load + LUT inflate).
    init?(device: MTLDevice, pixelFormat: MTLPixelFormat, displayScale: Float) {
        self.displayScale = displayScale
        guard let queue = device.makeCommandQueue(),
              let library = device.makeDefaultLibrary(),
              let vert = library.makeFunction(name: "backdropVert"),
              let frag = library.makeFunction(name: "backdropFragment")
        else { return nil }
        self.device = device
        self.queue = queue

        let pipe = MTLRenderPipelineDescriptor()
        pipe.vertexFunction = vert
        pipe.fragmentFunction = frag
        pipe.colorAttachments[0].pixelFormat = pixelFormat
        do { pipeline = try device.makeRenderPipelineState(descriptor: pipe) }
        catch { return nil }

        // ROUND 40: direct path — load Apple's metallib bytes and bind gs4
        // unmodified. The transcribed panacheBackgroundFragment path is retired:
        // it shipped two transcription bugs (inverted topFade, corner-hue split).
        if let fns = PanacheDirect.functions(device: device) {
            let dp = MTLRenderPipelineDescriptor()
            dp.vertexFunction = fns.vertex
            dp.fragmentFunction = fns.fragment
            dp.colorAttachments[0].pixelFormat = pixelFormat
            panacheDirectPipeline = try? device.makeRenderPipelineState(descriptor: dp)
            if panacheDirectPipeline == nil { print("[BD-PANACHE-DIRECT] pipeline state FAILED") }
        }

        // Decoded pinch pass: same vertex, mask fragment, premultiplied-alpha
        // blending (out = (rgb*(1-m), 1-m) -> blend ONE, 1-srcA).
        if let pfrag = library.makeFunction(name: "backdropMaskPinchFragment") {
            let ppipe = MTLRenderPipelineDescriptor()
            ppipe.vertexFunction = vert
            ppipe.fragmentFunction = pfrag
            ppipe.colorAttachments[0].pixelFormat = pixelFormat
            ppipe.colorAttachments[0].isBlendingEnabled = true
            ppipe.colorAttachments[0].rgbBlendOperation = .add
            ppipe.colorAttachments[0].sourceRGBBlendFactor = .one
            ppipe.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            ppipe.colorAttachments[0].alphaBlendOperation = .add
            ppipe.colorAttachments[0].sourceAlphaBlendFactor = .one
            ppipe.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
            pinchPipeline = try? device.makeRenderPipelineState(descriptor: ppipe)
        }

        // Pass 1 as real geometry. NOTE the pixel format: pass 1 renders into the
        // rgba8Unorm offscreen targets, not the drawable.
        if let lvert = library.makeFunction(name: "backdropLayerVertex"),
           let lfrag = library.makeFunction(name: "backdropLayerFragment") {
            let lp = MTLRenderPipelineDescriptor()
            lp.vertexFunction = lvert
            lp.fragmentFunction = lfrag
            lp.colorAttachments[0].pixelFormat = .rgba8Unorm
            lp.depthAttachmentPixelFormat = .depth32Float
            layerPipeline = try? device.makeRenderPipelineState(descriptor: lp)
            if layerPipeline == nil {
                print("[BD-GEO] layer pipeline FAILED to build")
            }
            // `.less` + writes = the decoded fall-through. `pos.z = floor(iid/3)` makes
            // the three LAYERS of one mesh share a depth plane, so a later layer only
            // draws where an earlier one did not rasterise (equal z fails `.less`).
            let ds = MTLDepthStencilDescriptor()
            ds.depthCompareFunction = .less
            ds.isDepthWriteEnabled = true
            layerDepthState = device.makeDepthStencilState(descriptor: ds)
            if layerDepthState == nil {
                print("[BD-GEO] depth state FAILED to build — pass 1 would collapse to one layer")
            }
        }

        let smp = MTLSamplerDescriptor()
        smp.minFilter = .linear
        smp.magFilter = .linear
        smp.mipFilter = .linear
        smp.sAddressMode = .clampToEdge
        smp.tAddressMode = .clampToEdge
        sampler = device.makeSamplerState(descriptor: smp)!

        // Apple's shader fallback is a flat 0.3 gray; 1x1 texture, 4 bytes.
        let gdesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm, width: 1, height: 1, mipmapped: false)
        gdesc.usage = [.shaderRead]
        grayTexture = device.makeTexture(descriptor: gdesc)!
        let g = Float(0.3) * 255
        let gbytes: [UInt8] = [UInt8(g), UInt8(g), UInt8(g), 255]
        grayTexture.replace(region: MTLRegionMake2D(0, 0, 1, 1),
                            mipmapLevel: 0, withBytes: gbytes, bytesPerRow: 4)

        maskTexture = BackdropRenderer.makeMaskTexture(device: device)

        // Masked-blur composite pass (the live engine's topBlurMask/bottomBlurMask
        // mechanism): base blur mixed with a further-blurred copy through the mask.
        if let mfrag = library.makeFunction(name: "backdropMaskedBlurFragment") {
            let mpipe = MTLRenderPipelineDescriptor()
            mpipe.vertexFunction = vert
            mpipe.fragmentFunction = mfrag
            // Offscreen target is always rgba8Unorm, not the drawable format.
            mpipe.colorAttachments[0].pixelFormat = .rgba8Unorm
            maskedBlurPipeline = try? device.makeRenderPipelineState(descriptor: mpipe)
        }

        super.init()
    }

    /// 196x241 r8Unorm mask from Apple's `variable-blur-mask` asset.
    private static func makeMaskTexture(device: MTLDevice) -> MTLTexture? {
        let w = BackdropBlurMask.width, h = BackdropBlurMask.height
        guard let bytes = BackdropBlurMask.bytes, bytes.count == w * h else {
            print("[BD-BLUR] mask blob unusable — masked blur disabled")
            return nil
        }
        let desc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r8Unorm, width: w, height: h, mipmapped: false)
        desc.usage = [.shaderRead]
        desc.storageMode = .shared
        guard let t = device.makeTexture(descriptor: desc) else { return nil }
        bytes.withUnsafeBytes { buf in
            t.replace(region: MTLRegionMake2D(0, 0, w, h), mipmapLevel: 0,
                      withBytes: buf.baseAddress!, bytesPerRow: w)
        }
        print("[BD-BLUR] loaded variable-blur mask \(w)x\(h)")
        return t
    }

    /// True while the view (or any ancestor) is visible in a window. The popup
    /// content view is `hidden` while the bar is presented but the popup is
    /// closed, so this is false exactly when there is nothing to draw.
    @MainActor
    private static func isVisible(_ view: MTKView) -> Bool {
        guard view.window != nil, view.alpha > 0.01 else { return false }
        var node: UIView? = view
        while let current = node {
            if current.isHidden { return false }
            node = current.superview
        }
        return true
    }

    /// Pass-1 render targets + depth, sized to the drawable.
    private func ensureRenderTargets(w: Int, h: Int) {
        guard w > 0, h > 0, (w != rtW || h != rtH || rtOld == nil) else { return }
        rtW = w
        rtH = h
        rtOld = makeOffscreen([.renderTarget, .shaderRead], w: w, h: h)
        rtNew = makeOffscreen([.renderTarget, .shaderRead], w: w, h: h)
        let dd = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .depth32Float, width: w, height: h, mipmapped: false)
        dd.usage = .renderTarget
        dd.storageMode = .private
        rtDepth = device.makeTexture(descriptor: dd)
    }

    private func makeOffscreen(_ usage: MTLTextureUsage, w: Int, h: Int) -> MTLTexture? {
        let d = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: false)
        d.usage = usage
        d.storageMode = .private
        return device.makeTexture(descriptor: d)
    }

    /// Swap to `key`'s backdrop. Reuses a cached texture when possible,
    /// otherwise downsamples + blurs off-main (Apple: downsample 4x, blur
    /// pre-baked — transform-only per frame afterwards).
    func prepareArtwork(key: String, image: UIImage?) {
        print("[BD] prepareArtwork key=\(key.prefix(40)) image=\(image != nil ? "ok" : "NIL")")
        lock.withLock { _ in requestedKey = key }
        if let cached = BackdropTextures.cached(key) {
            // Restore the target for a cached artwork, or pass 2 would stay off
            // on every return to a track whose textures are still in the store.
            let restored: Bool = lock.withLock { _ in
                guard let p = paletteByKey[key], let v = verticalDeltaByKey[key],
                      let lum = luminanceByKey[key], let m = meanByKey[key] else { return false }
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
            paletteByKey[key] = pal
            verticalDeltaByKey[key] = vd
            if paletteByKey.count > 24 { paletteByKey.removeAll() }
            if verticalDeltaByKey.count > 24 { verticalDeltaByKey.removeAll() }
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

    /// HSV <-> RGB helpers, used only to grade a dominant colour into distinct
    /// palette slots when hue bucketing yields fewer than six. h/s/v are
    /// 0...1; h is a fraction of a full turn (so 0 == red).
    nonisolated static func rgbToHSV(_ c: SIMD4<Float>) -> (x: Double, y: Double, z: Double) {
        let r = Double(c.x), g = Double(c.y), b = Double(c.z)
        let mx = max(r, max(g, b)), mn = min(r, min(g, b))
        let d = mx - mn
        var h = 0.0
        if d > 1e-6 {
            if mx == r { h = ((g - b) / d).truncatingRemainder(dividingBy: 6) }
            else if mx == g { h = (b - r) / d + 2 }
            else { h = (r - g) / d + 4 }
            if h < 0 { h += 6 }
            h /= 6
        }
        return (h, mx <= 1e-6 ? 0 : d / mx, mx)
    }

    nonisolated static func hsvToRGB(h: Double, s: Double, v: Double) -> SIMD3<Float> {
        if s <= 1e-6 { return SIMD3<Float>(Float(v), Float(v), Float(v)) }
        let hp = (h - h.rounded(.toNearestOrEven)) * 6.0
        let i = Int(hp.rounded(.down))
        let f = hp - Double(i)
        let p = v * (1 - s)
        let q = v * (1 - s * f)
        let t = v * (1 - s * (1 - f))
        switch (i % 6 + 6) % 6 {
        case 0: return SIMD3<Float>(Float(v), Float(t), Float(p))
        case 1: return SIMD3<Float>(Float(q), Float(v), Float(p))
        case 2: return SIMD3<Float>(Float(p), Float(v), Float(t))
        case 3: return SIMD3<Float>(Float(p), Float(q), Float(v))
        case 4: return SIMD3<Float>(Float(t), Float(p), Float(v))
        default: return SIMD3<Float>(Float(v), Float(p), Float(q))
        }
    }

    /// Panache palette0-5: the schema feeds SIX palette colours to the blob/gradient
    /// layers (Music names: colorPalette / PaletteWash / setBackgroundConfiguration:).
    /// Extraction: k-means-ish bucket pick — dominant colours by chroma-weighted
    /// count in hue buckets, deduped. Order = descending significance. This mirrors
    /// what the palette NAMES imply (an ordered palette), exact Apple method unknown
    /// (flagged). Stage 2 uses all six; stage 1 uses 0-3 for the gradient corners.
    // ROUND 43 DECODED — Artwork Luminance Analysis (MediaCoreUI FUN_1c5adf710):
    // L = mean over 16 samples of sqrt(0.299*r^2 + 0.587*g^2 + 0.114*b^2) with
    // channels /255; driver = max(0, |L - 0.65| - 0.05) (dead band [0.6, 0.7]).
    // Sample count DECODED (16, unrolled IR); positions ASSUMED 4x4 grid at
    // (1,3,5,7)/8 fractions — sampler closure not yet decoded.
    nonisolated(unsafe) static var decodedLuma: Float = 0
    nonisolated(unsafe) static var decodedLumDriver: Float = 0

    nonisolated static func computeDecodedLuminance(pixels: [UInt8], w: Int, h: Int) {
        var sum: Double = 0
        for gy in 0..<4 {
            for gx in 0..<4 {
                let x = min(w - 1, (2 * gx + 1) * w / 8)
                let y = min(h - 1, (2 * gy + 1) * h / 8)
                let i = (y * w + x) * 4
                let r = Double(pixels[i]) / 255, g = Double(pixels[i+1]) / 255, b = Double(pixels[i+2]) / 255
                sum += (0.299 * r * r + 0.587 * g * g + 0.114 * b * b).squareRoot()
            }
        }
        let l = Float(sum / 16)
        decodedLuma = l
        decodedLumDriver = max(0, abs(l - 0.65) - 0.05)
    }

    /// ROUND 46: read back the VISIBLE backdrop pass and log the five band means.
    ///
    /// This is the measurement that actually counts. The visible backdrop is the
    /// `backdropFragment` pass with the same two pass-1 targets and the same
    /// uniform block, so this reads precisely what the phone shows — no status
    /// bar, no Now Playing UI, no video compression in the number.
    ///
    /// Band fractions MUST match `BANDS` in reverse/measure_apple_backdrop.py.
    /// They are duplicated rather than shared because that script is ground truth
    /// and must stay runnable with no app in the loop; reverse/live_probe_check.py
    /// is what asserts the two still agree.
    nonisolated static func reportLiveProbe(texture: MTLTexture, width: Int, height: Int) {
        let bands: [(Float, Float)] = [(0.06, 0.20), (0.20, 0.40), (0.46, 0.62),
                                       (0.66, 0.82), (0.86, 0.99)]
        let bpr = width * 4
        var px = [UInt8](repeating: 0, count: bpr * height)
        texture.getBytes(&px, bytesPerRow: bpr,
                         from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0)
        var out: [String] = []
        for (t0, t1) in bands {
            let y0 = max(0, min(height - 1, Int(t0 * Float(height))))
            let y1 = max(y0 + 1, min(height, Int(t1 * Float(height))))
            var rs = 0.0, gs = 0.0, bs = 0.0
            var n = 0.0
            for y in y0..<y1 {
                for x in 0..<width {
                    let o = y * bpr + x * 4
                    // .bgra8Unorm -> B, G, R, A byte order
                    bs += Double(px[o]); gs += Double(px[o + 1]); rs += Double(px[o + 2])
                    n += 1
                }
            }
            if n > 0 {
                out.append(String(format: "%.3f/%.3f/%.3f", rs / n / 255, gs / n / 255, bs / n / 255))
            }
        }
        print("[BD-LIVE-PROBE] bands=" + out.joined(separator: " "))
    }

    /// Probe readback + logging, hoisted out of the render closure (the closure
    /// body was too big for the type-checker; also keeps render path lean).
    nonisolated static func reportProbe(probe: MTLTexture, ovrSig: String, dom: SIMD4<Float>, coverSat: Float, flip: Bool) {
        var pb = [UInt8](repeating: 0, count: 64 * 64 * 4)
        probe.getBytes(&pb, bytesPerRow: 64 * 4, from: MTLRegionMake2D(0, 0, 64, 64), mipmapLevel: 0)
        var rs = 0.0, gs = 0.0, bs = 0.0, asum = 0.0
        var bandSum = [Double](repeating: 0, count: 24)
        var nonBlack = 0
        for i in 0..<(64 * 64) {
            let o = i * 4
            let b = Double(pb[o]), g = Double(pb[o + 1]), r = Double(pb[o + 2]), a = Double(pb[o + 3])
            rs += r; gs += g; bs += b; asum += a
            let band = (i / 64) / 8
            bandSum[band * 3] += r
            bandSum[band * 3 + 1] += g
            bandSum[band * 3 + 2] += b
            if r + g + b > 12 { nonBlack += 1 }
        }
        let n = Double(64 * 64)
        let bn = Double(8 * 64) * 255
        var bandMeans = [Double](repeating: 0, count: 8)
        for bi in 0..<8 {
            let sum = bandSum[bi * 3] + bandSum[bi * 3 + 1] + bandSum[bi * 3 + 2]
            bandMeans[bi] = sum / (3 * bn) * 255
        }
        let profile = bandMeans.map { String(format: "%.2f", $0) }.joined(separator: ",")
        let tR = bandSum[0] + bandSum[3] + bandSum[6] + bandSum[9]
        let tG = bandSum[1] + bandSum[4] + bandSum[7] + bandSum[10]
        let tB = bandSum[2] + bandSum[5] + bandSum[8] + bandSum[11]
        let bR = bandSum[12] + bandSum[15] + bandSum[18] + bandSum[21]
        let bG = bandSum[13] + bandSum[16] + bandSum[19] + bandSum[22]
        let bB = bandSum[14] + bandSum[17] + bandSum[20] + bandSum[23]
        let hn = Double(32 * 64) * 255
        let meanPart = String(format: "[BD-PANACHE-PROBE] 64x64 meanRGB=(%.3f,%.3f,%.3f) meanA=%.3f nonBlack=%.3f", rs / n / 255, gs / n / 255, bs / n / 255, asum / n / 255, Double(nonBlack) / n)
        let rowPart = String(format: " rowsTop=(%.3f,%.3f,%.3f) rowsBot=(%.3f,%.3f,%.3f) profile(y0..y7)=%@ ovr=%@", tR / hn, tG / hn, tB / hn, bR / hn, bG / hn, bB / hn, profile, ovrSig)
        let palPart = String(format: " pal=(%.3f,%.3f,%.3f) sat=%.2f flip=%d", dom.x, dom.y, dom.z, coverSat, flip ? 1 : 0)
        let lumPart = String(format: " lum=%.3f drv=%.3f", decodedLuma, decodedLumDriver)
        let line = meanPart + rowPart + palPart + lumPart
        print(line)
        appendProbeLine(line)
    }

    nonisolated static func extractPalette(from image: UIImage?) -> [SIMD4<Float>] {
        guard let cg = image?.cgImage else {
            return (0..<6).map { _ in SIMD4<Float>(0.30, 0.30, 0.30, 1) }
        }
        let w = 64, h = 64
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let ctx = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8,
                            bytesPerRow: w * 4, space: CGColorSpaceCreateDeviceRGB(),
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        ctx?.interpolationQuality = .medium
        ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        computeDecodedLuminance(pixels: pixels, w: w, h: h)
        // Hue buckets (12) x lightness halves; accumulate mean rgb + count + chroma.
        var rS = [Double](repeating: 0, count: 24)
        var gS = [Double](repeating: 0, count: 24)
        var bS = [Double](repeating: 0, count: 24)
        var cS = [Double](repeating: 0, count: 24)
        var nS = [Int](repeating: 0, count: 24)
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let r = Double(pixels[i]) / 255, g = Double(pixels[i+1]) / 255, b = Double(pixels[i+2]) / 255
            let mx = max(r, g, b), mn = min(r, g, b)
            let chroma = mx - mn
            let l = (mx + mn) / 2
            var hue = 0.0
            if chroma > 0.02 {
                let d = chroma
                if mx == r { hue = ((g - b) / d).truncatingRemainder(dividingBy: 6) }
                else if mx == g { hue = (b - r) / d + 2 }
                else { hue = (r - g) / d + 4 }
                if hue < 0 { hue += 6 }
            }
            let bucket = Int(hue / 0.5) * 2 + (l > 0.5 ? 1 : 0)
            rS[bucket] += r; gS[bucket] += g; bS[bucket] += b
            cS[bucket] += chroma; nS[bucket] += 1
        }
        // Score = chroma-weighted coverage; skip near-neutral buckets for colour slots.
        var scored: [(idx: Int, score: Double)] = []
        for i in 0..<24 {
            let n = Double(max(1, nS[i]))
            let coverage = n / Double(w * h)
            let chroma = cS[i] / n
            scored.append((i, coverage * (0.25 + chroma)))
        }
        scored.sort { $0.score > $1.score }
        var out: [SIMD4<Float>] = []
        for s in scored {
            let n = Double(max(1, nS[s.idx]))
            let c = SIMD4<Float>(Float(rS[s.idx] / n), Float(gS[s.idx] / n), Float(bS[s.idx] / n), 1)
            // Dedup on ABSOLUTE per-channel distance, not squared. The old test
            // was (d*d).max() < 0.16, i.e. reject within sqrt(0.16)=0.4 per
            // channel -- so loose that on low-chroma artwork nearly every hue
            // bucket looked like a duplicate, one slot survived, and the rest
            // were padded with copies of the last colour. That degenerate
            // palette (observed: palette1-5 all identical) collapses the
            // six-blob field the shader needs, which is why the backdrop could
            // not express a left-right falloff at all.
            if out.contains(where: { o in
                let d = SIMD3<Float>(c.x - o.x, c.y - o.y, c.z - o.z)
                return max(abs(d.x), abs(d.y), abs(d.z)) < 0.05 }) { continue }
            out.append(c)
            if out.count == 6 { break }
        }
        // Do NOT pad by repeating the last colour. Apple feeds six DISTINCT
        // palette slots; duplicates destroy the blob field. If bucketing found
        // fewer than six, grade the dominant colour along lightness/chroma so
        // the remaining slots are still distinct and ordered by significance.
        // This ramp is a HYPOTHESIS, not a decoded Apple behaviour -- AMR-UNIF4
        // overrides exist for testing alternatives without a rebuild.
        if !out.isEmpty {
            let dom = out[0]
            let hsv = rgbToHSV(dom)
            while out.count < 6 {
                let k = Double(out.count)
                // Geometric ramp with NO absolute floor: an absolute floor made
                // dark dominants collapse (every slot clamped to the same value,
                // reintroducing the duplicate-slot bug for dark artwork like
                // D0CTOR). v0 * 0.72^k is strictly decreasing, so slots stay
                // distinct for any starting value.
                let v = Double(hsv.z) * pow(0.72, k)
                let s = max(0.0, Double(hsv.y) * (1.0 - 0.09 * k))
                let c = hsvToRGB(h: hsv.x, s: s, v: v)
                out.append(SIMD4<Float>(c.x, c.y, c.z, 1))
            }
        } else {
            while out.count < 6 { out.append(SIMD4<Float>(0.3, 0.3, 0.3, 1)) }
        }
        print("[BD-PALETTE-PANACHE] " + out.prefix(6).map { String(format: "(%.2f,%.2f,%.2f)", $0.x, $0.y, $0.z) }.joined(separator: " "))
        return out
    }

    /// Real-track spectrum source for the decoded pulse/saturation hooks.
    func setAudioEnvelope(_ e: AudioEnvelope?) {
        lock.withLock { _ in
            envelope = e
        }
    }

    /// Playback clock sync from the coordinator (snaps on seeks/track change;
    /// per-frame advance keeps it smooth between SwiftUI updates). `time` is
    /// optional: the draw loop free-runs `playbackT` at the fixed 1/60 step,
    /// so the caller only needs to snap it on a real discontinuity (track
    /// change / seek) rather than feeding it every SwiftUI update.
    func syncPlayback(playing: Bool, time: Double? = nil) {
        lock.withLock { _ in
            if let time { playbackT = time }
            playbackActive = playing
        }
    }

    /// Decoded pinch pass driver (pinch_vertex / mask_pinch_fragment).
    /// Sets the TARGET; draw() eases pinchMix toward it (smooth engage +
    /// spring-back on release).
    func setPinchTarget(_ v: Float) {
        lock.withLock { _ in
            pinchTarget = max(0, min(1, v))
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

    /// Downsample + pre-blur once — Apple's exact pipeline: artwork rastered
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
        // Apple's "Artwork Luminance Analysis". This is NOT the linear BT.709 luma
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
        // drives the treatment hardest: pure red is 0.5468 under Apple's formula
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
        // `anchor3` above. Apple's own backdrop tracks the plain mean almost exactly:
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
                luminanceByKey[key] = lum
                meanByKey[key] = mean
            } else {
                luminanceByKey.removeValue(forKey: key)
                meanByKey.removeValue(forKey: key)
            }
            if luminanceByKey.count > 24 {
                luminanceByKey.removeAll()
                meanByKey.removeAll()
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
        // was the spring cluster and has been retracted; Apple applies a single blur at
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
            // Variable blur: Apple names a base `blurredTexture` PLUS mask-driven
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

    // MARK: MTKViewDelegate

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        if size.width > 0, size.height > 0 {
            lock.withLock { _ in
                viewAspect = Float(size.width / size.height)
                // MEASURED raster: SQUARE (whole cover — no side-crop keeps the
                // field warm like Apple's 448pt quad), /8 (~148px) + edge-clamp.
                // Decoded raster: (w+3)>>2, (h+3)>>2 — full-screen aspect at /4
                // (no square squeeze) so the blurred cover keeps its own colour
                // layout (top band stays top band) instead of being re-shaped.
                drawableW = max(48, Int((size.width + 3) / 4))
                drawableH = max(48, Int((size.height + 3) / 4))
            }
        }
    }

    private struct DrawFrame {
        let u: BackdropUniforms
        let pbuf: PanacheUniformBuffer
        let instrumenting: Bool
        let ovrSig: String
        let dom: SIMD4<Float>
        let coverSat: Float
        let new: [MTLTexture]
        let old: [MTLTexture]
    }

    private func drawLocked(in view: MTKView, visible: Bool) -> DrawFrame? {
        // Apple advances the engine clock by exactly 1/60 per frame.
        engineTime += BackdropTuning.fixedDt
        if transition < 1 {
            // DECODED rate: `mix = min(mix + 2*dt/crossfadeDuration, 1)`
            // (MusicApplication 0x8c11a8-0x8c11d8: `fadd s0,s8,s8` doubles dt before
            // the divide). Our previous ramp ran at half Apple's speed.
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
        // ---- ROUND 40: 688-byte FullSphereUniforms at Apple's REFLECTED offsets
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
        // time: raw monotonic seconds — Apple feeds a timeline-driven value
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
        // is the invisible SEED — Apple's runtime payload fills it per track.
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
        // (OURS), replacing Apple's fixed default teal family. VERIFIED LIVE
        // (ROUND 42H, GPU probe + screen): these four offsets are what colour
        // the backdrop. Feeding the artwork's dominant hue here turns the field
        // from Apple's hardcoded teal into the track's own colour — the role the
        // runtime per-track config plays. Apple's default block ships this teal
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
        //            cover, the darker Apple's wash;
        //   step 3 = convert to linear light for the shader.
        // Provenance: FITTED from measurement, not decoded — Apple's runtime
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
        // Provenance: FITTED to measurement (Apple's own runtime treatment constants are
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
        // breathing amplitude to A_b = 0.0 — Apple's field is STATIC to within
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
        // +0.5 the bottom edge has a display floor of ~(89,71,89) but Apple's strip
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
        // softness=1 + these rim params ARE Apple's field softness (blur) constants;
        // the old zeros here were the fit-era placeholders, not Apple's.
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
        // live at Apple's defaults; inert only via blendWave = 0 below.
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
        // strip floor argument still holds (Apple's bottom edge (41,31,22) is
        // unreachable with any positive highlight).
        pbuf.set(-0.333, PanacheField.bghighlight)
        // ROUND 45M: bghighlightPower is a LIVE uniform in Apple's gs4 shader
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
        // backgroundStart/End/Bottom: Apple's decoded defaults are NON-zero
        // (struct 0x240-0x26f ← pools c00/c10/c20 — the 42-era "zero" claim came
        // from the same +1-shifted tail). We keep substituting the per-track
        // palette (runtime-role substitution, OURS) — Apple's Track system fills
        // them per artwork from the payload; the defaults are its no-data seed.
        // Blend weights: background only — Apple's default block also ships all
        // blend* = 0 (decoded); the runtime per-track config raises them. Wave/
        // orb/hero params above are now DECODED, so enabling a layer is a
        // one-line blend-weight flip with real numbers behind it.
        // Hero sphere — ROUND 45 DECODED (struct 0x270-0x287 ← pools c30/c40);
        // inert at blendHero = 0 below, present for parity with Apple's defaults.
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
        // ignored — which is how a "r41" run rendered Apple's decoded teal block.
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

    func draw(in view: MTKView) {
        // The panel stays in the view hierarchy while the popup is closed (and
        // the window survives backgrounding): running the two full-screen
        // pass-1 renders for a hidden view is pure waste. The engine clocks
        // still advance (so the field phase and any in-flight artwork
        // crossfade progress exactly as they did when every frame rendered),
        // but ALL GPU work is skipped until the view is actually on screen —
        // LNPopupController unhides the content view the moment a drag/open
        // starts, so the backdrop is live for the reveal and idle the rest of
        // the time. MTKView's display link drives draw on the main run loop;
        // tell the compiler so the UIKit visibility walk is a checked access.
        let visible = MainActor.assumeIsolated { Self.isVisible(view) }
        guard let frame = lock.withLock({ _ in drawLocked(in: view, visible: visible) }) else { return }
        let u = frame.u
        let pbuf = frame.pbuf
        let instrumenting = frame.instrumenting
        let ovrSig = frame.ovrSig
        let dom = frame.dom
        let coverSat = frame.coverSat
        let new = frame.new
        let old = frame.old

        guard let commandBuffer = queue.makeCommandBuffer() else { return }
        var uniforms = u

        // ---- PANACHE DIRECT PATH (ROUND 40): Apple's own gs4 shaders, verbatim
        // metallib, 688-byte uniform block at reflected offsets. One fullscreen
        // draw straight to the drawable; no artwork texture anywhere in the path.
        if BackdropTuning.panacheEnabled, !(instrumenting && LaunchHooks.flag("AMR-nopanache")), let direct = panacheDirectPipeline {
            if let drawable = view.currentDrawable {
                let rp = MTLRenderPassDescriptor()
                rp.colorAttachments[0].texture = drawable.texture
                rp.colorAttachments[0].loadAction = .dontCare
                rp.colorAttachments[0].storeAction = .store
                rp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
                if let enc = commandBuffer.makeRenderCommandEncoder(descriptor: rp) {
                    enc.setRenderPipelineState(direct)
                    // gs4_vertex expects buffer(0) = float2[4] quad corners in
                    // CLIP SPACE (it emits position = v verbatim, uv = v*0.5+0.5
                    // with y flipped — all per the AIR). Strip winding:
                    // BL, BR, TL, TR.
                    var corners = [SIMD2<Float>(-1, -1), SIMD2<Float>(1, -1),
                                   SIMD2<Float>(-1, 1), SIMD2<Float>(1, 1)]
                    enc.setVertexBytes(&corners, length: 32, index: 0)
                    pbuf.withBlockBytes { raw in
                        if let base = raw.baseAddress {
                            // Fragment buffer(0) = the 688-byte FullSphereUniforms.
                            enc.setFragmentBytes(base, length: PanacheUniformBuffer.size, index: 0)
                        }
                    }
                    enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    if u.pinchMix > 0.001, let pinchPipeline, let art = new.first {
                        enc.setRenderPipelineState(pinchPipeline)
                        enc.setFragmentBytes(&uniforms, length: MemoryLayout<BackdropUniforms>.stride, index: 0)
                        enc.setFragmentTexture(art, index: 0)
                        enc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    }
                    enc.endEncoding()
                }
                // ---- ROUND 42F PROBE: measure this pass instead of trusting eyes.
                // Renders the SAME pipeline + SAME uniform block into a 64x64
                // offscreen target once, then reads it back on the CPU. meanRGB
                // ~0 with nonBlackFrac 0 => Apple's shader really outputs black
                // for this block (a value problem); a non-zero probe while the
                // screen looks black => the black is NOT this pass (compositing
                // / a second view), and the search moves there.
                panacheProbeFrames += 1
                // ROUND 42R: the probe no longer needs `-AMR-instrument` to run. A
                // handful of measurements per launch (every ~600 frames, capped) is
                // cheap — one 64x64 offscreen draw + readback — and it means the
                // device can be measured WITHOUT a console launch, which is what
                // previously killed the app and black-screen'd the phone. Lines go
                // to Documents/amr-probe.log and are pulled with
                // `devicectl device copy from`. Still off in release builds.
                #if DEBUG
                if panacheProbeFrames % 600 == 20, probeLinesWritten < 20 {
                    let pd = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 64, height: 64, mipmapped: false)
                    pd.usage = [.renderTarget, .shaderRead]
                    pd.storageMode = .shared
                    if let probe = device.makeTexture(descriptor: pd), let pc = queue.makeCommandBuffer() {
                        let prp = MTLRenderPassDescriptor()
                        prp.colorAttachments[0].texture = probe
                        prp.colorAttachments[0].loadAction = .clear
                        prp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
                        prp.colorAttachments[0].storeAction = .store
                        if let penc = pc.makeRenderCommandEncoder(descriptor: prp) {
                            penc.setRenderPipelineState(direct)
                            var pcorners = [SIMD2<Float>(-1, -1), SIMD2<Float>(1, -1), SIMD2<Float>(-1, 1), SIMD2<Float>(1, 1)]
                            penc.setVertexBytes(&pcorners, length: 32, index: 0)
                            pbuf.withBlockBytes { raw in
                                if let base = raw.baseAddress { penc.setFragmentBytes(base, length: PanacheUniformBuffer.size, index: 0) }
                            }
                            penc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                            penc.endEncoding()
                        }
                        pc.addCompletedHandler { _ in
                            Self.reportProbe(probe: probe, ovrSig: ovrSig, dom: dom, coverSat: coverSat, flip: false)
                        }
                        probeLinesWritten += 1
                        pc.commit()
                    }
                }
                #endif
                commandBuffer.present(drawable)
                commandBuffer.commit()
                return
            }
        }

        // ---- PASS 1: the rotation stage, as real geometry ----------------------
        // One unit quad, instanced 3x, opaque, depth ordered. Rendered TWICE: once
        // with the outgoing artwork and once with the incoming one, so the crossfade
        // is `mix(pass1(old), pass1(new), transition)` -- the decoded blended_fragment
        // shape -- instead of mixing raw artwork samples.
        let dw = max(1, Int(view.drawableSize.width))
        let dh = max(1, Int(view.drawableSize.height))
        ensureRenderTargets(w: dw, h: dh)
        guard let oldRT = rtOld, let newRT = rtNew, let depthRT = rtDepth,
              let layerPipeline else { return }

        if !Self.didLogFirstGeometryDraw {
            Self.didLogFirstGeometryDraw = true
            print("[BD-GEO] pass1 real geometry: 3 instances of ONE texture (AIR: single texture2d arg), opaque, depth \(layerDepthState == nil ? "NOT ORDERED (no depth state)" : "ordered (.less, write)") -> iid/3=0 so all share one plane, first-writer-wins \(dw)x\(dh)")
        }

        func passOne(into target: MTLTexture, textures: [MTLTexture]) {
            let rp = MTLRenderPassDescriptor()
            rp.colorAttachments[0].texture = target
            rp.colorAttachments[0].loadAction = .clear
            // Clear COLOUR is an open decode gap (see re/SHADER_DECODED.md ROUND 24);
            // black is the neutral value, and this is exactly the region that shows
            // wherever no rotated quad covers a pixel.
            rp.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
            rp.colorAttachments[0].storeAction = .store
            rp.depthAttachment.texture = depthRT
            rp.depthAttachment.loadAction = .clear
            rp.depthAttachment.clearDepth = 1.0
            rp.depthAttachment.storeAction = .dontCare
            guard let enc = commandBuffer.makeRenderCommandEncoder(descriptor: rp) else { return }
            enc.setRenderPipelineState(layerPipeline)
            enc.setDepthStencilState(layerDepthState)
            enc.setVertexBytes(&uniforms, length: MemoryLayout<BackdropUniforms>.stride, index: 0)
            enc.setFragmentBytes(&uniforms, length: MemoryLayout<BackdropUniforms>.stride, index: 0)
            // ROUND 37: ONE texture for all instances — rotation_fragment's AIR
            // declares a single texture2d; the per-instance picking (textures[iid])
            // was the chromatic-blob bug. The array carrier (3x identical) stays so
            // the cache/swap plumbing is unchanged.
            enc.setFragmentTexture(textures[0], index: 0)
            enc.setFragmentSamplerState(sampler, index: 0)
            enc.drawPrimitives(type: .triangleStrip, vertexStart: 0,
                               vertexCount: 4, instanceCount: 3)
            enc.endEncoding()
        }

        passOne(into: oldRT, textures: old)
        passOne(into: newRT, textures: new)

        // ---- LIVE-PATH PROBE ---------------------------------------------------
        // ROUND 46. The visible backdrop is THIS pass (the one below, the same
        // `backdropFragment` + the same two pass-1 targets + the same uniform
        // block). Reading it back is the only way to compare our render against
        // the three real Apple recordings numerically, because:
        //   - this Xcode's `devicectl` has no `screenshot` subcommand, and
        //   - a screenshot would drag the status bar, the red screen-recording
        //     pill and the Now Playing UI into the measurement. That is not
        //     hypothetical: an early measurement did exactly that and invented a
        //     +0.046 R-G warm cast on a provably neutral album.
        // So probe the GPU directly. Target is 64x138, the device's 1170:2532
        // aspect, so the uv-dependent axial scrim sees the same geometry the
        // screen does. Row 0 is the top, matching Metal and matching the Apple
        // measurement's band order.
        // Bands are the SAME five fractions as reverse/measure_apple_backdrop.py
        // BANDS — keep the two in step or the comparison is meaningless.
        #if DEBUG
        liveProbeFrames += 1
        if liveProbeFrames % 90 == 30, liveProbeLines < 60 {
            liveProbeLines += 1
            let pw = 64, ph = 138
            if liveProbeTex == nil {
                let d = MTLTextureDescriptor.texture2DDescriptor(
                    pixelFormat: .bgra8Unorm, width: pw, height: ph, mipmapped: false)
                d.usage = [.renderTarget, .shaderRead]
                d.storageMode = .shared
                liveProbeTex = device.makeTexture(descriptor: d)
            }
            if let pt = liveProbeTex {
                let pd = MTLRenderPassDescriptor()
                pd.colorAttachments[0].texture = pt
                pd.colorAttachments[0].loadAction = .clear
                pd.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 1)
                pd.colorAttachments[0].storeAction = .store
                if let penc = commandBuffer.makeRenderCommandEncoder(descriptor: pd) {
                    penc.setRenderPipelineState(pipeline)
                    penc.setFragmentTexture(oldRT, index: 0)
                    penc.setFragmentTexture(newRT, index: 1)
                    penc.setFragmentSamplerState(sampler, index: 0)
                    penc.setFragmentBytes(&uniforms,
                                          length: MemoryLayout<BackdropUniforms>.stride,
                                          index: 0)
                    penc.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
                    penc.endEncoding()
                }
                commandBuffer.addCompletedHandler { _ in
                    Self.reportLiveProbe(texture: pt, width: pw, height: ph)
                }
            }
        }
        #endif

        // ---- PASS 1 -> SCREEN: crossfade, treatment, scrims -------------------
        guard let pass = view.currentRenderPassDescriptor,
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass)
        else {
            commandBuffer.commit()
            return
        }
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentTexture(oldRT, index: 0)
        encoder.setFragmentTexture(newRT, index: 1)
        encoder.setFragmentSamplerState(sampler, index: 0)
        encoder.setFragmentBytes(&uniforms,
                                 length: MemoryLayout<BackdropUniforms>.stride,
                                 index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)

        // Decoded pinch pass (skipped at rest — PinchRenderer draws only while
        // pinching; the lobed mask otherwise would show at pinchMix 0).
        if u.pinchMix > 0.001, let pinchPipeline,
           let art = new.first {
            encoder.setRenderPipelineState(pinchPipeline)
            encoder.setFragmentTexture(art, index: 0)
            encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        }
        encoder.endEncoding()
        if let drawable = view.currentDrawable {
            commandBuffer.present(drawable)
        }
        commandBuffer.commit()
    }
}
