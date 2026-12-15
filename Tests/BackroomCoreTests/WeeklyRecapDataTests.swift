import Foundation
import Testing
@testable import BackroomCore

struct WeeklyRecapDataTests {
    private static let calendar: Calendar = {
        var made = Calendar(identifier: .gregorian)
        made.timeZone = TimeZone(identifier: "America/New_York") ?? made.timeZone
        return made
    }()
    private var week: DateInterval {
        let start = Self.calendar.date(from: DateComponents(year: 2026, month: 12, day: 7))!
        return DateInterval(start: start, duration: 7 * 86_400)
    }
    private func at(_ day: Int, _ hour: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }
    private func song(_ title: String, _ artist: String, album: String?, cover: String? = nil) -> MediaItem {
        var item = MediaItem(id: "\(title)-\(artist)", title: title, artistName: artist,
                             source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(title).mp3")))
        item.albumTitle = album
        item.artworkURL = cover.map { URL(fileURLWithPath: "/tmp/\($0).jpg") }
        return item
    }
    private func play(_ item: MediaItem, _ day: Int, _ hour: Int, heard: TimeInterval = 200) -> PlayHistoryEntry {
        PlayHistoryEntry(id: UUID(), item: item, playedAt: at(day, hour), secondsListened: heard)
    }

    @Test func realWeek() throws {
        let nights = song("Nights", "Frank Ocean", album: "Blonde", cover: "blonde")
        let ivy = song("Ivy", "Frank Ocean", album: "Blonde", cover: "blonde")
        let dna = song("DNA.", "Kendrick Lamar", album: "DAMN.", cover: "damn")
        let lone = song("Lone", "SZA", album: nil)
        let entries = [
            play(nights, 8, 23), play(nights, 9, 23), play(ivy, 9, 23), play(nights, 10, 1),
            play(dna, 10, 14), play(dna, 11, 23), play(lone, 12, 23),
            play(dna, 12, 23, heard: 4),
            play(dna, 1, 12), play(dna, 2, 12), play(dna, 3, 12), play(dna, 4, 12),
        ]
        let recap = try #require(WeeklyRecapData.of(entries, week: week, calendar: Self.calendar), "a week with plays has a recap")
        #expect(recap.album.title == "Blonde" && recap.album.artist == "Frank Ocean", "the album of the week is the most-played album inside the week only")
        #expect(recap.album.plays == 4 && recap.album.artworkURL?.lastPathComponent == "blonde.jpg", "it carries its play count and its real cover, never a made-up one")
        #expect(recap.tracks.map(\.item.title) == ["Nights", "DNA.", "Ivy"], "top tracks rank by counted plays")
        #expect(recap.tracks.map(\.plays) == [3, 2, 1], "a play under 10 seconds does not count")
        #expect(recap.artists.map(\.name) == ["Frank Ocean", "Kendrick Lamar", "SZA"], "top artists rank by plays")
        #expect(recap.sign?.title == "Night Owl", "most listening after 11 PM makes a night owl")
        #expect(recap.sign?.detail == "86% of your listening was after 11 PM", "the share is counted from the time heard")
        #expect(WeeklyRecapData.of([play(dna, 1, 12)], week: week, calendar: Self.calendar) == nil, "no plays that week, no recap")
        #expect(WeeklyRecapData.of([play(lone, 8, 12)], week: week, calendar: Self.calendar) == nil, "no album that week, no album of the week")
        let day = WeeklyRecapData.of([play(dna, 8, 14), play(ivy, 9, 15)], week: week, calendar: Self.calendar)
        #expect(day != nil && day?.sign == nil, "daytime listening gets no sign")
    }
}
