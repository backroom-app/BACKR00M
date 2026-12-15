import SwiftUI
import MetalKit
import MetalPerformanceShaders
import QuartzCore

/// Mirrors MaskedBlurParams in BackdropShaders.metal — keep in sync.
struct MaskedBlurParams {
    var invert: Float = 0
    var mixScale: Float = 1
}

// Mirrors BackdropUniforms in BackdropShaders.metal — keep in sync.
struct BackdropUniforms {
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
    let device: MTLDevice
    let queue: MTLCommandQueue
    let pipeline: MTLRenderPipelineState
    let sampler: MTLSamplerState
    /// The original shader samples 0.3 gray when no texture exists — same fallback.
    let grayTexture: MTLTexture
    /// The system's 196x241 variable-blur mask (nil if the blob is unusable).
    let maskTexture: MTLTexture?
    var maskedBlurPipeline: MTLRenderPipelineState?
    /// Pass 1 as REAL GEOMETRY: one unit quad instanced 3x, opaque, depth ordered.
    var layerPipeline: MTLRenderPipelineState?
    /// ROUND 34: this did not exist. Pass 1 attached a depth texture but bound NO depth
    /// stencil state, and Metal's default compare is `.always` — so every instance passed,
    /// every instance wrote depth, and the LAST one drawn owned every pixel it covered.
    /// The depth ordering the comments describe ("nearest instance wins, later layers fall
    /// through") had never run. `pos.z = floor(iid/3)` is decoded and only means anything
    /// with a `.less` compare, which is what this state supplies.
    var layerDepthState: MTLDepthStencilState?
    /// Offscreen pass-1 targets (old backdrop / new backdrop) and shared depth.
    var rtOld: MTLTexture?
    var rtNew: MTLTexture?
    var rtDepth: MTLTexture?
    private var rtW = 0
    private var rtH = 0

    let lock = Locked(())
    var viewAspect: Float = 0.4621  // iPhone 13 portrait default
    var drawableW: Int = 293
    var drawableH: Int = 633
    private let displayScale: Float
    var engineTime: Double = 0
    var transition: Float = 1
    var texNew: [MTLTexture] = []
    var envelope: AudioEnvelope?
    var playbackT: Double = 0
    var playbackActive = false
    var pinchMix: Float = 0
    var pinchTarget: Float = 0
    var pinchPipeline: MTLRenderPipelineState?
    /// ROUND 40: pipeline running APPLE'S OWN COMPILED Panache shaders
    /// (gs4_vertex/gs4_fragment from the verbatim metallib) — no transcribed
    /// math on this path at all.
    var panacheDirectPipeline: MTLRenderPipelineState?
    /// ROUND 42F: frames drawn before the next 64x64 GPU probe fires (repeats).
    var panacheProbeFrames = 0
    /// ROUND 46: live-path probe state. Reads back what the VISIBLE pass actually
    /// produced, so our backdrop can be compared numerically against the three
    /// real reference recordings without a screenshot in the measurement.
    var liveProbeFrames = 0
    var liveProbeLines = 0
    var liveProbeTex: MTLTexture?
    /// ROUND 42R: probe lines written this launch (the probe is always on in DEBUG,
    /// so it is capped and rate-limited rather than gated behind instrumentation).
    var probeLinesWritten = 0
    /// ROUND 42V: live override file handling (mtime-gated, must be armed by the file).
    var overrideTick = 0
    var overrideSeen = false
    var lastOverrideStamp: Date?
    /// ROUND 42F: LIVE override file in the app's Documents dir. A sweep can
    /// rewrite it (devicectl device copy to) and the running app picks the new
    /// values up on the next frame — no relaunch, so the player view the user
    /// opened by hand stays put between measurements.
    static let unifOverrideFile = FileManager.default
        .urls(for: .documentDirectory, in: .userDomainMask).first?
        .appendingPathComponent("amr-unif.txt")
    /// Artwork palette: 6 dominant colours (schema palette0-5). Slots 0-3 feed the
    /// background gradient corners; 0-5 will feed the blob layers in stage 2.
    var palette: [SIMD4<Float>] = []
    let paletteByKey = Shelf<String, [SIMD4<Float>]>("BackdropPalettes", limit: 24, eviction: .everything)
    /// ROUND 42N: bottom-half luma MINUS top-half luma of the RAW cover (display
    /// units, ~ +-1). The real backdrops follow their own cover's vertical
    /// gradient — measured on two references: the amber cover is darker toward
    /// the bottom and its backdrop falls off downward too, while the red cover is
    /// brighter downward and its backdrop rises. Our falloff used to be a
    /// constant "darken the top", which mirrors any cover that is dark at the
    /// bottom (that is exactly what the amber comparison showed).
    var artworkVerticalDelta: Float = 0
    let verticalDeltaByKey = Shelf<String, Float>("BackdropVerticalDeltas", limit: 24, eviction: .everything)
    var requestedKey = ""

    var texOld: [MTLTexture] = []
    /// Artwork average luminance ("Artwork Luminance Analysis"), 0..1.
    var artworkLuminance: Float = 0.5
    /// Pass-2 strength and the value it ramps toward (`target` in the live
    /// engine's own naming). Starts at 0 so pass 2 eases in on first artwork.
    var treatmentIntensity: Float = 0
    var treatmentTarget: Float = 0
    /// Per-artwork luminance, so a cached-texture hit can restore the pass-2
    /// target without re-analysing the image. Bounded alongside the texture
    /// store (which holds 12 keys).
    let luminanceByKey = Shelf<String, Float>("BackdropLuminances", limit: 24, eviction: .everything)
    /// Derived scrim opacities for the current artwork.
    var lighteningScrim: Float = 0
    var darkeningScrim: Float = 0
    /// Artwork mean colour ("colour palette"), used as the two ends of pass 2's
    /// gradient map so the flattening stays in the track's own hue.
    var artworkMean: SIMD4<Float> = SIMD4(0.3, 0.3, 0.3, 0)
    /// Cached per artwork key, like luminance, so a texture-store hit restores it.
    let meanByKey = Shelf<String, SIMD4<Float>>("BackdropMeans", limit: 24, eviction: .everything)

    nonisolated(unsafe) static var didLogFirstDraw = false
    nonisolated(unsafe) static var didLogFirstGeometryDraw = false
    nonisolated(unsafe) static var didLogPanacheDraw = false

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

        // ROUND 40: direct path — load the original metallib bytes and bind gs4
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

        // The original shader's fallback is a flat 0.3 gray; 1x1 texture, 4 bytes.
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

    /// 196x241 r8Unorm mask from the system's MediaCoreUI `variable-blur-mask` asset.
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
    static func isVisible(_ view: MTKView) -> Bool {
        guard view.window != nil, view.alpha > 0.01 else { return false }
        var node: UIView? = view
        while let current = node {
            if current.isHidden { return false }
            node = current.superview
        }
        return true
    }

    /// Pass-1 render targets + depth, sized to the drawable.
    func ensureRenderTargets(w: Int, h: Int) {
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

    func makeOffscreen(_ usage: MTLTextureUsage, w: Int, h: Int) -> MTLTexture? {
        let d = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: false)
        d.usage = usage
        d.storageMode = .private
        return device.makeTexture(descriptor: d)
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

    func finishCrossfade() {
        lock.withLock { _ in transition = 1 }
    }
}
