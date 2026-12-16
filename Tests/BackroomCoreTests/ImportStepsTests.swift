import Foundation
import Testing
@testable import BackroomCore

struct ImportStepsTests {
    let spotify = ImportSteps.service("spotify", moduleHosts: ["api.spotify.com", "accounts.spotify.com"])!
    let youTube = ImportSteps.service("youtubeMusic", moduleHosts: ["music.youtube.com"])!

    @Test func servicesAreBackroomsOwn() {
        #expect(spotify.hosts == ["api.spotify.com"], "a module can't widen a service's servers; Backroom's list wins")
        #expect(spotify.session == .bearer && youTube.session == .page)
        #expect(ImportSteps.service("spotify", moduleHosts: ["evil.com"]) == nil, "a module that doesn't list the service's server can't read it")
        #expect(ImportSteps.service("bank", moduleHosts: ["bank.com"]) == nil, "a module can't invent a sign-in")
    }

    @Test func requestsStayOnTheServicesServer() {
        let good: [String: Any] = ["id": "liked", "url": "https://api.spotify.com/v1/me/tracks?limit=50"]
        #expect(ImportSteps.request(good, service: spotify) == ImportSteps.Request(id: "liked", url: URL(string: "https://api.spotify.com/v1/me/tracks?limit=50")!, post: nil))
        for url in ["https://evil.com/steal", "http://api.spotify.com/v1/me", "https://api.spotify.com.evil.com/x", "https://user@api.spotify.com/x"] {
            #expect(ImportSteps.request(["id": "x", "url": url], service: spotify) == nil, "\(url) is refused, so the sign-in never goes there")
        }
        #expect(ImportSteps.request(["url": "https://api.spotify.com/v1/me"], service: spotify) == nil, "every request needs an id")
    }

    @Test func onlyReadingRequests() {
        let delete: [String: Any] = ["id": "x", "url": "https://api.spotify.com/v1/me/tracks", "method": "DELETE"]
        #expect(ImportSteps.request(delete, service: spotify) == nil, "an import only reads")
        let post: [String: Any] = ["id": "x", "url": "https://api.spotify.com/v1/me/tracks", "method": "POST", "body": "{}"]
        #expect(ImportSteps.request(post, service: spotify) == nil, "Spotify is read with GET only")
        let browse: [String: Any] = ["id": "p", "url": "https://music.youtube.com/youtubei/v1/browse", "method": "POST", "body": "{\"browseId\":\"VLLM\"}"]
        #expect(ImportSteps.request(browse, service: youTube)?.post == "{\"browseId\":\"VLLM\"}", "YouTube Music reads through its browse call, in its own page")
        let huge: [String: Any] = ["id": "p", "url": "https://music.youtube.com/youtubei/v1/browse", "method": "POST", "body": String(repeating: "a", count: ImportSteps.mostBody + 1)]
        #expect(ImportSteps.request(huge, service: youTube) == nil)
        #expect(ImportSteps.request(["id": "x", "url": "https://api.spotify.com/v1/me", "body": "x"], service: spotify) == nil)
    }

    @Test func oneBadRequestSpoilsTheReply() {
        let reply: [String: Any] = ["next": [["id": "a", "url": "https://api.spotify.com/v1/a"], ["id": "b", "url": "https://evil.com/b"]]]
        #expect(ImportSteps.page(reply, service: spotify) == nil, "a reply that points anywhere else is not followed at all")
        let many: [String: Any] = ["next": (0...ImportSteps.mostNext).map { ["id": "\($0)", "url": "https://api.spotify.com/v1/\($0)"] }]
        #expect(ImportSteps.page(many, service: spotify) == nil)
        #expect(ImportSteps.page("nope", service: spotify) == nil)
        #expect(ImportSteps.page([String: Any](), service: spotify) == ImportSteps.Page(lists: [], next: []))
    }

    @Test func listsKeepOnlyRealSongs() {
        let lists = ImportSteps.lists([
            ["name": "Road Trip", "songs": [["title": "One More Time", "artist": "Daft Punk", "album": "Discovery"],
                                            ["title": "", "artist": "Nobody"], ["title": "No Artist"]]],
            ["name": "Empty", "songs": []],
            ["songs": [["title": "x", "artist": "y"]]],
            ["name": "Line\nBreak", "songs": [["title": "Song\nTitle", "artist": "A"]]],
        ])
        #expect(lists.map(\.name) == ["Road Trip", "Line Break"])
        #expect(lists[0].songs == [ImportedSong(title: "One More Time", artist: "Daft Punk", album: "Discovery")])
        #expect(lists[1].songs.first?.title == "Song Title")
    }

    @Test func pagesOfOneListJoin() {
        var kept: [ImportedList] = []
        ImportSteps.merged([ImportedList(name: "Liked", songs: [ImportedSong(title: "a", artist: "x")])], into: &kept)
        ImportSteps.merged([ImportedList(name: "Mix", songs: [ImportedSong(title: "b", artist: "x")]),
                            ImportedList(name: "Liked", songs: [ImportedSong(title: "c", artist: "x")])], into: &kept)
        #expect(kept.map(\.name) == ["Liked", "Mix"], "lists stay in the order they first came")
        #expect(kept[0].songs.map(\.title) == ["a", "c"], "a list's next page adds to it")
    }
}
