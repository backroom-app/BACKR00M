import XCTest
@testable import Backroom

final class SavedPlaybackSessionTests: XCTestCase {
    func testFileWithOnlyTheSongStillLoads() throws {
        let track = MediaItem(id: "s1", title: "Bohemian Rhapsody", artistName: "Queen", albumTitle: "A Night at the Opera",
                              albumArtistName: "Queen", duration: 354, artworkURL: nil,
                              source: .catalogTrack(provider: "apple", trackID: "s1", streamURL: URL(string: "https://example.com/s1.m4a")!),
                              discNumber: 1, trackNumber: 11, genre: "Rock", year: 1975)
        let trackJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(track))
        let data = try JSONSerialization.data(withJSONObject: ["track": trackJSON])
        let session = try JSONDecoder().decode(SavedPlaybackSession.self, from: data)
        XCTAssertEqual(session.track, track)
        XCTAssertEqual(session.queue, [track])
        XCTAssertEqual(session.queuePosition, 0)
        XCTAssertEqual(session.elapsed, 0)
        XCTAssertNil(session.queueDuration)
    }

    func testShuffleModeComesBackAfterRelaunch() throws {
        let track = MediaItem(id: "s1", title: "Bohemian Rhapsody", artistName: "Queen", albumTitle: "A Night at the Opera",
                              albumArtistName: "Queen", duration: 354, artworkURL: nil,
                              source: .catalogTrack(provider: "apple", trackID: "s1", streamURL: URL(string: "https://example.com/s1.m4a")!),
                              discNumber: 1, trackNumber: 11, genre: "Rock", year: 1975)
        let saved = SavedPlaybackSession(track: track, queue: [track], queuePosition: 0, elapsed: 12,
                                         queueDuration: 354, shuffled: true)
        let session = try JSONDecoder().decode(SavedPlaybackSession.self, from: JSONEncoder().encode(saved))
        XCTAssertTrue(session.shuffled)
    }
}
