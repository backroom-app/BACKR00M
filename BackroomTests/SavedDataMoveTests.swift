import XCTest
@testable import Backroom

@MainActor
final class SavedDataMoveTests: XCTestCase {
    private struct Sandbox {
        let folder: URL
        let settings: FileDefaults
        let settingsURL: URL

        init() {
            folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            settingsURL = folder.appendingPathComponent("settings.json")
            settings = FileDefaults(url: settingsURL,
                                    backupURL: folder.appendingPathComponent("backup").appendingPathComponent("settings.json"))
        }

        func file<Value: Codable & Sendable>(_ name: String, as type: Value.Type = Value.self) -> SavedFile<Value> {
            SavedFile<Value>(url: url(name), backupURL: folder.appendingPathComponent("backup").appendingPathComponent(name),
                             format: .json)
        }

        func url(_ name: String) -> URL { folder.appendingPathComponent(name) }

        func settingsKeysOnDisk() throws -> Set<String> {
            settings.flush()
            let data = try Data(contentsOf: settingsURL)
            let root = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
            return Set(root.keys)
        }

        func decoded<Value: Decodable>(_ name: String, as type: Value.Type = Value.self) throws -> Value {
            try JSONDecoder().decode(Value.self, from: Data(contentsOf: url(name)))
        }
    }

    private func sandbox() -> Sandbox {
        let box = Sandbox()
        let folder = box.folder
        addTeardownBlock {
            Work.io.flushBlocking()
            try? FileManager.default.removeItem(at: folder)
        }
        return box
    }

    private func streamed(_ id: String, title: String) -> MediaItem {
        MediaItem(id: id, title: title, artistName: "Queen", albumTitle: "A Night at the Opera",
                  albumArtistName: "Queen", duration: 354, artworkURL: nil,
                  source: .catalogTrack(provider: "apple", trackID: id, streamURL: URL(string: "https://example.com/\(id).m4a")!),
                  discNumber: 1, trackNumber: 11, genre: "Rock", year: 1975)
    }

    private func sheet(_ lines: [String]) -> Lyrics {
        Lyrics(lines: lines.enumerated().map { LyricLine(time: TimeInterval($0.offset * 4), text: $0.element) })
    }

    private func texts(_ sheet: Lyrics?) -> [String]? { sheet?.lines.map(\.text) }

    private func session(_ track: MediaItem) -> SavedPlaybackSession {
        SavedPlaybackSession(track: track, queue: [track], queuePosition: 0, elapsed: 83.5, queueDuration: 354)
    }

    private func assertSame(_ got: SavedPlaybackSession?, _ want: SavedPlaybackSession, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(got?.track, want.track, file: file, line: line)
        XCTAssertEqual(got?.queue, want.queue, file: file, line: line)
        XCTAssertEqual(got?.queuePosition, want.queuePosition, file: file, line: line)
        XCTAssertEqual(got?.elapsed, want.elapsed, file: file, line: line)
        XCTAssertEqual(got?.queueDuration, want.queueDuration, file: file, line: line)
    }

    private let favoritesKey = "favorites.items.v1"

    func testFavoriteItemsMoveOnceAndKeepEverything() throws {
        let box = sandbox()
        let old = [streamed("a1", title: "Death on Two Legs"), streamed("a2", title: "Bohemian Rhapsody")]
        box.settings.set(try JSONEncoder().encode(old), forKey: favoritesKey)

        let file = box.file("Favorite Items.json", as: [MediaItem].self)
        let loaded = FavoritesStore.loadStoredItems(itemsKey: favoritesKey, saved: file.value, fileName: "Favorite Items.json", defaults: box.settings)
        XCTAssertEqual(loaded.items, old)
        XCTAssertTrue(loaded.moved)
        file.save(loaded.items)
        file.flush()
        XCTAssertEqual(try box.decoded("Favorite Items.json", as: [MediaItem].self), old)
        XCTAssertFalse(try box.settingsKeysOnDisk().contains(favoritesKey))

        let moved = try Data(contentsOf: box.url("Favorite Items.json"))
        let relaunched = box.file("Favorite Items.json", as: [MediaItem].self)
        let again = FavoritesStore.loadStoredItems(itemsKey: favoritesKey, saved: relaunched.value, fileName: "Favorite Items.json", defaults: box.settings)
        XCTAssertEqual(again.items, old)
        XCTAssertFalse(again.moved)
        relaunched.flush()
        XCTAssertEqual(try Data(contentsOf: box.url("Favorite Items.json")), moved)
    }

    func testFavoriteItemsNewFileWinsAndLeavesTheOldKeyAlone() throws {
        let box = sandbox()
        let oldValue = [streamed("a1", title: "Old")]
        let newValue = [streamed("b1", title: "New 1"), streamed("b2", title: "New 2")]
        box.settings.set(try JSONEncoder().encode(oldValue), forKey: favoritesKey)
        let seed = box.file("Favorite Items.json", as: [MediaItem].self)
        seed.save(newValue)
        seed.flush()

        let file = box.file("Favorite Items.json", as: [MediaItem].self)
        let loaded = FavoritesStore.loadStoredItems(itemsKey: favoritesKey, saved: file.value, fileName: "Favorite Items.json", defaults: box.settings)
        XCTAssertEqual(loaded.items, newValue)
        XCTAssertFalse(loaded.moved)
        file.flush()
        XCTAssertEqual(try box.decoded("Favorite Items.json", as: [MediaItem].self), newValue)
        XCTAssertTrue(try box.settingsKeysOnDisk().contains(favoritesKey))
    }

    func testFavoriteItemsWithNothingSavedStayEmptyAndWriteNoFile() throws {
        let box = sandbox()
        let file = box.file("Favorite Items.json", as: [MediaItem].self)
        let loaded = FavoritesStore.loadStoredItems(itemsKey: favoritesKey, saved: file.value, fileName: "Favorite Items.json", defaults: box.settings)
        XCTAssertEqual(loaded.items, [])
        XCTAssertFalse(loaded.moved)
        file.flush()
        XCTAssertFalse(FileManager.default.fileExists(atPath: box.url("Favorite Items.json").path))
    }

    func testRemovingASettingThatIsNotThereWritesNothing() throws {
        let box = sandbox()
        box.settings.removeObject(forKey: "favorites.songs.v1")
        box.settings.flush()
        XCTAssertFalse(FileManager.default.fileExists(atPath: box.settingsURL.path))
    }

    private let sessionKey = "AMRLastPlaybackSession"

    func testPlaybackSessionMovesOnceAndKeepsEverything() throws {
        let box = sandbox()
        let old = session(streamed("p1", title: "Bohemian Rhapsody"))
        box.settings.set(try JSONEncoder().encode(old), forKey: sessionKey)

        let file = box.file("Playback Session.json", as: SavedPlaybackSession.self)
        assertSame(PlaybackSessionStore(file: file, defaults: box.settings).load(), old)
        file.flush()
        assertSame(try box.decoded("Playback Session.json", as: SavedPlaybackSession.self), old)
        XCTAssertFalse(try box.settingsKeysOnDisk().contains(sessionKey))

        let moved = try Data(contentsOf: box.url("Playback Session.json"))
        let relaunched = box.file("Playback Session.json", as: SavedPlaybackSession.self)
        assertSame(PlaybackSessionStore(file: relaunched, defaults: box.settings).load(), old)
        relaunched.flush()
        XCTAssertEqual(try Data(contentsOf: box.url("Playback Session.json")), moved)
    }

    func testPlaybackSessionNewFileWinsAndLeavesTheOldKeyAlone() throws {
        let box = sandbox()
        let oldValue = session(streamed("p1", title: "Old"))
        let newValue = session(streamed("p2", title: "New"))
        box.settings.set(try JSONEncoder().encode(oldValue), forKey: sessionKey)
        let seed = box.file("Playback Session.json", as: SavedPlaybackSession.self)
        seed.save(newValue)
        seed.flush()

        let file = box.file("Playback Session.json", as: SavedPlaybackSession.self)
        assertSame(PlaybackSessionStore(file: file, defaults: box.settings).load(), newValue)
        file.flush()
        assertSame(try box.decoded("Playback Session.json", as: SavedPlaybackSession.self), newValue)
        XCTAssertTrue(try box.settingsKeysOnDisk().contains(sessionKey))
    }

    func testClearedPlaybackSessionDoesNotComeBackFromTheOldKey() throws {
        let box = sandbox()
        box.settings.set(try JSONEncoder().encode(session(streamed("p1", title: "Old"))), forKey: sessionKey)
        let file = box.file("Playback Session.json", as: SavedPlaybackSession.self)
        let store = PlaybackSessionStore(file: file, defaults: box.settings)
        XCTAssertNotNil(store.load())
        store.clear()
        XCTAssertNil(store.load())
        XCTAssertFalse(try box.settingsKeysOnDisk().contains(sessionKey))
    }

    private let lyricPrefix = "AMRLyricOverride."

    func testLyricPinsMoveOnePerTrackWithoutLosingTheOthers() throws {
        let box = sandbox()
        let first = streamed("t1", title: "Somebody to Love")
        let second = streamed("t2", title: "Under Pressure")
        let firstSheet = sheet(["Can anybody find me", "Somebody to love"])
        let secondSheet = sheet(["Pressure pushing down on me"])
        box.settings.set(try JSONEncoder().encode(firstSheet), forKey: lyricPrefix + first.id)
        box.settings.set(try JSONEncoder().encode(secondSheet), forKey: lyricPrefix + second.id)

        let file = box.file("Lyric Overrides.json", as: [String: Lyrics].self)
        XCTAssertEqual(texts(LyricsService.lyricOverride(for: first, file: file, defaults: box.settings)), texts(firstSheet))
        file.flush()
        var keys = try box.settingsKeysOnDisk()
        XCTAssertFalse(keys.contains(lyricPrefix + first.id))
        XCTAssertTrue(keys.contains(lyricPrefix + second.id))
        XCTAssertEqual(try box.decoded("Lyric Overrides.json", as: [String: Lyrics].self).keys.sorted(), [first.id])

        XCTAssertEqual(texts(LyricsService.lyricOverride(for: second, file: file, defaults: box.settings)), texts(secondSheet))
        file.flush()
        keys = try box.settingsKeysOnDisk()
        XCTAssertFalse(keys.contains(lyricPrefix + second.id))
        let onDisk = try box.decoded("Lyric Overrides.json", as: [String: Lyrics].self)
        XCTAssertEqual(onDisk.keys.sorted(), [first.id, second.id])
        XCTAssertEqual(texts(onDisk[first.id]), texts(firstSheet))
        XCTAssertEqual(texts(onDisk[second.id]), texts(secondSheet))

        let moved = try Data(contentsOf: box.url("Lyric Overrides.json"))
        let relaunched = box.file("Lyric Overrides.json", as: [String: Lyrics].self)
        XCTAssertEqual(texts(LyricsService.lyricOverride(for: first, file: relaunched, defaults: box.settings)), texts(firstSheet))
        XCTAssertEqual(texts(LyricsService.lyricOverride(for: second, file: relaunched, defaults: box.settings)), texts(secondSheet))
        relaunched.flush()
        XCTAssertEqual(try Data(contentsOf: box.url("Lyric Overrides.json")), moved)
    }

    func testLyricPinNewFileWinsPerTrackAndOtherTracksStillMoveFromTheOldKey() throws {
        let box = sandbox()
        let pinned = streamed("t1", title: "Somebody to Love")
        let other = streamed("t2", title: "Under Pressure")
        box.settings.set(try JSONEncoder().encode(sheet(["old pinned"])), forKey: lyricPrefix + pinned.id)
        box.settings.set(try JSONEncoder().encode(sheet(["old other"])), forKey: lyricPrefix + other.id)
        let seed = box.file("Lyric Overrides.json", as: [String: Lyrics].self)
        seed.save([pinned.id: sheet(["new pinned"])])
        seed.flush()

        let file = box.file("Lyric Overrides.json", as: [String: Lyrics].self)
        XCTAssertEqual(texts(LyricsService.lyricOverride(for: pinned, file: file, defaults: box.settings)), ["new pinned"])
        XCTAssertEqual(texts(LyricsService.lyricOverride(for: other, file: file, defaults: box.settings)), ["old other"])
        file.flush()
        let keys = try box.settingsKeysOnDisk()
        XCTAssertTrue(keys.contains(lyricPrefix + pinned.id))
        XCTAssertFalse(keys.contains(lyricPrefix + other.id))
        let onDisk = try box.decoded("Lyric Overrides.json", as: [String: Lyrics].self)
        XCTAssertEqual(texts(onDisk[pinned.id]), ["new pinned"])
        XCTAssertEqual(texts(onDisk[other.id]), ["old other"])
    }

    private let retiredKey = "amr.retiredStreamRows.v1"

    func testRetiredStreamRowsMoveOnceAndKeepEveryRow() throws {
        let box = sandbox()
        let rows = [streamed("r1", title: "Death on Two Legs"), streamed("r2", title: "Bohemian Rhapsody")]
        var oldMap: [String: Data] = [:]
        for row in rows { oldMap[row.id] = try JSONEncoder().encode(row) }
        box.settings.set(oldMap, forKey: retiredKey)
        let want = Dictionary(uniqueKeysWithValues: rows.map { ($0.id, $0) })

        let file = box.file("Retired Stream Rows.json", as: [String: MediaItem].self)
        XCTAssertEqual(OfflineDownloadManager.retiredRows(file: file, defaults: box.settings), want)
        file.flush()
        XCTAssertEqual(try box.decoded("Retired Stream Rows.json", as: [String: MediaItem].self), want)
        XCTAssertFalse(try box.settingsKeysOnDisk().contains(retiredKey))

        let moved = try Data(contentsOf: box.url("Retired Stream Rows.json"))
        let relaunched = box.file("Retired Stream Rows.json", as: [String: MediaItem].self)
        XCTAssertEqual(OfflineDownloadManager.retiredRows(file: relaunched, defaults: box.settings), want)
        relaunched.flush()
        XCTAssertEqual(try Data(contentsOf: box.url("Retired Stream Rows.json")), moved)
    }

    func testRetiredStreamRowsNewFileWinsAndLeavesTheOldKeyAlone() throws {
        let box = sandbox()
        let oldRow = streamed("r1", title: "Old")
        let newRow = streamed("r2", title: "New")
        box.settings.set([oldRow.id: try JSONEncoder().encode(oldRow)], forKey: retiredKey)
        let seed = box.file("Retired Stream Rows.json", as: [String: MediaItem].self)
        seed.save([newRow.id: newRow])
        seed.flush()

        let file = box.file("Retired Stream Rows.json", as: [String: MediaItem].self)
        XCTAssertEqual(OfflineDownloadManager.retiredRows(file: file, defaults: box.settings), [newRow.id: newRow])
        file.flush()
        XCTAssertEqual(try box.decoded("Retired Stream Rows.json", as: [String: MediaItem].self), [newRow.id: newRow])
        XCTAssertTrue(try box.settingsKeysOnDisk().contains(retiredKey))
    }

    private let pendingKey = "amr.pendingDownloadBatches.v1"

    private func same(_ a: [OfflineDownloadManager.PendingBatch], _ b: [OfflineDownloadManager.PendingBatch], line: UInt = #line) {
        XCTAssertEqual(a.map(\.id), b.map(\.id), line: line)
        XCTAssertEqual(a.map(\.label), b.map(\.label), line: line)
        XCTAssertEqual(a.map(\.items), b.map(\.items), line: line)
        XCTAssertEqual(a.map(\.automatic), b.map(\.automatic), line: line)
    }

    func testPendingDownloadsMoveOnceAndKeepEveryBatch() throws {
        let box = sandbox()
        let old = [
            OfflineDownloadManager.PendingBatch(id: UUID(), label: "A Night at the Opera",
                                       items: [streamed("d1", title: "Death on Two Legs"), streamed("d2", title: "Bohemian Rhapsody")],
                                       automatic: nil),
            OfflineDownloadManager.PendingBatch(id: UUID(), label: "Auto Download Library", items: [streamed("d3", title: "Somebody to Love")],
                                       automatic: true),
        ]
        box.settings.set(try JSONEncoder().encode(old), forKey: pendingKey)

        let file = box.file("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self)
        same(OfflineDownloadManager.pendingBatches(file: file, defaults: box.settings), old)
        file.flush()
        same(try box.decoded("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self), old)
        XCTAssertFalse(try box.settingsKeysOnDisk().contains(pendingKey))

        let moved = try Data(contentsOf: box.url("Pending Downloads.json"))
        let relaunched = box.file("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self)
        same(OfflineDownloadManager.pendingBatches(file: relaunched, defaults: box.settings), old)
        relaunched.flush()
        XCTAssertEqual(try Data(contentsOf: box.url("Pending Downloads.json")), moved)
    }

    func testPendingDownloadsNewFileWinsAndLeavesTheOldKeyAlone() throws {
        let box = sandbox()
        let oldValue = [OfflineDownloadManager.PendingBatch(id: UUID(), label: "Old", items: [streamed("d1", title: "Old")], automatic: nil)]
        let newValue = [OfflineDownloadManager.PendingBatch(id: UUID(), label: "New", items: [streamed("d2", title: "New")], automatic: false)]
        box.settings.set(try JSONEncoder().encode(oldValue), forKey: pendingKey)
        let seed = box.file("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self)
        seed.save(newValue)
        seed.flush()

        let file = box.file("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self)
        same(OfflineDownloadManager.pendingBatches(file: file, defaults: box.settings), newValue)
        file.flush()
        same(try box.decoded("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self), newValue)
        XCTAssertTrue(try box.settingsKeysOnDisk().contains(pendingKey))
    }

    func testPendingDownloadsFromAnOlderBuildWithoutTheAutomaticFlagStillMove() throws {
        let box = sandbox()
        let id = UUID()
        let item = streamed("d1", title: "Death on Two Legs")
        let oldJSON = try JSONSerialization.data(withJSONObject: [[
            "id": id.uuidString, "label": "Old batch", "items": [try JSONSerialization.jsonObject(with: JSONEncoder().encode(item))],
        ]])
        box.settings.set(oldJSON, forKey: pendingKey)

        let file = box.file("Pending Downloads.json", as: [OfflineDownloadManager.PendingBatch].self)
        let got = OfflineDownloadManager.pendingBatches(file: file, defaults: box.settings)
        XCTAssertEqual(got.map(\.id), [id])
        XCTAssertEqual(got.first?.items, [item])
        XCTAssertNil(got.first?.automatic)
        file.flush()
        XCTAssertFalse(try box.settingsKeysOnDisk().contains(pendingKey))
    }
}
