import AVFoundation
import UIKit

/// A ready-to-play player for the current track's animated cover. Starting a
/// player at the tap takes ~0.3s to produce a first frame, which is most of the
/// 0.5s flight, so the player is built and prerolled ahead of time.
@MainActor
final class FlightVideoPrewarm {
    static let shared = FlightVideoPrewarm()
    private var url: URL?
    private var player: AVPlayer?
    private var readyWatch: NSKeyValueObservation?

    /// Build (or keep) the player for `url`; nil clears it.
    func prepare(_ url: URL?) {
        guard let url else { self.url = nil; player = nil; readyWatch = nil; return }
        if url == self.url, player != nil { return }
        let item = AVPlayerItem(url: url)
        let p = AVPlayer(playerItem: item)
        p.isMuted = true
        p.automaticallyWaitsToMinimizeStalling = false
        self.url = url
        player = p
        let watched = ObjectIdentifier(item)
        readyWatch = item.observe(\.status, options: [.initial, .new]) { item, _ in
            guard item.status == .readyToPlay else { return }
            Work.onMain { FlightVideoPrewarm.shared.ready(watched) }
        }
    }

    private func ready(_ watched: ObjectIdentifier) {
        guard let p = player, let item = p.currentItem, ObjectIdentifier(item) == watched else { return }
        readyWatch = nil
        Task { @MainActor in _ = await p.preroll(atRate: 1.0) }
    }

    func player(for url: URL) -> AVPlayer {
        prepare(url)
        return player!
    }
}

/// Muted video drawn by a plain player layer, parented to the flying art overlay.
final class FlightVideoView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    private let player: AVPlayer

    @MainActor
    init(url: URL, startAt: CMTime? = nil) {
        player = FlightVideoPrewarm.shared.player(for: url)
        super.init(frame: .zero)
        (layer as! AVPlayerLayer).player = player
        (layer as! AVPlayerLayer).videoGravity = .resizeAspectFill
        isUserInteractionEnabled = false
        player.seek(to: startAt ?? .zero, toleranceBefore: .zero, toleranceAfter: .zero)
        player.play()
    }

    required init?(coder: NSCoder) { fatalError() }
    deinit { player.pause() }
}

/// Looked up by name from the LNPopup package (`_AMRFlightCoverHook.h`).
@objc(AMRFlightCover)
final class AMRFlightCover: NSObject {
    // Explicit name: Swift would export `startFramePumpOn:`, which the package's hook never finds.
    @objc(startFramePumpOnLayer:) static func startFramePump(on layer: CALayer) -> FlightFramePump? {
        nonisolated(unsafe) let target = layer
        return MainActor.assumeIsolated { () -> FlightFramePump? in
            guard let url = flightVideoURL(),
                  let source = FrameVideoSource.nowPlaying, source.url == url else { return nil }
            return FlightFramePump(layer: target, source: source)
        }
    }

    @objc static func stopFramePump(_ pump: FlightFramePump?) {
        MainActor.assumeIsolated { pump?.stop() }
    }

    @objc static func coverFrameImage() -> UIImage? {
        MainActor.assumeIsolated {
            guard let url = flightVideoURL(),
                  let frame = FrameVideoSource.latestFrames[url] else { return nil }
            return UIImage(cgImage: frame)
        }
    }

    /// The cover video Now Playing is showing: the tall one in full-bleed,
    /// else the square one. The flight draws its frames.
    @MainActor private static func flightVideoURL() -> URL? {
        guard let track = MusicBackend.shared.player.currentTrack, let album = track.albumTitle else { return nil }
        return Covers.albumMotionNow(
            albumTitle: album, artist: track.coverArtist,
            type: FrameVideoSource.fullBleedActive ? "tall" : "square")
    }

    @objc static func isFullBleedNow() -> Bool {
        MainActor.assumeIsolated { FrameVideoSource.fullBleedActive }
    }

    /// The current cover frame's average colour, darkened: what the reference app's tall-cover open shows
    /// beside the narrow art (its blurred backdrop), where ours showed the box's black.
    @objc static func flightBoxColor() -> UIColor? {
        MainActor.assumeIsolated {
            guard let url = flightVideoURL(), let frame = FrameVideoSource.latestFrames[url] else { return nil }
            var px = [UInt8](repeating: 0, count: 4)
            guard let ctx = CGContext(data: &px, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            ctx.interpolationQuality = .medium
            ctx.draw(frame, in: CGRect(x: 0, y: 0, width: 1, height: 1))
            let dim: CGFloat = 0.35   // eyeballed against the reference app's Pink Tape open, frames 88-95
            return UIColor(red: CGFloat(px[0]) / 255 * dim, green: CGFloat(px[1]) / 255 * dim,
                           blue: CGFloat(px[2]) / 255 * dim, alpha: 1)
        }
    }

    @objc static func isPlayingNow() -> Bool {
        MainActor.assumeIsolated { MusicBackend.shared.player.isPlaying }
    }

    @objc static func playZoom() -> CGFloat {
        MainActor.assumeIsolated {
            // Portrait only; nil side = queue mode (small header art, no zoom).
            guard UIScreen.main.bounds.height > UIScreen.main.bounds.width,
                  PopupTransitionProgress.shared.npArtSide != nil,
                  MusicBackend.shared.player.isPlaying else { return 1 }
            return 342.0 / 249.33
        }
    }
}

/// Draws Now Playing's live animated cover into a layer's contents, one frame per display tick.
/// It reads the player that is already running, so there is no seek to wait for (a second player
/// sat frozen for the open flight) and the frame on the flight is the frame in the view it lands on.
/// Swapping contents a frame late is invisible; the layer's size is animated by the framework, and
/// its contents are scaled by the render server, so it cannot snap at the end of a flight.
@MainActor
final class FlightFramePump: NSObject {
    private var link: CADisplayLink?
    private weak var layer: CALayer?
    private let source: FrameVideoSource

    init(layer: CALayer, source: FrameVideoSource) {
        self.layer = layer
        self.source = source
        super.init()
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func tick() {
        guard let layer else { stop(); return }
        guard let frame = source.frame() else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer.contents = frame
        CATransaction.commit()
    }

    func stop() {
        link?.invalidate()
        link = nil
    }
}
