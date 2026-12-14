import Foundation
import Testing
@testable import BackroomCore

struct SpotifyLibraryTests {
    static let playlists = #"""
    {"href":"https://api.spotify.com/v1/me/playlists?offset=0&limit=2","limit":2,"offset":0,"total":3,
     "next":"https://api.spotify.com/v1/me/playlists?offset=2&limit=2",
     "items":[
       {"id":"37i9dQZF1DXcBWIGoYBM5M","name":"Today's Top Hits","owner":{"id":"spotify"},"tracks":{"href":"https://api.spotify.com/v1/playlists/37i9dQZF1DXcBWIGoYBM5M/tracks","total":50}},
       {"id":"","name":"No id"},
       {"id":"abc123","name":"  Road Trip  ","tracks":{"total":2}},
       {"id":"zzz","name":""}
     ]}
    """#

    static let tracks = #"""
    {"href":"https://api.spotify.com/v1/playlists/abc123/tracks?offset=0&limit=100","limit":100,"offset":0,"total":5,"next":null,
     "items":[
       {"added_at":"2020-01-01T00:00:00Z","is_local":false,"track":{"id":"1","name":"Halo","type":"track","is_local":false,"artists":[{"name":"Beyoncé"},{"name":"Kelly"}],"album":{"name":"I Am... Sasha Fierce"}}},
       {"track":{"id":"2","name":"Podcast Ep","type":"episode","artists":[],"album":{"name":"x"}}},
       {"track":null},
       {"track":{"id":"3","name":"Clocks","type":"track","artists":[{"name":"Coldplay"}],"album":{"name":"A Rush of Blood to the Head"}}},
       {"track":{"id":"4","name":"No artist","type":"track","artists":[],"album":{"name":"x"}}},
       {"track":{"name":"Local File","type":"track","is_local":true,"artists":[{"name":"Me"}],"album":{"name":""}}}
     ]}
    """#

    @Test func playlistsPage() {
        let page = SpotifyLibrary.playlists(Data(Self.playlists.utf8))
        #expect(page?.items.map(\.name) == ["Today's Top Hits", "Road Trip"])
        #expect(page?.items.map(\.id) == ["37i9dQZF1DXcBWIGoYBM5M", "abc123"])
        #expect(page?.next?.absoluteString == "https://api.spotify.com/v1/me/playlists?offset=2&limit=2")
    }

    @Test func trackItemsKeepTracksOnly() {
        let page = SpotifyLibrary.tracks(Data(Self.tracks.utf8))
        #expect(page?.items.map(\.title) == ["Halo", "Clocks", "Local File"], "episodes, empty entries and tracks with no artist are skipped")
        #expect(page?.items.first?.artist == "Beyoncé, Kelly")
        #expect(page?.items.first?.album == "I Am... Sasha Fierce")
        #expect(page?.items.last?.album == nil, "an empty album name is no album")
        #expect(page?.next == nil)
    }

    @Test func nextIsFollowedOnlyOnSpotifysApi() {
        let foreign = #"{"items":[],"next":"https://evil.example/v1/me/tracks?offset=50"}"#
        #expect(SpotifyLibrary.tracks(Data(foreign.utf8))?.next == nil)
        let plain = #"{"items":[],"next":"http://api.spotify.com/v1/me/tracks"}"#
        #expect(SpotifyLibrary.tracks(Data(plain.utf8))?.next == nil, "https only")
    }

    @Test func errorsAndJunkAreNil() {
        #expect(SpotifyLibrary.tracks(Data(#"{"error":{"status":401,"message":"The access token expired"}}"#.utf8)) == nil)
        #expect(SpotifyLibrary.playlists(Data("nope".utf8)) == nil)
        #expect(SpotifyLibrary.playlists(Data("[]".utf8)) == nil)
    }

    @Test func addressesAndToken() {
        #expect(SpotifyLibrary.likedName == "Liked Songs")
        #expect(SpotifyLibrary.likedAddress.absoluteString == "https://api.spotify.com/v1/me/tracks?limit=50")
        #expect(SpotifyLibrary.playlistsAddress.absoluteString == "https://api.spotify.com/v1/me/playlists?limit=50")
        #expect(SpotifyLibrary.tracksAddress(playlist: "abc123")?.absoluteString == "https://api.spotify.com/v1/playlists/abc123/tracks?limit=100")
        #expect(SpotifyLibrary.tracksAddress(playlist: "../x") == nil, "an id with anything but letters and digits is refused")
        #expect(SpotifyLibrary.bearer(from: "Bearer BQDabc-_.123") == "BQDabc-_.123")
        #expect(SpotifyLibrary.bearer(from: "BQDabc") == "BQDabc", "a bare token is taken as is")
        #expect(SpotifyLibrary.bearer(from: "Bearer a b") == nil, "whitespace inside a token is refused")
        #expect(SpotifyLibrary.bearer(from: "") == nil)
    }

    @Test func spotifyStepsLeadWithTheSignIn() {
        #expect(ImportService.spotify.webSite == .spotify)
        #expect(ImportService.spotify.fallbackSite == .exportify)
        #expect(ImportService.spotify.steps.first?.contains("sign in") == true)
    }
}
