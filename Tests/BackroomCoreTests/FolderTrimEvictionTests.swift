import Foundation
import Testing
@testable import BackroomCore

struct FolderTrimEvictionTests {
    private func entry(_ name: String, _ size: Int, _ age: Int) -> FolderTrim.Entry {
        FolderTrim.Entry(url: URL(fileURLWithPath: "/cache/\(name)"), size: size,
                         date: Date(timeIntervalSince1970: 1_000_000 + Double(age)))
    }

    private func names(_ urls: [URL]?) -> [String] { (urls ?? []).map(\.lastPathComponent) }

    @Test func nothingGoesAtOrUnderTheLimit() {
        let entries = [entry("a", 40, 1), entry("b", 60, 2)]
        #expect(FolderTrim.evictions(entries, limit: 100).isEmpty, "a folder exactly at its limit loses nothing")
        #expect(names(FolderTrim.evictions(entries, limit: 99)) == ["a"], "one byte over drops the oldest")
    }

    @Test func oldestGoFirstAndStopOnceUnderTheLimit() {
        let entries = [entry("new", 50, 30), entry("old", 50, 10), entry("mid", 50, 20)]
        #expect(names(FolderTrim.evictions(entries, limit: 100)) == ["old"], "only the oldest goes when that is enough")
        #expect(names(FolderTrim.evictions(entries, limit: 50)) == ["old", "mid"], "the next oldest follow until the folder fits")
    }

    @Test func keptFilesAreNeverEvicted() {
        let entries = [entry("old", 50, 10), entry("mid", 50, 20), entry("new", 50, 30)]
        let gone = FolderTrim.evictions(entries, limit: 100) { $0.lastPathComponent == "old" }
        #expect(names(gone) == ["mid"], "a kept file is skipped and the next oldest goes")
    }

    @Test func roomLeavesSpaceForTheNewFile() {
        let entries = [entry("old", 40, 10), entry("new", 60, 20)]
        #expect(names(FolderTrim.room(for: 40, in: entries, limit: 100)) == ["old"], "the folder is cut so the new file fits exactly")
        #expect(names(FolderTrim.room(for: 0, in: entries, limit: 100)) == [], "a zero-size file needs no room")
        #expect(FolderTrim.room(for: 100, in: entries, limit: 100) != nil, "a file as big as the limit fits once everything goes")
        #expect(FolderTrim.room(for: 101, in: entries, limit: 100) == nil, "a file bigger than the limit never fits")
        #expect(FolderTrim.room(for: -1, in: entries, limit: 100) == nil, "a negative size is refused")
    }

    @Test func roomFailsWhenKeptFilesBlockIt() {
        let entries = [entry("old", 40, 10), entry("new", 60, 20)]
        #expect(FolderTrim.room(for: 50, in: entries, limit: 100, keeping: { $0.lastPathComponent == "new" }) == nil,
               "kept files that leave too little space make room fail")
    }

    @Test func trimDeletesOldestFilesOnDisk() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("foldertrim-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        for (index, name) in ["old", "new"].enumerated() {
            let url = folder.appendingPathComponent(name)
            try Data(count: 50).write(to: url)
            try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 1_000_000 + Double(index * 100))],
                                                  ofItemAtPath: url.path)
        }
        FolderTrim.trim(folder, limit: 60)
        let left = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        #expect(left == ["new"], "trim removes the older file from disk")
        #expect(FolderTrim.makeRoom(for: 20, in: folder, limit: 60), "makeRoom reports success when room can be made")
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty, "makeRoom removes files to fit the new one")
    }
}
