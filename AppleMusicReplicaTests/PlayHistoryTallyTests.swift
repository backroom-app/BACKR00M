import XCTest
@testable import Backroom

final class PlayHistoryTallyTests: XCTestCase {
    private func entry(_ title: String, artist: String, album: String?, secs: TimeInterval, at date: Date) -> PlayHistoryEntry {
        let item = MediaItem(
            id: "local./\(title).mp3",
            title: title,
            artistName: artist,
            albumTitle: album,
            albumArtistName: nil,
            duration: 200,
            artworkURL: nil,
            source: .localFile(fileURL: URL(fileURLWithPath: "/\(title).mp3"))
        )
        return PlayHistoryEntry(id: UUID(), item: item, playedAt: date, secondsListened: secs, completed: true)
    }

    func testTallyRunsOffTheMainActorAndCountsWindow() async {
        let now = Date()
        let entries = [
            entry("A", artist: "X", album: "Al", secs: 120, at: now.addingTimeInterval(-60)),
            entry("A", artist: "X", album: "Al", secs: 60, at: now.addingTimeInterval(-3_600)),
            entry("B", artist: "Y", album: nil, secs: 30, at: now.addingTimeInterval(-30 * 86_400))
        ]
        let week = await Task.detached {
            PlayHistoryStore.tally(entries: entries, window: .days7, sortBy: .streams, now: now)
        }.value
        XCTAssertEqual(week.totalStreams, 2)
        XCTAssertEqual(week.uniqueSongs, 1)
        XCTAssertEqual(week.totalSeconds, 180)
        XCTAssertEqual(week.topArtists.first?.playCount, 2)

        let all = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        XCTAssertEqual(all.totalStreams, 3)
        XCTAssertEqual(all.uniqueArtists, 2)
    }

    func testAppendingOneEntryMatchesFullTally() {
        let now = Date()
        var entries = [entry("A", artist: "X", album: "Al", secs: 120, at: now.addingTimeInterval(-60))]
        let before = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        entries.insert(entry("B", artist: "Y", album: "Bl", secs: 90, at: now), at: 0)
        let after = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        XCTAssertEqual(after.totalStreams, before.totalStreams + 1)
        XCTAssertEqual(after.totalSeconds, before.totalSeconds + 90)
    }

    func testStreakIsNotCutOffByTheChosenPeriod() {
        let now = Date()
        let entries = (0..<400).map { day in
            entry("A", artist: "X", album: "Al", secs: 60, at: Calendar.current.date(byAdding: .day, value: -day, to: now)!)
        }
        XCTAssertEqual(PlayHistoryStore.tally(entries: entries, window: .days7, sortBy: .streams, now: now).streakDays, 400)
        XCTAssertEqual(PlayHistoryStore.tally(entries: entries, window: .months1, sortBy: .streams, now: now).streakDays, 400)
    }

    @MainActor
    func testClearingQueueHistoryKeepsStats() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let file = SavedFile<[PlayHistoryEntry]>(url: folder.appendingPathComponent("Play History.json"),
                                                 backupURL: folder.appendingPathComponent("backup/Play History.json"), format: .json)
        let settings = FileDefaults(url: folder.appendingPathComponent("settings.json"),
                                    backupURL: folder.appendingPathComponent("backup/settings.json"))
        let store = PlayHistoryStore(file: file, settings: settings)
        let song = entry("A", artist: "X", album: "Al", secs: 60, at: Date()).item
        store.record(song, at: Date().addingTimeInterval(-600))
        store.record(song, at: Date().addingTimeInterval(-300))
        store.clear()
        XCTAssertTrue(store.entries.isEmpty)
        XCTAssertEqual(store.statsEntries.count, 2)
        XCTAssertEqual(PlayHistoryStore(file: file, settings: settings).statsEntries.count, 2)
        XCTAssertTrue(PlayHistoryStore(file: file, settings: settings).entries.isEmpty)
    }

    func testSameTitledAlbumsByTwoArtistsAreTwoRows() {
        let now = Date()
        let entries = [
            entry("Bohemian Rhapsody", artist: "Queen", album: "Greatest Hits", secs: 60, at: now.addingTimeInterval(-60)),
            entry("Dancing Queen", artist: "ABBA", album: "Greatest Hits", secs: 60, at: now.addingTimeInterval(-120)),
        ]
        let summary = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        XCTAssertEqual(summary.uniqueAlbums, 2)
        XCTAssertEqual(Set(summary.topAlbums.map(\.artistName)), ["Queen", "ABBA"])
        XCTAssertEqual(Set(summary.topAlbums.map(\.id)).count, 2)
    }

    func testTiedRowsKeepOneOrder() {
        let now = Date()
        let entries = ["A", "B", "C", "D", "E", "F"].map { entry($0, artist: $0, album: $0, secs: 60, at: now) }
        let first = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        let again = PlayHistoryStore.tally(entries: entries.reversed(), window: .lifetime, sortBy: .streams, now: now)
        XCTAssertEqual(first.topSongs.map(\.id), again.topSongs.map(\.id))
        XCTAssertEqual(first.topArtists.map(\.id), again.topArtists.map(\.id))
        XCTAssertEqual(first.topAlbums.map(\.id), again.topAlbums.map(\.id))
    }
}
