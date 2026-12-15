import Foundation
import Testing
@testable import BackroomCore

struct DeezerGatewayTests {
    static let signedIn = #"{"error":[],"results":{"checkForm":"tok123abc","USER":{"USER_ID":"4242","BLOG_NAME":"me"}}}"#
    static let anonymous = #"{"error":[],"results":{"checkForm":"tok999","USER":{"USER_ID":0}}}"#

    static let favorites = #"{"error":[],"results":{"data":[{"SNG_ID":"11","DATE_ADD":"1"},{"SNG_ID":22},{"SNG_ID":""},{"x":1}],"count":2,"checksum":"c"}}"#

    static let profile = #"""
    {"error":[],"results":{"DATA":{"USER":{"BLOG_NAME":"me"}},"TAB":{"playlists":{"data":[
      {"PLAYLIST_ID":"1001","TITLE":"Gym","NB_SONG":3},
      {"PLAYLIST_ID":2002,"TITLE":"  Road Trip "},
      {"PLAYLIST_ID":"3003","TITLE":""},
      {"TITLE":"No id"},
      {"PLAYLIST_ID":"../x","TITLE":"Bad id"}
    ],"total":5}}}}
    """#

    static let songs = #"""
    {"error":[],"results":{"data":[
      {"SNG_ID":"11","SNG_TITLE":"Halo","ART_NAME":"Beyoncé","ALB_TITLE":"I Am... Sasha Fierce","ARTISTS":[{"ART_NAME":"Beyoncé"},{"ART_NAME":"Kelly"}]},
      {"SNG_ID":"22","SNG_TITLE":"Clocks","ART_NAME":"Coldplay","ALB_TITLE":""},
      {"SNG_ID":"33","SNG_TITLE":"Solo","ARTISTS":[{"ART_NAME":"Someone"}]},
      {"SNG_ID":"44","SNG_TITLE":"","ART_NAME":"x"},
      {"SNG_ID":"55","SNG_TITLE":"No artist"}
    ],"total":5}}
    """#

    @Test func userAndToken() {
        let user = DeezerGateway.user(Data(Self.signedIn.utf8))
        #expect(user?.id == "4242" && user?.token == "tok123abc")
        #expect(DeezerGateway.user(Data(Self.anonymous.utf8)) == nil, "user id 0 is a visitor who is not signed in")
        #expect(DeezerGateway.user(Data(#"{"error":{"GATEWAY_ERROR":"invalid api token"},"results":{}}"#.utf8)) == nil)
        #expect(DeezerGateway.user(Data("nope".utf8)) == nil)
    }

    @Test func favoriteIDsAndBatches() {
        #expect(DeezerGateway.favoriteIDs(Data(Self.favorites.utf8)) == ["11", "22"])
        let ids = (1...250).map(String.init)
        #expect(DeezerGateway.batches(ids).map(\.count) == [100, 100, 50])
    }

    @Test func profilePlaylists() {
        let found = DeezerGateway.playlists(Data(Self.profile.utf8))
        #expect(found?.map(\.title) == ["Gym", "Road Trip"], "no id, an unsafe id and no title are skipped")
        #expect(found?.map(\.id) == ["1001", "2002"])
    }

    @Test func songRows() {
        let found = DeezerGateway.songs(Data(Self.songs.utf8))
        #expect(found?.map(\.title) == ["Halo", "Clocks", "Solo"])
        #expect(found?.first?.artist == "Beyoncé, Kelly", "the artists list wins over the main artist name")
        #expect(found?.first?.album == "I Am... Sasha Fierce")
        #expect(found?[1].artist == "Coldplay" && found?[1].album == nil)
        #expect(found?[2].artist == "Someone", "no ART_NAME: the artists list is used")
    }

    @Test func requestsAndJunk() {
        #expect(DeezerGateway.userMethod == "deezer.getUserData")
        #expect(DeezerGateway.body(["nb": 100]) == #"{"nb":100}"#)
        #expect(sameJSON(DeezerGateway.playlistsArgs(user: "4242"), #"{"USER_ID":"4242","nb":100,"tab":"playlists"}"#))
        #expect(sameJSON(DeezerGateway.playlistArgs(id: "1001"), #"{"PLAYLIST_ID":"1001","nb":-1}"#))
        #expect(DeezerGateway.playlistArgs(id: "../x") == nil)
        #expect(DeezerGateway.songs(Data("[]".utf8)) == nil)
        #expect(DeezerGateway.playlists(Data(#"{"error":{"x":"y"},"results":{}}"#.utf8)) == nil)
    }

    @Test func deezerSteps() {
        #expect(ImportService.deezer.webSite == .deezer)
        #expect(ImportService.deezer.steps.first?.contains("sign in") == true)
    }

    /// Key order in JSONSerialization's output differs between Apple platforms and Linux; the gateway reads keys, not order.
    private func sameJSON(_ made: String?, _ wanted: String) -> Bool {
        guard let made, let a = try? JSONSerialization.jsonObject(with: Data(made.utf8)) as? NSDictionary,
              let b = try? JSONSerialization.jsonObject(with: Data(wanted.utf8)) as? NSDictionary else { return false }
        return a == b
    }
}
