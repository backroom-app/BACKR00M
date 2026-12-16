import TrackerKit
import Combine
import Foundation
import os

@MainActor
final class ModuleRegistry: ObservableObject {
    static let shared = ModuleRegistry()

    @Published private(set) var installed: [ModuleInfo] = []
    @Published private var installsRunning = 0
    var isBusy: Bool { installsRunning > 0 }
    @Published private(set) var failedToLoad: [FailedModule] = []

    @Published private(set) var asking: PendingModule?
    private var waitingAsks: [PendingModule] = []
    private var hostAnswers: [UUID: CheckedContinuation<Bool, Never>] = [:]

    func answer(_ module: PendingModule, allowed: Bool) {
        waitingAsks.removeAll { $0.id == module.id }
        if asking?.id == module.id { asking = waitingAsks.first }
        hostAnswers.removeValue(forKey: module.id)?.resume(returning: allowed)
    }

    private func askHosts(_ module: PendingModule) async -> Bool {
        await withCheckedContinuation { continuation in
            hostAnswers[module.id] = continuation
            waitingAsks.append(module)
            if asking == nil { asking = module }
        }
    }

    struct FailedModule: Identifiable, Sendable {
        var id: String { moduleID }
        let moduleID: String
        let url: String
        let reason: String
    }

    private let engine = ModuleEngine.shared

    private static var scriptsFolder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Modules", isDirectory: true)
    }

    private static let recordsFile = SavedFile<[StoredRecord]>("Modules.json", format: .json)

    private struct StoredRecord: Codable, Sendable {
        let url: String
        let moduleID: String
    }

    struct PendingModule: Identifiable {
        let id = UUID()
        let url: URL
        let script: String
        let prepared: ModuleEngine.Prepared
        let review: ModuleReview
        var info: ModuleInfo { prepared.info }
    }

    private init() {}

    struct CatalogEntry: Identifiable, Hashable {
        var id: String { url.absoluteString }
        let name: String
        let kind: String
        let roles: [ModuleRole]
        let description: String
        let url: URL
    }

    #if DEBUG
    static let catalog: [CatalogEntry] = [
        CatalogEntry(name: "YouTube Music Direct",
                     kind: "Source", roles: [.streaming],
                     description: "YouTube Music search with direct audio playback + download support.",
                     url: URL(string: ModuleMoves.youtubeMusicDirect)!),
        CatalogEntry(name: "Web Catalog",
                     kind: "Web", roles: [.catalog, .lyrics, .trackers],
                     description: "Catalog pages and API, synced lyrics + meanings, and community trackers in one module.",
                     url: URL(string: ModuleMoves.webCatalog)!),
    ]
    #else
    static let catalog: [CatalogEntry] = []
    #endif

    private var isLoaded = false

    func warmUp() {
        guard !isLoaded else { return }
        isLoaded = true
        let hasModuleList = [Self.recordsFile.url, Self.recordsFile.backupURL].contains { FileManager.default.fileExists(atPath: $0.path) }
        let stored = Self.recordsFile.value ?? []
        for record in stored where ModuleMoves.blocked(url: record.url, moduleID: record.moduleID) {
            if let script = scriptURL(id: record.moduleID) { try? FileManager.default.removeItem(at: script) }
        }
        let records = stored.filter { !ModuleMoves.blocked(url: $0.url, moduleID: $0.moduleID) }.map { record in
            StoredRecord(url: ModuleMoves.current(record.url), moduleID: record.moduleID)
        }
        for record in stored where ModuleMoves.current(record.url) != record.url {
            guard let old = URL(string: record.url), let moved = URL(string: ModuleMoves.current(record.url)) else { continue }
            ModuleEngine.moveSettings(moduleID: record.moduleID, from: old, to: moved)
        }
        if records.map(\.url) != stored.map(\.url) { Self.recordsFile.save(records) }
        var failed: [FailedModule] = []
        for record in records {
            guard let sourceURL = URL(string: record.url) else {
                failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                           reason: "Its address can't be read. Remove it and add it again."))
                continue
            }
            guard let script = loadScript(id: record.moduleID) else {
                failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                           reason: "Its file is missing. Remove it and add it again."))
                continue
            }
            if frozeLoading(record.moduleID) {
                failed.append(FailedModule(moduleID: record.moduleID, url: record.url, reason: ModuleLoadMark.froze))
                continue
            }
            markLoading(record.moduleID)
            do {
                let prepared = try engine.prepare(script: script, sourceURL: sourceURL)
                loaded(record.moduleID)
                if let problem = ModuleMoves.reloadProblem(saved: record.moduleID, declared: prepared.info.moduleID,
                                                           loaded: installed.map(\.moduleID)) {
                    engine.discard(prepared)
                    failed.append(FailedModule(moduleID: record.moduleID, url: record.url, reason: problem))
                    continue
                }
                installed.append(engine.activate(prepared))
            } catch {
                loaded(record.moduleID)
                os_log(.error, "[Modules] warmUp failed for %{public}@: %{public}@ %{private}@",
                       record.moduleID, SafeLog.error(error), (error as? ModuleError)?.detail ?? error.localizedDescription)
                failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                           reason: error.localizedDescription))
            }
        }
        ModuleEngine.adoptLegacySettings(installed)
        failedToLoad = failed
        applyTracker()
        installDefaults(installed: records.map(\.moduleID), hasModuleList: hasModuleList)
        refreshUnlisted(failed.filter { $0.reason == ModuleHosts.missingList })
    }

    private func refreshUnlisted(_ modules: [FailedModule]) {
        guard !modules.isEmpty else { return }
        Task {
            for module in modules {
                guard let url = URL(string: module.url) else { continue }
                _ = try? await installModule(from: url, automatic: true)
            }
        }
    }

    private var installingDefaults = false

    private func installDefaults(installed: [String], hasModuleList: Bool) {
        let record = DefaultModules.Record(read: FileDefaults.shared.stringArray(forKey:),
                                           write: { FileDefaults.shared.set($0, forKey: $1) })
        let install = DefaultModules.start(installed: installed, hasModuleList: hasModuleList,
                                           busy: installingDefaults, record: record)
        guard !install.isEmpty else { return }
        installingDefaults = true
        Task {
            defer { installingDefaults = false }
            await DefaultModules.install(install, record: record) { (try? await self.addModule(urlString: $0.url, automatic: true)) != nil }
        }
    }

    func installModule(from given: URL, automatic: Bool = false) async throws -> ModuleInfo {
        let module = try await review(from: given)
        let asks = ModuleHostConsent.asks(declared: module.info.hosts, allowed: allowedHosts(module.url),
                                          verified: module.review.verified, automatic: automatic)
        let saved = loadScript(id: module.info.moduleID)
        let codeChanged = saved != nil && saved != module.script
        if ModuleHostConsent.reviews(asks: asks, codeChanged: codeChanged, verified: module.review.verified),
           !(await askHosts(module)) {
            cancel(module)
            throw ModuleError.loadFailed("\(ModuleReview.shownName(module.info.name)) wasn't added: its servers weren't allowed.")
        }
        return try install(module)
    }

    private func allowedHosts(_ url: URL) -> [String]? {
        FileDefaults.shared.stringArray(forKey: ModuleHostConsent.key(for: url.absoluteString))
    }

    static let scriptSession: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        return URLSession(configuration: configuration)
    }()

    func review(from given: URL) async throws -> PendingModule {
        guard let url = ModuleMoves.admit(given.absoluteString) else {
            throw ModuleError.loadFailed("Enter a valid https module URL.")
        }
        warmUp()
        installsRunning += 1
        defer { installsRunning -= 1 }
        NetworkActivity.note(url, "Module code")
        let (data, response) = try await Self.scriptSession.data(from: url)
        guard data.count <= ModuleMoves.longestScript else {
            throw ModuleError.loadFailed("That module file is too big to be a module.")
        }
        if let problem = ModulePins.problem(url: url.absoluteString, sha256: Hashing.sha256Hex(data)) {
            throw ModuleError.loadFailed(problem)
        }
        if let http = response as? HTTPURLResponse, let problem = ModuleMoves.downloadProblem(status: http.statusCode) {
            throw ModuleError.loadFailed(problem)
        }
        guard let script = String(data: data, encoding: .utf8) else {
            throw ModuleError.loadFailed("Downloaded file isn't UTF-8 text.")
        }
        let prepared = try engine.prepare(script: script, sourceURL: url)
        let info = prepared.info
        guard !ModuleMoves.blocked(url: url.absoluteString, moduleID: info.moduleID) else {
            engine.discard(prepared)
            throw ModuleError.loadFailed("This module isn't available in Backroom.")
        }
        let previous = Self.recordsFile.value?.first { $0.moduleID == info.moduleID }
            .map { ModuleReview.Previous(url: $0.url, hosts: URL(string: $0.url).flatMap(allowedHosts)) }
        return PendingModule(url: url, script: script, prepared: prepared,
                             review: .of(sourceURL: url.absoluteString, hosts: info.hosts, previous: previous))
    }

    func reviewBuilt(_ recipe: TrackerRecipe) throws -> PendingModule {
        guard let script = recipe.script, let url = recipe.address else {
            throw ModuleError.loadFailed(recipe.problems.first.map { "Fix the recipe first. \($0.line)" } ?? "Fix the recipe first.")
        }
        warmUp()
        let prepared = try engine.prepare(script: script, sourceURL: url)
        let info = prepared.info
        if let other = Self.recordsFile.value?.first(where: { $0.moduleID == info.moduleID }),
           URL(string: other.url).map(TrackerRecipe.isBuilt) != true {
            engine.discard(prepared)
            throw ModuleError.loadFailed("Another module already uses the name \"\(info.moduleID)\". Change the recipe's id.")
        }
        let previous = Self.recordsFile.value?.first { $0.moduleID == info.moduleID }
            .map { ModuleReview.Previous(url: $0.url, hosts: URL(string: $0.url).flatMap(allowedHosts)) }
        return PendingModule(url: url, script: script, prepared: prepared,
                             review: .of(sourceURL: url.absoluteString, hosts: info.hosts, previous: previous))
    }

    func cancel(_ pending: PendingModule) {
        engine.discard(pending.prepared)
    }

    func install(_ pending: PendingModule) throws -> ModuleInfo {
        let (url, script, prepared, info) = (pending.url, pending.script, pending.prepared, pending.info)
        do {
            try saveScript(info.moduleID, script)
        } catch {
            engine.discard(prepared)
            throw ModuleError.loadFailed("The module couldn't be saved on this phone: \(error.localizedDescription)")
        }
        FileDefaults.shared.set(info.hosts, forKey: ModuleHostConsent.key(for: url.absoluteString))
        if let previous = Self.recordsFile.value?.first(where: { $0.moduleID == info.moduleID }),
           previous.url != url.absoluteString {
            streamLinks.forget(moduleID: info.moduleID)
            cappedModules.invalidate(info.moduleID)
        }
        engine.activate(prepared)
        failedToLoad.removeAll { $0.moduleID == info.moduleID }
        Self.recordsFile.update(default: []) { records in
            records.removeAll { $0.moduleID == info.moduleID }
            records.append(StoredRecord(url: url.absoluteString, moduleID: info.moduleID))
        }
        if let index = installed.firstIndex(where: { $0.moduleID == info.moduleID }) {
            installed[index] = info
        } else {
            installed.append(info)
        }
        if info.hasCapability("animatedArtwork") { Covers.forgetMotionMisses() }
        applyTracker()
        return info
    }

    private func frozeLoading(_ moduleID: String) -> Bool {
        ModuleLoadMark.froze(moduleID, in: Self.scriptsFolder)
    }

    private func markLoading(_ moduleID: String) {
        ModuleLoadMark.mark(moduleID, in: Self.scriptsFolder)
    }

    private func loaded(_ moduleID: String) {
        ModuleLoadMark.clear(moduleID, in: Self.scriptsFolder)
    }

    func uninstall(moduleID: String) {
        loaded(moduleID)
        let servedMotion = installed.first(where: { $0.moduleID == moduleID })?.hasCapability("animatedArtwork")
        for record in Self.recordsFile.value ?? [] where record.moduleID == moduleID {
            FileDefaults.shared.removeObject(forKey: ModuleHostConsent.key(for: record.url))
        }
        engine.remove(moduleID: moduleID)
        if let script = scriptURL(id: moduleID) { try? FileManager.default.removeItem(at: script) }
        Self.recordsFile.update(default: []) { records in records.removeAll { $0.moduleID == moduleID } }
        installed.removeAll { $0.moduleID == moduleID }
        Covers.forgetMotion(moduleID: moduleID, servedMotion: servedMotion)
        failedToLoad.removeAll { $0.moduleID == moduleID }
        ModuleRoles.forget(moduleID)
        streamLinks.forget(moduleID: moduleID)
        cappedModules.invalidate(moduleID)
        applyTracker()
    }

    func addModule(urlString: String, automatic: Bool = false) async throws -> ModuleInfo {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw ModuleError.loadFailed("Enter a valid https module URL.")
        }
        return try await installModule(from: url, automatic: automatic)
    }

    func reviewModule(urlString: String) async throws -> PendingModule {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw ModuleError.loadFailed("Enter a valid https module URL.")
        }
        return try await review(from: url)
    }

    private var lyricsSources: [ModuleInfo] { ModuleRoles.active(.lyrics, in: installed) }

    func lyricsSheets(_ query: [String: Any]) async throws -> [[String: Any]] {
        warmUp()
        return try await LyricLookup.rows(from: lyricsSources) { module in
            ModuleEngine.rows(try await reply(from: module, method: "getLyrics", args: [query]))
        }
    }

    private func answer(from module: ModuleInfo, method: String, args: [Any]) async -> Any? {
        try? await reply(from: module, method: method, args: args)
    }

    private func reply(from module: ModuleInfo, method: String, args: [Any]) async throws -> Any? {
        do {
            return try await engine.callAny(moduleID: module.moduleID, method: method, args: args)
        } catch ModuleError.methodMissing {
            return nil
        } catch {
            os_log(.error, "[Modules] %{public}@ %{public}@ failed: %{public}@ %{private}@",
                   module.moduleID, method, SafeLog.error(error), error.localizedDescription)
            throw error
        }
    }

    private func firstAnswer<T>(_ modules: [ModuleInfo], method: String, args: [Any],
                                _ read: (Any?) -> T?) async -> T? {
        warmUp()
        for module in modules {
            if let value = read(await answer(from: module, method: method, args: args)) { return value }
        }
        return nil
    }

    private func catalogModules(with capability: String) -> [ModuleInfo] {
        ModuleRoles.active(.catalog, in: installed).filter { $0.hasCapability(capability) }
    }

    private static func text(_ reply: Any?) -> String? {
        (reply as? String).flatMap { $0.isEmpty ? nil : $0 }
    }

    func rolesChanged() {
        applyTracker()
        objectWillChange.send()
    }

    private func applyTracker() {
        let trackers = ModuleRoles.active(.trackers, in: installed).filter { engine.isInstalled($0.moduleID) }
        guard !trackers.isEmpty else {
            TrackerAPI.shared = TrackerAPI()
            TrackLinkResolver.linkResolver = nil
            return
        }
        func url(_ key: String) -> URL? {
            for module in trackers {
                let hosts = engine.reachableHosts(module.moduleID)
                let found = engine.text(moduleID: module.moduleID, key: key).flatMap(ModuleEngine.webURL)
                    .flatMap { ModuleHosts.allows($0, hosts: hosts) ? $0 : nil }
                if let found { return found }
            }
            return nil
        }
        TrackerAPI.shared = TrackerAPI(configuration: .init(
            trackerBaseURL: url("trackerBaseURL"),
            artistsCSVURL: url("artistsCSVURL"),
            assetsBaseURL: url("assetsBaseURL"),
            sources: trackers.filter { $0.hasCapability("trackerReader") }.map(trackerSource)))
        let resolvers = trackers.filter { $0.hasCapability("tracker") }.map(\.moduleID)
        TrackLinkResolver.linkResolver = { urls in await ModuleRegistry.shared.resolveLinks(moduleIDs: resolvers, urls) }
    }

    private func trackerSource(_ module: ModuleInfo) -> TrackerSource {
        let id = module.moduleID
        let lists = module.hasCapability("trackerArtists")
        return TrackerSource(
            id: id, name: module.name,
            artists: lists ? { try await ModuleRegistry.shared.trackerArtists(moduleID: id) } : nil,
            read: { try await ModuleRegistry.shared.readTracker(moduleID: id, $0) })
    }

    private func trackerArtists(moduleID: String) async throws -> [Artist] {
        let reply = try await engine.callAny(moduleID: moduleID, method: "getArtists", args: [])
        return ModuleTracker.artists(reply)
    }

    private func readTracker(moduleID: String, _ id: String) async throws -> Data {
        let reply = try await engine.callAny(moduleID: moduleID, method: "readTracker", args: [id])
        guard let data = ModuleTracker.json(reply) else {
            throw ModuleError.loadFailed("The tracker module didn't send a tracker.")
        }
        return data
    }

    private func resolveLinks(moduleIDs: [String], _ urls: [String]) async -> LinkAnswer {
        var answer = LinkAnswer.failed
        for id in moduleIDs {
            switch await resolveLinks(moduleID: id, urls) {
            case .found(let url): return .found(url)
            case .none: answer = .none
            case .failed: continue
            }
        }
        return answer
    }

    private func resolveLinks(moduleID: String, _ urls: [String]) async -> LinkAnswer {
        do {
            let resolved = try await engine.callAny(moduleID: moduleID, method: "resolveLinks", args: [urls])
            let hosts = engine.handBackHosts(moduleID)
            return (resolved as? String).flatMap(ModuleEngine.webURL)
                .flatMap { ModuleHosts.handsBack($0, hosts: hosts) ? $0 : nil }
                .map(LinkAnswer.found) ?? LinkAnswer.none
        } catch {
            return .failed
        }
    }

    func webPage(_ path: String) async -> String? {
        await webCall("applePage", path)
    }

    func ampGet(_ pathAndQuery: String) async -> Data? {
        await webCall("ampGet", pathAndQuery).map { Data($0.utf8) }
    }

    private func webCall(_ method: String, _ arg: String) async -> String? {
        await firstAnswer(catalogModules(with: "web"), method: method, args: [arg], Self.text)
    }

    func artistBio(_ name: String) async -> String? {
        await firstAnswer(catalogModules(with: "artistBio"), method: "getArtistBio", args: [["name": name]], Self.text)
    }

    var describes: Bool { !catalogModules(with: "description").isEmpty }

    var findsCovers: Bool { !catalogModules(with: "covers").isEmpty }

    private var importers: [ModuleInfo] { ModuleRoles.active(.imports, in: installed) }

    func importService(_ id: String) -> (moduleID: String, service: ImportSteps.Service)? {
        warmUp()
        for module in importers where module.capabilities.contains("import") {
            if let service = ImportSteps.service(id, moduleHosts: engine.reachableHosts(module.moduleID)) {
                return (module.moduleID, service)
            }
        }
        return nil
    }

    func importPage(moduleID: String, service: ImportSteps.Service, request: ImportSteps.Request?,
                    status: Int?, body: String?) async -> ImportSteps.Page? {
        var asked: [String: Any] = ["service": service.id]
        if let request {
            asked["request"] = ["id": request.id, "url": request.url.absoluteString]
            asked["status"] = status ?? 0
            asked["body"] = body ?? ""
        }
        let reply = try? await engine.callAny(moduleID: moduleID, method: "readPage", args: [asked])
        return ImportSteps.page(reply, service: service)
    }

    func importFile(name: String, text: String) async -> [ImportedList]? {
        warmUp()
        for module in importers {
            let reply = await answer(from: module, method: "readFile", args: [["name": name, "text": text]])
            let lists = ImportSteps.lists((reply as? [String: Any])?["lists"])
            if !lists.isEmpty { return lists }
        }
        return nil
    }

    private var scrobblers: [ModuleInfo] { ModuleRoles.active(.scrobble, in: installed) }

    private func scrobbler(for target: String, handing: [ModuleHandoff.Credential]) async -> ModuleInfo? {
        warmUp()
        for module in scrobblers {
            if !handing.isEmpty, !ModuleHandoff.allowed(sourceURL: module.sourceURL.absoluteString,
                                                        moduleHosts: engine.reachableHosts(module.moduleID), credentials: handing) { continue }
            let targets = ScrobbleAnswer.targets(await answer(from: module, method: "scrobbleTargets", args: []))
            if targets.contains(where: { $0.id == target }) { return module }
        }
        return nil
    }

    func scrobbleTargets() async -> [(moduleID: String, id: String, name: String, ready: Bool)] {
        warmUp()
        var found: [(moduleID: String, id: String, name: String, ready: Bool)] = []
        for module in scrobblers {
            for target in ScrobbleAnswer.targets(await answer(from: module, method: "scrobbleTargets", args: []))
            where !found.contains(where: { $0.id == target.id }) {
                found.append((module.moduleID, target.id, target.name, target.ready))
            }
        }
        return found
    }

    func scrobble(target: String, _ items: [ScrobbleItem], handing: [ModuleHandoff.Credential] = []) async -> ScrobbleAnswer? {
        let batch = Array(items.prefix(ScrobbleAnswer.mostAtOnce))
        guard !batch.isEmpty, let module = await scrobbler(for: target, handing: handing) else { return nil }
        let reply = try? await engine.callAny(moduleID: module.moduleID, method: "scrobble",
                                              args: [["target": target, "plays": batch.map(ScrobbleAnswer.play)]], handing: handing)
        return ScrobbleAnswer.of(reply, asked: batch.count)
    }

    func nowPlaying(target: String, _ item: ScrobbleItem, handing: [ModuleHandoff.Credential] = []) async -> Bool {
        guard let module = await scrobbler(for: target, handing: handing), module.capabilities.contains("scrobble") else { return false }
        let reply = try? await engine.callAny(moduleID: module.moduleID, method: "nowPlaying",
                                              args: [["target": target, "play": ScrobbleAnswer.play(item)]], handing: handing)
        return reply != nil
    }

    func covers(_ query: [String: Any]) async -> [CoverChoice] {
        warmUp()
        for module in catalogModules(with: "covers") {
            let rows = ModuleEngine.rows(await answer(from: module, method: "getCovers", args: [query]))
            let found = CoverChoice.list(rows, hosts: engine.handBackHosts(module.moduleID))
            if !found.isEmpty { return found }
        }
        return []
    }

    func description(_ query: [String: Any]) async throws -> WikipediaText? {
        warmUp()
        var failure: (any Error)?
        for module in catalogModules(with: "description") {
            do {
                if let text = DescriptionSource.moduleText(try await reply(from: module, method: "getDescription", args: [query]) as? [String: Any]) {
                    return text
                }
            } catch {
                failure = error
            }
        }
        if let failure { throw failure }
        return nil
    }

    func translatedLines(_ lines: [String], to target: String, from source: String?) async -> (lines: [String], from: String?)? {
        var query: [String: Any] = ["lines": lines, "to": target]
        if let source { query["from"] = source }
        return await firstAnswer(lyricsSources.filter { $0.hasCapability("translate") }, method: "translateLines", args: [query]) { reply in
            guard let answer = reply as? [String: Any], let said = answer["lines"] as? [String] else { return nil }
            return (said, answer["from"] as? String)
        }
    }

    func romanizedLines(_ lines: [String], language: String?) async -> [String]? {
        var query: [String: Any] = ["lines": lines]
        if let language { query["language"] = language }
        return await firstAnswer(lyricsSources.filter { $0.hasCapability("romanize") }, method: "romanizeLines", args: [query]) { reply in
            (reply as? [String: Any])?["lines"] as? [String]
        }
    }

    func meanings(_ query: [String: Any]) async -> [[String: Any]] {
        await firstAnswer(lyricsSources, method: "getMeanings", args: [query]) { reply in
            let rows = ModuleEngine.rows(reply)
            return rows.isEmpty ? nil : rows
        } ?? []
    }

    var searchSources: [ModuleInfo] {
        ModuleRoles.active(.streaming, in: installed).filter { !ModuleMoves.hiddenFromSearch.contains($0.moduleID) }
    }

    var playbackSource: ModuleInfo? { searchSources.first }

    func isPlaybackSource(moduleID: String) -> Bool {
        moduleID == playbackSource?.moduleID || ModuleRank.isYouTubeShaped(moduleID)
    }

    func tracks(query: String, module: ModuleInfo, limit: Int = 25) async throws -> [ModuleTrack] {
        try await engine.searchTracks(moduleID: module.moduleID, query: query, limit: limit)
    }

    func search(query: String, module: ModuleInfo, limit: Int = 25) async throws -> [MediaItem] {
        try await tracks(query: query, module: module, limit: limit).map { mediaItem(from: $0, moduleID: module.moduleID) }
    }

    private func mediaItem(from track: ModuleTrack, moduleID: String) -> MediaItem {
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
        return try await handedOutURL(moduleID: moduleID, trackID: trackID)
    }

    func freshStreamURL(replacing dead: URL) async throws -> URL? {
        guard let source = streamLinks.retire(dead) else { return nil }
        return try await handedOutURL(moduleID: source.moduleID, trackID: source.trackID)
    }

    private func handedOutURL(moduleID: String, trackID: String) async throws -> URL {
        let url = try await providerURL(moduleID: moduleID, trackID: trackID)
        streamLinks.handOut(url, moduleID: moduleID, trackID: trackID)
        return url
    }

    private func providerURL(moduleID: String, trackID: String) async throws -> URL {
        if !engine.isInstalled(moduleID) {
            warmUp()
        }
        if let cached = streamLinks.link(moduleID: moduleID, trackID: trackID, at: Date()) {
            return cached
        }
        if cappedModules.cached(moduleID).value == true,
           let download = try? await engine.downloadURL(moduleID: moduleID, trackID: trackID),
           await StreamAssetLoader.servesWholeFile(download) {
            streamLinks.keep(download, moduleID: moduleID, trackID: trackID)
            return download
        }
        let result = try await engine.streamURL(moduleID: moduleID, trackID: trackID)
        if let bitrate = result.bitrate {
            os_log(.info, "[Stream] %{public}@ %{private}@ → %d bps (%{public}@)",
                   moduleID, trackID, bitrate, result.declaredQuality ?? "-")
        }
        let playable = await wholeFileURL(result.streamURL, moduleID: moduleID, trackID: trackID)
        if playable.checked { streamLinks.keep(playable.url, moduleID: moduleID, trackID: trackID) }
        return playable.url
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
                              trackID: String) async -> (url: URL, checked: Bool) {
        let fallback = Task { @MainActor [engine] () -> URL? in
            guard let download = try? await engine.downloadURL(moduleID: moduleID, trackID: trackID),
                  await StreamAssetLoader.servesWholeFile(download) else { return nil }
            return download
        }
        if await StreamAssetLoader.servesWholeFile(stream) {
            fallback.cancel()
            cappedModules.invalidate(moduleID)
            return (stream, true)
        }
        if let download = await fallback.value {
            cappedModules.put(true, for: moduleID)
            os_log(.info, "[Stream] %{private}@ capped by the CDN — falling back to the module's whole-file URL",
                   trackID)
            return (download, true)
        }
        return (stream, false)
    }

    private var streamLinks = ModuleStreamLinks()
    private let cappedModules = Store<String, Bool>(StorePolicy(
        name: "CappedModules",
        version: 1,
        memoryLimit: 1000,
        isFresh: { _, _ in true },
        persistence: .memory
    ))

    func streamLinkFailed(_ url: URL) {
        _ = streamLinks.retire(url)
    }

    func clearStreamCache() {
        streamLinks.removeAll()
    }

    private func scriptURL(id: String) -> URL? {
        guard ModuleMoves.isSafeID(id) else { return nil }
        return Self.scriptsFolder.appendingPathComponent("\(id).js")
    }

    private func saveScript(_ id: String, _ script: String) throws {
        guard let url = scriptURL(id: id) else { throw ModuleError.loadFailed("Module id \"\(id)\" can't name a file.") }
        try FileManager.default.createDirectory(at: Self.scriptsFolder, withIntermediateDirectories: true)
        try script.write(to: url, atomically: true, encoding: .utf8)
        loaded(id)
    }

    private func loadScript(id: String) -> String? {
        scriptURL(id: id).flatMap { try? String(contentsOf: $0, encoding: .utf8) }
    }
}
