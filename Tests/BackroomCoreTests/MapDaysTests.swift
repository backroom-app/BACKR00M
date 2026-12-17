import Foundation
import Testing
@testable import BackroomCore

struct MapDaysTests {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func point(_ day: Int, _ hour: Int, _ minute: Int, _ latitude: Double) -> TrailPoint {
        TrailPoint(latitude: latitude, longitude: -82.5, at: at(day, hour, minute))
    }

    private func play(_ title: String, _ artist: String, album: String, _ day: Int, _ hour: Int, _ minute: Int,
                      heard: TimeInterval = 200, counted: Bool = true) -> PlayHistoryEntry {
        var item = MediaItem(id: "\(title)-\(artist)", title: title, artistName: artist,
                             source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(title).mp3")))
        item.albumTitle = album
        return PlayHistoryEntry(id: UUID(), item: item, playedAt: at(day, hour, minute), secondsListened: heard, counted: counted)
    }

    @Test func gapsWithNoListeningBreakThePath() {
        let points = [point(10, 9, 0, 27.0), point(10, 9, 5, 27.01), point(10, 9, 30, 27.2), point(10, 9, 34, 27.21)]
        let runs = MapDays.runs(points)
        #expect(runs.count == 2, "a 25-minute gap with no listening is never drawn across")
        #expect(runs.map(\.count) == [2, 2], "each listening stretch keeps its own points")
    }

    @Test func eachDayIsItsOwnPath() {
        let points = [point(10, 22, 0, 27.0), point(10, 23, 55, 27.01), point(11, 0, 4, 27.02), point(11, 0, 8, 27.03)]
        let window = DateInterval(start: at(1, 0), end: at(31, 0))
        let days = MapDays.days(points, plays: [], in: window, by: .artist, calendar: Self.calendar)
        #expect(days.map(\.id) == [at(10, 0), at(11, 0)], "points split at local midnight, oldest day first")
        #expect(days[0].runs.flatMap { $0 }.count == 2 && days[1].runs.flatMap { $0 }.count == 2, "no point is drawn on the wrong day")
    }

    @Test func onlyTheWindowIsDrawn() {
        let points = [point(10, 9, 0, 27.0), point(10, 9, 5, 27.01), point(10, 9, 9, 27.02)]
        let window = DateInterval(start: at(10, 9, 4), end: at(10, 9, 9))
        let days = MapDays.days(points, plays: [], in: window, by: .artist, calendar: Self.calendar)
        #expect(days.first?.runs.first?.map(\.latitude) == [27.01, 27.02], "the bar's start undraws the path from its start")
    }

    @Test func colorsByTheDaysMostListenedArtistOrAlbum() {
        let points = [point(10, 9, 0, 27.0), point(10, 10, 0, 27.1)]
            + (0...12).map { point(10, 9, $0 * 5, 27.0 + Double($0) / 100) }
        let plays = [
            play("A", "Frank Ocean", album: "Blonde", 10, 9, 1),
            play("B", "SZA", album: "SOS", 10, 9, 10, heard: 150),
            play("C", "SZA", album: "Ctrl", 10, 9, 20, heard: 150),
            play("D", "Drake", album: "Views", 10, 9, 30, heard: 900, counted: false),
            play("E", "Drake", album: "Views", 9, 9, 30, heard: 900)
        ]
        let window = DateInterval(start: at(1, 0), end: at(31, 0))
        let byArtist = MapDays.days(points, plays: plays, in: window, by: .artist, calendar: Self.calendar)
        #expect(byArtist.first?.top?.name == "SZA", "the artist heard longest that day colors the path (300 s over 200 s)")
        #expect(byArtist.first?.top?.item.albumTitle == "SOS", "the bubble shows that artist's first most-heard album")
        let byAlbum = MapDays.days(points, plays: plays, in: window, by: .album, calendar: Self.calendar)
        #expect(byAlbum.first?.top?.name == "Blonde", "by album, the album heard longest wins (200 s over 150 s)")
        #expect(byArtist.first?.top?.name != "Drake", "uncounted plays and other days' plays never color the path")
    }

    @Test func barMarksOnlyWhereThereWasListening() {
        let points = [point(10, 0, 0, 27.0), point(10, 0, 5, 27.01), point(20, 0, 0, 27.2), point(20, 0, 9, 27.21)]
        let window = DateInterval(start: at(1, 0), end: at(31, 0))
        let marks = MapDays.marks(points, in: window)
        #expect(marks.count == 2, "two listening stretches, two marks; the time between stays empty")
        #expect(abs(marks[0].lowerBound - 0.3) < 0.001 && abs(marks[1].lowerBound - 19.0 / 30) < 0.001, "marks sit where their time is on the bar")
        #expect(marks.allSatisfy { $0.upperBound <= 1 && $0.lowerBound >= 0 }, "marks stay on the bar")
    }
}
