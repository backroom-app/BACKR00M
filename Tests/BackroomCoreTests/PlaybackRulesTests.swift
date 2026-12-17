import Foundation
import Testing
@testable import BackroomCore

struct PlaybackRulesTests {
    private static func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "Queen", albumTitle: "A Night at the Opera",
                  albumArtistName: "Queen", duration: 200, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(id).m4a")),
                  discNumber: 1, trackNumber: 1, genre: nil, year: nil)
    }

    private static var songs: [MediaItem] { (0..<10).map { song("s\($0)") } }

    @Test func oneLoadingRingPerSong() {
        let tapped = LoadingSong(id: "catalog:42", key: "blinding lights|the weeknd")
        #expect(LoadingSong.barShows(tapped, rowsShowing: 0), "the music bar shows the ring when no row on screen does")
        #expect(!LoadingSong.barShows(tapped, rowsShowing: 1), "two loading rings show for one song: the row's and the music bar's")
        #expect(!LoadingSong.barShows(LoadingSong(id: nil, key: "a|b"), rowsShowing: 0), "the music bar rings for a song only being looked up")
    }

    @Test func shuffledListStartsWithTheChosenSongAndHoldsEverySongOnce() {
        let items = Self.songs
        let order = PlaybackRules.queueOrder(items, startingWith: items[5], shuffled: true)
        #expect(order.first?.id == "s5", "a shuffled list starts with the tapped song")
        #expect(order.map(\.id).sorted() == items.map(\.id).sorted(), "a shuffled list holds every song once")
    }

    @Test func unshuffledListKeepsItsOrder() {
        let items = Self.songs
        #expect(PlaybackRules.queueOrder(items, startingWith: items[5], shuffled: false).map(\.id) == items.map(\.id),
                "a list played without shuffle keeps its order")
    }

    @Test func turningShuffleOffGoesBackToTheListOrderFromThePlayingSong() {
        let items = Self.songs
        let shuffled = [7, 2, 9, 0, 5, 1, 8, 3, 6, 4].map { items[$0] }
        let back = PlaybackRules.unshuffled(shuffled, original: items, position: 4)
        #expect(back.queue.map(\.id) == items.map(\.id), "turning shuffle off puts the list back in its order")
        #expect(back.position == 5, "turning shuffle off keeps the playing song as the current row")
    }

    @Test func turningShuffleOffKeepsAddedSongsRightAfterThePlayingSong() {
        let items = Self.songs
        let shuffled = [7, 2, 5].map { items[$0] } + [Self.song("added")] + [9, 0, 1, 8, 3, 6, 4].map { items[$0] }
        let back = PlaybackRules.unshuffled(shuffled, original: items, position: 2)
        #expect(back.queue.map(\.id) == ["s0", "s1", "s2", "s3", "s4", "s5", "added", "s6", "s7", "s8", "s9"],
                "a song added to the queue stays right after the playing song when shuffle goes off")
        #expect(back.position == 5, "the playing song stays the current row when shuffle goes off")
    }

    @Test func sleepTimerWaitsForTheSongToEnd() {
        #expect(PlaybackRules.sleepEnding(songRemaining: 120) == .stopAtSongEnd, "the sleep timer waits for a song with 2 minutes left")
        #expect(PlaybackRules.sleepEnding(songRemaining: 300) == .stopAtSongEnd, "the sleep timer waits for a song with exactly 5 minutes left")
    }

    @Test func sleepTimerFadesOutWhenTheSongRunsMoreThanFiveMinutesPastTheTime() {
        #expect(PlaybackRules.sleepEnding(songRemaining: 301) == .fadeNow, "the sleep timer fades out when the song runs over 5 minutes past the time")
    }

    @Test func sleepTimerFadesOutWhenTheSongLengthIsUnknown() {
        #expect(PlaybackRules.sleepEnding(songRemaining: nil) == .fadeNow, "the sleep timer fades out when the song's length is unknown")
    }

    @Test func tappingThePausedSongResumesItWhereItPaused() {
        let album = ["s1", "s2", "s3"]
        #expect(PlaybackRules.rowTap(tapped: "s2", current: "s2", showsPlaying: false, at: 42,
                                     playingFrom: album, tappedIn: album) == .resume,
                "tapping the paused song in the list it plays from restarts it instead of resuming it")
        #expect(PlaybackRules.rowTap(tapped: "s2", current: "s2", showsPlaying: false, at: 42,
                                     playingFrom: ["x", "s2"], tappedIn: album) == .resumeInList(at: 42),
                "tapping the paused song in another list does not start that list where the song paused")
        #expect(PlaybackRules.rowTap(tapped: "s2", current: "s2", showsPlaying: false, at: 42,
                                     playingFrom: ["x", "s2"], tappedIn: ["s2"]) == .resume,
                "tapping a paused lone song does not resume it")
    }

    @Test func tappingAnotherOrAPlayingSongStartsIt() {
        let album = ["s1", "s2", "s3"]
        #expect(PlaybackRules.rowTap(tapped: "s3", current: "s2", showsPlaying: false, at: 42,
                                     playingFrom: album, tappedIn: album) == .start,
                "tapping another song while one is paused resumes the paused one")
        #expect(PlaybackRules.rowTap(tapped: "s2", current: "s2", showsPlaying: true, at: 42,
                                     playingFrom: album, tappedIn: album) == .start,
                "tapping the playing song does not start it as before")
        #expect(PlaybackRules.rowTap(tapped: "s2", current: nil, showsPlaying: false, at: 0,
                                     playingFrom: [], tappedIn: album) == .start,
                "tapping a song with nothing playing does not start it")
    }
}
