import Foundation

enum ArtworkStore {
    static var artworkFolder: URL {
        DatabaseStore.folder.appendingPathComponent("Artwork", isDirectory: true)
    }

    static var artworkRegistryURL: URL {
        DatabaseStore.folder.appendingPathComponent("Artwork Registry.json")
    }

    static var artworkChoicesURL: URL {
        DatabaseStore.folder.appendingPathComponent("Artwork Choices.json")
    }

    struct ArtworkCandidate: Codable, Hashable, Sendable {
        let contentID: String
        let ext: String
        let byteCount: Int
        var rows: Int
    }

    struct ArtworkDiscRecord: Codable, Hashable, Sendable {
        let disc: Int
        var candidates: [ArtworkCandidate]
    }

    struct ArtworkAlbumRecord: Codable, Hashable, Sendable {
        let key: String
        let title: String
        var discs: [ArtworkDiscRecord]
    }

    struct ArtworkChoices: Codable, Sendable {
        var albumViewDisc: [String: Int] = [:]
        var discAssignments: [String: [Int: String]] = [:]
    }

    private static func slotArtworkFile(key: String, disc: Int,
                                        contentID: String, ext: String) -> URL {
        artworkFolder.appendingPathComponent(
            "\(fileTitle(key)) - Disc \(disc) - \(contentID).\(ext)")
    }

    private static func fileTitle(_ key: String) -> String {
        let title = key.split(separator: "\0", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? key
        let bad = CharacterSet(charactersIn: "/\\:?*\"<>|").union(.controlCharacters)
        let clean = title.components(separatedBy: bad).joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? "Album" : String(clean.prefix(80)).capitalized
    }

    private static func isSlotArtworkFile(_ url: URL) -> Bool {
        let name = url.lastPathComponent
        return name.contains(" - Disc ") || (name.hasPrefix("A") && name.contains("_d"))
    }

    private static func slotIdentity(from url: URL) -> (contentID: String, ext: String)? {
        let name = url.lastPathComponent
        guard url.isFileURL, let dot = name.lastIndex(of: ".") else { return nil }
        let stem = name[..<dot], ext = String(name[name.index(after: dot)...])
        if let r = stem.range(of: " - ", options: .backwards), stem.contains(" - Disc ") {
            return (String(stem[r.upperBound...]), ext)
        }
        let parts = name.split(separator: "_")
        guard parts.count >= 3, let last = parts.last,
              let d = last.lastIndex(of: ".") else { return nil }
        return (String(last[..<d]), String(last[last.index(after: d)...]))
    }

    @discardableResult
    private static func materializeContent(contentID: String,
                                           into key: String, disc: Int) -> URL? {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: artworkFolder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]
        ) else { return nil }
        for file in files {
            let name = file.lastPathComponent
            guard let dot = name.lastIndex(of: "."),
                  (name[..<dot].hasSuffix("_\(contentID)") || name[..<dot].hasSuffix(" - \(contentID)")) else { continue }
            guard AddressCheck.isFile(file, inside: artworkFolder), let data = try? Data(contentsOf: file) else { continue }
            let ext = String(name[name.index(after: dot)...])
            return storeSlotArtwork(data: data, key: key, disc: disc, ext: ext)
        }
        return nil
    }

    @discardableResult
    static func storeSlotArtwork(data: Data, key: String,
                                 disc: Int, ext: String? = nil) -> URL? {
        ensureFolderExists()
        let file = slotArtworkFile(key: key, disc: max(1, disc),
                                   contentID: stableHash(data),
                                   ext: ext ?? artworkFileExtension(for: data))
        if FileManager.default.fileExists(atPath: file.path) { return file }
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }

    @discardableResult
    static func storeFileArtwork(data: Data, for path: String) -> URL? {
        ensureFolderExists()
        let file = artworkFolder.appendingPathComponent(
            "F\(stableHash(path.utf8))-\(stableHash(data)).\(artworkFileExtension(for: data))")
        if FileManager.default.fileExists(atPath: file.path) { return file }
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }

    private static let liveArtworkFolderPath = DatabaseStore.canonicalLocalPath(artworkFolder.path)

    static func isDirectlyInArtworkFolder(_ path: String) -> Bool {
        guard let slash = path.lastIndex(of: "/") else { return false }
        return DatabaseStore.canonicalLocalPath(String(path[..<slash])) == liveArtworkFolderPath
    }

    static func rebasedArtworkURL(_ url: URL?) -> URL? {
        guard let url else { return nil }
        guard url.isFileURL else { return url }
        if isDirectlyInArtworkFolder(url.path) { return url }
        if FileManager.default.fileExists(atPath: url.path) { return url }
        let name = url.lastPathComponent
        guard !name.isEmpty else { return nil }
        let live = artworkFolder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: live.path) { return live }
        return url
    }

    static func fetchRemoteArtwork(from url: URL) async -> Data? {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http" else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = ArtworkLimits.coverTimeout
        for attempt in 0..<3 {
            if attempt > 0 {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
            let outcome = await ArtworkDownload.outcome(for: request, limit: ArtworkLimits.stillBytes)
            if let data = outcome.data { return data.isEmpty ? nil : ImageStore.savableCover(data) }
            guard outcome.isWorthRetrying else { return nil }
        }
        return nil
    }

    private static func artworkFileExtension(for data: Data) -> String {
        let isPNG = data.starts(with: [0x89, 0x50, 0x4E, 0x47])
        return isPNG ? "png" : "jpg"
    }

    /// Stable (launch-independent) FNV-1a hash — Swift's `Hasher` is randomly
    /// seeded per process, so file names derived from it would change every
    /// launch and defeat the instant-load artwork cache.
    private static func stableHash(_ bytes: some Sequence<UInt8>) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in bytes {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return String(hash, radix: 36)
    }

    private static let registryFile = SavedFile<[String: ArtworkAlbumRecord]>(artworkRegistryURL.lastPathComponent, format: .json(
        as: [ArtworkAlbumRecord].self,
        save: { $0.values.sorted { $0.key < $1.key } },
        load: { list in Dictionary(list.map { ($0.key, $0) }, uniquingKeysWith: { _, last in last }) }))
    private static let choicesFile = SavedFile<ArtworkChoices>(artworkChoicesURL.lastPathComponent, format: .json)

    private static func loadRegistry() -> [String: ArtworkAlbumRecord] {
        registryFile.value ?? [:]
    }

    private static func saveRegistry(_ albums: [String: ArtworkAlbumRecord]) {
        registryFile.save(albums)
    }

    private static func loadChoices() -> ArtworkChoices {
        choicesFile.value ?? ArtworkChoices()
    }

    private static func saveChoices(_ choices: ArtworkChoices) {
        choicesFile.save(choices)
    }

    static func albumKey(for item: MediaItem) -> String? {
        guard let album = item.albumTitle else { return nil }
        let title = album.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return nil }
        let artist = normalizedKeyArtist(for: item)
        guard !artist.isEmpty else { return title.lowercased() }
        return title.lowercased() + "\0" + artist
    }

    nonisolated static func normalizedKeyArtist(for item: MediaItem) -> String {
        let raw = item.albumArtistName
            ?? folderKeyArtist(for: item)
            ?? item.artistName
        let stripped = TrackerRules.splitTitleFeature(raw).title
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: ",;-/\\"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return ArtistCredits.primary(stripped.isEmpty ? raw : stripped).lowercased()
    }

    private static func folderKeyArtist(for item: MediaItem) -> String? {
        MediaLibrary.folderAlbumArtist(for: item)
    }

    static func reconcileArtwork(_ entries: inout [String: DatabaseStore.StoredEntry]) -> Bool {
        #if DEBUG
        let t0 = CFAbsoluteTimeGetCurrent()
        defer {
            TouchLog.log("artwork reconcile \(entries.count) rows in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        }
        #endif
        let choices = loadChoices()
        var registry = loadRegistry()
        var didChange = false
        var registryChanged = false

        var byAlbum: [String: [Int: [String]]] = [:]
        for (path, entry) in entries {
            guard let key = albumKey(for: entry.item) else { continue }
            let disc = entry.item.coverDisc
            byAlbum[key, default: [:]][disc, default: []].append(path)
        }

        for albumKey in byAlbum.keys.sorted() {
            let discs = byAlbum[albumKey]!
            let title = entries[discs.values.flatMap { $0 }.min() ?? ""]?.item.albumTitle
                ?? albumKey
            if registry[albumKey] == nil {
                registry[albumKey] = ArtworkAlbumRecord(key: albumKey, title: title, discs: [])
                registryChanged = true
            }

            for disc in discs.keys.sorted() {
                let paths = discs[disc]!.sorted()

                var byContent: [String: (ext: String, bytes: Int, count: Int)] = [:]
                var coverRows: [CoverRow] = []
                var origins: [String: String] = [:]
                for path in paths {
                    var url = entries[path]!.item.artworkURL
                    var fresh = false
                    if let legacy = url, !isSlotArtworkFile(legacy),
                       AddressCheck.isFile(legacy, inside: artworkFolder),
                       let data = try? Data(contentsOf: legacy) {
                        url = storeSlotArtwork(data: data, key: albumKey, disc: disc)
                        fresh = true
                    }
                    guard let finalURL = url, let identity = slotIdentity(from: finalURL)
                    else { continue }
                    let origin = fresh ? identity.contentID : entries[path]!.originalCover ?? identity.contentID
                    origins[path] = origin
                    coverRows.append(CoverRow(current: identity.contentID, original: origin))
                    if byContent[identity.contentID] == nil {
                        let bytes = (try? finalURL.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
                        byContent[identity.contentID] = (identity.ext, bytes, 1)
                    } else {
                        byContent[identity.contentID]!.count += 1
                    }
                }

                var targetID: String?
                if let assigned = choices.discAssignments[albumKey]?[disc]
                    ?? choices.discAssignments[Self.albumKey(title: title)]?[disc] {
                    targetID = assigned
                } else {
                    let candidates = registry[albumKey]?.discs.first { $0.disc == disc }?.candidates ?? []
                    targetID = automaticContent(coverRows) { id in
                        byContent[id]?.bytes ?? candidates.first { $0.contentID == id }?.byteCount ?? 0
                    }
                }

                func resolve(_ id: String) -> URL? {
                    guard let ext = byContent[id]?.ext ?? registryExtension(id, in: registry)
                    else { return nil }
                    let url = slotArtworkFile(key: albumKey, disc: disc, contentID: id, ext: ext)
                    if FileManager.default.fileExists(atPath: url.path) { return url }
                    return materializeContent(contentID: id, into: albumKey, disc: disc)
                }
                var targetURL = targetID.flatMap(resolve)
                if targetURL == nil {
                    targetURL = registry[albumKey]?.discs.first { $0.disc == disc }?.candidates
                        .sorted { $0.byteCount > $1.byteCount }
                        .lazy.compactMap { resolve($0.contentID) }.first
                }

                for path in paths {
                    var entry = entries[path]!
                    if targetURL == nil, entry.item.artworkURL?.isFileURL == false { continue }
                    let origin = origins[path] ?? entry.originalCover
                    guard entry.item.artworkURL != targetURL || entry.originalCover != origin else { continue }
                    entry.originalCover = origin
                    entries[path] = entry.with(item: entry.item.withArtwork(targetURL))
                    didChange = true
                }

                let existing = registry[albumKey]!.discs
                    .first { $0.disc == disc }?.candidates ?? []
                var seen = Set(existing.map { $0.contentID })
                var candidates = existing
                for (id, meta) in byContent where !seen.contains(id) {
                    candidates.append(ArtworkCandidate(contentID: id, ext: meta.ext,
                                                       byteCount: meta.bytes,
                                                       rows: meta.count))
                    seen.insert(id)
                }
                let refreshed = candidates.map { candidate in
                    var copy = candidate
                    copy.rows = byContent[candidate.contentID]?.count ?? 0
                    return copy
                }

                var albumDiscs = registry[albumKey]!.discs
                if let index = albumDiscs.firstIndex(where: { $0.disc == disc }) {
                    if albumDiscs[index].candidates != refreshed { registryChanged = true }
                    albumDiscs[index].candidates = refreshed
                } else {
                    albumDiscs.append(ArtworkDiscRecord(disc: disc, candidates: refreshed))
                    registryChanged = true
                }
                registry[albumKey]!.discs = albumDiscs
            }
        }

        let live = RegistryPrune.keepingLive(registry, liveKeys: Set(byAlbum.keys))
        if live.count != registry.count {
            registry = live
            registryChanged = true
        }
        if registryChanged { saveRegistry(registry) }
        return didChange
    }

    private static func registryExtension(_ contentID: String,
                                          in registry: [String: ArtworkAlbumRecord]) -> String? {
        for album in registry.values {
            for disc in album.discs {
                if let candidate = disc.candidates.first(where: { $0.contentID == contentID }) {
                    return candidate.ext
                }
            }
        }
        return nil
    }

    static func albumKey(title: String, artist: String) -> String {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let a = artist.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return a.isEmpty ? t : t + "\0" + a
    }
    static func albumKey(title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    @discardableResult
    static func applyArtworkPass() -> Bool {
        guard !DatabaseStore.loadEntries().isEmpty else { return false }
        let changed = DatabaseStore.mutate { _ = reconcileArtwork(&$0) }
        removeUnreferencedArtwork()
        return changed
    }

    @discardableResult
    static func chooseDiscArtwork(albumKey: String, disc: Int, contentID: String?) -> Bool {
        var choices = loadChoices()
        if let contentID {
            choices.discAssignments[albumKey, default: [:]][disc] = contentID
        } else {
            choices.discAssignments[albumKey]?[disc] = nil
            if choices.discAssignments[albumKey]?.isEmpty == true {
                choices.discAssignments[albumKey] = nil
            }
        }
        saveChoices(choices)
        return applyArtworkPass()
    }

    static func albumViewDiscs() -> [String: Int] {
        loadChoices().albumViewDisc
    }

    static func setAlbumViewDisc(albumKey: String, disc: Int) {
        var choices = loadChoices()
        if disc > 1 {
            choices.albumViewDisc[albumKey] = disc
        } else {
            choices.albumViewDisc[albumKey] = nil
        }
        saveChoices(choices)
        MediaLibrary.databaseChanged()
    }

    struct ArtworkOption: Identifiable, Hashable, Sendable {
        var id: String { contentID }
        let contentID: String
        let fileURL: URL?
        let byteCount: Int
        let rows: Int
    }

    struct DiscArtworkOptions: Identifiable, Hashable, Sendable {
        var id: Int { disc }
        let disc: Int
        let currentContentID: String?
        let assignedContentID: String?
        let options: [ArtworkOption]
    }

    struct AlbumArtworkOptions: Identifiable, Hashable, Sendable {
        var id: String { key }
        let key: String
        let title: String
        let albumViewDisc: Int
        let discs: [DiscArtworkOptions]

        var hasChoices: Bool {
            discs.contains { $0.options.count > 1 } || discs.count > 1
        }
    }

    static func artworkChoicesModel() -> [AlbumArtworkOptions] {
        let entries = DatabaseStore.loadEntries()
        let registry = loadRegistry()
        let choices = loadChoices()

        var rowsByDisc: [String: [Int: [String: Int]]] = [:]
        for entry in entries.values {
            guard let key = albumKey(for: entry.item) else { continue }
            let disc = entry.item.coverDisc
            guard let identity = entry.item.artworkURL.flatMap({ slotIdentity(from: $0) }) else { continue }
            rowsByDisc[key, default: [:]][disc, default: [:]][identity.contentID, default: 0] += 1
        }

        var albums: [AlbumArtworkOptions] = []
        for albumKey in RegistryPrune.listed(registry.keys, withRows: Set(rowsByDisc.keys)) {
            guard let record = registry[albumKey], let discRows = rowsByDisc[albumKey] else { continue }
            let discs: [DiscArtworkOptions] = record.discs
                .sorted { $0.disc < $1.disc }
                .map { discRecord in
                    let assignment = choices.discAssignments[albumKey]?[discRecord.disc]
                    let liveRows = discRows[discRecord.disc] ?? [:]
                    let majorityID = liveRows.max { $0.value < $1.value }?.key
                    let options = discRecord.candidates
                        .sorted { lhs, rhs in
                            if lhs.rows != rhs.rows { return lhs.rows > rhs.rows }
                            return lhs.contentID < rhs.contentID
                        }
                        .map { candidate in
                            let url = slotArtworkFile(key: albumKey, disc: discRecord.disc,
                                                      contentID: candidate.contentID,
                                                      ext: candidate.ext)
                            return ArtworkOption(contentID: candidate.contentID,
                                                 fileURL: FileManager.default.fileExists(atPath: url.path)
                                                     ? url : nil,
                                                 byteCount: candidate.byteCount,
                                                 rows: liveRows[candidate.contentID] ?? candidate.rows)
                        }
                    return DiscArtworkOptions(disc: discRecord.disc,
                                              currentContentID: assignment ?? majorityID,
                                              assignedContentID: assignment,
                                              options: options)
                }
            albums.append(AlbumArtworkOptions(key: record.key,
                                              title: record.title,
                                              albumViewDisc: choices.albumViewDisc[albumKey] ?? 1,
                                              discs: discs))
        }
        return albums
    }

    struct CoverHolders: Sendable {
        var rows: [URL?] = []
        var registry: [String: ArtworkAlbumRecord] = [:]
        var userFiles: [URL?] = []
        var assigned: Set<String> = []
    }

    private static func fileNames(_ urls: [URL?]) -> Set<String> {
        Set(urls.compactMap { url in
            guard let url, url.isFileURL, !url.lastPathComponent.isEmpty else { return nil }
            return url.lastPathComponent
        })
    }

    static func removable(_ files: [URL], holders: CoverHolders, regenerating: Bool) -> [URL] {
        var keep = fileNames(holders.userFiles)
        if !regenerating {
            keep.formUnion(fileNames(holders.rows))
            for album in holders.registry.values {
                for disc in album.discs {
                    for candidate in disc.candidates {
                        keep.insert(slotArtworkFile(key: album.key, disc: disc.disc, contentID: candidate.contentID,
                                                    ext: candidate.ext).lastPathComponent)
                    }
                }
            }
        }
        return files.filter { file in
            guard !keep.contains(file.lastPathComponent) else { return false }
            guard let id = slotIdentity(from: file)?.contentID else { return true }
            return !holders.assigned.contains(id)
        }
    }

    private struct SavedAlbumCover: Decodable {
        let artworkFile: String?
    }

    private static func savedAlbumCovers() -> [URL?] {
        guard let data = FileDefaults.shared.data(forKey: "AMRAlbumFacts.v2") else { return [] }
        do {
            return try JSONDecoder().decode([String: SavedAlbumCover].self, from: data).values
                .map { cover in cover.artworkFile.map { artworkFolder.appendingPathComponent($0) } }
        } catch {
            SavedFiles.report("saved album covers unreadable", "saved album covers could not be read: \(error.localizedDescription)")
            return []
        }
    }

    private struct HeldOutside {
        var covers: [URL?] = []
        var archived: Set<String> = []
    }

    private static func heldOutsideLibrary() -> HeldOutside {
        let archived = LibraryScanner.listArchivedFiles()
        var covers = PlaylistStore.savedItems.map(\.artworkURL)
        covers += archived.map { LibraryScanner.archivedInfo(for: $0.url)?.artworkURL }
        covers += savedAlbumCovers()
        return HeldOutside(covers: covers, archived: Set(archived.map(\.url.lastPathComponent)))
    }

    private static func currentHolders(besides outside: HeldOutside) -> CoverHolders {
        let entries = DatabaseStore.loadEntries().values
        var holders = CoverHolders()
        holders.rows = entries.map(\.item.artworkURL)
        holders.registry = loadRegistry()
        holders.assigned = Set(loadChoices().discAssignments.values.flatMap(\.values))
        var user: [URL?] = DatabaseStore.loadTagOverrides().values.map { $0.customArtworkPath.map { URL(fileURLWithPath: $0) } }
        user += entries.filter { $0.item.localFileURL == nil }.map(\.item.artworkURL)
        user += outside.covers
        user += archivedNames().filter { !outside.archived.contains($0) }
            .map { LibraryScanner.archivedInfo(for: LibraryScanner.archiveFolder.appendingPathComponent($0))?.artworkURL }
        holders.userFiles = user
        return holders
    }

    private static func archivedNames() -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: LibraryScanner.archiveFolder.path)) ?? []
        return names.filter { !$0.hasPrefix(".") && LibraryScanner.supportedExtensions.contains(($0 as NSString).pathExtension.lowercased()) }
    }

    private static func listedArtworkFiles() -> [URL] {
        do {
            return try FileManager.default.contentsOfDirectory(
                at: artworkFolder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
        } catch CocoaError.fileReadNoSuchFile {
            return []
        } catch {
            SavedFiles.report("artwork folder unreadable", "the artwork folder could not be listed: \(error.localizedDescription)")
            return []
        }
    }

    private static func remove(_ files: [URL]) {
        for file in files {
            do { try FileManager.default.removeItem(at: file) } catch {
                SavedFiles.report("artwork not removed", "\(file.lastPathComponent) was not removed: \(error.localizedDescription)")
            }
        }
    }

    struct CoverRow: Sendable {
        let current: String
        let original: String?
    }

    static func automaticContent(_ rows: [CoverRow], bytes: (String) -> Int) -> String? {
        var counts: [String: Int] = [:]
        for row in rows { counts[row.original ?? row.current, default: 0] += 1 }
        return counts.max { a, b in
            if a.value != b.value { return a.value < b.value }
            if bytes(a.key) != bytes(b.key) { return bytes(a.key) < bytes(b.key) }
            return a.key > b.key
        }?.key
    }

    static func removeUnreferencedArtwork() {
        let files = listedArtworkFiles()
        let outside = heldOutsideLibrary()
        DatabaseStore.holdingWrites {
            remove(removable(files, holders: currentHolders(besides: outside), regenerating: false))
        }
    }

    static func ensureFolderExists() {
        try? FileManager.default.createDirectory(
            at: artworkFolder, withIntermediateDirectories: true
        )
    }

    static func wipeExtractedFiles() {
        let files = listedArtworkFiles()
        let outside = heldOutsideLibrary()
        DatabaseStore.holdingWrites {
            remove(removable(files, holders: currentHolders(besides: outside), regenerating: true))
        }
        registryFile.save([:])
    }
}
