import AVFoundation
import CryptoKit
import Foundation
import MediaPlayer
import OSLog

@MainActor
final class AnimatedArtworkService {
    static let shared = AnimatedArtworkService()

    private static let log = Logger(subsystem: "backroom",
                                    category: "AnimatedArtwork")

    private var artworkKey: String = ""
    private var artwork: MPMediaItemAnimatedArtwork?
    private var previewImage: UIImage?
    private var localVideoURL: URL?
    private struct AlbumLinkKey: StoreKey {
        let raw: String
        var fileName: String {
            SHA256.hash(data: Data(raw.utf8)).hex
        }
    }

    private struct AlbumLinkMiss: Error {}

    private let appleAlbums = Store<AlbumLinkKey, String>(StorePolicy(
        name: "AppleAlbumLinks",
        version: 1,
        memoryLimit: 200,
        isFresh: { _, _ in true }
    ))
    private var preparing = false
    private var pendingTrack: MediaItem?
    private static var prunedThisLaunch = false

    private init() {}

    nonisolated private static var cacheFolder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AnimatedArtwork", isDirectory: true)
    }


    /// Synchronous provider hook: the cached object for `track`, else nil.
    /// Pin mode with an owner-chosen track: every track gets the chosen
    /// cover. Pin mode with NO choice behaves per-track (nothing is ever
    /// pinned by default — a random first resolution must not stick).
    private var pinnedArtwork: (key: String, artwork: MPMediaItemAnimatedArtwork)?
    private var pinEnabled: Bool { ModSettings.shared.pinAnimatedArtwork }
    /// The track whose art we actually resolve/serve: the owner's pinned
    /// choice when pinning is on, else the playing track.
    private var effectiveTrackOverride: MediaItem? {
        pinEnabled ? ModSettings.shared.pinnedArtworkTrack : nil
    }

    func cachedArtwork(for track: MediaItem) -> MPMediaItemAnimatedArtwork? {
        // Pin gate first: while a choice is pinned, ANY track gets it.
        if pinEnabled, ModSettings.shared.pinnedArtworkTrack != nil, let pinned = pinnedArtwork {
            return pinned.artwork
        }
        return artworkKey == track.id ? artwork : nil
    }

    func motionAssetURL(for track: MediaItem) -> URL? {
        artworkKey == track.id ? localVideoURL : nil
    }

    func prepare(for track: MediaItem) async {
        guard Self.enabled else { return }
        await Self.pruneStaleEntriesIfNeeded()
        // Pin with a choice: resolve the CHOSEN track, not the playing one.
        let target = effectiveTrackOverride ?? track
        if preparing {
            pendingTrack = track
            return
        }
        guard target.artworkURL != nil else {
            clear()
            return
        }
        // Pin mode with a choice: nothing past this point may touch the
        // live artwork except a re-resolution of the choice itself.
        if pinEnabled, effectiveTrackOverride != nil, pinnedArtwork != nil { return }
        if target.id == artworkKey, artwork != nil { return }
        preparing = true
        defer {
            preparing = false
            if let pending = pendingTrack {
                pendingTrack = nil
                Task { await self.prepare(for: pending) }
            }
        }
        clear()

        guard let module = await ensureArtworkModule() else {
            Self.log.info("no artwork module available")
            return
        }
        guard let albumID = await resolveAppleAlbumID(for: target) else {
            Self.log.info("no Apple album for \"\(target.title, privacy: .public)\"")
            return
        }

        let wantsTall = PlaybackCoordinator.preferredAnimatedArtworkKey
            == PlaybackCoordinator.animated3x4Key
        let type = wantsTall ? "tall" : "square"
        let aspect = wantsTall ? 0.75 : 1.0

        let result = try? await ModuleEngine.shared.callAny(
            moduleID: module.moduleID,
            method: "getAnimatedArtwork",
            args: [albumID, "us", type]
        )
        guard let remoteVideo = result.flatMap(Self.videoURL(in:)) else {
            Self.log.info("album \(albumID) has no motion asset")
            return
        }

        let preview = await ArtworkLoader.uiImage(from: target.artworkURL)
        guard let local = await Self.localizeVideo(remoteVideo,
                                                   aspect: aspect,
                                                   name: "\(albumID)_\(type)") else {
            Self.log.error("could not localize \(remoteVideo.absoluteString, privacy: .public)")
            return
        }
        Self.log.info("ready: album \(albumID) \(type) -> \(local.lastPathComponent, privacy: .public)")
        artworkKey = target.id
        previewImage = preview
        localVideoURL = local
        artwork = NowPlayingAnimatedArtwork.make(
            id: "animated.\(albumID).\(type)",
            preview: preview,
            video: local
        )
        // Pin fill-in: the resolved CHOICE becomes the permanent cover.
        // With no choice set, nothing sticks (per-track behavior).
        if pinEnabled, effectiveTrackOverride != nil, pinnedArtwork == nil, let resolved = artwork {
            pinnedArtwork = (key: target.id, artwork: resolved)
        }
    }


    private static let albumMotionKey = "AMRAlbumMotion.v1"
    static var enabled: Bool {
        ModSettings.shared.animatedCovers && PlaybackCoordinator.preferredAnimatedArtworkKey != nil
    }
    private var noMotion: [String: Date] = [:]
    private static let missLifetime: TimeInterval = 15 * 60

    func cachedAlbumMotionVideo(albumTitle: String, artist: String, type: String = "square") -> URL? {
        guard Self.enabled,
              let id = (FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String])?[
                "\(albumTitle.lowercased())|\(artist.lowercased())"] else { return nil }
        let file = Self.cacheFolder.appendingPathComponent("motion_\(id)_\(type).mp4")
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        Work.later(.utility) { Self.markUsed(file) }
        return file
    }

    nonisolated static func markUsed(_ file: URL) {
        try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
    }

    func albumMotionVideo(albumTitle: String, artist: String, type: String = "square",
                          storeID: String? = nil) async -> URL? {
        guard Self.enabled else { return nil }
        let key = "\(albumTitle.lowercased())|\(artist.lowercased())"
        let missKey = "\(key)|\(type)"
        if let missedAt = noMotion[missKey], Date().timeIntervalSince(missedAt) < Self.missLifetime { return nil }
        var saved = FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String] ?? [:]
        func cachedFile(_ id: String) -> URL? {
            let file = Self.cacheFolder.appendingPathComponent("motion_\(id)_\(type).mp4")
            guard FileManager.default.fileExists(atPath: file.path) else { return nil }
            Work.later(.utility) { Self.markUsed(file) }
            return file
        }
        if let id = saved[key], let file = cachedFile(id) { return file }

        var albumID: String?
        if let storeID { albumID = await resolveAppleAlbumID(storeID: storeID) }
        if albumID == nil { albumID = await resolveAppleAlbumID(album: albumTitle, artist: artist) }
        guard let module = await ensureArtworkModule(), let albumID else {
            noMotion[missKey] = Date()
            return nil
        }
        let result = try? await ModuleEngine.shared.callAny(
            moduleID: module.moduleID, method: "getAnimatedArtwork", args: [albumID, "us", type])
        guard let remote = result.flatMap(Self.videoURL(in:)),
              let local = await Self.localizeVideo(remote, aspect: type == "tall" ? 0.75 : 1.0,
                                                   name: "\(albumID)_\(type)") else {
            noMotion[missKey] = Date()
            return nil
        }
        saved[key] = albumID
        FileDefaults.shared.set(saved, forKey: Self.albumMotionKey)
        return local
    }

    private func clear() {
        // The local movie file is deliberately NOT deleted: the system holds
        // the `MPMediaItemAnimatedArtwork` we already published, and its video
        // URL handler may be called again at any point — a file removed here
        // would break artwork still on screen. The on-disk cache is pruned by
        // `pruneCache` instead.
        artworkKey = ""
        artwork = nil
        previewImage = nil
        localVideoURL = nil
    }


    private func ensureArtworkModule() async -> ModuleInfo? {
        let registry = ModuleRegistry.shared
        registry.warmUp()
        if registry.installed.contains(where: { $0.hasCapability("animatedArtwork") }) {
            return ModuleRoles.active(.catalog, in: registry.installed).first { $0.hasCapability("animatedArtwork") }
        }
        guard let entry = ModuleRegistry.catalog.first(where: { $0.kind == "Artwork" }) else {
            return nil
        }
        return try? await registry.installModule(from: entry.url)
    }


    private func resolveAppleAlbumID(for track: MediaItem) async -> String? {
        if let storeID = track.appleStoreID, let id = await resolveAppleAlbumID(storeID: storeID) { return id }
        guard let album = track.albumTitle, !album.isEmpty else { return nil }
        return await resolveAppleAlbumID(album: album, artist: track.artistName)
    }

    private func resolveAppleAlbumID(storeID: String) async -> String? {
        let key = AlbumLinkKey(raw: "id:\(storeID)")
        if case .fresh(let cached) = appleAlbums.cached(key) { return cached }
        return try? await appleAlbums.value(key) { _ in
            guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)") else { throw AlbumLinkMiss() }
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let id = ((json["results"] as? [[String: Any]])?.first?["collectionId"]).map({ "\($0)" })
            else { throw AlbumLinkMiss() }
            return id
        }
    }

    private func resolveAppleAlbumID(album albumTitle: String, artist artistName: String) async -> String? {
        let term = "\(albumTitle) \(artistName)"
        let key = AlbumLinkKey(raw: term)
        if case .fresh(let cached) = appleAlbums.cached(key) { return cached }
        return try? await appleAlbums.value(key) { _ in
            var components = URLComponents(string: "https://itunes.apple.com/search")!
            components.queryItems = [
                URLQueryItem(name: "term", value: term),
                URLQueryItem(name: "media", value: "music"),
                URLQueryItem(name: "limit", value: "10"),
            ]
            guard let url = components.url else { throw AlbumLinkMiss() }
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            guard let results = json?["results"] as? [[String: Any]], !results.isEmpty else {
                throw AlbumLinkMiss()
            }
            let album = albumTitle.lowercased()
            let artist = artistName.lowercased()
            let id = results.first {
                guard ($0["collectionName"] as? String)?.lowercased() == album else {
                    return false
                }
                guard let names = $0["artistName"] as? String else { return true }
                let hit = names.lowercased()
                return hit.contains(artist) || artist.contains(hit)
            }?["collectionId"].map { "\($0)" }
            guard let id else { throw AlbumLinkMiss() }
            return id
        }
    }


    private static func pruneStaleEntriesIfNeeded() async {
        guard !prunedThisLaunch else { return }
        prunedThisLaunch = true
        let folder = cacheFolder
        Work.later(.utility) { pruneCache(in: folder) }
    }

    private static func videoURL(in value: Any) -> URL? {
        if let string = value as? String, string.hasPrefix("http") {
            return URL(string: string)
        }
        var candidates: [String] = []
        func walk(_ value: Any) {
            if let dict = value as? [String: Any] {
                for (_, child) in dict { walk(child) }
            } else if let array = value as? [Any] {
                for child in array { walk(child) }
            } else if let string = value as? String, string.hasPrefix("http") {
                candidates.append(string)
            }
        }
        walk(value)
        if let direct = candidates.first(where: {
            $0.contains(".mp4") || $0.contains(".mov")
        }) { return URL(string: direct) }
        return candidates.first.flatMap { URL(string: $0) }
    }

    private struct Variant {
        let width: Int
        let height: Int
        let codec: String
        let url: URL
        var aspect: CGFloat { CGFloat(width) / CGFloat(height) }
        var longEdge: Int { max(width, height) }
    }

    /// The result is cached at a path derived from the album and aspect, because
    /// the system re-requests these assets and the API asks for them to come
    /// back quickly.
    nonisolated private static func localizeVideo(_ remote: URL, aspect: CGFloat, name: String) async -> URL? {
        let folder = cacheFolder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let final = folder.appendingPathComponent("motion_\(name).mp4")
        if FileManager.default.fileExists(atPath: final.path) { markUsed(final); return final }

        pruneCache(in: folder, keeping: final)

        let scratch = folder.appendingPathComponent("scratch_\(UUID().uuidString).mp4")
        guard let movie = await movieData(remote, aspect: aspect) else { return nil }
        do {
            try movie.write(to: scratch, options: .atomic)
        } catch {
            return nil
        }
        guard hasVideoTrack(scratch) else {
            try? FileManager.default.removeItem(at: scratch)
            return nil
        }

        if let cropped = await crop(scratch, aspect: aspect, output: final) {
            try? FileManager.default.removeItem(at: scratch)
            return cropped
        }
        try? FileManager.default.removeItem(at: final)
        try? FileManager.default.moveItem(at: scratch, to: final)
        return FileManager.default.fileExists(atPath: final.path) ? final : nil
    }

    nonisolated private static func movieData(_ remote: URL, aspect: CGFloat) async -> Data? {
        guard remote.absoluteString.lowercased().contains(".m3u8") else {
            return await fetch(remote)
        }
        guard let variant = await bestVariant(of: remote, aspect: aspect) else { return nil }
        return await download(variant)
    }

    nonisolated private static func fetch(_ url: URL) async -> Data? {
        guard let (data, response) = try? await URLSession.shared.data(from: url) else { return nil }
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            return nil
        }
        return data.isEmpty ? nil : data
    }


    nonisolated private static func bestVariant(of master: URL, aspect: CGFloat) async -> Variant? {
        guard let data = await fetch(master),
              let text = String(data: data, encoding: .utf8) else { return nil }

        let lines = text.split(whereSeparator: \.isNewline).map(String.init)
        var all: [Variant] = []
        for (index, line) in lines.enumerated() where line.hasPrefix("#EXT-X-STREAM-INF") {
            guard index + 1 < lines.count,
                  let size = resolution(in: line),
                  let codec = quoted(after: "CODECS=", in: line),
                  let url = URL(string: lines[index + 1].trimmingCharacters(in: .whitespaces),
                                relativeTo: master)?.absoluteURL else { continue }
            all.append(Variant(width: size.width, height: size.height, codec: codec, url: url))
        }
        guard !all.isEmpty else { return nil }

        let shaped = all.filter { abs($0.aspect - aspect) < 0.05 }
        let pool = shaped.isEmpty ? all : shaped
        let hevc = pool.filter { $0.codec.lowercased().hasPrefix("hvc1")
            || $0.codec.lowercased().hasPrefix("hev1") }
        let codecs = hevc.isEmpty ? pool : hevc
        let withinCap = codecs.filter { $0.longEdge <= 1200 }
        if let best = withinCap.max(by: { $0.longEdge < $1.longEdge }) { return best }
        return codecs.min(by: { $0.longEdge < $1.longEdge })
    }

    /// Fetch the media bytes for a rendition. Apple packs each rendition into a
    /// single MP4 addressed by byte ranges, so one request gets the whole video;
    /// a playlist that really is split across files is concatenated instead.
    nonisolated private static func download(_ variant: Variant) async -> Data? {
        guard let data = await fetch(variant.url),
              let text = String(data: data, encoding: .utf8) else { return nil }

        var files: [URL] = []
        if let map = quoted(after: "#EXT-X-MAP:URI=", in: text),
           let url = URL(string: map, relativeTo: variant.url)?.absoluteURL {
            files.append(url)
        }
        for line in text.split(whereSeparator: \.isNewline) {
            let entry = line.trimmingCharacters(in: .whitespaces)
            guard !entry.isEmpty, !entry.hasPrefix("#"),
                  let url = URL(string: entry, relativeTo: variant.url)?.absoluteURL else { continue }
            if !files.contains(url) { files.append(url) }
        }
        guard !files.isEmpty else { return nil }

        var movie = Data()
        for file in files {
            guard let chunk = await fetch(file) else { return nil }
            movie.append(chunk)
        }
        return movie.isEmpty ? nil : movie
    }

    nonisolated private static func resolution(in line: String) -> (width: Int, height: Int)? {
        guard let range = line.range(of: "RESOLUTION=") else { return nil }
        let token = line[range.upperBound...].prefix { $0.isNumber || $0 == "x" || $0 == "X" }
        let parts = token.lowercased().split(separator: "x")
        guard parts.count == 2, let width = Int(parts[0]), let height = Int(parts[1]) else {
            return nil
        }
        return (width, height)
    }

    nonisolated private static func quoted(after prefix: String, in line: String) -> String? {
        guard let range = line.range(of: prefix) else { return nil }
        var rest = line[range.upperBound...]
        if rest.hasPrefix("\"") { rest = rest.dropFirst() }
        let value = rest.prefix { $0 != "\"" }
        return value.isEmpty ? nil : String(value)
    }

    nonisolated private static func hasVideoTrack(_ file: URL) -> Bool {
        guard let track = AVURLAsset(url: file).tracks(withMediaType: .video).first else {
            return false
        }
        let size = track.naturalSize
        return size.width > 0 && size.height > 0
    }

    nonisolated private static func crop(_ file: URL, aspect: CGFloat, output: URL) async -> URL? {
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
        session.outputURL = output
        session.outputFileType = .mp4
        session.videoComposition = composition
        session.shouldOptimizeForNetworkUse = false

        let box = ExportSessionBox(session)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            box.session.exportAsynchronously {
                continuation.resume()
            }
        }
        guard session.status == .completed else {
            try? FileManager.default.removeItem(at: output)
            return nil
        }
        return output
    }

    nonisolated private static func pruneCache(in folder: URL, keeping keep: URL? = nil, limit: Int = 200_000_000) {
        let keys: [URLResourceKey] = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: keys
        ) else { return }

        var entries: [(url: URL, size: Int, date: Date)] = []
        var total = 0
        for file in files {
            let values = try? file.resourceValues(forKeys: Set(keys))
            let size = values?.fileSize ?? 0
            total += size
            entries.append((file, size, values?.contentModificationDate ?? .distantPast))
        }
        guard total > limit else { return }

        for entry in entries.sorted(by: { $0.date < $1.date }) {
            guard total > limit, entry.url != keep else { continue }
            try? FileManager.default.removeItem(at: entry.url)
            total -= entry.size
        }
    }
}

private final class ExportSessionBox: @unchecked Sendable {
    let session: AVAssetExportSession
    init(_ session: AVAssetExportSession) { self.session = session }
}
