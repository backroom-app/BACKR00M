import Foundation
import Testing
@testable import BackroomCore

struct SessionCoverTests {
    private struct Play {
        let name: String
        let album: String?
    }

    @Test func mostPlayedAlbum() {
        let plays = [Play(name: "a", album: "Blonde"), Play(name: "b", album: "Igor"), Play(name: "c", album: "Igor"),
                     Play(name: "d", album: "Blonde"), Play(name: "e", album: "Igor")]
        #expect(PlaySessions.cover(plays, album: \.album)?.album == "Igor", "the session picture is the album played most in it (owner, Dec 14)")
        #expect(PlaySessions.cover(plays, album: \.album)?.name == "b", "it shows the newest play of that album")
        let tie = [Play(name: "a", album: "Blonde"), Play(name: "b", album: "Igor"), Play(name: "c", album: "Igor"), Play(name: "d", album: "Blonde")]
        #expect(PlaySessions.cover(tie, album: \.album)?.album == "Blonde", "on a tie the album heard most recently wins")
        let loose = [Play(name: "a", album: nil), Play(name: "b", album: nil), Play(name: "c", album: "Igor")]
        #expect(PlaySessions.cover(loose, album: \.album)?.album == "Igor", "songs with no album never win over an album")
        #expect(PlaySessions.cover([Play(name: "a", album: nil)], album: \.album)?.name == "a", "a session with no album at all shows its newest song")
        #expect(PlaySessions.cover([Play](), album: \.album) == nil)
    }
}
