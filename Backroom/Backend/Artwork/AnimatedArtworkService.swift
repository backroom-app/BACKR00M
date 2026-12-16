import AVFoundation
import Foundation
import MediaPlayer
import OSLog

@MainActor
final class AnimatedArtworkService {
    static let shared = AnimatedArtworkService()

    private static let log = Logger(subsystem: "backroom",
                                    category: "AnimatedArtwork")

    private var artworkKey: String = ""
    private var artworkName = ""
    private var artworkShown: ArtworkLimits.MotionShown?
    private var artwork: MPMediaItemAnimatedArtwork?
    private var localVideoURL: URL? {
        didSet { Self.keepShown([localVideoURL, pinnedArtwork?.file]) }
    }
    private struct AlbumLinkKey: StoreKey {
        let raw: String

        init(storeID: String) {
            raw = "id:\(storeID)"
        }

        init(album: String, artist: String) {
            raw = "\(album) \(artist)"
        }

        var fileName: String {
            Hashing.sha256Hex(raw)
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

    nonisolated static var motionFolder: URL { cacheFolder }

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
    private var pinnedArtwork: (key: String, artwork: MPMediaItemAnimatedArtwork, file: URL)? {
        didSet { Self.keepShown([localVideoURL, pinnedArtwork?.file]) }
    }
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
        return artworkKey == track.id || showsAlbum(of: track) ? artwork : nil
    }

    func motionAssetURL(for track: MediaItem) -> URL? {
        artworkKey == track.id || showsAlbum(of: track) ? localVideoURL : nil
    }

    private func showsAlbum(of track: MediaItem) -> Bool {
        artwork != nil
            && artworkShown?.shows(album: Self.albumKey(for: track), address: track.artworkURL?.absoluteString, storeID: track.appleStoreID,
                                   knownAlbumID: knownAppleAlbumID(for: track)) == true
    }

    private func knownAppleAlbumID(for track: MediaItem) -> String? {
        if let storeID = track.appleStoreID { return appleAlbums.peek(AlbumLinkKey(storeID: storeID)).value }
        guard let album = track.albumTitle, !album.isEmpty else { return nil }
        return appleAlbums.peek(AlbumLinkKey(album: album, artist: track.artistName)).value
    }

    private func showing(_ target: MediaItem, albumID: String) {
        var shown = artworkShown.flatMap { $0.albumID == albumID ? $0 : nil } ?? ArtworkLimits.MotionShown(albumID: albumID)
        shown.add(album: Self.albumKey(for: target), address: target.artworkURL?.absoluteString, storeID: target.appleStoreID)
        artworkShown = shown
    }

    private static var motionType: String {
        PlaybackCoordinator.preferredAnimatedArtworkKey == PlaybackCoordinator.animated3x4Key ? "tall" : "square"
    }

    private static func albumKey(for track: MediaItem) -> String? {
        let type = motionType
        return ArtworkLimits.motionAlbumKey(album: track.albumTitle, artist: track.coverArtist, type: type)
    }

    private func keep(_ target: MediaItem, artwork current: MPMediaItemAnimatedArtwork, file: URL) {
        artworkKey = target.id
        if pinEnabled, effectiveTrackOverride != nil {
            pinnedArtwork = (key: target.id, artwork: current, file: file)
        }
        Self.markUsedOnce(file)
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
        if pinEnabled, let choice = effectiveTrackOverride, let pinned = pinnedArtwork, pinned.key == choice.id,
           FileManager.default.fileExists(atPath: pinned.file.path) {
            Self.markUsedOnce(pinned.file)
            return
        }
        if let current = artwork, let local = localVideoURL, target.id == artworkKey || showsAlbum(of: target),
           FileManager.default.fileExists(atPath: local.path) {
            keep(target, artwork: current, file: local)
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
        guard let module = artworkModule() else {
            clear()
            Self.log.info("no artwork module available")
            return
        }
        guard let albumID = await resolveAppleAlbumID(for: target) else {
            clear()
            Self.log.info("no Apple album for \"\(target.title, privacy: .private)\"")
            return
        }

        let type = Self.motionType
        let aspect = type == "tall" ? 0.75 : 1.0
        let name = "\(albumID)_\(type)"
        if name == artworkName, let current = artwork, let local = localVideoURL,
           FileManager.default.fileExists(atPath: local.path) {
            keep(target, artwork: current, file: local)
            showing(target, albumID: albumID)
            return
        }
        clear()
        let misses = ArtworkLimits.motionMissKeys(albumID: albumID, album: target.albumTitle,
                                                  artist: target.coverArtist, type: type)
        guard let local = await resolvedMotion(named: name, aspect: aspect, module: module, albumID: albumID,
                                               type: type, misses: misses) else {
            Self.log.info("album \(albumID) has no motion asset")
            return
        }
        let preview = await ArtworkLoader.uiImage(from: target.artworkURL)
        guard Self.serves(module.moduleID) else { return }
        Self.log.info("ready: album \(albumID) \(type) -> \(local.lastPathComponent, privacy: .private)")
        artworkKey = target.id
        artworkName = name
        showing(target, albumID: albumID)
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
    private static let motionOwnersKey = "AMRMotionOwners.v1"
    private static var enabled: Bool {
        PlaybackCoordinator.preferredAnimatedArtworkKey != nil
    }
    private var noMotion = AnimatedArtworkService.freshMisses()
    private let refusals = Store<String, Bool>(StorePolicy(
        name: "MotionRefusals",
        version: 1,
        memoryLimit: 200,
        isFresh: { _, age in age < ArtworkLimits.motionRefusalSeconds },
        discardAfter: ArtworkLimits.motionRefusalSeconds
    ))

    private func recentlyMissed(_ keys: [String]) async -> Bool {
        let now = Date()
        for key in keys {
            if !noMotion.mayTry(key, now: now) { return true }
            await refusals.restore(key)
            if case .fresh = refusals.peek(key) { return true }
        }
        return false
    }

    private func remember(_ keys: [String], refused: Bool) {
        for key in keys {
            if refused {
                refusals.put(true, for: key)
            } else {
                noMotion.missed(key, now: Date())
            }
        }
    }

    private func askModule(_ module: ModuleInfo, albumID: String, type: String) async -> URL? {
        let moduleID = module.moduleID
        return try? await Work.deadline(.seconds(ArtworkLimits.motionCallSeconds)) { @MainActor in
            let result = try await ModuleEngine.shared.callAny(
                moduleID: moduleID, method: "getAnimatedArtwork", args: [albumID, "us", type])
            let hosts = ModuleEngine.shared.reachableHosts(moduleID)
            return result.flatMap(Self.videoURL(in:)).flatMap { ModuleHosts.handsBack($0, hosts: hosts) ? $0 : nil }
        }
    }

    private func resolvedMotion(named name: String, aspect: CGFloat, module: ModuleInfo, albumID: String,
                                type: String, misses: [String]) async -> URL? {
        if let saved = await Self.checkedMotion(name) {
            Self.markUsedOnce(saved)
            return saved
        }
        if await recentlyMissed(misses) { return nil }
        let wifiOnly = ModSettings.shared.preloadWifiOnly
        guard NetworkPath.mayPreload(wifiOnly: wifiOnly), NetworkPath.isConstrained != true else { return nil }
        guard let remote = await askModule(module, albumID: albumID, type: type) else {
            if Task.isCancelled { return nil }
            remember(misses, refused: false)
            return nil
        }
        switch await Self.sharedSave(remote, aspect: aspect, name: name, wifiOnly: wifiOnly, moduleID: module.moduleID) {
        case .file(let local):
            guard Self.serves(module.moduleID) else { return nil }
            return local
        case .refused: remember(misses, refused: true)
        case .failed: remember(misses, refused: false)
        }
        Self.log.error("could not save \(remote.absoluteString, privacy: .private)")
        return nil
    }

    private static func serves(_ moduleID: String) -> Bool {
        ModuleRegistry.shared.installed.contains { $0.moduleID == moduleID }
    }

    private static func claim(_ name: String, by moduleID: String) -> Bool {
        guard serves(moduleID) else { return false }
        own(name, by: moduleID)
        return true
    }

    private static func own(_ name: String, by moduleID: String) {
        var owners = FileDefaults.shared.dictionary(forKey: motionOwnersKey) as? [String: String] ?? [:]
        guard owners[name] != moduleID else { return }
        owners[name] = moduleID
        FileDefaults.shared.set(owners, forKey: motionOwnersKey)
    }

    func forget(moduleID: String, servedMotion: Bool?) {
        let registry = ModuleRegistry.shared
        let others = registry.installed.contains { $0.moduleID != moduleID && $0.hasCapability("animatedArtwork") }
            || registry.failedToLoad.contains { $0.moduleID != moduleID }
        let left = ArtworkLimits.motionLeft(forgetting: moduleID, servedMotion: servedMotion,
                                            owners: FileDefaults.shared.dictionary(forKey: Self.motionOwnersKey) as? [String: String] ?? [:],
                                            albums: FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String] ?? [:],
                                            othersServeMotion: others)
        if servedMotion != false || left.changes { forgetMisses() }
        guard left.changes else { return }
        FileDefaults.shared.set(left.owners, forKey: Self.motionOwnersKey)
        FileDefaults.shared.set(left.albums, forKey: Self.albumMotionKey)
        let shown = [localVideoURL, pinnedArtwork?.file].compactMap { $0 }
        if shown.contains(where: { Self.motionName($0).map(left.removes) ?? false }) {
            clear()
            pinnedArtwork = nil
            MusicBackend.shared.player.republishNowPlaying()
        }
        Work.later(.utility) { Self.removeMotionFiles(left) }
    }

    nonisolated private static func freshMisses() -> CacheMisses {
        CacheMisses(firstWait: ArtworkLimits.motionMissSeconds, longestWait: ArtworkLimits.motionMissSeconds)
    }

    func forgetMisses() {
        noMotion = Self.freshMisses()
        refusals.invalidateAll()
    }

    nonisolated private static func motionName(_ file: URL) -> String? {
        guard file.pathExtension == "mp4" else { return nil }
        let stem = file.deletingPathExtension().lastPathComponent
        for prefix in [checkedPrefix, uncheckedPrefix] where stem.hasPrefix(prefix) {
            return String(stem.dropFirst(prefix.count))
        }
        return nil
    }

    nonisolated private static func removeMotionFiles(_ left: ArtworkLimits.MotionLeft) {
        let files = (try? FileManager.default.contentsOfDirectory(at: cacheFolder, includingPropertiesForKeys: nil)) ?? []
        for file in files {
            guard let name = motionName(file), left.removes(name) else { continue }
            try? FileManager.default.removeItem(at: file)
        }
    }

    func cachedAlbumMotionVideo(albumTitle: String, artist: String, type: String = "square") -> URL? {
        guard Self.enabled,
              let id = (FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String])?[
                "\(albumTitle.lowercased())|\(artist.lowercased())"] else { return nil }
        let file = Self.motionFile("\(id)_\(type)")
        guard FileManager.default.fileExists(atPath: file.path) else { return nil }
        Self.markUsedOnce(file)
        return file
    }

    nonisolated private static func markUsed(_ file: URL) {
        try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: file.path)
    }

    nonisolated private static let usedThisSession = Locked<Set<String>>([])
    nonisolated private static let shown = Locked<Set<String>>([])

    private static func keepShown(_ files: [URL?]) {
        shown.set(Set(files.compactMap { $0?.lastPathComponent }))
    }

    nonisolated private static func isShown(_ file: URL) -> Bool {
        shown.withLock { $0.contains(file.lastPathComponent) }
    }

    nonisolated private static func markUsedOnce(_ file: URL) {
        guard usedThisSession.withLock({ $0.insert(file.lastPathComponent).inserted }) else { return }
        Work.later(.utility) { markUsed(file) }
    }

    nonisolated private static let motionChecks = Locked<[String: Task<URL?, Never>]>([:])

    nonisolated static func checkedMotion(_ name: String) async -> URL? {
        let checked = motionFile(name)
        if FileManager.default.fileExists(atPath: checked.path) { return checked }
        let unchecked = motionFile(name, checked: false)
        guard FileManager.default.fileExists(atPath: unchecked.path) else { return nil }
        let check = motionChecks.withLock { running -> Task<URL?, Never> in
            if let check = running[name] { return check }
            let check = Task<URL?, Never> {
                let fits = await Work.background(.utility) { Self.hasVideoTrack(unchecked, in: cacheFolder) }
                if fits, (try? FileManager.default.moveItem(at: unchecked, to: checked)) != nil { return checked }
                try? FileManager.default.removeItem(at: unchecked)
                return FileManager.default.fileExists(atPath: checked.path) ? checked : nil
            }
            running[name] = check
            return check
        }
        let found = await check.value
        motionChecks.withLock { running in
            if running[name] == check { running[name] = nil }
        }
        return found
    }

    nonisolated static func sweepMotionFiles() async {
        let folder = cacheFolder
        pruneCache(in: folder)
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.pathExtension == "mp4" {
            let stem = file.deletingPathExtension().lastPathComponent
            guard stem.hasPrefix(uncheckedPrefix) else { continue }
            let name = String(stem.dropFirst(uncheckedPrefix.count))
            if FileManager.default.fileExists(atPath: motionFile(name).path) {
                try? FileManager.default.removeItem(at: file)
                continue
            }
            _ = await checkedMotion(name)
        }
        let left = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        let present = Set(left.compactMap(motionName))
        await keepOwners(of: present)
    }

    private static func keepOwners(of present: Set<String>) {
        let owners = FileDefaults.shared.dictionary(forKey: motionOwnersKey) as? [String: String] ?? [:]
        let kept = owners.filter { present.contains($0.key) || FileManager.default.fileExists(atPath: motionFile($0.key).path) }
        guard kept.count != owners.count else { return }
        FileDefaults.shared.set(kept, forKey: motionOwnersKey)
    }

    func albumMotionVideo(albumTitle: String, artist: String, type: String = "square",
                          storeID: String? = nil) async -> URL? {
        guard Self.enabled else { return nil }
        let key = "\(albumTitle.lowercased())|\(artist.lowercased())"
        let saved = FileDefaults.shared.dictionary(forKey: Self.albumMotionKey) as? [String: String] ?? [:]
        if let id = saved[key], let file = await Self.checkedMotion("\(id)_\(type)") {
            Self.markUsedOnce(file)
            return file
        }
        let titleMisses = ArtworkLimits.motionMissKeys(albumID: nil, album: albumTitle, artist: artist, type: type)
        if await recentlyMissed(titleMisses) { return nil }
        guard let module = artworkModule() else {
            remember(titleMisses, refused: false)
            return nil
        }
        var albumID: String?
        if let storeID { albumID = await resolveAppleAlbumID(storeID: storeID) }
        if albumID == nil { albumID = await resolveAppleAlbumID(album: albumTitle, artist: artist) }
        guard let albumID else {
            if Task.isCancelled { return nil }
            remember(titleMisses, refused: false)
            return nil
        }
        let misses = ArtworkLimits.motionMissKeys(albumID: albumID, album: albumTitle, artist: artist, type: type)
        guard let local = await resolvedMotion(named: "\(albumID)_\(type)", aspect: type == "tall" ? 0.75 : 1.0,
                                               module: module, albumID: albumID, type: type, misses: misses) else {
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
        artworkName = ""
        artworkShown = nil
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
        let key = AlbumLinkKey(storeID: storeID)
        return try? await appleAlbums.value(key) { _ in
            let results = try await ITunesProvider.results(.lookup, ["id": storeID, "country": "us"], what: "album link")
            guard let id = results.first?["collectionId"].map({ "\($0)" }) else { throw AlbumLinkMiss() }
            return id
        }
    }

    func appleAlbumID(album: String, artist: String) async -> String? {
        await resolveAppleAlbumID(album: album, artist: artist)
    }

    private func resolveAppleAlbumID(album albumTitle: String, artist artistName: String) async -> String? {
        let key = AlbumLinkKey(album: albumTitle, artist: artistName)
        let term = key.raw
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

    private enum Saved: Sendable {
        case file(URL)
        case refused
        case failed
    }

    private enum CropOutcome {
        case notNeeded
        case failed
        case cropped(URL, made: Bool)
    }

    private struct SaveJob {
        let job: Task<Saved, Never>
        var waiting: Int
    }

    nonisolated private static let saving = Locked<[String: SaveJob]>([:])

    nonisolated private static func sharedSave(_ remote: URL, aspect: CGFloat, name: String, wifiOnly: Bool, moduleID: String) async -> Saved {
        let job = saving.withLock { running -> Task<Saved, Never> in
            if let shared = running[name] {
                running[name]?.waiting += 1
                return shared.job
            }
            let job = Task { await localizeVideo(remote, aspect: aspect, name: name, wifiOnly: wifiOnly, moduleID: moduleID) }
            running[name] = SaveJob(job: job, waiting: 1)
            return job
        }
        let saved = await Work.value(of: job, within: .seconds(ArtworkLimits.motionSaveSeconds))
        let alone = saving.withLock { running -> Bool in
            guard let shared = running[name], shared.job == job else { return true }
            guard shared.waiting > 1 else {
                running[name] = nil
                return true
            }
            running[name]?.waiting -= 1
            return false
        }
        guard let saved else {
            if alone { job.cancel() }
            return .failed
        }
        return saved
    }

    /// The result is cached at a path derived from the album and aspect, because
    /// the system re-requests these assets and the API asks for them to come
    /// back quickly.
    nonisolated private static func localizeVideo(_ remote: URL, aspect: CGFloat, name: String, wifiOnly: Bool, moduleID: String) async -> Saved {
        let folder = cacheFolder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let final = motionFile(name)
        if let cached = await checkedMotion(name) {
            markUsedOnce(cached)
            return .file(cached)
        }

        let movie: Data
        switch await movieData(remote, aspect: aspect, wifiOnly: wifiOnly) {
        case .data(let data): movie = data
        case .refused: return Task.isCancelled ? .failed : .refused
        case .failed: return .failed
        }
        let scratch = FileManager.default.temporaryDirectory.appendingPathComponent("scratch_\(UUID().uuidString).mp4")
        do {
            try movie.write(to: scratch, options: .atomic)
        } catch {
            return .failed
        }
        guard hasVideoTrack(scratch, in: FileManager.default.temporaryDirectory) else {
            try? FileManager.default.removeItem(at: scratch)
            return .refused
        }
        guard FolderTrim.makeRoom(for: movie.count, in: folder, limit: ArtworkLimits.motionCacheBytes, keeping: isShown) else {
            try? FileManager.default.removeItem(at: scratch)
            return .failed
        }

        var made = false
        let saved: Saved
        switch await crop(scratch, in: FileManager.default.temporaryDirectory, aspect: aspect, output: final) {
        case .cropped(let cropped, let moved):
            made = moved
            saved = .file(cropped)
        case .failed:
            saved = .failed
        case .notNeeded:
            made = (try? FileManager.default.moveItem(at: scratch, to: final)) != nil
            saved = FileManager.default.fileExists(atPath: final.path) ? .file(final) : .failed
        }
        try? FileManager.default.removeItem(at: scratch)
        pruneCache(in: folder)
        guard case .file(let file) = saved else { return saved }
        guard await claim(name, by: moduleID) else {
            if made { try? FileManager.default.removeItem(at: file) }
            return .failed
        }
        return saved
    }

    nonisolated private static func movieData(_ remote: URL, aspect: CGFloat, wifiOnly: Bool) async -> ArtworkLimits.Outcome {
        guard ArtworkLimits.isMotionAddress(remote) else { return .refused }
        var reads = ArtworkLimits.MotionReads(wifiOnly: wifiOnly)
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
        var request = URLRequest(url: url)
        request.allowsConstrainedNetworkAccess = false
        request.allowsExpensiveNetworkAccess = !reads.wifiOnly
        let outcome = await ArtworkDownload.outcome(for: request, limit: reads.limit(playlist: playlist), onlyTooBigRefused: true, within: nil)
        guard let data = outcome.data else { return outcome }
        guard reads.took(data.count) else { return .refused }
        guard !data.isEmpty else { return .failed }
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
        return nil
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

    nonisolated private static func hasVideoTrack(_ file: URL, in folder: URL) -> Bool {
        guard AddressCheck.isFile(file, inside: folder) else { return false }
        let asset = AVURLAsset(url: file)
        guard let track = asset.tracks(withMediaType: .video).first,
              ArtworkLimits.isMotionLength(seconds: CMTimeGetSeconds(asset.duration)) else {
            return false
        }
        let size = track.naturalSize
        return ArtworkLimits.isMotionVideo(width: Double(size.width), height: Double(size.height))
    }

    nonisolated private static func crop(_ file: URL, in folder: URL, aspect: CGFloat, output: URL) async -> CropOutcome {
        guard AddressCheck.isFile(file, inside: folder) else { return .failed }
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

        let limit = CMTime(seconds: ArtworkLimits.motionSeconds, preferredTimescale: 600)
        let length = ArtworkLimits.isKnownLength(seconds: CMTimeGetSeconds(asset.duration)) ? CMTimeMinimum(asset.duration, limit) : limit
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
        let moved = (try? FileManager.default.moveItem(at: staged, to: output)) != nil
        if !moved { try? FileManager.default.removeItem(at: staged) }
        return FileManager.default.fileExists(atPath: output.path) ? .cropped(output, made: moved) : .failed
    }

    nonisolated private static func pruneCache(in folder: URL) {
        FolderTrim.trim(folder, limit: ArtworkLimits.motionCacheBytes, keeping: isShown)
    }
}
