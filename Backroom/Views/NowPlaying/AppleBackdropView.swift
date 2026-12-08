import SwiftUI
import MetalKit

enum BackdropTextures {
    private final class Box {
        let textures: [MTLTexture]
        init(_ textures: [MTLTexture]) { self.textures = textures }
    }

    private static func key(_ name: String) -> ImageKey {
        ImageKey(source: .id(name), pixels: 0, variant: .backdropTextures)
    }

    static func cached(_ name: String) -> [MTLTexture]? {
        (ImageStore.shared.cached(key(name))?.object as? Box)?.textures
    }

    static func put(_ textures: [MTLTexture], for name: String) {
        let cost = textures.reduce(0) { $0 + $1.allocatedSize }
        ImageStore.shared.put(ImagePayload(object: Box(textures), cost: cost), for: key(name))
    }
}

/// SwiftUI bridge. Replaces the old MeshGradient backdrop at the same call
/// site (NowPlayingView), keeping the AnimatedArtworkBackground API.
struct AppleBackdropView: UIViewRepresentable {
    let artworkURL: URL?
    var fallbackName: String = ""
    var audioFileURL: URL? = nil
    var isPlaying: Bool = true
    /// False while Now Playing is closed. This view lives INSIDE the popup
    /// content, which is mounted from launch whether or not the popup is open,
    /// so building the Metal renderer eagerly spent seconds of shader
    /// compilation and LUT work before the owner could even scroll the Library
    /// (measured build 42: a 4.9s main stall, `[BD] renderer init OK` only at
    /// 20.2s). Nothing is drawn while closed anyway — the backdrop fades in
    /// from the halfway point of the open — so the build now waits for
    /// `isActive`.
    var isActive: Bool = true
    var isShown: Bool = true

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        view.enableSetNeedsDisplay = false
        // Start paused: the renderer is built on a background queue below and
        // unpauses the view when it's ready, so nothing draws half-built.
        view.isPaused = true
        view.preferredFramesPerSecond = 60
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        view.isOpaque = true
        view.backgroundColor = .black
        print("[BD] makeUIView device=\(view.device != nil ? "ok" : "NIL")")
        // ROUND 45U bleed reference capture: no renderer, no field, flat black.
        // enableSetNeedsDisplay + isPaused makes MTKView clear the drawable to
        // `clearColor` exactly once, so the drawable is deterministic rather
        // than whatever the last frame left behind.
        if BackdropTuning.bleedReferenceFill {
            view.enableSetNeedsDisplay = true
            view.isPaused = true
            view.setNeedsDisplay()
            view.backgroundColor = .black
            print("[BD-BLEEDREF] ON — backdrop DISABLED, flat black field. The artwork bleed underlay is now measurable in isolation.")
            return view
        }
        // Build the pipeline/library off the main thread. Creating the five
        // render pipeline states (MTLCompiler), loading the 100 KB Panache
        // metallib, and inflating the LUT used to run synchronously on the
        // main actor the moment the popup bar was presented — a visible hitch
        // right before the popup could open. Snapshot the view's Metal
        // properties on main and hand the work to a background task.
        let coordinator = context.coordinator
        coordinator.view = view
        coordinator.shown = isShown
        // Record the desired artwork/playback NOW (before the renderer exists);
        // the build completion applies whatever is current when it lands, so a
        // track change during the build can't leave stale art on screen.
        coordinator.artworkChanged(url: artworkURL, fallback: fallbackName)
        coordinator.playbackChanged(fileURL: audioFileURL, isPlaying: isPlaying)
        // Deferred: no renderer while the popup is closed (see `isActive`).
        // A closed popup draws nothing, so skipping the build costs no frame.
        if isActive {
            coordinator.buildRenderer(pixelFormat: view.colorPixelFormat,
                                      displayScale: Float(view.contentScaleFactor))
        }
        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {
        // Always record the desired state; the coordinator applies it when the
        // renderer is ready (see `attach`).
        context.coordinator.artworkChanged(url: artworkURL, fallback: fallbackName)
        context.coordinator.playbackChanged(fileURL: audioFileURL, isPlaying: isPlaying)
        // The popup is opening: build now, once (`buildRenderer` is idempotent
        // and never touches the main thread beyond wiring the finished one up).
        if isActive, context.coordinator.renderer == nil {
            context.coordinator.buildRenderer(pixelFormat: view.colorPixelFormat,
                                              displayScale: Float(view.contentScaleFactor))
        }
        context.coordinator.shown = isShown
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    /// Sendable snapshot of the MTKView's Metal properties, so the renderer
    /// build can happen off the main actor without touching UIKit.
    private struct BackdropBuildInput: @unchecked Sendable {
        let device: MTLDevice?
        let pixelFormat: MTLPixelFormat
        let displayScale: Float
    }

    @MainActor
    final class Coordinator {
        var renderer: BackdropRenderer?
        weak var view: MTKView?
        private var currentKey = ""
        private var currentAudioURL: URL? = nil
        /// Latest requested state, applied once the (background-built) renderer
        /// exists. `makeUIView`/`updateUIView` record it; `attach` replays it.
        private var desiredArtworkURL: URL?
        private var desiredFallback = ""
        private var desiredAudioURL: URL?
        private var desiredPlaying = false
        var shown = true {
            didSet {
                guard shown != oldValue, let renderer else { return }
                if shown { renderer.finishCrossfade() }
                view?.isPaused = !shown
            }
        }

        /// True once the Metal build has been kicked off (it is started
        /// lazily, the first time the popup opens, so a launch never pays for
        /// it).
        private var buildStarted = false

        /// Start the (background) renderer build. Safe to call repeatedly:
        /// only the first call does anything.
        func buildRenderer(pixelFormat: MTLPixelFormat, displayScale: Float) {
            guard !buildStarted, let view, let device = view.device else { return }
            buildStarted = true
            let build = BackdropBuildInput(device: device,
                                           pixelFormat: pixelFormat,
                                           displayScale: displayScale)
            Work.later(.userInitiated) {
                let renderer = build.device.flatMap {
                    BackdropRenderer(device: $0, pixelFormat: build.pixelFormat,
                                     displayScale: build.displayScale)
                }
                await MainActor.run {
                    guard let renderer, let view = self.view else {
                        print("[BD] renderer init FAILED")
                        self.view?.isPaused = true
                        return
                    }
                    print("[BD] renderer init OK")
                    view.delegate = renderer
                    self.attach(renderer: renderer)
                    self.installPinchGesture(on: view)
                    view.isPaused = !self.shown
                }
            }
        }

        /// Install the finished renderer and apply whatever artwork/playback
        /// state was requested while it was still building.
        func attach(renderer: BackdropRenderer) {
            self.renderer = renderer
            applyArtwork(url: desiredArtworkURL, fallback: desiredFallback)
            applyPlayback(fileURL: desiredAudioURL, isPlaying: desiredPlaying)
        }

        func artworkChanged(url: URL?, fallback: String) {
            desiredArtworkURL = url
            desiredFallback = fallback
            applyArtwork(url: url, fallback: fallback)
        }

        private func applyArtwork(url: URL?, fallback: String) {
            guard renderer != nil else { return }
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
        static func loadImage(url: URL?, fallback: String,
                                      key: String) async -> UIImage? {
            // A restored session keeps the cover path from a previous install's data
            // container; rebase it onto the live Artwork folder (else: gray default).
            if let url = ArtworkStore.rebasedArtworkURL(url), url.isFileURL {
                return await ArtworkLoader.uiImage(from: url)
            }
            if key == fallback, !fallback.isEmpty, let asset = UIImage(named: fallback) {
                return asset
            }
            if let url {
                return await ArtworkLoader.uiImage(from: url)
            }
            return nil
        }

        func playbackChanged(fileURL: URL?, isPlaying: Bool) {
            desiredAudioURL = fileURL
            desiredPlaying = isPlaying
            applyPlayback(fileURL: fileURL, isPlaying: isPlaying)
        }

        private func applyPlayback(fileURL: URL?, isPlaying: Bool) {
            guard let renderer else { return }
            renderer.syncPlayback(playing: isPlaying)
            if fileURL != currentAudioURL {
                currentAudioURL = fileURL
                // Drop the old track's envelope immediately — never pulse to
                // the wrong track during the async decode.
                renderer.setAudioEnvelope(nil)
                guard let fileURL else { return }
                Task {
                    let env = await AudioEnvelope.load(url: fileURL)
                    guard fileURL == self.currentAudioURL else { return }
                    renderer.setAudioEnvelope(env)
                }
            }
        }

        /// Pinch on the backdrop area drives the decoded pinch pass. (The reference app's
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
            return await Work.background(.utility) { () -> Bool in
                guard let dataA = try? Data(contentsOf: urlA),
                      let dataB = try? Data(contentsOf: urlB) else {
                    return false
                }
                return dataA == dataB
            }
        }
    }
}
