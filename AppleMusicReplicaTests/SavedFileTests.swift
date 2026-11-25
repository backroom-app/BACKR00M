import XCTest
@testable import AppleMusicReplica

final class SavedFileTests: XCTestCase {
    private func scratch() -> (url: URL, backup: URL) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return (folder.appendingPathComponent("Scrobble Queue.json"),
                folder.appendingPathComponent("backup", isDirectory: true).appendingPathComponent("Scrobble Queue.json"))
    }

    private let queen = ScrobbleItem(artist: "Queen", track: "Bohemian Rhapsody", album: "A Night at the Opera",
                                     albumArtist: "Queen", timestamp: Date(timeIntervalSinceReferenceDate: 700_000_000),
                                     duration: 354)

    func testCoalescedWritesLeaveTheLastValue() throws {
        let paths = scratch()
        let file = SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json)
        for n in 0..<500 { file.save([n]) }
        XCTAssertEqual(file.value, [499])
        file.flush()
        let onDisk = try JSONDecoder().decode([Int].self, from: Data(contentsOf: paths.url))
        XCTAssertEqual(onDisk, [499])
        XCTAssertEqual(SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json).value, [499])
    }

    func testUpdatesFromManyThreadsAreAllKept() {
        let paths = scratch()
        let file = SavedFile<[String: Int]>(url: paths.url, backupURL: paths.backup, format: .json)
        DispatchQueue.concurrentPerform(iterations: 200) { n in
            file.update(default: [:]) { $0["k\(n)"] = n }
        }
        file.flush()
        XCTAssertEqual(SavedFile<[String: Int]>(url: paths.url, backupURL: paths.backup, format: .json).value?.count, 200)
    }

    func testCorruptFileFallsBackToBackup() throws {
        let paths = scratch()
        let file = SavedFile<[ScrobbleItem]>(url: paths.url, backupURL: paths.backup, format: .json)
        file.save([queen])
        file.flush()
        try Data("{ not json".utf8).write(to: paths.url)
        XCTAssertEqual(SavedFile<[ScrobbleItem]>(url: paths.url, backupURL: paths.backup, format: .json).value, [queen])
    }

    func testMissingFileIsEmptyEvenWithABackup() throws {
        let paths = scratch()
        let file = SavedFile<[ScrobbleItem]>(url: paths.url, backupURL: paths.backup, format: .json)
        file.save([queen])
        file.flush()
        try FileManager.default.removeItem(at: paths.url)
        XCTAssertNil(SavedFile<[ScrobbleItem]>(url: paths.url, backupURL: paths.backup, format: .json).value)
    }

    func testTodaysScrobbleQueueLoadsAndSavesTheSameBytes() throws {
        let paths = scratch()
        let today = #"[{"artist":"Queen","track":"Bohemian Rhapsody","album":"A Night at the Opera","albumArtist":"Queen","timestamp":700000000,"duration":354}]"#
        try Data(today.utf8).write(to: paths.url)
        let file = SavedFile<[ScrobbleItem]>(url: paths.url, backupURL: paths.backup, format: .json)
        XCTAssertEqual(file.value, [queen])
        file.save([queen])
        file.flush()
        XCTAssertEqual(try Data(contentsOf: paths.url), try JSONEncoder().encode([queen]))
    }

    func testTodaysFavoritesFileLoadsAndSavesTheSameBytes() throws {
        let paths = scratch()
        let today = Data("[\n  \"Queen/A Night at the Opera/01 Death on Two Legs.flac\",\n  \"module.tidal:123\"\n]".utf8)
        try today.write(to: paths.url)
        let file = SavedFile<Set<String>>(url: paths.url, backupURL: paths.backup, format: FavoritesFile.format)
        let keys: Set<String> = ["local.Documents/Queen/A Night at the Opera/01 Death on Two Legs.flac", "module.tidal:123"]
        XCTAssertEqual(file.value, keys)
        file.save(keys)
        file.flush()
        XCTAssertEqual(try Data(contentsOf: paths.url), FavoritesFile.encode(keys: keys))
    }
}
