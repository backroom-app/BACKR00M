import SwiftUI
import MetalKit
import MetalPerformanceShaders

// Apple Music's animated backdrop, rebuilt from the reverse-engineered
// ShaderFallbackKit engine (see re/SHADER_DECODED.md for the decoded
// metallib + driver findings). The shader math in BackdropShaders.metal is
// Apple's verbatim; the numbers below are the constants extracted from the
// real MusicApplication.framework, with the few label ambiguities called out.
enum BackdropTuning {
    // Seconds per revolution per layer. From the static config table
    // (1.0, 152/180/288, N) — the shader needs exactly one period per layer
    // and there are exactly 3 layers. (448/464 variants = wide/compact alt.)
    nonisolated(unsafe) static var layerPeriods: [Float] = [152.75, 180.0, 288.0]  // exact immediates @0x8b0ae8/0x8b0a4c/0x8b0b84
    // Coverage zooms. Apple scales model geometry; equivalent UV zoom here.
    // >= sqrt(2) keeps the rotated sample window inside the square texture.
    // Apple's 448pt quad shows ~the whole texture (1.15x width overhang on
    // 390pt) — sampling the FULL raster is what makes the field read as one
    // solid adaptive color (rotational average of the whole artwork). The
    // sqrt(2) rule only applied to a square texture; the raster is
    // screen-aspect and clampToEdge smear is soft under heavy blur.
    nonisolated(unsafe) static var layerZooms: [Float] = [1.25, 1.35, 1.45]
    // Composite weights. Apple's inter-layer blend mode is the one decode gap;
    // front-dominant mix matches the real look, tune against the live app.
    nonisolated(unsafe) static var layerWeights: [Float] = [0.5, 0.3, 0.2]  // 0.2 literal @0xae2f4; others visual
    // Wash seeds (candidates 0.35/0.25/0.2 from the config table; final values
    // by A/B against the real app).
    // MEASURED against the real Music field (Bankroll): effective saturation
    // ~0.65 reproduces the measured R-B warmth; the decoded 0.35 constant
    // under-saturates vs the screenshot at every pipeline reading tried.
    nonisolated(unsafe) static var saturation: Float = 0.65
    // Tuple (0.35, 0.0, 0.25, 1.0) @0x8b0a9c-b0: field order to uniforms is not
    // pinned by the reader (self-copying animation fns). Two readings:
    //   B: (sat, black=0.0, white=0.25) -> no darkening, slight contrast  [default]
    //   A: (sat, white=0.0, black=0.25) -> 25% darken                     [toggle]
    // B matches the real app's luminous (not darkened) field + pinch's white use.
    nonisolated(unsafe) static var whiteScrim: Float = 0.25
    nonisolated(unsafe) static var blackScrim: Float = 0.0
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
    nonisolated(unsafe) static var layerBlurRadii: [Float] = [25, 24, 26.25]  // pt, decoded per-layer; sigma = r*scale/ds
    // Crossfade length (shader mixes linearly; duration is Swift-side).
    nonisolated(unsafe) static var crossfadeDuration: Double = 0.5
    // TexturePan drift.
    nonisolated(unsafe) static var panAmplitude: Float = 0.02
    nonisolated(unsafe) static var panPeriod: Float = 60
    // Backdrop texture resolution (square: ideal for continuous rotation).
    nonisolated(unsafe) static var textureWidth = 256

    nonisolated(unsafe) static var spectrumPower: SIMD4<Float> = .zero  // hook for a future audio tap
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

    private let lock = NSLock()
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
    private var texOld: [MTLTexture] = []

    private let textureStore = BackdropTextureStore()

    nonisolated(unsafe) private static var didLogFirstDraw = false

    init?(view: MTKView) {
        displayScale = Float(view.contentScaleFactor)
        guard let device = view.device ?? MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue(),
              let library = device.makeDefaultLibrary(),
              let vert = library.makeFunction(name: "backdropVert"),
              let frag = library.makeFunction(name: "backdropFragment")
        else { return nil }
        self.device = device
        self.queue = queue

        let pipe = MTLRenderPipelineDescriptor()
        pipe.vertexFunction = vert
        pipe.fragmentFunction = frag
        pipe.colorAttachments[0].pixelFormat = view.colorPixelFormat
        do { pipeline = try device.makeRenderPipelineState(descriptor: pipe) }
        catch { return nil }

        // Decoded pinch pass: same vertex, mask fragment, premultiplied-alpha
        // blending (out = (rgb*(1-m), 1-m) -> blend ONE, 1-srcA).
        if let pfrag = library.makeFunction(name: "backdropMaskPinchFragment") {
            let ppipe = MTLRenderPipelineDescriptor()
            ppipe.vertexFunction = vert
            ppipe.fragmentFunction = pfrag
            ppipe.colorAttachments[0].pixelFormat = view.colorPixelFormat
            ppipe.colorAttachments[0].isBlendingEnabled = true
            ppipe.colorAttachments[0].rgbBlendOperation = .add
            ppipe.colorAttachments[0].sourceRGBBlendFactor = .one
            ppipe.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            ppipe.colorAttachments[0].alphaBlendOperation = .add
            ppipe.colorAttachments[0].sourceAlphaBlendFactor = .one
            ppipe.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
            pinchPipeline = try? device.makeRenderPipelineState(descriptor: ppipe)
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

        super.init()
    }

    /// Swap to `key`'s backdrop. Reuses a cached texture when possible,
    /// otherwise downsamples + blurs off-main (Apple: downsample 4x, blur
    /// pre-baked — transform-only per frame afterwards).
    func prepareArtwork(key: String, image: UIImage?) {
        print("[BD] prepareArtwork key=\(key.prefix(40)) image=\(image != nil ? "ok" : "NIL")")
        if let cached = textureStore.texture(for: key) {
            swapTextures(new: cached)
            return
        }
        DispatchQueue.global(qos: .userInteractive).async { [weak self] in
            guard let self else { return }
            let texs = self.buildBlurredTextures(image: image)
            print("[BD] blurredTextures result=\(texs != nil ? "ok(3)" : "NIL")")
            if let texs { self.textureStore.store(texs, for: key) }
            self.swapTextures(new: texs ?? [self.grayTexture, self.grayTexture, self.grayTexture])
        }
    }

    /// Real-track spectrum source for the decoded pulse/saturation hooks.
    func setAudioEnvelope(_ e: AudioEnvelope?) {
        lock.lock()
        envelope = e
        lock.unlock()
    }

    /// Playback clock sync from the coordinator (snaps on seeks/track change;
    /// per-frame advance keeps it smooth between SwiftUI updates).
    func syncPlayback(playing: Bool, time: Double) {
        lock.lock()
        playbackT = time
        playbackActive = playing
        lock.unlock()
    }

    /// Decoded pinch pass driver (pinch_vertex / mask_pinch_fragment).
    /// Sets the TARGET; draw() eases pinchMix toward it (smooth engage +
    /// spring-back on release).
    func setPinchTarget(_ v: Float) {
        lock.lock()
        pinchTarget = max(0, min(1, v))
        lock.unlock()
    }

    private func swapTextures(new: [MTLTexture]) {
        lock.lock()
        if texNew.first !== new.first {
            texOld = texNew.isEmpty ? [grayTexture, grayTexture, grayTexture] : texNew
            texNew = new
            transition = 0  // blended_fragment fades old -> new
        }
        lock.unlock()
    }

    /// Downsample + pre-blur once — Apple's exact pipeline: artwork rastered
    /// at drawable/4 (Uniforms.downsample == 4.0, decoded), then a REAL
    /// Gaussian per layer via MPSImageGaussianBlur (decoded class) with the
    /// decoded per-layer radii 25/24/26.25pt: sigma = radius*scale/downsample.
    private func buildBlurredTextures(image: UIImage?) -> [MTLTexture]? {
        let w = drawableW, h = drawableH
        guard let image, let cg = image.cgImage else { return nil }
        let bytesPerRow = w * 4
        var pixels = [UInt8](repeating: 0, count: h * bytesPerRow)
        let iw = CGFloat(cg.width), ih = CGFloat(cg.height)
        guard iw > 0, ih > 0 else { return nil }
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
        guard let cmd = queue.makeCommandBuffer() else { return nil }
        var outs: [MTLTexture] = []
        for (idx, radius) in BackdropTuning.layerBlurRadii.enumerated() {
            let ddesc = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .rgba8Unorm, width: w, height: h, mipmapped: false)
            ddesc.usage = [.shaderRead, .shaderWrite]
            ddesc.storageMode = .private
            guard let dst = device.makeTexture(descriptor: ddesc) else { return nil }
            // USER-CALIBRATED: the decoded radius/unit is the one label the
            // metallib cannot pin (raster size unknown). Empirically the field
            // must read as ONE solid adaptive color -> sigma = radius pt at
            // FULL raster scale (4x the /downsample reading).
            let sigma = Float(radius) * displayScale
            let mps = MPSImageGaussianBlur(device: device, sigma: sigma)
            mps.edgeMode = .clamp   // zero-pad outside edges darkened the field
            mps.encode(commandBuffer: cmd, sourceTexture: src, destinationTexture: dst)
            outs.append(dst)
        }
        cmd.commit()
        cmd.waitUntilCompleted()
        return outs
    }

    // MARK: MTKViewDelegate

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        if size.width > 0, size.height > 0 {
            lock.lock()
            viewAspect = Float(size.width / size.height)
            // USER-CALIBRATED raster: Apple's "more solid" field requires the
            // blur to integrate the WHOLE artwork. /8 (~148x319) + edge-clamp:
            // strongly homogenized mean color without MPS zero-pad black.
            drawableW = max(48, Int(size.width) / 8)
            drawableH = max(48, Int(size.height) / 8)
            lock.unlock()
        }
    }

    func draw(in view: MTKView) {
        if !Self.didLogFirstDraw {
            Self.didLogFirstDraw = true
            print("[BD] first draw frame")
        }
        lock.lock()
        // Apple advances the engine clock by exactly 1/60 per frame.
        engineTime += BackdropTuning.fixedDt
        if transition < 1 {
            transition = min(1, transition +
                Float(BackdropTuning.fixedDt / BackdropTuning.crossfadeDuration))
        }
        var u = BackdropUniforms()
        u.time = Float(engineTime)
        u.pan = SIMD2(0, BackdropTuning.panAmplitude *
            sin(Float(engineTime) * 2 * .pi / BackdropTuning.panPeriod))
        u.transition = transition
        u.saturation = BackdropTuning.saturation
        if BackdropTuning.useSwappedWashReading {
            u.whiteScrim = 0.0
            u.blackScrim = 0.25
        } else {
            u.whiteScrim = BackdropTuning.whiteScrim
            u.blackScrim = BackdropTuning.blackScrim
        }
        if playbackActive { playbackT += BackdropTuning.fixedDt }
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
        let w = BackdropTuning.additiveComposite
            ? BackdropTuning.additiveWeights : weights
        u.layerWeight = SIMD4(w.count > 0 ? w[0] : 0.5,
                              w.count > 1 ? w[1] : 0.3,
                              w.count > 2 ? w[2] : 0.2, 0)
        u.addMode = BackdropTuning.additiveComposite ? 1 : 0
        pinchMix += (pinchTarget - pinchMix) * 0.25
        u.pinchMix = pinchMix
        u.aspect = viewAspect
        let new = texNew.isEmpty ? [grayTexture, grayTexture, grayTexture] : texNew
        let old = texOld.isEmpty ? [grayTexture, grayTexture, grayTexture] : texOld
        lock.unlock()

        guard let commandBuffer = queue.makeCommandBuffer(),
              let pass = view.currentRenderPassDescriptor,
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass)
        else { return }
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentTexture(new[0], index: 0)
        encoder.setFragmentTexture(new[1], index: 1)
        encoder.setFragmentTexture(new[2], index: 2)
        encoder.setFragmentTexture(old[0], index: 3)
        encoder.setFragmentTexture(old[1], index: 4)
        encoder.setFragmentTexture(old[2], index: 5)
        encoder.setFragmentSamplerState(sampler, index: 0)
        var uniforms = u
        encoder.setFragmentBytes(&uniforms,
                                 length: MemoryLayout<BackdropUniforms>.stride,
                                 index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)

        // Decoded pinch pass (skipped at rest — PinchRenderer draws only while
        // pinching; the lobed mask otherwise would show at pinchMix 0).
        if u.pinchMix > 0.001, let pinchPipeline,
           let art = texNew.first ?? texOld.first {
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

/// Small LRU-ish cache of pre-blurred backdrop textures (bounded: a 256x256
/// rgba texture is 256KB, so even 12 entries are trivial).
final class BackdropTextureStore: @unchecked Sendable {
    private let lock = NSLock()
    private var order: [String] = []
    private var cache: [String: [MTLTexture]] = [:]
    private let capacity = 12

    func texture(for key: String) -> [MTLTexture]? {
        lock.lock(); defer { lock.unlock() }
        return cache[key]
    }

    func store(_ tex: [MTLTexture], for key: String) {
        lock.lock(); defer { lock.unlock() }
        if cache[key] == nil {
            order.append(key)
            while order.count > capacity {
                cache.removeValue(forKey: order.removeFirst())
            }
        }
        cache[key] = tex
    }
}

/// SwiftUI bridge. Replaces the old MeshGradient backdrop at the same call
/// site (NowPlayingView), keeping the AnimatedArtworkBackground API.
struct AppleBackdropView: UIViewRepresentable {
    let artworkURL: URL?
    var fallbackName: String = ""
    var audioFileURL: URL? = nil
    var isPlaying: Bool = true
    var playbackTime: Double = 0

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        view.preferredFramesPerSecond = 60
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        view.isOpaque = true
        view.backgroundColor = .black
        print("[BD] makeUIView device=\(view.device != nil ? "ok" : "NIL")")
        if let renderer = BackdropRenderer(view: view) {
            print("[BD] renderer init OK")
            context.coordinator.renderer = renderer
            view.delegate = renderer
            context.coordinator.artworkChanged(url: artworkURL, fallback: fallbackName)
            context.coordinator.playbackChanged(fileURL: audioFileURL,
                                                isPlaying: isPlaying, time: playbackTime)
            context.coordinator.installPinchGesture(on: view)
        } else {
            print("[BD] renderer init FAILED")
            // DIAGNOSTIC: red view = renderer init failed (Metal library/pipeline).
            view.isPaused = true
            view.backgroundColor = .systemRed
        }
        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {
        guard context.coordinator.renderer != nil else { return }
        context.coordinator.artworkChanged(url: artworkURL, fallback: fallbackName)
        context.coordinator.playbackChanged(fileURL: audioFileURL,
                                            isPlaying: isPlaying, time: playbackTime)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    @MainActor
    final class Coordinator {
        var renderer: BackdropRenderer?
        private var currentKey = ""
        private var currentAudioURL: URL? = nil

        func artworkChanged(url: URL?, fallback: String) {
            let key = url?.absoluteString ?? fallback
            guard key != currentKey else { return }
            let oldKey = currentKey
            currentKey = key
            Task {
                // Per-song artwork stores the same cover as separate files —
                // compare bytes so identical covers never trigger a crossfade.
                // Off-main: whole-file byte compares hitch the UI otherwise.
                if oldKey != "", !key.hasPrefix(oldKey), await Self.sameCoverContent(oldKey, key) {
                    return
                }
                let image = await Self.loadImage(url: url, fallback: fallback, key: key)
                // Out-of-order guard: a faster decode for a NEWER track may
                // already have swapped — never overwrite it with this older
                // result (the "background doesn't update on skip" race).
                guard key == currentKey else { return }
                renderer?.prepareArtwork(key: key, image: image)
            }
        }

        /// Local files load synchronously-fast; remote catalog art goes
        /// through ArtworkLoader like the old backdrop did.
        private static func loadImage(url: URL?, fallback: String,
                                      key: String) async -> UIImage? {
            if let url, url.isFileURL {
                return UIImage(contentsOfFile: url.path)
            }
            if key == fallback, !fallback.isEmpty, let asset = UIImage(named: fallback) {
                return asset
            }
            if let url {
                return await ArtworkLoader.uiImage(from: url)
            }
            return nil
        }

        func playbackChanged(fileURL: URL?, isPlaying: Bool, time: Double) {
            guard let renderer else { return }
            renderer.syncPlayback(playing: isPlaying, time: time)
            if fileURL != currentAudioURL {
                currentAudioURL = fileURL
                // Drop the old track's envelope immediately — never pulse to
                // the wrong track during the async decode.
                renderer.setAudioEnvelope(nil)
                guard let fileURL else { return }
                Task {
                    let env = await AudioEnvelope.load(url: fileURL)
                    renderer.setAudioEnvelope(env)
                }
            }
        }

        /// Pinch on the backdrop area drives the decoded pinch pass. (Apple's
        /// gesture lives app-side on the artwork; ours starts on the backdrop
        /// view itself — documented deviation, visual is verbatim.)
        func installPinchGesture(on view: MTKView) {
            guard pinchGestureInstalled == false else { return }
            pinchGestureInstalled = true
            let rec = UIPinchGestureRecognizer(target: self, action: #selector(onPinch(_:)))
            view.addGestureRecognizer(rec)
        }
        @objc func onPinch(_ g: UIPinchGestureRecognizer) {
            switch g.state {
            case .began, .changed:
                renderer?.setPinchTarget(Float(max(0, (g.scale - 1) * 0.8)))
            case .ended, .cancelled:
                renderer?.setPinchTarget(0)
            default: break
            }
        }
        private var pinchGestureInstalled = false

        private static func sameCoverContent(_ a: String, _ b: String) async -> Bool {
            guard a.hasPrefix("file://"), b.hasPrefix("file://"),
                  let urlA = URL(string: a), let urlB = URL(string: b) else {
                return false
            }
            return await Task.detached(priority: .utility) { () -> Bool in
                guard let dataA = try? Data(contentsOf: urlA),
                      let dataB = try? Data(contentsOf: urlB) else {
                    return false
                }
                return dataA == dataB
            }.value
        }
    }
}
