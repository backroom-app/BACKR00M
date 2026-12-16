import Foundation

protocol AppDataFile: AnyObject, Sendable {
    func reloadFromDisk()
}

final class AppDataRegistry: Sendable {
    static let tracked: [String] = [
        "Library Database.json", "Tag Overrides.json",
        "Merge Groups.json", "Playlists.json", "Play History.json",
        "Artwork Registry.json", "Artwork Choices.json", "Scrobble Queue.json",
        "Modules.json", "settings.json", FavoritesFile.name,
        "Pending Downloads.json", "Retired Stream Rows.json",
        "Favorite Items.json", "Lyric Overrides.json", "Pin History.json",
        "Past Recaps.json", "Module Scrobble Queue.json", "Tracker Recipes.json", "My Trackers.json",
    ]

    static let live = AppDataRegistry(
        folder: DatabaseStore.folder,
        outsideFiles: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AppData", isDirectory: true))

    enum Kind { case deleted, modified }
    struct Change { let name: String; let kind: Kind }

    private struct FileSeen {
        let size: Int
        let modified: Date

        static func of(_ url: URL) -> FileSeen? {
            guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
                  let size = (attributes[.size] as? NSNumber)?.intValue,
                  let modified = attributes[.modificationDate] as? Date else { return nil }
            return FileSeen(size: size, modified: modified)
        }
    }

    private struct Entry: Codable {
        let sha256: String
        var previous: String?
        var size: Int?
        var modified: Date?

        init(sha256: String, previous: String? = nil, stamp: FileSeen? = nil) {
            self.sha256 = sha256
            self.previous = previous
            size = stamp?.size
            modified = stamp?.modified
        }

        func matches(_ stamp: FileSeen) -> Bool {
            guard let size, let modified else { return false }
            return size == stamp.size && abs(modified.timeIntervalSince(stamp.modified)) < 0.000_001
        }

        mutating func stamp(_ stamp: FileSeen) {
            size = stamp.size
            modified = stamp.modified
        }
    }

    private struct Watched {
        weak var file: (any AppDataFile)?
    }

    private struct State {
        var found: [Change]?
        var asking: Set<String> = []
        var waiting: [String: Data] = [:]
        var answered: [@MainActor @Sendable () -> Void] = []
        var files: [String: [Watched]] = [:]
    }

    let folder: URL
    let tracked: [String]
    private let outsideFiles: URL
    private let state = Locked(State())

    init(folder: URL, outsideFiles: URL, tracked: [String] = AppDataRegistry.tracked) {
        self.folder = folder
        self.outsideFiles = outsideFiles
        self.tracked = tracked
    }

    private var manifestURL: URL { outsideFiles.appendingPathComponent("manifest.json") }
    private var backupFolder: URL { outsideFiles.appendingPathComponent("backup", isDirectory: true) }
    func backupURL(_ name: String) -> URL {
        backupFolder.appendingPathComponent(name)
    }

    func isTracked(_ url: URL) -> Bool {
        tracked.contains(url.lastPathComponent)
            && url.deletingLastPathComponent().standardizedFileURL.path == folder.standardizedFileURL.path
    }
    func fileURL(_ name: String) -> URL { folder.appendingPathComponent(name) }

    var hasManifest: Bool { FileManager.default.fileExists(atPath: manifestURL.path) }

    private static func digest(_ data: Data) -> String {
        Hashing.sha256Hex(data)
    }

    private static func isReadable(_ data: Data) -> Bool {
        (try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])) != nil
    }

    private func keepBackup(_ name: String, _ data: Data) {
        do {
            try FileManager.default.createDirectory(at: backupFolder, withIntermediateDirectories: true)
            try data.write(to: backupURL(name), options: .atomic)
        } catch {
            SavedFiles.report("data backup failed \(name)", "\(name) backup was not saved: \(error.localizedDescription)")
        }
    }

    private func record(_ name: String, _ data: Data, in m: inout [String: Entry]) {
        m[name] = Entry(sha256: Self.digest(data), stamp: FileSeen.of(fileURL(name)))
        guard Self.isReadable(data) else { return }
        keepBackup(name, data)
    }

    private func manifest() -> [String: Entry] {
        guard let data = try? Data(contentsOf: manifestURL) else { return [:] }
        return (try? JSONDecoder().decode([String: Entry].self, from: data)) ?? [:]
    }

    private func saveManifest(_ m: [String: Entry]) {
        do {
            try FileManager.default.createDirectory(at: outsideFiles, withIntermediateDirectories: true)
            try StableJSON.encoder().encode(m).write(to: manifestURL, options: .atomic)
        } catch {
            SavedFiles.report("data record failed", "the saved-data record was not written: \(error.localizedDescription)")
        }
    }

    private func check(_ s: inout State) -> [Change] {
        if let found = s.found { return found }
        var m = manifest()
        var found: [Change] = []
        var restamped = false
        for (name, entry) in m {
            let stamp = FileSeen.of(fileURL(name))
            if let stamp, entry.matches(stamp) { continue }
            guard let data = try? Data(contentsOf: fileURL(name)) else {
                found.append(Change(name: name, kind: .deleted))
                continue
            }
            let now = Self.digest(data)
            if now != entry.sha256, now != entry.previous {
                found.append(Change(name: name, kind: .modified))
            } else if let stamp {
                m[name]?.stamp(stamp)
                restamped = true
            }
        }
        found.sort { $0.name < $1.name }
        let before = m.count
        if found.isEmpty {
            for name in tracked where m[name] == nil {
                guard let data = try? Data(contentsOf: fileURL(name)) else { continue }
                record(name, data, in: &m)
            }
        }
        if restamped || m.count != before { saveManifest(m) }
        s.found = found
        s.asking = Set(found.map(\.name))
        return found
    }

    private func commit(_ name: String, _ data: Data) throws {
        var m = manifest()
        m[name] = Entry(sha256: Self.digest(data), previous: m[name]?.sha256)
        saveManifest(m)
        try data.write(to: fileURL(name), options: .atomic)
        keepBackup(name, data)
        guard let stamp = FileSeen.of(fileURL(name)) else { return }
        m[name]?.stamp(stamp)
        saveManifest(m)
    }

    private func finishAnswer(_ s: inout State) -> [@MainActor @Sendable () -> Void] {
        s.asking = []
        let waiting = s.waiting
        s.waiting = [:]
        for (name, data) in waiting.sorted(by: { $0.key < $1.key }) {
            do { try commit(name, data) } catch {
                SavedFiles.report("saved write failed \(name)", "\(name) was not saved: \(error.localizedDescription)")
            }
        }
        let answered = s.answered
        s.answered = []
        return answered
    }

    private func run(_ bodies: [@MainActor @Sendable () -> Void]) {
        guard !bodies.isEmpty else { return }
        if Thread.isMainThread {
            MainActor.assumeIsolated { bodies.forEach { $0() } }
        } else {
            Task { @MainActor in bodies.forEach { $0() } }
        }
    }

    func watch(_ file: any AppDataFile, as name: String) {
        state.withLock { s in
            s.files[name, default: []].removeAll { $0.file == nil }
            s.files[name, default: []].append(Watched(file: file))
        }
    }

    func changes() -> [Change] {
        state.withLock { check(&$0) }
    }

    func snapshot() {
        let answered = state.withLock { s in
            _ = check(&s)
            let answered = finishAnswer(&s)
            var m: [String: Entry] = [:]
            for name in tracked {
                guard let data = try? Data(contentsOf: fileURL(name)) else { continue }
                record(name, data, in: &m)
            }
            saveManifest(m)
            return answered
        }
        run(answered)
    }

    func write(_ data: Data, to url: URL) throws {
        guard isTracked(url) else {
            try data.write(to: url, options: .atomic)
            return
        }
        let name = url.lastPathComponent
        try state.withLock { s in
            _ = check(&s)
            guard s.asking.isEmpty else {
                s.waiting[name] = data
                return
            }
            try commit(name, data)
        }
    }

    @MainActor
    func whenAnswered(_ body: @escaping @MainActor @Sendable () -> Void) {
        let now = state.withLock { s in
            _ = check(&s)
            guard !s.asking.isEmpty else { return true }
            s.answered.append(body)
            return false
        }
        if now { body() }
    }

    @discardableResult
    func revert(_ name: String) -> Bool {
        let (restored, files, answered) = state.withLock { s in
            _ = check(&s)
            s.waiting[name] = nil
            var m = manifest()
            var restored = false
            if let data = try? Data(contentsOf: backupURL(name)) {
                do {
                    try data.write(to: fileURL(name), options: .atomic)
                    m[name] = Entry(sha256: Self.digest(data), stamp: FileSeen.of(fileURL(name)))
                    restored = true
                } catch {
                    SavedFiles.report("data undo failed \(name)", "\(name) could not be put back: \(error.localizedDescription)")
                }
            } else {
                m[name] = nil
            }
            saveManifest(m)
            let wasAsking = s.asking.remove(name) != nil
            let answered = wasAsking && s.asking.isEmpty ? finishAnswer(&s) : []
            return (restored, s.files[name]?.compactMap(\.file) ?? [], answered)
        }
        files.forEach { $0.reloadFromDisk() }
        run(answered)
        return restored
    }

    static var hasManifest: Bool { live.hasManifest }
    static func backupURL(_ name: String) -> URL { live.backupURL(name) }
    static func isTracked(_ url: URL) -> Bool { live.isTracked(url) }
    static func changes() -> [Change] { live.changes() }
    static func snapshot() { live.snapshot() }
    static func write(_ data: Data, to url: URL) throws { try live.write(data, to: url) }
    @discardableResult
    static func revert(_ name: String) -> Bool { live.revert(name) }
}
