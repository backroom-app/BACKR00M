import Foundation
import Testing
@testable import BackroomCore

struct RecordingPickTests {
    @Test func lengthSlackEdge() {
        let wanted = RecordingPick.Song(title: "Song", artist: "Artist", album: "One", duration: 200)
        let atSlack = RecordingPick.Song(title: "Song", artist: "Artist", album: "Two", duration: 200 + RecordingPick.lengthSlack)
        let pastSlack = RecordingPick.Song(title: "Song", artist: "Artist", album: "One", duration: 200 + RecordingPick.lengthSlack + 0.5)
        #expect(!RecordingPick.otherVersion(wanted, atSlack), "lengths exactly the slack apart are the same recording, even on another album")
        #expect(RecordingPick.otherVersion(wanted, pastSlack), "lengths more than the slack apart are another version, even on the same album")
    }

    @Test func unknownLengthsAndAMissingAlbum() {
        let wanted = RecordingPick.Song(title: "Song", artist: "Artist", album: "One")
        #expect(!RecordingPick.otherVersion(wanted, RecordingPick.Song(title: "Song", artist: "Artist")), "with no lengths, a song with no album name is not called another version")
        #expect(!RecordingPick.otherVersion(wanted, RecordingPick.Song(title: "Song", artist: "Artist", album: "")), "with no lengths, a song with an empty album name is not called another version")
        #expect(RecordingPick.otherVersion(wanted, RecordingPick.Song(title: "Song", artist: "Artist", album: "Two")), "with no lengths, a song on another named album is another version")
    }

    @Test func anotherArtistsStreamIsNeverPicked() {
        let drake = RecordingPick.Song(title: "Hold On", artist: "Drake", duration: 200)
        #expect(RecordingPick.pick(drake, from: [RecordingPick.Song(title: "Hold On", artist: "Drake Bell", duration: 200)]) == nil, "Drake's song plays Drake Bell's stream")
        #expect(RecordingPick.pick(RecordingPick.Song(title: "Hold On", artist: "Adele", duration: 200),
                                   from: [RecordingPick.Song(title: "Hold On", artist: "Adele Tribute Band", duration: 200)]) == nil, "Adele's song plays a tribute band's stream")
        #expect(RecordingPick.pick(drake, from: [RecordingPick.Song(title: "Hold On", artist: "Future & Drake", duration: 200)])?.index == 0, "Drake's song misses a stream crediting Drake second")
        #expect(RecordingPick.pick(drake, from: [RecordingPick.Song(title: "Drake - Hold On", artist: "Various Artists", duration: 200)])?.index == 0, "a stream naming the artist in its title is missed")
        #expect(RecordingPick.pick(RecordingPick.Song(title: "Stronger", artist: "Kanye West", duration: 200),
                                   from: [RecordingPick.Song(title: "Stronger", artist: "Ye", duration: 200)])?.index == 0, "Kanye West's song misses the stream credited to Ye")
    }
}
