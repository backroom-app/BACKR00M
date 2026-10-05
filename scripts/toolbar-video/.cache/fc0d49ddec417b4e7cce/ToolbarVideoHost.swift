import SwiftUI
import UIKit

/// Video rig for the Library toolbar fade. Production source is copied and
/// hooked (driver offset override + 10x slow motion so a 0.08s fade spans
/// measurable frames); production itself is never touched. Absolute duration
/// stays a code constant — the video verifies curve shape, glass sync, and
/// the trigger mapping, all frame-stamped.
@MainActor
final class ToolbarVideoDriver: ObservableObject {
    static let shared = ToolbarVideoDriver()
    /// When non-nil, LibraryView's scroll geometry uses this instead of the
    /// real content offset (nil = live scroll). The `> 12` trigger logic in
    /// the copy stays exactly as in production.
    @Published var offset: CGFloat?
}

struct ToolbarVideoRoot: View {
    var body: some View {
        LibraryView()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.large)
            .tint(.white)
    }
}

@main
struct ToolbarVideoMain {
    static func main() {
        UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, nil)
    }
}

final class ToolbarVideoSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var lastID: String?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(rootView: ToolbarVideoRoot())
        window.makeKeyAndVisible()
        self.window = window
        print("TOOLBAR_VIDEO_READY")
        poll()
    }

    private func documents() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private func poll() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.check()
            self?.poll()
        }
    }

    private func check() {
        let url = documents().appendingPathComponent("request.json")
        guard let data = try? Data(contentsOf: url),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let id = json["id"] as? String, id != lastID
        else { return }
        lastID = id
        handle(json, id: id)
    }

    private func render(scale: CGFloat) -> UIImage? {
        guard let window else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
        }
    }

    private func save(_ image: UIImage?, to url: URL) -> Bool {
        guard let data = image?.pngData() else { return false }
        do {
            try data.write(to: url)
            return true
        } catch {
            return false
        }
    }

    private func manifest(id: String, _ fields: [String: Any]) {
        var payload = fields
        payload["requestID"] = id
        payload["hostPID"] = ProcessInfo.processInfo.processIdentifier
        let url = documents().appendingPathComponent("video.json")
        if let data = try? JSONSerialization.data(withJSONObject: payload) {
            try? data.write(to: url)
        }
    }

    private func handle(_ json: [String: Any], id: String) {
        let mode = json["mode"] as? String ?? "rest"
        let offset = (json["offset"] as? NSNumber)?.doubleValue ?? 0
        if mode == "rest" {
            ToolbarVideoDriver.shared.offset = CGFloat(offset)
            // Let the (10x slow-motion) ease land, then one 3x still.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
                guard let self else { return }
                let ok = self.save(
                    self.render(scale: 3),
                    to: self.documents().appendingPathComponent("frame-rest.png"))
                self.manifest(id: id, ["mode": "rest", "scale": 3, "ok": ok])
            }
        } else {
            // Ramp the driver offset linearly (finger simulation) while
            // burst-capturing with per-frame offsets: verifies the scrubbed
            // mapping is progressive and linear, not stepped.
            let from = (json["from"] as? NSNumber)?.doubleValue ?? 0
            let seconds = (json["seconds"] as? NSNumber)?.doubleValue ?? 4
            ToolbarVideoDriver.shared.offset = CGFloat(from)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                guard let self else { return }
                let t0 = Date().timeIntervalSinceReferenceDate
                let timer = DispatchSource.makeTimerSource(queue: .main)
                timer.schedule(deadline: .now(), repeating: 1.0 / 60)
                timer.setEventHandler {
                    let t = Date().timeIntervalSinceReferenceDate - t0
                    let p = min(1, t / seconds)
                    ToolbarVideoDriver.shared.offset = CGFloat(from + (offset - from) * p)
                    if p >= 1 { timer.cancel() }
                }
                timer.resume()
                self.burstRamp(id: id, t0: t0, seconds: seconds)
            }
        }
    }

    private func burstRamp(id: String, t0: Double, seconds: Double) {
            // Fast burst at 1x, recording the live driver offset per frame so
            // opacity-vs-offset linearity is directly measurable.
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self else { return }
                var stamps: [Double] = []
                var offsets: [Double] = []
                let start = Date().timeIntervalSinceReferenceDate
                for i in 0..<64 {
                    var off: CGFloat = 0
                    let image = DispatchQueue.main.sync { () -> UIImage? in
                        off = ToolbarVideoDriver.shared.offset ?? 0
                        return self.render(scale: 1)
                    }
                    stamps.append(Date().timeIntervalSinceReferenceDate - t0)
                    offsets.append(Double(off))
                    _ = self.save(
                        image,
                        to: self.documents().appendingPathComponent(
                            String(format: "frame-%03d.png", i)))
                    if Date().timeIntervalSinceReferenceDate - start > seconds + 3 { break }
                }
                let fps = Double(stamps.count) / max(stamps.last ?? 1, 0.001)
                let manifestFields: [String: Any] =
                    ["mode": "video", "scale": 1, "frames": stamps.count,
                     "timestamps": stamps, "offsets": offsets, "fps": fps]
                DispatchQueue.main.sync {
                    self.manifest(id: id, manifestFields)
                }
            }
    }
}
