import Foundation
import Testing
@testable import BackroomCore

struct ListBackdropTests {
    let list = "playlist-1"
    let songs = ["a", "b", "c"]

    func started(from list: String, _ ids: [String]) -> ListPlayOrigin {
        ListPlayOrigin(list: list, songIDs: Set(ids))
    }

    @Test func startedHereShowsThePlayingSong() {
        #expect(ListBackdrop.showsPlaying(list: list, listIDs: songs, origin: started(from: list, songs), playingID: "b"),
                "playback started from this playlist shows the playing song's art")
    }

    @Test func startedElsewhereKeepsTheList() {
        #expect(!ListBackdrop.showsPlaying(list: list, listIDs: songs, origin: nil, playingID: "b"),
                "a song of the playlist started elsewhere keeps the normal blur")
        #expect(!ListBackdrop.showsPlaying(list: list, listIDs: songs, origin: started(from: "playlist-2", ["b", "x"]),
                                           playingID: "b"),
                "a song shared with another playlist started there keeps the normal blur")
    }

    @Test func aSongOutsideTheListKeepsTheList() {
        #expect(!ListBackdrop.showsPlaying(list: list, listIDs: songs, origin: started(from: list, songs), playingID: "x"),
                "a song queued after the playlist's songs is not on this page")
        #expect(!ListBackdrop.showsPlaying(list: list, listIDs: ["a", "c"], origin: started(from: list, songs),
                                           playingID: "b"),
                "a song taken out of the playlist since it started keeps the normal blur")
        #expect(!ListBackdrop.showsPlaying(list: list, listIDs: songs, origin: started(from: list, songs), playingID: nil),
                "nothing playing keeps the normal blur")
    }

    @Test func aQueueThePlaylistDidNotStartKeepsTheList() {
        #expect(!ListBackdrop.showsPlaying(list: list, listIDs: songs + ["d"], origin: started(from: list, songs),
                                           playingID: "d"),
                "a song the playlist's start did not queue was started some other way")
    }
}
