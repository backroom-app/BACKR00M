import TrackerKit
import Combine
import Foundation
import os

@MainActor
final class ModuleRegistry: ObservableObject {
    static let shared = ModuleRegistry()

    @Published private(set) var installed: [ModuleInfo] = []
    @Published private(set) var isBusy = false
    @Published private(set) var lastError: String?
    @Published private(set) var failedToLoad: [FailedModule] = []

    struct FailedModule: Identifiable, Sendable {
        var id: String { moduleID }
        let moduleID: String
        let url: String
        let reason: String
    }

    private let engine = ModuleEngine.shared
    private var storedScripts: [String: String] = [:]

    private static var scriptsFolder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Modules", isDirectory: true)
    }

    private static let recordsFile = SavedFile<[StoredRecord]>("Modules.json", format: .json)

    private struct StoredRecord: Codable, Sendable {
        let url: String
        let moduleID: String
        let installedAt: Date
        var enabled: Bool
    }

    private init() {}

    struct CatalogEntry: Identifiable, Hashable {
        var id: String { url.absoluteString }
        let name: String
        let kind: String
        let roles: [ModuleRole]
        let source: String
        let description: String
        let url: URL
        let verified: Bool
    }

    #if DEBUG
    static let catalog: [CatalogEntry] = [
        CatalogEntry(name: "YouTube Music Direct",
                     kind: "Source", roles: [.streaming],
                     source: "backroom-app/streaming (GitHub)",
                     description: "YouTube Music search with direct audio playback + download support.",
                     url: URL(string: ModuleMoves.youtubeMusicDirect)!,
                     verified: true),
        CatalogEntry(name: "Web Catalog",
                     kind: "Web", roles: [.catalog, .lyrics, .trackers],
                     source: "gliddd4/web-catalog (GitHub)",
                     description: "Catalog pages and API, synced lyrics + meanings, and community trackers in one module.",
                     url: URL(string: "https://raw.githubusercontent.com/gliddd4/web-catalog/main/modules/web.js")!,
                     verified: true),
    ]
    #else
    static let catalog: [CatalogEntry] = []
    #endif

    func warmUp() {
        guard installed.isEmpty else { return }
        let stored = loadRecords()
        for record in stored where ModuleMoves.blocked(url: record.url, moduleID: record.moduleID) {
            try? FileManager.default.removeItem(at: scriptURL(id: record.moduleID))
        }
        let records = stored.filter { !ModuleMoves.blocked(url: $0.url, moduleID: $0.moduleID) }.map { record in
            StoredRecord(url: ModuleMoves.current(record.url), moduleID: record.moduleID,
                         installedAt: record.installedAt, enabled: record.enabled)
        }
        if records.map(\.url) != stored.map(\.url) { saveRecords(records) }
        var failed: [FailedModule] = []
        for record in records {
            guard let script = loadScript(id: record.moduleID) else {
                failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                           reason: "Its file is missing. Remove it and add it again."))
                continue
            }
            do {
                let info = try engine.install(script: script, sourceURL: URL(string: record.url) ?? URL(string: "bundled://\(record.moduleID)")!)
                storedScripts[info.moduleID] = script
                installed.append(info)
            } catch {
                os_log(.error, "[Modules] warmUp failed for %{public}@: %{public}@",
                       record.url, error.localizedDescription)
                failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                           reason: error.localizedDescription))
            }
        }
        failedToLoad = failed
        applyTracker()
    }

    func installModule(from url: URL) async throws -> ModuleInfo {
        isBusy = true
        defer { isBusy = false }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let script = String(data: data, encoding: .utf8) else {
                throw ModuleError.loadFailed("Downloaded file isn't UTF-8 text.")
            }
            let info = try engine.install(script: script, sourceURL: url)
            guard !ModuleMoves.blocked(url: url.absoluteString, moduleID: info.moduleID) else {
                engine.remove(moduleID: info.moduleID)
                throw ModuleError.loadFailed("This module isn't available in Backroom.")
            }
            try? FileManager.default.createDirectory(at: Self.scriptsFolder,
                                                     withIntermediateDirectories: true)
            saveScript(info.moduleID, script)
            var records = loadRecords()
            records.removeAll { $0.moduleID == info.moduleID }
            records.append(StoredRecord(url: url.absoluteString, moduleID: info.moduleID,
                                        installedAt: Date(), enabled: true))
            saveRecords(records)
            if !installed.contains(where: { $0.moduleID == info.moduleID }) {
                installed.append(info)
            }
            applyTracker()
            lastError = nil
            return info
        } catch {
            lastError = "Install failed: \(error.localizedDescription)"
            throw error
        }
    }

    func uninstall(moduleID: String) {
        engine.remove(moduleID: moduleID)
        storedScripts[moduleID] = nil
        try? FileManager.default.removeItem(at: scriptURL(id: moduleID))
        var records = loadRecords()
        records.removeAll { $0.moduleID == moduleID }
        saveRecords(records)
        installed.removeAll { $0.moduleID == moduleID }
        failedToLoad.removeAll { $0.moduleID == moduleID }
        ModuleRoles.forget(moduleID)
        streamCache = streamCache.filter { !$0.key.hasPrefix("\(moduleID):") }
        cappedModules.remove(moduleID)
        applyTracker()
    }

    func addModule(urlString: String) async throws -> ModuleInfo {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme == "https" else {
            throw ModuleError.loadFailed("Enter a valid https module URL.")
        }
        return try await installModule(from: url)
    }

    static let retiredModuleIDs: Set<String> = ["internet-archive-audio"]

    var lyricsSources: [ModuleInfo] { ModuleRoles.active(.lyrics, in: installed) }

    func lyricsSheets(_ query: [String: Any]) async -> [[String: Any]] {
        warmUp()
        var out: [[String: Any]] = []
        for module in lyricsSources {
            let sheets = try? await engine.callAny(moduleID: module.moduleID, method: "getLyrics", args: [query])
            out += sheets as? [[String: Any]] ?? []
        }
        return out
    }

    func rolesChanged() {
        applyTracker()
        objectWillChange.send()
    }

    private func applyTracker() {
        guard let module = ModuleRoles.active(.trackers, in: installed).first,
              let object = try? engine.moduleObject(module.moduleID) else {
            TrackerAPI.shared = TrackerAPI()
            TrackLinkResolver.linkResolver = nil
            return
        }
        func url(_ key: String) -> URL? {
            guard let value = object.objectForKeyedSubscript(key), value.isString else { return nil }
            return URL(string: value.toString())
        }
        TrackerAPI.shared = TrackerAPI(configuration: .init(
            trackerBaseURL: url("trackerBaseURL"),
            artistsCSVURL: url("artistsCSVURL"),
            assetsBaseURL: url("assetsBaseURL")))
        let id = module.moduleID
        TrackLinkResolver.linkResolver = { urls in await ModuleRegistry.shared.resolveLinks(moduleID: id, urls) }
    }

    func resolveLinks(moduleID: String, _ urls: [String]) async -> URL? {
        let resolved = try? await engine.callAny(moduleID: moduleID, method: "resolveLinks", args: [urls])
        return (resolved as? String).flatMap(URL.init(string:))
    }

    func webPage(_ path: String) async -> String? {
        await webCall("applePage", path)
    }

    func ampGet(_ pathAndQuery: String) async -> Data? {
        await webCall("ampGet", pathAndQuery).map { Data($0.utf8) }
    }

    private func webCall(_ method: String, _ arg: String) async -> String? {
        warmUp()
        for module in ModuleRoles.active(.catalog, in: installed) where module.hasCapability("web") {
            if let text = try? await engine.callAny(moduleID: module.moduleID, method: method, args: [arg]) as? String,
               !text.isEmpty { return text }
        }
        return nil
    }

    func artistBio(_ name: String) async -> String? {
        warmUp()
        for module in ModuleRoles.active(.catalog, in: installed) where module.hasCapability("artistBio") {
            if let bio = try? await engine.callAny(moduleID: module.moduleID, method: "getArtistBio",
                                                   args: [["name": name]]) as? String,
               !bio.isEmpty { return bio }
        }
        return nil
    }

    func meanings(_ query: [String: Any]) async -> [[String: Any]] {
        warmUp()
        for module in lyricsSources {
            let found = try? await engine.callAny(moduleID: module.moduleID, method: "getMeanings", args: [query])
            if let rows = found as? [[String: Any]], !rows.isEmpty { return rows }
        }
        return []
    }

    var searchSources: [ModuleInfo] {
        ModuleRoles.active(.streaming, in: installed).filter { !Self.retiredModuleIDs.contains($0.moduleID) }
    }

    static let preferredPlaybackIDs = [
        "youtube-music-direct",
        "youtube-music",
        "ytm-instant",
    ]

    var playbackSource: ModuleInfo? {
        if ModuleRoles.hasOrder(.streaming), let top = searchSources.first { return top }
        for id in Self.preferredPlaybackIDs {
            if let module = searchSources.first(where: { $0.moduleID == id }) { return module }
        }
        return searchSources.first { Self.isYouTubeShaped($0.moduleID) }
            ?? searchSources.first
    }

    static func isYouTubeShaped(_ moduleID: String) -> Bool {
        let id = moduleID.lowercased()
        return id.contains("youtube") || id.contains("ytm")
    }

    func isPlaybackSource(moduleID: String) -> Bool {
        Self.preferredPlaybackIDs.contains(moduleID) || Self.isYouTubeShaped(moduleID)
    }

    func search(query: String, module: ModuleInfo, limit: Int = 25) async throws -> [MediaItem] {
        let tracks = try await engine.searchTracks(moduleID: module.moduleID,
                                                   query: query, limit: limit)
        return tracks.map { mediaItem(from: $0, moduleID: module.moduleID) }
    }

    func mediaItem(from track: ModuleTrack, moduleID: String) -> MediaItem {
        MediaItem(
            id: "module.\(moduleID):\(track.id)",
            title: track.title,
            artistName: track.artistName,
            albumTitle: track.albumTitle,
            albumArtistName: track.albumArtistName,
            duration: track.duration,
            artworkURL: track.artworkURL,
            source: .moduleTrack(moduleID: moduleID, trackID: track.id)
        )
    }

    func resolvePlaybackURL(for item: MediaItem) async throws -> URL {
        guard case .moduleTrack(let moduleID, let trackID) = item.source else {
            throw PlaybackCoordinator.PlaybackError(reason: "Not a module track.")
        }
        if !engine.isInstalled(moduleID) {
            warmUp()
        }
        if let cached = streamCache["\(moduleID):\(trackID)"] {
            return cached
        }
        let info = installed.first { $0.moduleID == moduleID }
        let quality = ModuleEngine.settingValue(moduleID: moduleID, key: "quality")
            ?? info?.settings.first { $0.key == "quality" }?.defaultValue
        if cappedModules.contains(moduleID),
           let download = try? await engine.downloadURL(moduleID: moduleID, trackID: trackID,
                                                        quality: quality),
           await StreamAssetLoader.servesWholeFile(download) {
            streamCache["\(moduleID):\(trackID)"] = download
            return download
        }
        let result = try await engine.streamURL(moduleID: moduleID, trackID: trackID,
                                                quality: quality)
        if let bitrate = result.bitrate {
            os_log(.info, "[Stream] %{public}@ %{public}@ → %d bps (%{public}@)",
                   moduleID, trackID, bitrate, result.declaredQuality ?? "-")
        }
        let playable = await wholeFileURL(result.streamURL,
                                          moduleID: moduleID,
                                          trackID: trackID,
                                          quality: quality)
        streamCache["\(moduleID):\(trackID)"] = playable
        return playable
    }

    /// The URL to hand the player.
    ///
    /// A module's *stream* URL is not always one the CDN will serve in full:
    /// YouTube's audio-only DASH URLs now answer 403 to every byte past their
    /// first MiB (see `StreamAssetLoader`), which is half a song at best and a
    /// stall at worst. The module's *download* URL — the progressive muxed
    /// file — serves its whole length, so it is tried when the stream URL fails
    /// the last-byte check. That file carries video the app never shows, so it
    /// stays a fallback rather than the first choice.
    private func wholeFileURL(_ stream: URL,
                              moduleID: String,
                              trackID: String,
                              quality: String?) async -> URL {
        let fallback = Task { @MainActor [engine] () -> URL? in
            guard let download = try? await engine.downloadURL(moduleID: moduleID,
                                                                trackID: trackID,
                                                                quality: quality),
                  await StreamAssetLoader.servesWholeFile(download) else { return nil }
            return download
        }
        if await StreamAssetLoader.servesWholeFile(stream) {
            fallback.cancel()
            cappedModules.remove(moduleID)
            return stream
        }
        if let download = await fallback.value {
            cappedModules.insert(moduleID)
            os_log(.info, "[Stream] %{public}@ capped by the CDN — falling back to the module's whole-file URL",
                   trackID)
            return download
        }
        return stream
    }

    private var streamCache: [String: URL] = [:]
    private var cappedModules: Set<String> = []

    func clearStreamCache() {
        streamCache.removeAll()
    }

    private func loadRecords() -> [StoredRecord] {
        Self.recordsFile.value ?? []
    }

    private func saveRecords(_ records: [StoredRecord]) {
        Self.recordsFile.save(records)
    }

    private func scriptURL(id: String) -> URL {
        Self.scriptsFolder.appendingPathComponent("\(id).js")
    }

    private func saveScript(_ id: String, _ script: String) {
        storedScripts[id] = script
        try? script.write(to: scriptURL(id: id), atomically: true, encoding: .utf8)
    }

    private func loadScript(id: String) -> String? {
        try? String(contentsOf: scriptURL(id: id), encoding: .utf8)
    }
}
