import UIKit
import QuartzCore

// MARK: - DEBUG real-frame capture (-AMR-capture)

/// DEBUG-HARNESS (temporary): records what actually renders during a flight,
/// instead of what the driver intends. Two independent pixel paths per frame —
/// the render-server snapshot (`UIScreen.snapshotView`) and the model-tree draw
/// (`drawHierarchy`, what the toolbar rig used) — so a single run shows which
/// one reflects presentation-layer state. Plus a geometry line per tick for
/// every layer the transition moves (strip, bar, art overlay, glass mask).
///
/// Inert unless `-AMR-capture` is passed. Entire block removed at sign-off.
@MainActor
final class TransitionFrameCapture {
    static let shared = TransitionFrameCapture()
    var enabled = false

    private var active = false
    private var flight = 0
    private var frame = 0
    private var t0: CFTimeInterval = 0
    private var lines: [String] = []
    private var flightDir: URL?
    private let root: URL
    private let io = Work.Lane("amr.capture")

    private init() {
        root = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("amr-frames")
    }

    var isRunning: Bool { active }

    /// Monotonic id of the current/last flight, for finish-generation
    /// guards.
    var flightNumber: Int { flight }

    /// Flush + stop, but only if flight `f` is still the latest and no
    /// transition is running (a re-grab keeps recording; a new flight
    /// flushes separately via begin).
    func finishIfSettled(_ f: Int) {
        guard active, f == flight else { return }
        guard !PopupTransitionProgress.shared.transitioning else { return }
        flush()
        active = false
    }

    private var treePending = false

    /// One-shot per-flight hierarchy dump (view order is the one thing the
    /// geometry log cannot show).
    func noteTree(_ build: () -> String) {
        guard active, treePending else { return }
        treePending = false
        lines.append("TREE " + build())
    }

    func begin(direction opening: Bool) {
        // Dismiss flights self-record (no launch args needed): the active
        // width/bottom-overshoot investigation needs real dismiss frames.
        // Opens still require -AMR-capture. Entire block removed at sign-off.
        guard enabled || !opening else { return }
        flush()
        flight += 1
        frame = 0
        t0 = CACurrentMediaTime()
        active = true
        treePending = true
        let d = root.appendingPathComponent(String(format: "f%02d-%@", flight, opening ? "open" : "dismiss"))
        try? FileManager.default.removeItem(at: d)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        flightDir = d
        lines = []
        if PopupTransitionProgress.shared.debugLogging {
            PopupTransitionProgress.flog("CAPTURE begin f\(flight) \(opening ? "open" : "dismiss")")
        }
    }

    func noteBail(_ reason: String) {
        guard active else { return }
        let ms = (CACurrentMediaTime() - t0) * 1000
        let t = PopupTransitionProgress.shared
        lines.append(String(format: "t=%.1f BAIL %@ cvWeak=%@ cvLive=%@ cvSuper=%@ cvWin=%@",
                            ms, reason,
                            String(describing: t.contentView != nil),
                            String(describing: t.liveContentView != nil),
                            String(describing: t.liveContentView?.superview != nil),
                            String(describing: t.liveContentView?.window != nil)))
        if ms > 5000 { flush(); active = false }
    }

    func note(p: CGFloat, stripMinY: CGFloat, bar: CGRect?, art: CGRect?, glass: CGRect?, npArt: CGRect, barAlpha: CGFloat?) {
        guard active else { return }
        let ms = (CACurrentMediaTime() - t0) * 1000
        frame += 1
        let t = PopupTransitionProgress.shared
        // Liveness of the strip: which ref is alive, is it still in a
        // superview/window. This is what decides whether the tick keeps
        // running to the END of a dismissal (owner: "music bar completely
        // missing" / "no bar content at 1/4" / "no glass behind the blur").
        let cvWeak = t.contentView != nil
        let cvLive = t.liveContentView != nil
        let cvSuper = t.liveContentView?.superview != nil
        let cvWin = t.liveContentView?.window != nil
        lines.append(String(format: "t=%.1f p=%.3f playing=%@ artInFlight=%@ trans=%@ dismissing=%@ stripMinY=%.1f bar=%@ barAlpha=%@ art=%@ glass=%@ glassActive=%@ glassFail=%@ npArt=%@ cvWeak=%@ cvLive=%@ cvSuper=%@ cvWin=%@",
                            ms, p,
                            String(describing: MusicBackend.shared.player.isPlaying),
                            String(describing: t.artInFlight), String(describing: t.transitioning),
                            String(describing: t.isDismissing), stripMinY,
                            Self.s(bar), barAlpha.map { String(format: "%.2f", $0) } ?? "-", Self.s(art), Self.s(glass),
                            String(describing: SharedGlassController.shared.isActive),
                            SharedGlassController.shared.lastBeginFailure ?? "-",
                            Self.s(npArt),
                            String(describing: cvWeak), String(describing: cvLive),
                            String(describing: cvSuper), String(describing: cvWin)))

        // Geometry line only. The PNG draw used to run HERE, on the main
        // thread inside the display-link tick — rendering the whole window
        // took ~140 ms and starved the next ticks, which then saw a huge
        // progress delta and (via the snap filter) killed the morph. The
        // measurement was breaking the thing it measured. Geometry text is
        // cheap and lands reliably; pixel capture, if needed, must happen off
        // the display-link path.
        if ms > 5000 {
            flush()
            active = false
        }
    }

    /// Save whatever the current/last flight recorded into Documents (no
    /// stop, no clear) — called from the SwiftUI-side settle/backstops so
    /// a dismiss always leaves a pullable file even when landing detection
    /// never fires and no follow-up flight ever begins.
    func saveLatest() {
        guard !lines.isEmpty else { return }
        let text = lines.joined(separator: "\n") + "\n"
        io.write {
            if let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                try? text.write(to: docs.appendingPathComponent("flight-frames.log"), atomically: true, encoding: .utf8)
            }
        }
    }

    /// Frames recorded so far (diagnostic: tells a settle tag whether the
    /// recorder ever armed for this flight).
    var recordedFrames: Int { lines.count }

    private func flush() {
        guard let dir = flightDir, !lines.isEmpty else { return }
        let text = lines.joined(separator: "\n") + "\n"
        io.write { try? text.write(to: dir.appendingPathComponent("frames.log"), atomically: true, encoding: .utf8) }
        // DEBUG fetch: tmp/ isn't pullable off-device; mirror the latest
        // flight into Documents (overwritten per flight) so devicectl can
        // fetch it. Only runs when a capture ran.
        io.write {
            if let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                try? text.write(to: docs.appendingPathComponent("flight-frames.log"), atomically: true, encoding: .utf8)
            }
        }
        lines = []
    }

    private static func s(_ r: CGRect?) -> String {
        guard let r else { return "nil" }
        return String(format: "(%.1f,%.1f,%.1f,%.1f)", r.minX, r.minY, r.width, r.height)
    }
}
