import CryptoKit
import XCTest
@testable import Backroom

final class SavedFileTests: XCTestCase {
    private func scratch() -> (url: URL, backup: URL) {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock {
            Work.io.flushBlocking()
            try? FileManager.default.removeItem(at: folder)
        }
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
        XCTAssertEqual(try Data(contentsOf: paths.url), try StableJSON.encoder().encode([queen]))
    }

    func testTodaysFavoritesFileLoadsAndSavesTheSameBytes() throws {
        let paths = scratch()
        let today = Data("[\n  \"Queen/A Night at the Opera/01 Death on Two Legs.flac\",\n  \"module.tidal:123\"\n]".utf8)
        try today.write(to: paths.url)
        let format = SavedFileFormat<Set<String>>(
            encode: { try FavoritesFile.encode(keys: $0) },
            decode: { data in
                guard let keys = FavoritesFile.decode(data) else { throw SavedFileUnreadable() }
                return keys
            })
        let file = SavedFile<Set<String>>(url: paths.url, backupURL: paths.backup, format: format)
        let keys: Set<String> = ["local.Documents/Queen/A Night at the Opera/01 Death on Two Legs.flac", "module.tidal:123"]
        XCTAssertEqual(file.value, keys)
        file.save(keys)
        file.flush()
        XCTAssertEqual(try Data(contentsOf: paths.url), today)
    }

    private func databaseRow(_ id: String, source: TrackSource) -> DatabaseStore.StoredEntry {
        DatabaseStore.StoredEntry(
            modified: 700_000_000,
            item: MediaItem(id: id, title: "Bohemian Rhapsody", artistName: "Queen", albumTitle: "A Night at the Opera",
                            albumArtistName: "Queen", duration: 354, artworkURL: nil, source: source,
                            discNumber: 1, trackNumber: 11, genre: "Rock", year: 1975),
            version: DatabaseStore.databaseVersion)
    }

    func testTodaysLibraryDatabaseLoadsAndSavesTheSameBytes() throws {
        let paths = scratch()
        let local = DatabaseStore.folder.appendingPathComponent("Queen/A Night at the Opera/11 Bohemian Rhapsody.flac")
        let rows = [
            databaseRow("catalog.123", source: .catalogTrack(provider: "apple", trackID: "123",
                                                             streamURL: URL(string: "https://example.com/a.m4a")!)),
            databaseRow(DatabaseStore.localID(local), source: .localFile(fileURL: URL(fileURLWithPath: DatabaseStore.canonicalLocalPath(local.path)))),
        ]
        let today = try StableJSON.encoder().encode(rows)
        try today.write(to: paths.url)
        let file = SavedFile<[DatabaseStore.StoredEntry]>(url: paths.url, backupURL: paths.backup,
                                                          format: DatabaseStore.databaseFormat)
        let loaded = try XCTUnwrap(file.value)
        XCTAssertEqual(loaded.map(\.item), rows.map(\.item))
        file.save(loaded)
        file.flush()
        XCTAssertEqual(try Data(contentsOf: paths.url), today)
    }

    func testLibraryDatabaseFromAnOldContainerLoadsWithTodaysPaths() throws {
        let paths = scratch()
        let old = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/OLD-UUID/Documents/Queen/x.flac")
        try StableJSON.encoder().encode([databaseRow("local.\(old.path)", source: .localFile(fileURL: old))]).write(to: paths.url)
        let file = SavedFile<[DatabaseStore.StoredEntry]>(url: paths.url, backupURL: paths.backup,
                                                          format: DatabaseStore.databaseFormat)
        let live = DatabaseStore.folder.appendingPathComponent("Queen/x.flac")
        XCTAssertEqual(file.value?.first?.item.id, DatabaseStore.localID(live))
    }

    func testTodaysCredentialsFileLoadsAndSavesTheSameBytes() throws {
        let paths = scratch()
        let key = CryptoKit.SymmetricKey(data: Data(repeating: 7, count: 32))
        let nonce = try CryptoKit.AES.GCM.Nonce(data: Data(repeating: 3, count: 12))
        let secrets = ["lastfm.session": "abc", "spotify.secret": "xyz"]
        let sealed = try XCTUnwrap(CryptoKit.AES.GCM.seal(StableJSON.encoder().encode(secrets), using: key, nonce: nonce).combined)
        let today = try JSONSerialization.data(
            withJSONObject: ["v": 1, "data": sealed.base64EncodedString()], options: [.prettyPrinted, .sortedKeys])
        try today.write(to: paths.url)
        let format = CredentialsFile.format(key: { key }, nonce: nonce)
        let file = SavedFile<[String: String]>(url: paths.url, backupURL: paths.backup, format: format)
        XCTAssertEqual(file.value, secrets)
        file.save(secrets)
        file.flush()
        XCTAssertEqual(try Data(contentsOf: paths.url), today)
        XCTAssertEqual(try Data(contentsOf: paths.backup), today)
    }

    func testCredentialsFileSealsEverySaveWithAFreshNonce() throws {
        let key = CryptoKit.SymmetricKey(data: Data(repeating: 7, count: 32))
        let format = CredentialsFile.format(key: { key })
        let first = try format.encode(["a": "b"])
        let second = try format.encode(["a": "b"])
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(try format.decode(first), ["a": "b"])
        XCTAssertEqual(try format.decode(second), ["a": "b"])
    }

    func testCredentialsFileFromAnotherKeyIsEmpty() throws {
        let paths = scratch()
        let key = CryptoKit.SymmetricKey(data: Data(repeating: 7, count: 32))
        let other = CryptoKit.SymmetricKey(data: Data(repeating: 9, count: 32))
        let writer = SavedFile<[String: String]>(url: paths.url, backupURL: paths.backup,
                                                 format: CredentialsFile.format(key: { key }))
        writer.save(["a": "b"])
        writer.flush()
        let reader = SavedFile<[String: String]>(url: paths.url, backupURL: paths.backup,
                                                 format: CredentialsFile.format(key: { other }))
        XCTAssertNil(reader.value)
    }

    func testRemovedFileIsGoneAndEmpty() throws {
        let paths = scratch()
        let file = SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json)
        file.save([1])
        file.remove()
        XCTAssertFalse(FileManager.default.fileExists(atPath: paths.url.path))
        XCTAssertNil(file.value)
        file.save([2])
        file.flush()
        XCTAssertEqual(SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json).value, [2])
    }

    func testADamagedFileIsKeptBesideTheNewSave() throws {
        let paths = scratch()
        try Data("{ not json".utf8).write(to: paths.url)
        let file = SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json)
        XCTAssertNil(file.value)
        file.save([1])
        file.flush()
        let aside = paths.url.appendingPathExtension("unreadable")
        XCTAssertEqual(try String(contentsOf: aside, encoding: .utf8), "{ not json")
        XCTAssertEqual(SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json).value, [1])
    }

    func testAFileThatCannotBeOpenedIsNeverWrittenOver() throws {
        let paths = scratch()
        try Data("[7]".utf8).write(to: paths.url)
        try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: paths.url.path)
        let file = SavedFile<[Int]>(url: paths.url, backupURL: paths.backup, format: .json)
        file.update(default: []) { $0.append(1) }
        file.flush()
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: paths.url.path)
        XCTAssertEqual(try String(contentsOf: paths.url, encoding: .utf8), "[7]")
        XCTAssertEqual(file.value, [7])
    }

    func testSavingOverAnUnreadableCredentialsFileKeepsTheOldBytes() throws {
        let paths = scratch()
        let key = CryptoKit.SymmetricKey(data: Data(repeating: 7, count: 32))
        let other = CryptoKit.SymmetricKey(data: Data(repeating: 9, count: 32))
        let writer = SavedFile<[String: String]>(url: paths.url, backupURL: paths.backup,
                                                 format: CredentialsFile.format(key: { key }))
        writer.save(["a": "b"])
        writer.flush()
        let before = try Data(contentsOf: paths.url)
        let reader = SavedFile<[String: String]>(url: paths.url, backupURL: paths.backup,
                                                 format: CredentialsFile.format(key: { other }))
        XCTAssertNil(reader.value)
        reader.save(["c": "d"])
        reader.flush()
        XCTAssertEqual(try Data(contentsOf: paths.url.appendingPathExtension("unreadable")), before)
    }

    func testRegenerateKeepsStreamedSongsAndRereadsFiles() {
        let streamed = databaseRow("catalog.123", source: .catalogTrack(provider: "apple", trackID: "123",
                                                                       streamURL: URL(string: "https://example.com/a.m4a")!))
        let file = databaseRow("local./x.flac", source: .localFile(fileURL: URL(fileURLWithPath: "/x.flac")))
        let kept = DatabaseStore.rowsKeptByRegenerate(["catalog.123": streamed, "/x.flac": file])
        XCTAssertEqual(Array(kept.keys), ["catalog.123"])
    }
}
