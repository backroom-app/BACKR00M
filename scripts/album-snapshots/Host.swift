import SwiftUI
import UIKit

private struct Fixture: Decodable {
    struct Track: Decodable {
        let number: Int
        let title: String
        let durationSeconds: Int
        let discNumber: Int?
        let artists: String?
        let isExplicit: Bool?
    }
    let title: String
    let artists: String
    let metadata: String
    let description: String?
    let tracks: [Track]

    var album: Album {
        Album(title: title, artists: artists, metadata: metadata,
              songs: tracks.map {
                  Song(number: $0.number, title: $0.title,
                       durationSeconds: $0.durationSeconds, discNumber: $0.discNumber,
                       isExplicit: $0.isExplicit ?? false, artists: $0.artists)
              }, description: description,
              artworkURL: Bundle.main.url(forResource: "cover", withExtension: "jpg"))
    }
}

// Only the isolated build copy references this object. Production source is unchanged.
@MainActor
final class AlbumSnapshotTuning: ObservableObject {
    static let shared = AlbumSnapshotTuning()
    @Published private(set) var revision = 0
    private var parameters: [String: Double] = [:]

    func value(_ name: String, default fallback: Double) -> CGFloat {
        CGFloat(parameters[name] ?? fallback)
    }

    func weight(_ name: String, default fallback: Font.Weight) -> Font.Weight {
        guard let value = parameters[name] else { return fallback }
        switch Int(value.rounded()) {
        case 0: return .regular
        case 1: return .medium
        case 2: return .semibold
        default: return .bold
        }
    }

    func apply(_ parameters: [String: Double]) {
        self.parameters = parameters
        revision += 1
    }
}

private struct AlbumPreviewRoot: View {
    let album: Album
    @ObservedObject private var tuning = AlbumSnapshotTuning.shared

    var body: some View {
        AlbumNavigationPreview(album: album)
            .id(tuning.revision)
            .preferredColorScheme(.dark)
            .environment(\.locale, Locale(identifier: "en_US"))
            .environment(\.dynamicTypeSize, .large)
            .tint(.white)
    }
}

private struct AlbumNavigationPreview: View {
    let album: Album
    @State private var path = ["album"]

    var body: some View {
        NavigationStack(path: $path) {
            Color.black
                .navigationDestination(for: String.self) { _ in
                    AlbumDetailView(album: album).background(Color.black)
                }
        }
    }
}

private struct CaptureRequest: Decodable {
    let id: String
    let parameters: [String: Double]
}

final class SnapshotSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var pollTimer: Timer?
    private var requestID: String?
    private var pending = false
    private var lastPNG: Data?
    private var stableSamples = 0
    private var attempts = 0
    private var started = Date()
    private var earliestSample = Date()
    private var documents: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        do {
            guard let scene = scene as? UIWindowScene,
                  let fixtureURL = Bundle.main.url(forResource: "fixture", withExtension: "json") else {
                fatalError("Missing scene or fixture")
            }
            let fixture = try JSONDecoder().decode(Fixture.self, from: Data(contentsOf: fixtureURL))
            let window = UIWindow(windowScene: scene)
            window.overrideUserInterfaceStyle = .dark
            window.backgroundColor = .black
            window.rootViewController = UIHostingController(rootView: AlbumPreviewRoot(album: fixture.album))
            self.window = window
            window.makeKeyAndVisible()
            pollTimer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.poll() }
            }
        } catch {
            fatalError("Fixture load failed: \(error)")
        }
    }

    private func poll() {
        let url = documents.appendingPathComponent("request.json")
        if let data = try? Data(contentsOf: url),
           let request = try? JSONDecoder().decode(CaptureRequest.self, from: data),
           request.id != requestID {
            requestID = request.id
            AlbumSnapshotTuning.shared.apply(request.parameters)
            started = Date()
            earliestSample = started.addingTimeInterval(0.7)
            stableSamples = 0
            attempts = 0
            lastPNG = nil
            pending = true
        }
        if pending && Date() >= earliestSample { sample() }
    }

    private func sample() {
        guard let window, let requestID else { return }
        window.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        var drawn = false
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            drawn = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        guard drawn, let png = image.pngData() else { fatalError("Snapshot failed") }
        attempts += 1
        stableSamples = png == lastPNG ? stableSamples + 1 : 0
        lastPNG = png
        if stableSamples >= 2 {
            do {
                let metadata: [String: Any] = [
                    "requestID": requestID, "hostPID": ProcessInfo.processInfo.processIdentifier,
                    "widthPoints": window.bounds.width, "heightPoints": window.bounds.height,
                    "scale": 3, "osVersion": UIDevice.current.systemVersion,
                    "safeAreaTop": window.safeAreaInsets.top, "safeAreaBottom": window.safeAreaInsets.bottom,
                    "settleSeconds": Date().timeIntervalSince(started), "stable": true
                ]
                try png.write(to: documents.appendingPathComponent("capture.png"), options: .atomic)
                // Metadata is the completion marker, written after the image.
                try JSONSerialization.data(withJSONObject: metadata, options: .sortedKeys)
                    .write(to: documents.appendingPathComponent("capture.json"), options: .atomic)
                pending = false
                print("ALBUM_SNAPSHOT_READY \(requestID)")
                fflush(stdout)
            } catch { fatalError("Snapshot write failed: \(error)") }
        } else if attempts >= 40 {
            fatalError("Album rendering did not stabilize; refusing to score a moving frame")
        }
    }
}

final class SnapshotAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Snapshot", sessionRole: connectingSceneSession.role)
        config.delegateClass = SnapshotSceneDelegate.self
        return config
    }
}

@main
struct SnapshotMain {
    static func main() {
        UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil,
                          NSStringFromClass(SnapshotAppDelegate.self))
    }
}
