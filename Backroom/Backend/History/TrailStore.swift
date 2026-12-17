import Foundation

@MainActor
final class TrailStore {
    static let shared = TrailStore(folder: TrailStore.place)

    static let place: URL = {
        let fm = FileManager.default
        var folder = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Trail", isDirectory: true)
        try? fm.createDirectory(at: folder, withIntermediateDirectories: true)
        try? fm.setAttributes([.protectionKey: FileProtectionType.completeUnlessOpen], ofItemAtPath: folder.path)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? folder.setResourceValues(values)
        let old = DatabaseStore.folder
            .appendingPathComponent(HistoryStore.folderName, isDirectory: true)
            .appendingPathComponent("Trail", isDirectory: true)
        for name in (try? fm.contentsOfDirectory(atPath: old.path)) ?? [] {
            let from = old.appendingPathComponent(name)
            let to = folder.appendingPathComponent(name)
            if fm.fileExists(atPath: to.path) { continue }
            try? fm.moveItem(at: from, to: to)
            try? fm.setAttributes([.protectionKey: FileProtectionType.completeUnlessOpen], ofItemAtPath: to.path)
        }
        if ((try? fm.contentsOfDirectory(atPath: old.path)) ?? []).allSatisfy({ fm.fileExists(atPath: folder.appendingPathComponent($0).path) }) {
            try? fm.removeItem(at: old)
        }
        return folder
    }()

    private let files: SavedFolder<[TrailPoint]>
    private(set) var version = 0

    init(folder: URL) {
        files = SavedFolder(directory: folder)
    }

    private static let months: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }()

    private static func file(for date: Date) -> String {
        let parts = months.dateComponents([.year, .month], from: date)
        return String(format: "%04d-%02d.json", parts.year ?? 0, parts.month ?? 0)
    }

    func add(_ points: [TrailPoint]) {
        guard !points.isEmpty else { return }
        for (name, added) in Dictionary(grouping: points, by: { Self.file(for: $0.at) }) {
            files.revise(name) { saved in (saved ?? []) + added }
        }
        version += 1
    }

    func all() async -> [TrailPoint] {
        let files = files
        let names = files.names().filter { $0.hasSuffix(".json") }.sorted()
        var points: [TrailPoint] = []
        for name in names {
            points += await files.load(name) ?? []
        }
        return points
    }

    func newest() async -> TrailPoint? {
        let files = files
        guard let name = files.names().filter({ $0.hasSuffix(".json") }).max() else { return nil }
        return await files.load(name)?.max { $0.at < $1.at }
    }

    func clear() {
        files.removeAll()
        version += 1
    }
}
