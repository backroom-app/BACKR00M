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
            // Settle at baseline, flip to the target, burst-capture the
            // fixed-length transition with timestamps.
            let baseline = (json["baseline"] as? NSNumber)?.doubleValue ?? 0
            ToolbarVideoDriver.shared.offset = CGFloat(baseline)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
                guard let self else { return }
                ToolbarVideoDriver.shared.offset = CGFloat(offset)
                self.burst(id: id)
            }
        }
    }

    private func renderStrip() -> UIImage? {
        // Toolbar strip only (y 40-107pt @1x): ~13x fewer pixels than full
        // frame, so the burst loop runs near display rate and the 0.15s ease
        // spans measurable frames.
        guard let window else { return nil }
        let size = CGSize(width: window.bounds.size.width, height: 67)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            guard let ctx = UIGraphicsGetCurrentContext() else { return }
            ctx.translateBy(x: 0, y: -40)
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
        }
    }

    private func burst(id: String) {
            // Fast burst at 1x with per-frame timestamps; no stability wait —
            // mid-animation frames are the product.
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self else { return }
                var stamps: [Double] = []
                let t0 = Date().timeIntervalSinceReferenceDate
                for i in 0..<64 {
                    let image = DispatchQueue.main.sync { self.renderStrip() }
                    stamps.append(Date().timeIntervalSinceReferenceDate - t0)
                    _ = self.save(
                        image,
                        to: self.documents().appendingPathComponent(
                            String(format: "frame-%03d.png", i)))
                    if Date().timeIntervalSinceReferenceDate - t0 > 8 { break }
                }
                let fps = Double(stamps.count) / max(stamps.last ?? 1, 0.001)
                let manifestFields: [String: Any] =
                    ["mode": "video", "scale": 1, "frames": stamps.count,
                     "timestamps": stamps, "fps": fps]
                DispatchQueue.main.sync {
                    self.manifest(id: id, manifestFields)
                }
            }
    }
}
