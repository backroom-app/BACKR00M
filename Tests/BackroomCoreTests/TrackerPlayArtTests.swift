import Foundation
import Testing
@testable import BackroomCore

struct TrackerPlayArtTests {
    private static let trackerArt = URL(string: "https://i.imgur.com/era-cover.jpg")!
    private static let catalogArt = URL(string: "https://is1-ssl.mzstatic.com/image/released/600x600bb.jpg")!
    private static let week = DateInterval(start: Date(timeIntervalSinceReferenceDate: 800_000_000), duration: 7 * 86_400)

    private func tracker() -> MediaItem {
        MediaItem(id: "tracker.sheet.abc", title: "Hurricane", artistName: "Kanye West", albumTitle: "Donda",
                  albumArtistName: "Kanye West", duration: 200, artworkURL: Self.trackerArt,
                  source: .catalogTrack(provider: "tracker", trackID: "abc",
                                        streamURL: URL(string: "https://pillows.su/f/abc")!))
    }

    private func catalog() -> MediaItem {
        MediaItem(id: "apple.1", title: "Hurricane", artistName: "Kanye West", albumTitle: "Donda",
                  albumArtistName: "Kanye West", duration: 243, artworkURL: Self.catalogArt,
                  source: .catalogTrack(provider: "apple", trackID: "1",
                                        streamURL: URL(string: "https://audio-ssl.itunes.apple.com/a.m4a")!))
    }

    private func play(_ item: MediaItem, _ minutes: Double) -> PlayHistoryEntry {
        PlayHistoryEntry(id: UUID(), item: item, playedAt: Self.week.start.addingTimeInterval(minutes * 60),
                         secondsListened: 200)
    }

    @Test func aTrackerPlayReadsBackWithItsOwnArt() throws {
        let saved = try JSONEncoder().encode([play(tracker(), 1)])
        let read = try JSONDecoder().decode([PlayHistoryEntry].self, from: saved)
        #expect(read.first?.item.artworkURL == Self.trackerArt, "the play keeps the art it played with")
    }

    @Test func theRecapKeepsTheTrackerArtOnItsOwnRow() throws {
        let plays = [play(catalog(), 30), play(tracker(), 20), play(tracker(), 10)]
        let recap = try #require(WeeklyRecapData.of(plays, week: Self.week))
        let trackerRow = recap.tracks.first { $0.item.isTrackerStream }
        #expect(trackerRow?.item.artworkURL == Self.trackerArt, "a tracker play is its own top-track row with its own art")
        #expect(recap.tracks.contains { $0.item.artworkURL == Self.catalogArt }, "the released song keeps its art")
    }

    @Test func theRecapAlbumShowsTheReleasedCoverWhenTheReleaseWasPlayed() throws {
        let plays = [play(tracker(), 30), play(catalog(), 20), play(tracker(), 10)]
        let recap = try #require(WeeklyRecapData.of(plays, week: Self.week))
        #expect(recap.album.artworkURL == Self.catalogArt, "an album that has a released play shows the released cover")
    }

    @Test func theRecapAlbumOfOnlyTrackerPlaysShowsTheTrackerArt() throws {
        let recap = try #require(WeeklyRecapData.of([play(tracker(), 10), play(tracker(), 20)], week: Self.week))
        #expect(recap.album.artworkURL == Self.trackerArt)
    }

    @Test func theMapPinOfATrackerDayShowsTheTrackerArt() throws {
        let plays = [play(catalog(), 1), play(tracker(), 5), play(tracker(), 9)]
        let top = try #require(MapDays.top(plays, by: .album))
        #expect(top.item.artworkURL == Self.trackerArt, "the pin shows the art of the plays that won the day")
    }

    @Test func aTrackerPlayGetsNoReleasedMovingCover() {
        #expect(PlayArt.motionAlbum(tracker()) == nil, "the released album's moving cover never covers a tracker play")
        #expect(PlayArt.motionAlbum(catalog()) == "Donda", "a released play keeps its album's moving cover")
        #expect(PlayArt.motionAlbum(nil) == nil)
    }
}
