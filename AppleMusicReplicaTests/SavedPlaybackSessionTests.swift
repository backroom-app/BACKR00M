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

    func testTheListOrderComesBackAfterRelaunch() throws {
        let songs = (1...3).map { (n: Int) in
            MediaItem(id: "s\(n)", title: "Song \(n)", artistName: "Queen", albumTitle: "A Night at the Opera",
                      albumArtistName: "Queen", duration: 200, artworkURL: nil,
                      source: .catalogTrack(provider: "apple", trackID: "s\(n)",
                                            streamURL: URL(string: "https://example.com/s\(n).m4a")!),
                      discNumber: 1, trackNumber: n, genre: "Rock", year: 1975)
        }
        let saved = SavedPlaybackSession(track: songs[0], queue: [songs[0], songs[2], songs[1]], queuePosition: 0,
                                         elapsed: 12, queueDuration: 200, shuffled: true, listOrder: songs)
        let session = try JSONDecoder().decode(SavedPlaybackSession.self, from: JSONEncoder().encode(saved))
        XCTAssertEqual(session.listOrder.map(\.id), ["s1", "s2", "s3"])
    }
}
