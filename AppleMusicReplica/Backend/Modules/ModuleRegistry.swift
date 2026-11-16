import TrackerKit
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

    /// Modules offered in the Modules screen. Every entry here was checked
    /// against its live backend, not just its download URL — a module file can
    /// keep returning 200 long after the service it talks to has gone. The
    /// five community sources that used to be listed here (Qobuz via
    /// squid.wtf, Cerberus, SpotiFLAC Bridge/MusicDL, Invidious and
    /// All-In-One) all failed that check and were removed:
    ///
    /// * squid.wtf no longer resolves at all.
    /// * Cerberus races ~23 endpoints; all of them return either a DNS failure,
    ///   a "Technical Problems" page, a redirect to nowhere, or a Tidal token
    ///   refusal (401 from auth.tidal.com).
    /// * musicdl returns 404 on every path it exposes.
    /// * Invidious only 303s to an HTML "select an instance" page — there is
    ///   no API behind it any more.
    /// * All-In-One's download URL is itself 404.
    ///
    /// What is left is what actually works: the artwork module, the YouTube
    /// playback module, and TorBox (account-gated but alive — not dead, just
    /// paid).
    ///
    /// There is deliberately no lyrics module here. The community lyrics
    /// modules (including `lrcib-lyrics`) are thin wrappers around
    /// lrclib.net, which `LyricsService` already calls directly — routing that
    /// through a downloadable script would add a failure mode and no data.
    // App Store builds pre-list no third-party modules either (same decision):
    // the catalog below is Debug-only; Release users add repos themselves.
    #if DEBUG
    static let catalog: [CatalogEntry] = [
        CatalogEntry(name: "Apple Music Animated (Web Scraper)",
                     kind: "Artwork",
                     source: "8SPINE module library (official)",
                     description: "Animated Apple Music album + artist artwork (editorialVideo motion) for the lock screen and Now Playing.",
                     url: URL(string: "https://8spine-modules.vercel.app/artworks-modules/apple_music_animated.8spine")!,
                     verified: true),
        CatalogEntry(name: "TorBox (Torrent / Usenet)",
                     kind: "Source",
                     source: "Jawsh777/8spine-modules (GitHub)",
                     description: "Debrid search + streaming. Needs a TorBox account, but the service is up.",
                     url: URL(string: "https://raw.githubusercontent.com/Jawsh777/8spine-modules/main/dist/torbox.8spine")!,
                     verified: true),
        CatalogEntry(name: "YouTube Music Direct",
                     kind: "Source",
                     source: "gliddd4/backroom-ytmusic (GitHub)",
                     description: "YouTube Music search with direct audio playback + download support.",
                     url: URL(string: "https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js")!,
                     verified: true),
        CatalogEntry(name: "Audius",
                     kind: "Source",
                     source: "gliddd4/backroom-ytmusic (GitHub)",
                     description: "Independent artists: search and full-length playback.",
                     url: URL(string: "https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/audius.js")!,
                     verified: true),
        CatalogEntry(name: "Web Catalog",
                     kind: "Web",
                     source: "gliddd4/web-catalog (GitHub)",
                     description: "Catalog pages and API, synced lyrics + meanings, and community trackers in one module.",
                     url: URL(string: "https://raw.githubusercontent.com/gliddd4/web-catalog/main/modules/web.js")!,
                     verified: true),
    ]
    #else
    static let catalog: [CatalogEntry] = []
    #endif

    // MARK: - Install lifecycle

    /// Load previously installed modules (scripts are on disk) into the
    /// engine. Called lazily — first time the Modules UI or search asks.
    func warmUp() {
        guard installed.isEmpty else { return }
        for record in loadRecords() {
            guard let script = loadScript(id: record.moduleID) else { continue }
            do {
                let info = try engine.install(script: script, sourceURL: URL(string: record.url) ?? URL(string: "bundled://\(record.moduleID)")!)
                storedScripts[info.moduleID] = script
                installed.append(info)
            } catch {
                os_log(.error, "[Modules] warmUp failed for %{public}@: %{public}@",
                       record.url, error.localizedDescription)
            }
        }
        applyTracker()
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
        applyTracker()
    }

    /// Install by pasteable module URL; simple validation that it resolved.
    func addModule(urlString: String) async throws -> ModuleInfo {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme == "https" else {
            // Remote module scripts are third-party code executed inside
            // the app: http would let a hostile network replace the
            // script in transit. Bundled/local installs take no URL.
            throw ModuleError.loadFailed("Enter a valid https module URL.")
        }
        return try await installModule(from: url)
    }

    // MARK: - Search (source modules)

    /// Community modules deliberately dropped from Search. They are not
    /// removed from disk behind the user's back — they stay installed and
    /// listed in Modules so they can be uninstalled there — but Search no
    /// longer fans out to them and the catalog no longer offers them.
    ///
    /// Internet Archive Audio is here because it answers queries with
    /// public-domain speech, radio and podcasts, which is noise in a music
    /// catalog: the shelf filled up with recordings that were not songs.
    static let retiredModuleIDs: Set<String> = ["internet-archive-audio"]

    /// Source modules the Search tab offers (any module with a search
    /// capability — modules whose strict install check required `searchTracks`).
    /// Installed modules that answer `getLyrics`. None by default: the app fetches no lyrics on its own.
    var lyricsSources: [ModuleInfo] { ModuleRoles.active(.lyrics, in: installed) }

    /// Every lyrics module's sheets for `query` (title, artist, album, duration, isrc, youtubeId, mode),
    /// best first, each `{source, format: lrc|ttml|plain, body, translation?}`.
    func lyricsSheets(_ query: [String: Any]) async -> [[String: Any]] {
        warmUp()
        var out: [[String: Any]] = []
        for module in lyricsSources {
            let sheets = try? await engine.callAny(moduleID: module.moduleID, method: "getLyrics", args: [query])
            out += sheets as? [[String: Any]] ?? []
        }
        return out
    }

    /// Points TrackerKit at the first added tracker module (its addresses + `resolveLinks`),
    /// or leaves it unconfigured: no artists, trackers, images or link resolving.
    /// The Modules screen changed a switch or an order: re-point everything that was configured once.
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

    /// Catalog web pages and the web catalog API come only from an added web module
    /// (`applePage(path)` -> HTML, `ampGet(pathAndQuery)` -> JSON text). None installed: nil.
    func webPage(_ path: String) async -> String? {
        await webCall("applePage", path)
    }

    func ampGet(_ pathAndQuery: String) async -> Data? {
        await webCall("ampGet", pathAndQuery).map { Data($0.utf8) }
    }

    private func webCall(_ method: String, _ arg: String) async -> String? {
        warmUp()
        for module in installed where module.hasCapability("web")
            && (ModuleRoles.isOn(module.moduleID, .search) || ModuleRoles.isOn(module.moduleID, .metadata)) {
            if let text = try? await engine.callAny(moduleID: module.moduleID, method: method, args: [arg]) as? String,
               !text.isEmpty { return text }
        }
        return nil
    }

    /// Plain-text artist bio from the first module answering `getArtistBio({name})`. None installed: nil.
    func artistBio(_ name: String) async -> String? {
        warmUp()
        for module in ModuleRoles.active(.metadata, in: installed) where module.hasCapability("artistBio") {
            if let bio = try? await engine.callAny(moduleID: module.moduleID, method: "getArtistBio",
                                                   args: [["name": name]]) as? String,
               !bio.isEmpty { return bio }
        }
        return nil
    }

    /// Genius-style line annotations `{fragment, meaning}` from the first lyrics module that has any.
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

    /// Module IDs preferred for full-length audio, best first. The bundled
    /// YouTube module ships inside the app bundle, so this resolves on a fresh
    /// install with no network fetch.
    static let preferredPlaybackIDs = [
        "youtube-music-direct",
        "youtube-music",
        "ytm-instant",
    ]

    /// The module used to play whole songs. Search and the playback resolver
    /// both go through this, so they can never disagree about which source is
    /// providing full-length audio — if they did, a row could merge under one
    /// provider and then fail to resolve under another.
    var playbackSource: ModuleInfo? {
        for id in Self.preferredPlaybackIDs {
            if let module = searchSources.first(where: { $0.moduleID == id }) { return module }
        }
        // Anything YouTube-shaped beats an arbitrary source, which might be one
        // of the dead catalog entries.
        return searchSources.first { Self.isYouTubeShaped($0.moduleID) }
            ?? searchSources.first
    }

    /// Module IDs that name a YouTube/YTMusic provider. Such modules are all
    /// alternative routes to the same catalogue, so they are folded into the
    /// one merged list rather than each getting a section of its own.
    static func isYouTubeShaped(_ moduleID: String) -> Bool {
        let id = moduleID.lowercased()
        return id.contains("youtube") || id.contains("ytm")
    }

    /// True when this module supplies full-length playback, and therefore
    /// already appears inside the merged Search list.
    func isPlaybackSource(moduleID: String) -> Bool {
        Self.preferredPlaybackIDs.contains(moduleID) || Self.isYouTubeShaped(moduleID)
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
        // The user's pick wins; the module's declared default otherwise.
        let quality = ModuleEngine.settingValue(moduleID: moduleID, key: "quality")
            ?? info?.settings.first { $0.key == "quality" }?.defaultValue
        // This module's stream links were capped earlier this session: go straight
        // to its whole-file link (saves the stream call and its check, ~0.5s).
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
        // The fallback is fetched AT THE SAME TIME as the stream is checked: on
        // YouTube the check fails nearly every time, and doing them one after the
        // other cost ~1s per search play (measured).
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
        // Nothing better to offer: the player surfaces the failure itself.
        return stream
    }

    private var streamCache: [String: URL] = [:]
    /// Modules whose stream links the CDN capped this session (see wholeFileURL).
    private var cappedModules: Set<String> = []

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
