import Foundation
import Observation

struct CleanRecord: Codable, Equatable, Sendable {
    var file: String
    var fades: [CleanFade]
    var wordCount: Int
    var unclear: [Double]
    var listVersion: Int
    var playClean: Bool
    var made: Date
}

@MainActor
@Observable
final class CleanLibrary {
    static let shared = CleanLibrary()

    nonisolated static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Clean", isDirectory: true)
    }

    @ObservationIgnored private let saved = SavedFile<[String: CleanRecord]>("Clean Songs.json", format: .json)
    private(set) var records: [String: CleanRecord] = [:]

    private init() {
        records = saved.value ?? [:]
    }

    nonisolated static func fileName(for id: String) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in id.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return String(format: "%016llx.m4a", hash)
    }

    nonisolated static func fileURL(for id: String) -> URL {
        folder.appendingPathComponent(fileName(for: id))
    }

    func record(for id: String?) -> CleanRecord? {
        guard let id, let record = records[id],
              FileManager.default.fileExists(atPath: Self.folder.appendingPathComponent(record.file).path) else { return nil }
        return record
    }

    func isClean(_ id: String?) -> Bool {
        CleanAccess.allowed && record(for: id)?.playClean == true
    }

    func hasCleanCopy(_ id: String?) -> Bool {
        record(for: id) != nil
    }

    func badgeLetter(for id: String?) -> String {
        isClean(id) ? "C" : "E"
    }

    func cleanURL(for id: String) -> URL? {
        guard CleanAccess.allowed, let record = record(for: id), record.playClean else { return nil }
        return Self.folder.appendingPathComponent(record.file)
    }

    func store(_ record: CleanRecord, for id: String) {
        records[id] = record
        saved.save(records)
    }

    func setPlayClean(_ on: Bool, for id: String) {
        guard let file = records[id]?.file else { return }
        for (key, record) in records where record.file == file {
            var changed = record
            changed.playClean = on
            records[key] = changed
        }
        saved.save(records)
    }

    func prune(libraryIDs: Set<String>) {
        let plan = CleanPrune.plan(files: records.mapValues(\.file), libraryIDs: libraryIDs, saved: AlbumDownloads.saved)
        guard !plan.droppedIDs.isEmpty else { return }
        for id in plan.droppedIDs { records[id] = nil }
        saved.save(records)
        for file in plan.droppedFiles {
            try? FileManager.default.removeItem(at: Self.folder.appendingPathComponent(file))
        }
    }

    func removeAll() {
        records = [:]
        saved.save(records)
        try? FileManager.default.removeItem(at: Self.folder)
    }
}

enum CleanBadge {
    @MainActor
    static func letter(for id: String?) -> String {
        CleanLibrary.shared.badgeLetter(for: id)
    }
}

enum CleanAccess {
    @MainActor
    static var allowed: Bool {
        #if DEBUG
        LanternAsk.allows(debug: true) { Lantern.allows(.extras) }
        #else
        LanternAsk.allows(debug: false) { Lantern.allows(.extras) }
        #endif
    }
}
