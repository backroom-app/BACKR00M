import Foundation
import Testing
@testable import BackroomCore

struct PlayStatsTests {
    @Test func windows() {
        let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
        let days = StatsWindow.allCases.map { $0.cutoff(from: now).map { now.timeIntervalSince($0) / 86_400 } }
        #expect(days == [7, 30, 90, 180, 365, nil], "each period reaches back its own number of days, Overall has no start")
        #expect(StatsWindow.allCases.map(\.shortLabel) == ["7D", "1M", "3M", "6M", "12M", "All"], "the period pill shows the short names")
        #expect(StatsWindow.months1.id == "1 Month", "a period is known by its full name")
    }

    @Test func minutes() {
        let song = SongStats(track: MediaItem(id: "a", title: "A", artistName: "B", source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/a.mp3"))), playCount: 1, seconds: 150)
        #expect(song.minutes == 3, "two and a half minutes show as 3, rounded, not cut")
        #expect(ArtistStats(artistName: "X", artworkURL: nil, playCount: 2, seconds: 89).minutes == 1, "89 seconds show as 1 minute")
        #expect(ArtistStats(artistName: "Ye", artworkURL: nil, playCount: 2, seconds: 1).id == "ye", "an artist is one entry whatever its case")
    }

    @Test func dayRange() {
        let start = Date(timeIntervalSinceReferenceDate: 0)
        let end = Calendar.current.date(byAdding: .day, value: 2, to: start)!
        let day = StatsDay(id: 0, start: start, end: end, seconds: 0, artists: [], albums: [], songs: [])
        #expect(day.range.end == Calendar.current.date(byAdding: .day, value: 3, to: start), "a bar's range takes in its last day whole")
        #expect(PlayStats.empty.days.isEmpty && PlayStats.empty.summary.totalStreams == 0, "nothing played, nothing shown")
    }
}
