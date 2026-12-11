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
}
