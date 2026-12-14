import Foundation
import Testing
@testable import BackroomCore

struct TidalLibraryTests {
    static let session = #"{"sessionId":"abc","userId":12345678,"countryCode":"DE","channelId":1}"#

    static let favorites = #"""
    {"limit":100,"offset":0,"totalNumberOfItems":230,"items":[
      {"created":"2024-01-01T00:00:00.000+0000","item":{"id":1,"title":"Halo","artist":{"id":9,"name":"Beyoncé"},"artists":[{"id":9,"name":"Beyoncé"},{"id":10,"name":"Kelly"}],"album":{"id":3,"title":"I Am... Sasha Fierce"}}},
      {"created":"x","item":{"id":2,"title":"Clocks","artist":{"name":"Coldplay"},"album":{"title":""}}},
      {"created":"x","item":{"id":3,"title":"","artist":{"name":"x"}}},
      {"created":"x","item":{"id":4,"title":"No artist"}}
    ]}
    """#

    static let playlists = #"""
    {"limit":50,"offset":0,"totalNumberOfItems":4,"items":[
      {"type":"USER_CREATED","created":"x","playlist":{"uuid":"0a1b2c3d-1111-2222-3333-444455556666","title":"Gym","numberOfTracks":3}},
      {"type":"FAVORITE","created":"x","playlist":{"uuid":"ffffffff-0000-0000-0000-000000000001","title":"  Mix  "}},
      {"type":"x","playlist":{"uuid":"../etc","title":"Bad"}},
      {"type":"x","playlist":{"uuid":"ffffffff-0000-0000-0000-000000000002","title":""}}
    ]}
    """#

    static let items = #"""
    {"limit":100,"offset":0,"totalNumberOfItems":3,"items":[
      {"type":"track","item":{"id":5,"title":"Stronger","artists":[{"name":"Kanye West"}],"album":{"title":"Graduation"}}},
      {"type":"video","item":{"id":6,"title":"A Video","artist":{"name":"V"}}},
      {"type":"track","item":{"id":7,"title":"Yellow","artist":{"name":"Coldplay"}}}
    ]}
    """#

    @Test func sessionGivesUserAndCountry() {
        let found = TidalLibrary.session(Data(Self.session.utf8))
        #expect(found?.user == "12345678" && found?.country == "DE")
        #expect(TidalLibrary.session(Data(#"{"userId":1,"countryCode":"germany"}"#.utf8)) == nil, "a country code is two letters")
        #expect(TidalLibrary.session(Data(#"{"status":401,"subStatus":6001}"#.utf8)) == nil)
    }

    @Test func favoriteTracks() {
        let page = TidalLibrary.favorites(Data(Self.favorites.utf8))
        #expect(page?.items.map(\.title) == ["Halo", "Clocks"], "no title and no artist are skipped")
        #expect(page?.items.first?.artist == "Beyoncé, Kelly", "the artists list wins over the single artist")
        #expect(page?.items.first?.album == "I Am... Sasha Fierce")
        #expect(page?.items.last?.artist == "Coldplay" && page?.items.last?.album == nil)
        #expect(page?.total == 230 && page?.offset == 0)
    }

    @Test func playlistsAndFavoritePlaylists() {
        let page = TidalLibrary.playlists(Data(Self.playlists.utf8))
        #expect(page?.items.map(\.title) == ["Gym", "Mix"], "an id with anything but hex and dashes, and a missing name, are skipped")
        #expect(page?.items.first?.id == "0a1b2c3d-1111-2222-3333-444455556666")
    }

    @Test func playlistItemsKeepTracksOnly() {
        let page = TidalLibrary.playlistTracks(Data(Self.items.utf8))
        #expect(page?.items.map(\.title) == ["Stronger", "Yellow"], "videos are skipped")
        #expect(page?.total == 3)
    }

    @Test func paging() {
        #expect(TidalLibrary.nextOffset(offset: 0, total: 230, limit: 100) == 100)
        #expect(TidalLibrary.nextOffset(offset: 200, total: 230, limit: 100) == nil)
        #expect(TidalLibrary.nextOffset(offset: 100, total: 200, limit: 100) == nil)
        #expect(TidalLibrary.nextOffset(offset: 0, total: 0, limit: 100) == nil)
    }

    @Test func addresses() {
        #expect(TidalLibrary.sessionAddress.absoluteString == "https://api.tidal.com/v1/sessions")
        #expect(TidalLibrary.favoritesAddress(user: "12345678", country: "DE", offset: 100)?.absoluteString == "https://api.tidal.com/v1/users/12345678/favorites/tracks?countryCode=DE&limit=100&offset=100")
        #expect(TidalLibrary.playlistsAddress(user: "12345678", country: "DE", offset: 0)?.absoluteString == "https://api.tidal.com/v1/users/12345678/playlistsAndFavoritePlaylists?countryCode=DE&limit=50&offset=0")
        #expect(TidalLibrary.itemsAddress(playlist: "0a1b2c3d-1111-2222-3333-444455556666", country: "DE", offset: 0)?.absoluteString == "https://api.tidal.com/v1/playlists/0a1b2c3d-1111-2222-3333-444455556666/items?countryCode=DE&limit=100&offset=0")
        #expect(TidalLibrary.favoritesAddress(user: "1/../2", country: "DE", offset: 0) == nil)
        #expect(TidalLibrary.itemsAddress(playlist: "../x", country: "DE", offset: 0) == nil)
        #expect(TidalLibrary.favoritesAddress(user: "1", country: "D&E", offset: 0) == nil)
    }

    @Test func junkIsNil() {
        #expect(TidalLibrary.favorites(Data("nope".utf8)) == nil)
        #expect(TidalLibrary.playlists(Data("[]".utf8)) == nil)
        #expect(TidalLibrary.playlistTracks(Data(#"{"status":404,"userMessage":"x"}"#.utf8)) == nil)
    }

    @Test func tidalSteps() {
        #expect(ImportService.tidal.webSite == .tidal)
        #expect(ImportService.tidal.steps.first?.contains("sign in") == true)
    }
}
