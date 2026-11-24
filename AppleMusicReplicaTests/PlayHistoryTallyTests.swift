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
}
