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

    private init() {}

    nonisolated private static var cacheFolder: URL {
        URL.cachesDirectory.appendingPathComponent("AnimatedArtwork", isDirectory: true)
    }

    nonisolated private static let aspectTolerance: CGFloat = 0.05

    nonisolated private static let checkedPrefix = "motion2_"
    nonisolated private static let uncheckedPrefix = "motion_"

    nonisolated static func motionFile(_ name: String, checked: Bool = true) -> URL {
        cacheFolder.appendingPathComponent((checked ? checkedPrefix : uncheckedPrefix) + name + ".mp4")
    }


    /// Synchronous provider hook: the cached object for `track`, else nil.
    /// Pin mode with an owner-chosen track: every track gets the chosen
    /// cover. Pin mode with NO choice behaves per-track (nothing is ever
    /// pinned by default — a random first resolution must not stick).
    private var pinnedArtwork: (key: String, artwork: MPMediaItemAnimatedArtwork, file: URL)?
    private var pinEnabled: Bool { ModSettings.shared.pinAnimatedArtwork }
    /// The track whose art we actually resolve/serve: the owner's pinned
    /// choice when pinning is on, else the playing track.
    private var effectiveTrackOverride: MediaItem? {
        pinEnabled ? ModSettings.shared.pinnedArtworkTrack : nil
    }

    func cachedArtwork(for track: MediaItem) -> MPMediaItemAnimatedArtwork? {
        // Pin gate first: while a choice is pinned, ANY track gets it.
        if pinEnabled, let choice = ModSettings.shared.pinnedArtworkTrack,
           let pinned = pinnedArtwork, pinned.key == choice.id {
            return pinned.artwork
        }
        return artworkKey == track.id ? artwork : nil
    }

    func motionAssetURL(for track: MediaItem) -> URL? {
        artworkKey == track.id ? localVideoURL : nil
    }

    func prepare(for track: MediaItem) async {
        guard Self.enabled else { return }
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
        if pinEnabled, let choice = effectiveTrackOverride, let pinned = pinnedArtwork, pinned.key == choice.id {
            let file = pinned.file
            Work.later(.utility) { Self.markUsed(file) }
            return
        }
        if target.id == artworkKey, let current = artwork, let local = localVideoURL {
            if pinEnabled, effectiveTrackOverride != nil {
                pinnedArtwork = (key: target.id, artwork: current, file: local)
            }
            return
        }
        preparing = true
        defer {
            preparing = false
            if let pending = pendingTrack {
                pendingTrack = nil
                Task { await self.prepare(for: pending) }
            }
        }
        clear()

        guard let module = artworkModule() else {
            Self.log.info("no artwork module available")
            return
        }
        guard let albumID = await resolveAppleAlbumID(for: target) else {
            Self.log.info("no Apple album for \"\(target.title, privacy: .private)\"")
            return
        }

        let wantsTall = PlaybackCoordinator.preferredAnimatedArtworkKey
            == PlaybackCoordinator.animated3x4Key
        let type = wantsTall ? "tall" : "square"
        let aspect = wantsTall ? 0.75 : 1.0
        let name = "\(albumID)_\(type)"
        if recentlyMissed(name) { return }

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
        guard let local = await Self.localizeVideo(remoteVideo, aspect: aspect, name: name) else {
            noMotion[name] = Date()
            Self.log.error("could not localize \(remoteVideo.absoluteString, privacy: .private)")
            return
        }
        Self.log.info("ready: album \(albumID) \(type) -> \(local.lastPathComponent, privacy: .private)")
        artworkKey = target.id
        localVideoURL = local
        artwork = NowPlayingAnimatedArtwork.make(
            id: "animated.\(albumID).\(type)",
            preview: preview,
            video: local
        )
        // Pin fill-in: the resolved CHOICE becomes the permanent cover.
        // With no choice set, nothing sticks (per-track behavior).
        if pinEnabled, effectiveTrackOverride != nil, let resolved = artwork {
            pinnedArtwork = (key: target.id, artwork: resolved, file: local)
        }
    }


    private static let albumMotionKey = "AMRAlbumMotion.v1"
    private static var enabled: Bool {
        PlaybackCoordinator.preferredAnimatedArtworkKey != nil
    }
    private var noMotion: [String: Date] = [:]
    private static let missLifetime: TimeInterval = 15 * 60

    private func recentlyMissed(_ key: String) -> Bool {
        guard let missedAt = noMotion[key] else { return false }
        return Date().timeIntervalSince(missedAt) < Self.missLifetime
    }

    func cachedAlbumMotionVideo(albumTitle: String, artist: String, type: String = "square") -> URL? {
        guard Self.enabled,
              let id = (FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String])?[
                "\(albumTitle.lowercased())|\(artist.lowercased())"] else { return nil }
        let file = Self.motionFile("\(id)_\(type)")
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        Work.later(.utility) { Self.markUsed(file) }
        return file
    }

    nonisolated private static func markUsed(_ file: URL) {
        try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
    }

    nonisolated private static let motionChecks = Locked<Set<String>>([])

    nonisolated private static func checkedMotion(_ name: String) async -> URL? {
        let checked = motionFile(name)
        if FileManager.default.fileExists(atPath: checked.path) { return checked }
        let unchecked = motionFile(name, checked: false)
        guard FileManager.default.fileExists(atPath: unchecked.path),
              motionChecks.withLock({ $0.insert(unchecked.lastPathComponent).inserted }) else { return nil }
        defer { motionChecks.withLock { _ = $0.remove(unchecked.lastPathComponent) } }
        let fits = await Work.background(.utility) { Self.hasVideoTrack(unchecked) }
        if fits, (try? FileManager.default.moveItem(at: unchecked, to: checked)) != nil { return checked }
        try? FileManager.default.removeItem(at: unchecked)
        return FileManager.default.fileExists(atPath: checked.path) ? checked : nil
    }

    nonisolated static func sweepMotionFiles() async {
        let folder = cacheFolder
        pruneCache(in: folder)
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.pathExtension == "mp4" {
            let stem = file.deletingPathExtension().lastPathComponent
            guard stem.hasPrefix(uncheckedPrefix) else { continue }
            _ = await checkedMotion(String(stem.dropFirst(uncheckedPrefix.count)))
        }
    }

    func albumMotionVideo(albumTitle: String, artist: String, type: String = "square",
                          storeID: String? = nil) async -> URL? {
        guard Self.enabled else { return nil }
        let key = "\(albumTitle.lowercased())|\(artist.lowercased())"
        let missKey = "\(key)|\(type)"
        if recentlyMissed(missKey) { return nil }
        let saved = FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String] ?? [:]
        if let id = saved[key], let file = await Self.checkedMotion("\(id)_\(type)") {
            Work.later(.utility) { Self.markUsed(file) }
            return file
        }

        var albumID: String?
        if let storeID { albumID = await resolveAppleAlbumID(storeID: storeID) }
        if albumID == nil { albumID = await resolveAppleAlbumID(album: albumTitle, artist: artist) }
        guard let module = artworkModule(), let albumID else {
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
        var latest = FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String] ?? [:]
        latest[key] = albumID
        FileDefaults.shared.set(latest, forKey: Self.albumMotionKey)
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
        localVideoURL = nil
    }


    private func artworkModule() -> ModuleInfo? {
        let registry = ModuleRegistry.shared
        registry.warmUp()
        return ModuleRoles.active(.catalog, in: registry.installed).first { $0.hasCapability("animatedArtwork") }
    }


    private func resolveAppleAlbumID(for track: MediaItem) async -> String? {
        if let storeID = track.appleStoreID, let id = await resolveAppleAlbumID(storeID: storeID) { return id }
        guard let album = track.albumTitle, !album.isEmpty else { return nil }
        return await resolveAppleAlbumID(album: album, artist: track.artistName)
    }

    private func resolveAppleAlbumID(storeID: String) async -> String? {
        let key = AlbumLinkKey(raw: "id:\(storeID)")
        return try? await appleAlbums.value(key) { _ in
            let results = try await ITunesProvider.results(.lookup, ["id": storeID, "country": "us"], what: "album link")
            guard let id = results.first?["collectionId"].map({ "\($0)" }) else { throw AlbumLinkMiss() }
            return id
        }
    }

    private func resolveAppleAlbumID(album albumTitle: String, artist artistName: String) async -> String? {
        let term = "\(albumTitle) \(artistName)"
        let key = AlbumLinkKey(raw: term)
        return try? await appleAlbums.value(key) { _ in
            let results = try await ITunesProvider.results(.search, ["term": term, "media": "music", "limit": "10", "country": "us"], what: "album link")
            guard !results.isEmpty else { throw AlbumLinkMiss() }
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



    private static func videoURL(in value: Any) -> URL? {
        var candidates: [URL] = []
        func walk(_ value: Any) {
            if let dict = value as? [String: Any] {
                for (_, child) in dict { walk(child) }
            } else if let array = value as? [Any] {
                for child in array { walk(child) }
            } else if let string = value as? String, let url = URL(string: string), ArtworkLimits.isMotionAddress(url) {
                candidates.append(url)
            }
        }
        walk(value)
        return candidates.first {
            $0.absoluteString.contains(".mp4") || $0.absoluteString.contains(".mov")
        } ?? candidates.first
    }

    private struct Variant {
        let width: Int
        let height: Int
        let codec: String
        let url: URL
        var aspect: CGFloat { CGFloat(width) / CGFloat(height) }
        var longEdge: Int { max(width, height) }
    }

    private enum CropOutcome {
        case notNeeded
        case failed
        case cropped(URL)
    }

    /// The result is cached at a path derived from the album and aspect, because
    /// the system re-requests these assets and the API asks for them to come
    /// back quickly.
    nonisolated private static func localizeVideo(_ remote: URL, aspect: CGFloat, name: String) async -> URL? {
        let folder = cacheFolder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let final = motionFile(name)
        if let cached = await checkedMotion(name) {
            markUsed(cached)
            return cached
        }

        guard let movie = await movieData(remote, aspect: aspect).data,
              FolderTrim.makeRoom(for: movie.count, in: folder, limit: ArtworkLimits.motionCacheBytes) else { return nil }
        let scratch = folder.appendingPathComponent("scratch_\(UUID().uuidString).mp4")
        do {
            try movie.write(to: scratch, options: .atomic)
        } catch {
            return nil
        }
        guard hasVideoTrack(scratch) else {
            try? FileManager.default.removeItem(at: scratch)
            return nil
        }

        let saved: URL?
        switch await crop(scratch, aspect: aspect, output: final) {
        case .cropped(let cropped):
            saved = cropped
        case .failed:
            saved = nil
        case .notNeeded:
            _ = try? FileManager.default.moveItem(at: scratch, to: final)
            saved = FileManager.default.fileExists(atPath: final.path) ? final : nil
        }
        try? FileManager.default.removeItem(at: scratch)
        pruneCache(in: folder)
        return saved
    }

    nonisolated private static func movieData(_ remote: URL, aspect: CGFloat) async -> ArtworkLimits.Outcome {
        guard ArtworkLimits.isMotionAddress(remote) else { return .refused }
        var reads = ArtworkLimits.MotionReads()
        guard remote.absoluteString.lowercased().contains(".m3u8") else {
            return await fetch(remote, playlist: false, reads: &reads)
        }
        let master = await fetch(remote, playlist: true, reads: &reads)
        guard let masterText = master.data else { return master }
        guard let text = String(data: masterText, encoding: .utf8),
              let variant = bestVariant(in: text, master: remote, aspect: aspect) else { return .refused }
        let media = await fetch(variant.url, playlist: true, reads: &reads)
        guard let mediaText = media.data else { return media }
        guard let text = String(data: mediaText, encoding: .utf8),
              let files = pieces(in: text, playlist: variant.url) else { return .refused }
        var movie = Data()
        for file in files {
            let piece = await fetch(file, playlist: false, reads: &reads)
            guard let chunk = piece.data else { return piece }
            movie.append(chunk)
        }
        return movie.isEmpty ? .refused : .data(movie)
    }

    nonisolated private static func fetch(_ url: URL, playlist: Bool,
                                          reads: inout ArtworkLimits.MotionReads) async -> ArtworkLimits.Outcome {
        let request = URLRequest(url: url)
        let outcome = await ArtworkDownload.outcome(for: request, limit: reads.limit(playlist: playlist))
        guard let data = outcome.data else { return outcome }
        guard !data.isEmpty, reads.took(data.count) else { return .refused }
        return outcome
    }

    nonisolated private static func bestVariant(in text: String, master: URL, aspect: CGFloat) -> Variant? {
        let lines = text.split(whereSeparator: \.isNewline).map(String.init)
        var all: [Variant] = []
        for (index, line) in lines.enumerated() where line.hasPrefix("#EXT-X-STREAM-INF") {
            guard index + 1 < lines.count,
                  let size = resolution(in: line),
                  let codec = quoted(after: "CODECS=", in: line),
                  let url = ArtworkLimits.playlistAddress(lines[index + 1], relativeTo: master) else { continue }
            all.append(Variant(width: size.width, height: size.height, codec: codec, url: url))
        }
        guard !all.isEmpty else { return nil }

        let shaped = all.filter { abs($0.aspect - aspect) < Self.aspectTolerance }
        let pool = shaped.isEmpty ? all : shaped
        let hevc = pool.filter { $0.codec.lowercased().hasPrefix("hvc1")
            || $0.codec.lowercased().hasPrefix("hev1") }
        let codecs = hevc.isEmpty ? pool : hevc
        let withinCap = codecs.filter { $0.longEdge <= ArtworkLimits.motionVariantSide }
        if let best = withinCap.max(by: { $0.longEdge < $1.longEdge }) { return best }
        return codecs.min(by: { $0.longEdge < $1.longEdge })
    }

    nonisolated private static func pieces(in text: String, playlist: URL) -> [URL]? {
        var files: [URL] = []
        if let map = quoted(after: "#EXT-X-MAP:URI=", in: text),
           let url = ArtworkLimits.playlistAddress(map, relativeTo: playlist) {
            files.append(url)
        }
        var entries = 0
        for line in text.split(whereSeparator: \.isNewline) {
            guard let url = ArtworkLimits.playlistAddress(line, relativeTo: playlist) else { continue }
            entries += 1
            guard entries <= ArtworkLimits.motionPieces else { return nil }
            if !files.contains(url) { files.append(url) }
        }
        guard !files.isEmpty, files.count <= ArtworkLimits.motionPieces else { return nil }
        return files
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
        let asset = AVURLAsset(url: file)
        guard let track = asset.tracks(withMediaType: .video).first,
              ArtworkLimits.isMotionLength(seconds: CMTimeGetSeconds(asset.duration)) else {
            return false
        }
        let size = track.naturalSize
        return ArtworkLimits.isMotionVideo(width: Double(size.width), height: Double(size.height))
    }

    nonisolated private static func crop(_ file: URL, aspect: CGFloat, output: URL) async -> CropOutcome {
        let asset = AVURLAsset(url: file)
        guard let track = asset.tracks(withMediaType: .video).first else { return .failed }
        let size = track.naturalSize.applying(track.preferredTransform)
        let width = abs(size.width)
        let height = abs(size.height)
        guard width > 0, height > 0 else { return .failed }
        let ratio = width / height
        if abs(ratio - aspect) < aspectTolerance { return .notNeeded }

        let cropRect: CGRect
        if ratio > aspect {
            let newWidth = height * aspect
            cropRect = CGRect(x: (width - newWidth) / 2, y: 0, width: newWidth, height: height)
        } else {
            let newHeight = width / aspect
            cropRect = CGRect(x: 0, y: (height - newHeight) / 2, width: width, height: newHeight)
        }

        let length = CMTimeMinimum(asset.duration, CMTime(seconds: ArtworkLimits.motionSeconds, preferredTimescale: 600))
        let composition = AVMutableVideoComposition()
        composition.renderSize = cropRect.size
        composition.frameDuration = CMTime(value: 1, timescale: 30)
        let instruction = AVMutableVideoCompositionInstruction()
        instruction.timeRange = CMTimeRange(start: .zero, duration: length)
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
            return .failed
        }
        session.videoComposition = composition
        session.timeRange = CMTimeRange(start: .zero, duration: length)
        session.fileLengthLimit = Int64(ArtworkLimits.motionBytes)
        session.shouldOptimizeForNetworkUse = false
        let staged = output.deletingLastPathComponent().appendingPathComponent("crop_\(UUID().uuidString).mp4")
        do {
            try await session.export(to: staged, as: .mp4)
        } catch {
            try? FileManager.default.removeItem(at: staged)
            return .failed
        }
        if (try? FileManager.default.moveItem(at: staged, to: output)) == nil {
            try? FileManager.default.removeItem(at: staged)
        }
        return FileManager.default.fileExists(atPath: output.path) ? .cropped(output) : .failed
    }

    nonisolated private static func pruneCache(in folder: URL) {
        FolderTrim.trim(folder, limit: ArtworkLimits.motionCacheBytes)
    }
}
