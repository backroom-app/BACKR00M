import AVFoundation
import Foundation
import MediaPlayer

/// iOS 26 animated lock-screen artwork pipeline, mirroring how Apple Music
/// (and EeveeSpotify's canvas publisher) drive `MPMediaItemAnimatedArtwork`:
///
/// 1. Resolve the current track to an Apple catalog album id via the free
///    iTunes Search API (no developer account needed).
/// 2. Ask the installed ARTWORK module (Apple Music Animated web scraper) for
///    the album's `editorialVideo` motion asset.
/// 3. Localize the video (download the mp4, crop to the aspect ratio the
///    system key expects — 3:4 or 1:1).
/// 4. Build an `MPMediaItemAnimatedArtwork` and cache it; PlaybackCoordinator
///    re-attaches it on every now-playing push.
///
/// Everything degrades to nil → the regular static cover shows. The scraper
/// depends on Apple's web client staying scrapeable; when it breaks (or the
/// album simply has no motion art) this silently no-ops.
@MainActor
final class AnimatedArtworkService {
    static let shared = AnimatedArtworkService()

    /// Bound to the track id the cached artwork was built for.
    private var artworkKey: String = ""
    private var artwork: MPMediaItemAnimatedArtwork?
    private var previewImage: UIImage?
    private var localVideoURL: URL?
    private var appleAlbumCache: [String: String] = [:]
    private var preparing = false
    /// Track requested while another prepare was in flight — ran afterwards.
    private var pendingTrack: MediaItem?

    private init() {}

    private static var cacheFolder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AnimatedArtwork", isDirectory: true)
    }

    // MARK: - Cache for the coordinator

    /// Synchronous provider hook: the cached object for `track`, else nil.
    func cachedArtwork(for track: MediaItem) -> MPMediaItemAnimatedArtwork? {
        artworkKey == track.id ? artwork : nil
    }

    /// Kick off (or refresh) resolution for the now-playing track. Single-
    /// flight: a track change mid-prepare is remembered and processed after.
    func prepare(for track: MediaItem) async {
        guard PlaybackCoordinator.preferredAnimatedArtworkKey != nil else { return }
        if preparing {
            pendingTrack = track
            return
        }
        // No cover at all → nothing to animate, clear stale art.
        guard track.artworkURL != nil else {
            clear()
            return
        }
        if track.id == artworkKey, artwork != nil { return }
        preparing = true
        defer {
            preparing = false
            if let pending = pendingTrack {
                pendingTrack = nil
                Task { await self.prepare(for: pending) }
            }
        }
        clear()

        guard let module = await ensureArtworkModule() else { return }
        guard let albumID = await resolveAppleAlbumID(for: track) else { return }

        let wantsTall = PlaybackCoordinator.preferredAnimatedArtworkKey
            == PlaybackCoordinator.animated3x4Key
        let type = wantsTall ? "tall" : "square"
        let aspect = wantsTall ? 0.75 : 1.0

        let result = (try? await ModuleEngine.shared.callObject(
            moduleID: module.moduleID,
            method: "getAnimatedArtwork",
            args: [albumID, "us", type]
        )) ?? [:]
        guard let remoteVideo = Self.firstVideoURL(in: result) else { return }

        let preview = await ArtworkLoader.uiImage(from: track.artworkURL)
        guard let local = await Self.localizeVideo(remoteVideo, aspect: aspect) else {
            return
        }
        artworkKey = track.id
        previewImage = preview
        localVideoURL = local
        artwork = MPMediaItemAnimatedArtwork(
            artworkID: "animated.\(track.id)",
            previewImageRequestHandler: { [weak self] _ in self?.previewImage },
            videoAssetFileURLRequestHandler: { [local] _ in local }
        )
    }

    private func clear() {
        artworkKey = ""
        artwork = nil
        previewImage = nil
        if let localVideoURL {
            try? FileManager.default.removeItem(at: localVideoURL)
        }
        localVideoURL = nil
    }

    // MARK: - Artwork module

    /// The ARTWORK module (Apple Music Animated) must be installed. Auto-install
    /// once from the registry catalog the first time it's needed; a user
    /// uninstall simply disables the feature (no nagging re-installs).
    private func ensureArtworkModule() async -> ModuleInfo? {
        let registry = ModuleRegistry.shared
        registry.warmUp()
        if let installed = registry.installed.first(where: { $0.hasCapability("animatedArtwork") }) {
            return installed
        }
        guard let entry = ModuleRegistry.catalog.first(where: { $0.kind == "Artwork" }) else {
            return nil
        }
        return try? await registry.installModule(from: entry.url)
    }

    // MARK: - Apple catalog id resolution (iTunes Search API, no auth)

    private func resolveAppleAlbumID(for track: MediaItem) async -> String? {
        let term: String
        if let album = track.albumTitle, !album.isEmpty {
            term = "\(album) \(track.artistName)"
        } else {
            term = "\(track.title) \(track.artistName)"
        }
        if let cached = appleAlbumCache[term] { return cached }

        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "limit", value: "10"),
        ]
        guard let url = components.url else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            guard let results = json?["results"] as? [[String: Any]], !results.isEmpty else {
                return nil
            }
            // Prefer a result whose album name matches exactly; otherwise the
            // first (iTunes ranks by relevance).
            var id: String?
            if let album = track.albumTitle?.lowercased() {
                id = results.first {
                    ($0["collectionName"] as? String)?.lowercased() == album
                }?["collectionId"].map { "\($0)" }
            }
            id = id ?? results.first?["collectionId"].map { "\($0)" }
            if let id {
                appleAlbumCache[term] = id
                return id
            }
        } catch {
            return nil
        }
        return nil
    }

    // MARK: - Video localization + crop

    /// Deep-scan the module's returned object for a direct video URL. Prefers a
    /// direct .mp4/.mov (downloadable); HLS .m3u8 can't be handed to the lock
    /// screen as a file, so it's skipped.
    private static func firstVideoURL(in value: Any) -> URL? {
        var candidates: [String] = []
        func walk(_ value: Any) {
            if let dict = value as? [String: Any] {
                for (_, child) in dict { walk(child) }
            } else if let array = value as? [Any] {
                for child in array { walk(child) }
            } else if let string = value as? String,
                      string.hasPrefix("http"),
                      let url = URL(string: string) {
                candidates.append(url.absoluteString)
            }
        }
        walk(value)
        if let direct = candidates.first(where: {
            $0.contains(".mp4") || $0.contains(".mov") || $0.contains("motion")
        }) { return URL(string: direct) }
        return candidates.first.flatMap { URL(string: $0) }
    }

    /// Download a direct video to a local file and crop it to `aspect`
    /// (0.75 for the 3:4 key, 1.0 for 1:1) using AVFoundation — the system
    /// expects the file to already match the key's aspect.
    private static func localizeVideo(_ remote: URL, aspect: CGFloat) async -> URL? {
        let ext = ["mp4", "mov"].first(where: { remote.pathExtension.lowercased() == $0 }) ?? "mp4"
        let folder = cacheFolder
        try? FileManager.default.createDirectory(at: folder,
                                                 withIntermediateDirectories: true)
        let output = folder.appendingPathComponent("motion_\(stableHash(remote.absoluteString)).\(ext)")

        do {
            let (data, _) = try await URLSession.shared.data(from: remote)
            try data.write(to: output, options: .atomic)
        } catch {
            return nil
        }
        return await cropIfNeeded(output, aspect: aspect) ?? output
    }

    private static func cropIfNeeded(_ file: URL, aspect: CGFloat) async -> URL? {
        let asset = AVURLAsset(url: file)
        guard let track = asset.tracks(withMediaType: .video).first else { return nil }
        let size = track.naturalSize.applying(track.preferredTransform)
        let width = abs(size.width)
        let height = abs(size.height)
        guard width > 0, height > 0 else { return nil }
        let ratio = width / height
        if abs(ratio - aspect) < 0.05 { return nil }

        let cropRect: CGRect
        if ratio > aspect {
            let newWidth = height * aspect
            cropRect = CGRect(x: (width - newWidth) / 2, y: 0, width: newWidth, height: height)
        } else {
            let newHeight = width / aspect
            cropRect = CGRect(x: 0, y: (height - newHeight) / 2, width: width, height: newHeight)
        }

        let composition = AVMutableVideoComposition()
        composition.renderSize = cropRect.size
        composition.frameDuration = CMTime(value: 1, timescale: 30)
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: asset.duration)
        let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: track)
        layerInstruction.setTransform(
            track.preferredTransform.concatenating(
                CGAffineTransform(translationX: -cropRect.origin.x, y: -cropRect.origin.y)),
            at: .zero
        )
        instruction.layerInstructions = [layerInstruction]
        composition.instructions = [instruction]

        guard let session = AVAssetExportSession(asset: asset,
                                                 presetName: AVAssetExportPresetHighestQuality) else {
            return nil
        }
        let out = file.deletingLastPathComponent()
            .appendingPathComponent("motion_cropped_\(UUID().uuidString).mp4")
        session.outputURL = out
        session.outputFileType = .mp4
        session.videoComposition = composition
        session.shouldOptimizeForNetworkUse = false

        // AVAssetExportSession isn't Sendable; carry it in a box so the
        // continuation closure only captures Sendable values.
        let box = ExportSessionBox(session)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            box.session.exportAsynchronously {
                continuation.resume()
            }
        }
        guard session.status == .completed else {
            try? FileManager.default.removeItem(at: out)
            return nil
        }
        try? FileManager.default.removeItem(at: file)
        return out
    }

    private static func stableHash(_ string: String) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return String(hash, radix: 36)
    }
}

/// AVAssetExportSession is not Sendable; boxed so continuation closures stay
/// Sendable-clean. The session is only touched from its own completion path.
private final class ExportSessionBox: @unchecked Sendable {
    let session: AVAssetExportSession
    init(_ session: AVAssetExportSession) { self.session = session }
}
