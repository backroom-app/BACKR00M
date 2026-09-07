import Combine
import Foundation
import os

/// Owns the module catalog + installed modules for the app: fetching module
/// scripts, keeping them on disk, loading them into `ModuleEngine`, and
/// exposing the consumers (Search → stream, animated artwork).
///
/// The catalog ships with the plaintext modules verified open-source in the
/// community (module index.json mirrors + GitHub); users can also add any
/// `.8spine`/module JS URL.
@MainActor
final class ModuleRegistry: ObservableObject {
    static let shared = ModuleRegistry()

    @Published private(set) var installed: [ModuleInfo] = []
    @Published private(set) var isBusy = false
    @Published private(set) var lastError: String?

    private let engine = ModuleEngine.shared
    private var storedScripts: [String: String] = [:] // moduleID -> script text

    private static var scriptsFolder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Modules", isDirectory: true)
    }

    /// User-visible record (Documents root, alongside the DB files).
    private static var recordsURL: URL {
        DatabaseStore.folder.appendingPathComponent("Modules.json")
    }

    private struct StoredRecord: Codable {
        let url: String
        let moduleID: String // real engine id, known after first install
        let installedAt: Date
        var enabled: Bool
    }

    private init() {}

    // MARK: - Catalog (verified plaintext modules)

    /// Open, plaintext modules verified by fetching + reading each file. Kept
    /// as suggestions — nothing is installed until the user taps Install.
    struct CatalogEntry: Identifiable, Hashable {
        var id: String { url.absoluteString }
        let name: String
        let kind: String // "Source" or "Artwork"
        let source: String
        let description: String
        let url: URL
        /// Hand-verified reachable + plaintext at the time it was added.
        /// Community/user-added URLs never carry this flag.
        let verified: Bool
    }

    static let catalog: [CatalogEntry] = [
        CatalogEntry(name: "Apple Music Animated (Web Scraper)",
                     kind: "Artwork",
                     source: "8SPINE module library (official)",
                     description: "Animated Apple Music album + artist artwork (editorialVideo motion) for the lock screen and Now Playing.",
                     url: URL(string: "https://8spine-modules.vercel.app/artworks-modules/apple_music_animated.8spine")!,
                     verified: true),
        CatalogEntry(name: "Internet Archive Audio",
                     kind: "Source",
                     source: "sevenmomoco/8spine-modules (GitHub)",
                     description: "Search + stream public-domain audio from archive.org. Clean, no account.",
                     url: URL(string: "https://raw.githubusercontent.com/sevenmomoco/8spine-modules/main/ia-module.js")!,
                     verified: true),
        CatalogEntry(name: "Qobuz (Squid.wtf)",
                     kind: "Source",
                     source: "Jawsh777/8spine-modules (GitHub)",
                     description: "Qobuz search + lossless streams via squid.wtf. Declares a quality setting (Lossy/Lossless).",
                     url: URL(string: "https://raw.githubusercontent.com/Jawsh777/8spine-modules/main/dist/qobuz.8spine")!,
                     verified: true),
        CatalogEntry(name: "Cerberus",
                     kind: "Source",
                     source: "Jawsh777/8spine-modules (GitHub)",
                     description: "Search + stream source from the open Jawsh777 module set.",
                     url: URL(string: "https://raw.githubusercontent.com/Jawsh777/8spine-modules/main/dist/cerberus.8spine")!,
                     verified: true),
        CatalogEntry(name: "TorBox (Torrent / Usenet)",
                     kind: "Source",
                     source: "Jawsh777/8spine-modules (GitHub)",
                     description: "Debrid search + streaming. Requires a TorBox account.",
                     url: URL(string: "https://raw.githubusercontent.com/Jawsh777/8spine-modules/main/dist/torbox.8spine")!,
                     verified: true),
        CatalogEntry(name: "YouTube Music Direct",
                     kind: "Source",
                     source: "nvmindl/8spine-ytmusic (GitHub)",
                     description: "YouTube Music search with direct audio playback + download support.",
                     url: URL(string: "https://raw.githubusercontent.com/nvmindl/8spine-ytmusic/main/modules/youtubeMusicDirect.8spine")!,
                     verified: true),
        CatalogEntry(name: "SpotiFLAC Bridge — MusicDL",
                     kind: "Source",
                     source: "meskrebooted/8spine-modules (GitHub)",
                     description: "Search/stream via musicdl with getAlbum + getArtist support.",
                     url: URL(string: "https://raw.githubusercontent.com/meskrebooted/8spine-modules/main/musicdl/musicdl_stream.8spine")!,
                     verified: true),
        CatalogEntry(name: "Invidious (YouTube)",
                     kind: "Source",
                     source: "Tootzie047/8spine-modules (GitHub)",
                     description: "YouTube search/stream through Invidious instances.",
                     url: URL(string: "https://raw.githubusercontent.com/Tootzie047/8spine-modules/main/eclipse-invidious.js")!,
                     verified: true),
        CatalogEntry(name: "All-In-One (Cyrus / Ricky)",
                     kind: "Source",
                     source: "improved-all-in-one.cyrusna29.workers.dev",
                     description: "HiFi, SoundCloud, Internet Archive, Podcasts, Audiobooks and Radio in one module. Quality + fallback settings, getAlbum/getArtist.",
                     url: URL(string: "https://improved-all-in-one.cyrusna29.workers.dev/8spine.js")!,
                     verified: true),
        // Claudo (Tidal+Qobuz) and Qobuz-Tidal-Eclipse are known plaintext
        // community modules whose hosts were erroring (Cloudflare 1042/empty)
        // during verification — added once reachable again.
    ]

    // MARK: - Install lifecycle

    /// Load previously installed modules (scripts are on disk) into the
    /// engine. Called lazily — first time the Modules UI or search asks.
    func warmUp() {
        guard installed.isEmpty else { return }
        for record in loadRecords() {
            guard let script = loadScript(id: record.moduleID) else { continue }
            do {
                let info = try engine.install(script: script, sourceURL: URL(string: record.url)!)
                storedScripts[info.moduleID] = script
                installed.append(info)
            } catch {
                os_log(.error, "[Modules] warmUp failed for %{public}@: %{public}@",
                       record.url, error.localizedDescription)
            }
        }
    }

    /// Fetch + install a module from a URL. Persists the script and record so
    /// relaunch rehydrates without the network.
    func installModule(from url: URL) async throws -> ModuleInfo {
        isBusy = true
        defer { isBusy = false }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let script = String(data: data, encoding: .utf8) else {
                throw ModuleError.loadFailed("Downloaded file isn't UTF-8 text.")
            }
            let info = try engine.install(script: script, sourceURL: url)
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
    }

    /// Install by pasteable module URL; simple validation that it resolved.
    func addModule(urlString: String) async throws -> ModuleInfo {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme == "https" || url.scheme == "http" else {
            throw ModuleError.loadFailed("Enter a valid http(s) module URL.")
        }
        return try await installModule(from: url)
    }

    // MARK: - Search (source modules)

    /// Source modules the Search tab offers (any module with a search
    /// capability — modules whose strict install check required `searchTracks`).
    var searchSources: [ModuleInfo] {
        installed.filter { $0.hasCapability("search") }
    }

    func search(query: String, module: ModuleInfo, limit: Int = 25) async throws -> [MediaItem] {
        let result = try await engine.searchTracks(moduleID: module.moduleID,
                                                   query: query, limit: limit)
        return result.tracks.map { mediaItem(from: $0, moduleID: module.moduleID) }
    }

    /// A module search hit mapped into the app's MediaItem. Stream URLs are
    /// resolved lazily at playback (see `resolvePlaybackURL`).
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

    // MARK: - Playback

    /// Given a module-backed MediaItem, ask its module for the playable URL.
    /// Resolved URLs are cached per (module, track) — modules are queried once
    /// per track per session (their stream URLs are stable short-term).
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
        let quality = info?.settings.first { $0.key == "quality" }?.defaultValue
        let result = try await engine.streamURL(moduleID: moduleID, trackID: trackID,
                                                quality: quality)
        streamCache["\(moduleID):\(trackID)"] = result.streamURL
        return result.streamURL
    }

    private var streamCache: [String: URL] = [:]

    func clearStreamCache() {
        streamCache.removeAll()
    }

    // MARK: - Persistence helpers

    private func loadRecords() -> [StoredRecord] {
        guard let data = try? Data(contentsOf: Self.recordsURL),
              let records = try? JSONDecoder().decode([StoredRecord].self, from: data) else {
            return []
        }
        return records
    }

    private func saveRecords(_ records: [StoredRecord]) {
        if let data = try? JSONEncoder().encode(records) {
            try? data.write(to: Self.recordsURL, options: .atomic)
        }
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
