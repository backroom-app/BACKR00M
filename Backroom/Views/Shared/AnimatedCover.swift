import AVFoundation
import SwiftUI
import VideoToolbox

/// At most this many cached covers play at once (grids, rails); the rest stay
/// static. Prominent covers (album page) are exempt: there is one on screen.
@MainActor
private enum AnimatedCoverPool {
    static let cap = 4
    static var active = 0
}

extension View {
    /// Lay the catalog's animated cover over this (static) cover once it is ready.
    /// `album`/`artist` nil = no single album (playlists, mixes): no overlay.
    /// `fetch` false = only a cover already saved on disk (no network), and it
    /// counts against the player cap; true downloads it on first sight.
    /// `active` false fades the animated cover out (static shows through) and
    /// true fades it in: Now Playing passes whether it is open.
    /// `nowPlaying` marks the cover the Now Playing flight has to stay in sync with.
    func animatedCover(album: String?, artist: String?, side: CGFloat, fit: PictureFit = .alone,
                       fetch: Bool = false, active: Bool = true, paused: Bool = false,
                       nowPlaying: Bool = false, storeID: String? = nil) -> some View {
        modifier(AnimatedCoverModifier(album: album, artist: artist,
                                       side: side, fit: fit, fetch: fetch, active: active, paused: paused,
                                       nowPlaying: nowPlaying, storeID: storeID))
    }
}

private struct AnimatedCoverModifier: ViewModifier {
    let album: String?
    let artist: String?
    let side: CGFloat
    let fit: PictureFit
    let fetch: Bool
    let active: Bool
    /// Freeze on the current frame (Now Playing while it is being dragged).
    let paused: Bool
    let nowPlaying: Bool
    /// The song's iTunes store id (search plays): finds the exact album when title search can't.
    let storeID: String?
    @State private var url: URL?
    @State private var shown = false

    init(album: String?, artist: String?, side: CGFloat, fit: PictureFit, fetch: Bool, active: Bool,
         paused: Bool, nowPlaying: Bool, storeID: String?) {
        self.album = album; self.artist = artist; self.side = side; self.fit = fit
        self.fetch = fetch; self.active = active; self.paused = paused
        self.nowPlaying = nowPlaying; self.storeID = storeID
        // Prominent covers (album page, Now Playing) start WITH a saved video,
        // so the album zoom carries the motion from its first frame instead
        // of landing static and fading the video in afterwards. Grid tiles
        // keep the async path (their player count is capped).
        if fetch, active, let album, let artist, !album.isEmpty, !artist.isEmpty,
           let cached = AnimatedArtworkService.shared.cachedAlbumMotionVideo(albumTitle: album, artist: artist) {
            _url = State(initialValue: cached)
            _shown = State(initialValue: true)
        }
    }
    /// Live copy of `active`: the task closure below captures the value from when it
    /// started, which is stale by the time the video is ready.
    @State private var activeNow = false
    @State private var holdsSlot = false

    func body(content: Content) -> some View {
        content
            .overlay {
                // Low Power Mode: covers hold still (a video decoded and
                // drawn 30 times a second per cover is what made album pages
                // stutter there). Now Playing's own cover keeps its motion.
                if let url, nowPlaying || !LowPowerMode.shared.isOn {
                    // Prominent covers (album page, Now Playing) draw through SwiftUI so
                    // they scale/animate with the art they sit on; grid cells use the
                    // cheaper layer-backed player.
                    Group { if fetch { FrameVideoView(url: url, paused: paused, nowPlaying: nowPlaying) } else { LoopingVideoView(url: url) } }
                        .id(url) // fresh player per video (FrameVideoView's source is @StateObject)
                        .picture(side, fit)
                        .opacity(shown ? 1 : 0)
                        .allowsHitTesting(false)
                }
            }
            // Runs on every appear, cancelled on disappear: nothing fetches or
            // plays while off screen.
            .task(id: "\(album ?? "")|\(artist ?? "")") {
                guard let album, let artist, !album.isEmpty, !artist.isEmpty else {
                    url = nil; shown = false; return
                }
                let service = AnimatedArtworkService.shared
                // Already showing this album's saved video (seeded at init):
                // keep it — clearing it here was the static-then-fade pop.
                if let url, url == service.cachedAlbumMotionVideo(albumTitle: album, artist: artist) {
                    if fetch { shown = activeNow }
                    return
                }
                // New album: drop the previous one's video (and its pool slot: a tile
                // that changes album while on screen re-acquired without releasing,
                // and after 4 leaks no grid cover animated again, review PR #8).
                url = nil
                shown = false
                if holdsSlot { AnimatedCoverPool.active -= 1; holdsSlot = false }
                let found = fetch
                    ? await service.albumMotionVideo(albumTitle: album, artist: artist, storeID: storeID)
                    : service.cachedAlbumMotionVideo(albumTitle: album, artist: artist)
                guard !Task.isCancelled, let found else { return }
                if !fetch {
                    guard AnimatedCoverPool.active < AnimatedCoverPool.cap else { return }
                    AnimatedCoverPool.active += 1
                    holdsSlot = true
                }
                url = found
                // Insert at opacity 0, then fade the static cover out / this one in.
                await Task.yield()
                withAnimation(.easeInOut(duration: 0.45)) { shown = activeNow }
            }
            .onChange(of: active, initial: true) { _, now in
                activeNow = now
                withAnimation(.easeInOut(duration: 0.45)) { shown = now && url != nil }
            }
            .onDisappear {
                url = nil
                shown = false
                if holdsSlot { AnimatedCoverPool.active -= 1; holdsSlot = false }
            }
    }
}

/// Debug trace for the cover's lifecycle, appended to Documents/amr-tx.log next to the flight log.
func amrCoverLog(_ line: @autoclosure () -> String) {
    #if DEBUG
    guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first,
          let data = "COVER \(String(format: "%.3f", CACurrentMediaTime())) \(line())\n".data(using: .utf8) else { return }
    let path = dir.appendingPathComponent("amr-tx.log")
    if let h = try? FileHandle(forWritingTo: path) {
        h.seekToEndOfFile(); h.write(data); try? h.close()
    } else {
        try? data.write(to: path)
    }
    #endif
}

/// Muted, looping, aspect-fill video (the animated cover).
/// Where each cover video was when its player went away, so a cover that leaves the
/// screen (tab switch, back) resumes there instead of restarting (owner: like Now Playing).
@MainActor enum CoverPlayhead {
    static var times: [URL: CMTime] = [:]
    static func save(_ player: AVPlayer, for url: URL) {
        let t = player.currentTime()
        if t.isValid, t.seconds > 0 { times[url] = t }
    }
    static func restore(_ player: AVPlayer, for url: URL) {
        guard let t = times[url] else { return }
        player.seek(to: t, toleranceBefore: .zero, toleranceAfter: .zero)
    }
}

struct LoopingVideoView: UIViewRepresentable {
    let url: URL

    final class PlayerView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var looper: AVPlayerLooper?
        // iOS pauses the player in the background and never restarts it: resume on return.
        private lazy var resume = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main
        ) { [weak self] _ in (self?.layer as? AVPlayerLayer)?.player?.play() }
        func watchForeground() { _ = resume }
        deinit { NotificationCenter.default.removeObserver(resume) }
    }

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        let player = AVQueuePlayer()
        player.isMuted = true
        view.looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        let layer = view.layer as! AVPlayerLayer
        layer.player = player
        layer.videoGravity = .resizeAspectFill
        CoverPlayhead.restore(player, for: url)
        player.play()
        view.watchForeground()
        return view
    }

    func updateUIView(_ view: PlayerView, context: Context) {}

    static func dismantleUIView(_ view: PlayerView, coordinator: ()) {
        guard let player = (view.layer as? AVPlayerLayer)?.player,
              let url = (player.currentItem?.asset as? AVURLAsset)?.url else { return }
        CoverPlayhead.save(player, for: url)
    }
}

/// Looping video drawn as a SwiftUI image (AVPlayerItemVideoOutput -> CGImage on a
/// 30 fps timeline). Unlike a layer-backed player it is an ordinary SwiftUI view,
/// so scale/clip/opacity animations (Now Playing's play-zoom) apply to it exactly
/// as they do to the static cover.
final class FrameVideoSource: ObservableObject {
    /// Last decoded frame per video file, so a flight can show the cover without a player.
    @MainActor static var latestFrames: [URL: CGImage] = [:]
    /// Most recent last: the cache keeps 4 videos' frames. Dropping a frame when its
    /// player went away (review PR #8) left a rebuilt cover blank until its first
    /// decode, a one-frame blink on tap (owner); a small cap bounds memory instead.
    @MainActor private static var frameOrder: [URL] = []
    @MainActor static func storeFrame(_ frame: CGImage, for url: URL) {
        latestFrames[url] = frame
        frameOrder.removeAll { $0 == url }
        frameOrder.append(url)
        while frameOrder.count > 4 { latestFrames[frameOrder.removeFirst()] = nil }
    }
    /// Now Playing's source: the flight draws its frames from this running player.
    @MainActor static weak var nowPlaying: FrameVideoSource?
    /// Now Playing is showing a full-screen tall cover, so there is no square art to fly.
    @MainActor static var fullBleedActive = false
    let url: URL
    private let player = AVPlayer()
    private let output = AVPlayerItemVideoOutput(outputSettings: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        AVVideoColorPropertiesKey: [
            AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
            AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
            AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
        ],
    ])
    private static let displaySpace = CGColorSpace(name: CGColorSpace.sRGB)!
    private var last: CGImage?
    private var endObserver: NSObjectProtocol?
    private var lifecycleObservers: [NSObjectProtocol] = []
    /// Paused by the view (Now Playing drag), as opposed to by the app leaving the foreground.
    private var heldPaused = false

    init(url: URL) {
        self.url = url
        amrCoverLog("source init \(url.lastPathComponent)")
        let item = AVPlayerItem(url: url)
        item.add(output)
        player.isMuted = true
        player.actionAtItemEnd = .none
        player.replaceCurrentItem(with: item)
        nonisolated(unsafe) let fresh = player  // not yet shared: init runs on main
        MainActor.assumeIsolated { CoverPlayhead.restore(fresh, for: url) }
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main
        ) { [weak self] _ in
            self?.player.seek(to: .zero)
            self?.player.play()
        }
        player.play()
        // Paused while the app is away (no decoding off screen), resumed from the same frame on
        // return; iOS's own background pause never resumed, which froze the cover.
        let center = NotificationCenter.default
        lifecycleObservers = [
            center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil,
                               queue: .main) { [weak self] _ in self?.player.pause() },
            center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil,
                               queue: .main) { [weak self] _ in
                guard let self, !self.heldPaused else { return }
                self.player.play()
            },
        ]
    }

    deinit {
        let key0 = url
        amrCoverLog("source deinit \(url.lastPathComponent)")
        player.pause()
        let player = player
        Task { @MainActor in CoverPlayhead.save(player, for: key0) }
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        lifecycleObservers.forEach(NotificationCenter.default.removeObserver)
    }

    func setPaused(_ paused: Bool) {
        if paused != heldPaused { amrCoverLog("source paused=\(paused) \(url.lastPathComponent)") }
        heldPaused = paused
        if paused {
            player.pause()
            // Keep the decoder primed while paused, so resuming shows motion at once
            // instead of after a warm-up (owner: delay before the tall art resumes).
            if player.currentItem?.status == .readyToPlay { player.preroll(atRate: 1) }
        } else {
            player.playImmediately(atRate: 1)
        }
    }

    func frame() -> CGImage? {
        let time = output.itemTime(forHostTime: CACurrentMediaTime())
        if output.hasNewPixelBuffer(forItemTime: time),
           let buffer = output.copyPixelBuffer(forItemTime: time, itemTimeForDisplay: nil) {
            // Wraps the decoded frame as-is. CIContext.createCGImage rendered it on the GPU and
            // read it back to the CPU on the main thread, 30 times a second: on a full-screen
            // tall cover that starved Now Playing's open flight (owner: "horrible vs static").
            var image: CGImage?
            VTCreateCGImageFromCVPixelBuffer(buffer, options: nil, imageOut: &image)
            image = image?.copy(colorSpace: Self.displaySpace) ?? image
            last = image ?? last
            if let frame = image {
                let key = url
                Task { @MainActor in Self.storeFrame(frame, for: key) }
            }
        }
        return last
    }
}

struct FrameVideoView: View {
    @StateObject private var source: FrameVideoSource

    let paused: Bool
    let nowPlaying: Bool

    init(url: URL, paused: Bool = false, nowPlaying: Bool = false) {
        self.paused = paused
        self.nowPlaying = nowPlaying
        _source = StateObject(wrappedValue: FrameVideoSource(url: url))
    }

    var body: some View {
        // Paused with the video: a held cover shows its last frame without
        // asking for a new one 30 times a second.
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: paused)) { _ in
            // A rebuilt view shows the last frame decoded for this file until its own first frame.
            if let image = source.frame() ?? FrameVideoSource.latestFrames[source.url] {
                Image(decorative: image, scale: 1).resizable().scaledToFill()
            } else {
                Color.clear
            }
        }
        .onChange(of: paused, initial: true) { _, now in source.setPaused(now) }
        .onAppear { if nowPlaying { FrameVideoSource.nowPlaying = source } }
    }
}
