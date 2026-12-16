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
    private func historyFile(in folder: URL) -> (SavedFile<[PlayHistoryEntry]>, FileDefaults) {
        let file = SavedFile<[PlayHistoryEntry]>(url: folder.appendingPathComponent("Play History.json"),
                                                 backupURL: folder.appendingPathComponent("backup/Play History.json"), format: .json)
        let settings = FileDefaults(url: folder.appendingPathComponent("settings.json"),
                                    backupURL: folder.appendingPathComponent("backup/settings.json"))
        return (file, settings)
    }

    @MainActor
    func testClearingQueueHistoryKeepsStats() async {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let (file, settings) = historyFile(in: folder)
        let store = PlayHistoryStore(file: file, settings: settings)
        await store.loaded()
        let song = entry("A", artist: "X", album: "Al", secs: 60, at: Date()).item
        store.record(song, at: Date().addingTimeInterval(-600))
        store.record(song, at: Date().addingTimeInterval(-300))
        store.clear()
        XCTAssertTrue(store.entries.isEmpty)
        XCTAssertEqual(store.statsEntries.count, 2)
        let reopened = PlayHistoryStore(file: file, settings: settings)
        await reopened.loaded()
        XCTAssertEqual(reopened.statsEntries.count, 2)
        XCTAssertTrue(reopened.entries.isEmpty)
    }

    @MainActor
    func testPlayBeforeTheLoadLandsKeepsTheSavedHistory() async {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let (file, settings) = historyFile(in: folder)
        let first = PlayHistoryStore(file: file, settings: settings)
        await first.loaded()
        first.record(entry("A", artist: "X", album: "Al", secs: 60, at: Date()).item, at: Date().addingTimeInterval(-900))
        first.record(entry("B", artist: "X", album: "Al", secs: 60, at: Date()).item, at: Date().addingTimeInterval(-600))
        await Work.io.flush()
        file.reloadFromDisk()
        let store = PlayHistoryStore(file: file, settings: settings)
        let early = entry("C", artist: "Y", album: "Bl", secs: 60, at: Date()).item
        store.record(early)
        await store.loaded()
        XCTAssertEqual(store.statsEntries.map(\.item.title), ["C", "B", "A"])
        await Work.io.flush()
        file.reloadFromDisk()
        XCTAssertEqual(file.value?.map(\.item.title), ["C", "B", "A"])
    }

    func testTotalsCountOnlyCountedPlays() {
        let now = Date()
        var short = entry("A", artist: "X", album: "Al", secs: 4, at: now.addingTimeInterval(-30))
        short.counted = false
        let entries = [short, entry("B", artist: "Y", album: "Bl", secs: 90, at: now.addingTimeInterval(-60))]
        let all = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        XCTAssertEqual(all.totalStreams, 1)
        XCTAssertEqual(all.uniqueSongs, 1)
        XCTAssertEqual(all.uniqueArtists, 1)
        XCTAssertEqual(all.totalSeconds, 90)
    }

    @MainActor
    func testShortPlaysShowInHistoryButNotInTotals() async {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let (file, settings) = historyFile(in: folder)
        let store = PlayHistoryStore(file: file, settings: settings)
        await store.loaded()
        store.record(entry("A", artist: "X", album: "Al", secs: 4, at: Date()).item, at: Date().addingTimeInterval(-600),
                     secondsListened: 4, counted: PlayCount.counts(4))
        store.record(entry("B", artist: "Y", album: "Bl", secs: 40, at: Date()).item, at: Date().addingTimeInterval(-300),
                     secondsListened: 40, counted: PlayCount.counts(40))
        XCTAssertEqual(store.plays.map(\.item.title), ["B", "A"])
        XCTAssertEqual(store.statsEntries.map(\.item.title), ["B"])
        XCTAssertEqual(store.entries.map(\.item.title), ["B"])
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
        let names = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P"]
        let entries = names.reversed().map { entry($0, artist: $0, album: $0, secs: 60, at: now) }
        let summary = PlayHistoryStore.tally(entries: entries, window: .lifetime, sortBy: .streams, now: now)
        XCTAssertEqual(summary.topSongs.map(\.id), names.map { "local./\($0).mp3" })
        XCTAssertEqual(summary.topArtists.map(\.id), names.map { $0.lowercased() })
        XCTAssertEqual(summary.topAlbums.map(\.albumTitle), names)
    }
}
