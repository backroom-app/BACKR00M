import Foundation
import Testing
@testable import BackroomCore

struct ImportBatchTests {
    func song(_ title: String, _ artist: String) -> ImportedSong { ImportedSong(title: title, artist: artist) }

    @Test func batchesMergeIntoOneSessionWithoutDoubles() {
        let first = [ImportedList(name: "Gym", songs: [song("Stronger", "Kanye West"), song("Halo", "Beyoncé")])]
        let second = [
            ImportedList(name: "gym", songs: [song("  STRONGER ", "kanye west"), song("Clocks", "Coldplay")]),
            ImportedList(name: "Chill", songs: [song("Yellow", "Coldplay")]),
        ]
        let merged = ImportBatch.merge([first, second])
        #expect(merged.map(\.name) == ["Gym", "Chill"], "same-named playlists across batches are one, in first-seen order")
        #expect(merged.first?.songs.map(\.title) == ["Stronger", "Halo", "Clocks"], "the same title and artist is kept once, first spelling wins")
        #expect(ImportBatch.merge([]).isEmpty)
    }

    @Test func accentsAndCaseDoNotMakeNewSongs() {
        let merged = ImportBatch.merge([[ImportedList(name: "A", songs: [song("Café", "Beyoncé")])], [ImportedList(name: "A", songs: [song("cafe", "BEYONCE")])]])
        #expect(merged.first?.songs.count == 1)
    }

    @Test func differentArtistIsADifferentSong() {
        let merged = ImportBatch.merge([[ImportedList(name: "A", songs: [song("Hold On", "Drake"), song("Hold On", "Justin Bieber")])]])
        #expect(merged.first?.songs.count == 2)
    }

    @Test func countsForTheTip() {
        let lists = [ImportedList(name: "A", songs: [song("x", "y"), song("z", "y")]), ImportedList(name: "B", songs: [song("q", "y")])]
        #expect(ImportBatch.songCount(lists) == 3)
    }

    @Test func deezerProfileLinks() {
        #expect(DeezerProfile.userID("https://www.deezer.com/en/profile/2529") == "2529")
        #expect(DeezerProfile.userID("https://deezer.com/profile/2529?utm=x") == "2529")
        #expect(DeezerProfile.userID("https://www.deezer.com/us/profile/2529/loved") == "2529")
        #expect(DeezerProfile.userID(" 2529 ") == "2529", "a bare number is an id")
        #expect(DeezerProfile.userID("https://evil.com/profile/2529") == nil)
        #expect(DeezerProfile.userID("https://www.deezer.com.evil.example/profile/2529") == nil)
        #expect(DeezerProfile.userID("https://www.deezer.com/en/playlist/99") == nil)
    }

    @Test func deezerStepsOfferTheProfileLink() {
        #expect(ImportService.deezer.readsDeezerProfile && !ImportService.tidal.readsDeezerProfile)
        #expect(ImportService.deezer.steps.contains { $0.contains("Paste Profile Link") })
        #expect(WebImportSite.tuneMyMusic.tip?.contains("500") == true && WebImportSite.exportify.tip == nil)
    }

    @Test func deezerPages() {
        let playlists = #"{"data":[{"id":11,"title":"Gym","nb_tracks":3},{"id":12,"title":"","nb_tracks":1},{"title":"x"}],"next":"https://api.deezer.com/user/2529/playlists?index=25"}"#
        let page = DeezerProfile.playlists(Data(playlists.utf8))
        #expect(page?.items.map(\.title) == ["Gym"] && page?.items.first?.id == "11", "entries without an id or a title are skipped")
        #expect(page?.next?.host == "api.deezer.com")
        let tracks = #"{"data":[{"title":"Halo","artist":{"name":"Beyoncé"},"album":{"title":"I Am"}},{"title":"","artist":{"name":"x"}},{"title":"Orphan"}]}"#
        let songs = DeezerProfile.tracks(Data(tracks.utf8))
        #expect(songs?.items == [ImportedSong(title: "Halo", artist: "Beyoncé", album: "I Am", storeID: nil)])
        #expect(songs?.next == nil)
        #expect(DeezerProfile.tracks(Data("nope".utf8)) == nil)
        let foreign = #"{"data":[],"next":"https://evil.example/x"}"#
        #expect(DeezerProfile.tracks(Data(foreign.utf8))?.next == nil, "a next page off Deezer's API is never followed")
        let denied = #"{"error":{"type":"OAuthException","message":"x","code":300}}"#
        #expect(DeezerProfile.playlists(Data(denied.utf8)) == nil)
    }
}
