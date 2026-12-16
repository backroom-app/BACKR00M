import Foundation
import Testing
@testable import BackroomCore

struct SoundCloudLibraryTests {
    static let likes = #"""
    {"collection":[
      {"created_at":"2024-01-01T00:00:00Z","kind":"like","track":{"id":111,"kind":"track","title":"Halo (Live)","user":{"id":9,"username":"beyonce-official"},"publisher_metadata":{"artist":"Beyoncé","album_title":"I Am"}}},
      {"kind":"like","track":{"id":222,"title":"Clocks","user":{"username":"coldplay"}}},
      {"kind":"like","track":{"id":333,"user":{"username":"x"}}},
      {"kind":"like","playlist":{"id":5}},
      {"kind":"like","track":{"id":444,"title":"No user"}}
    ],"next_href":"https://api-v2.soundcloud.com/users/1/track_likes?offset=abc&limit=100"}
    """#

    static let library = #"""
    {"collection":[
      {"created_at":"x","type":"playlist-like","playlist":{"id":1001,"title":"Gym","kind":"playlist"}},
      {"type":"system-playlist-like","system_playlist":{"id":"soundcloud:system-playlists:x","title":"Daily Drops"}},
      {"type":"playlist","playlist":{"id":1002}},
      {"type":"playlist","playlist":{"id":1003,"title":"Road Trip"}}
    ],"next_href":null}
    """#

    static let playlist = #"""
    {"id":1001,"title":"Gym","tracks":[
      {"id":1,"title":"Stronger","user":{"username":"kanye"},"publisher_metadata":{"artist":"Kanye West"}},
      {"id":2},
      {"id":3,"title":"Lose Yourself","user":{"username":"eminem"}},
      {"id":4}
    ]}
    """#

    @Test func likedTracksKeepTitleAndArtist() {
        let page = SoundCloudLibrary.likes(Data(Self.likes.utf8))
        #expect(page?.items.map(\.title) == ["Halo (Live)", "Clocks"], "no title, no user and non-track likes are skipped")
        #expect(page?.items.first?.artist == "Beyoncé", "the publisher's artist wins over the uploader's name")
        #expect(page?.items.first?.album == "I Am")
        #expect(page?.items.last?.artist == "coldplay", "the uploader is the artist otherwise")
        #expect(page?.next?.host == "api-v2.soundcloud.com")
    }

    @Test func libraryListsGiveIDsAndKeepTheirNames() {
        let page = SoundCloudLibrary.libraryPlaylists(Data(Self.library.utf8))
        #expect(page?.items.map(\.id) == ["1001", "1002", "1003"], "system playlists have a different shape and are skipped")
        #expect(page?.items.map(\.title) == ["Gym", nil, "Road Trip"])
        #expect(page?.next == nil)
    }

    @Test func playlistObjectSplitsSongsAndStubs() {
        let list = SoundCloudLibrary.playlist(Data(Self.playlist.utf8))
        #expect(list?.title == "Gym")
        #expect(list?.stubIDs == ["2", "4"])
        let resolved = #"[{"id":2,"title":"Halo","user":{"username":"b"},"publisher_metadata":{"artist":"Beyoncé"}},{"id":4,"title":"Clocks","user":{"username":"coldplay"}}]"#
        let found = SoundCloudLibrary.tracksByID(Data(resolved.utf8))
        #expect(found?["2"]?.title == "Halo" && found?["4"]?.artist == "coldplay")
        let songs = list.map { SoundCloudLibrary.songs($0, resolved: found ?? [:]) }
        #expect(songs?.map(\.title) == ["Stronger", "Halo", "Lose Yourself", "Clocks"], "stubs are filled in where they stood")
    }

    @Test func unresolvedStubsAreDropped() {
        let list = SoundCloudLibrary.playlist(Data(Self.playlist.utf8))!
        #expect(SoundCloudLibrary.songs(list, resolved: [:]).map(\.title) == ["Stronger", "Lose Yourself"])
    }

    @Test func idBatchesAndAddresses() {
        let ids = (1...120).map(String.init)
        let batches = SoundCloudLibrary.batches(ids)
        #expect(batches.map(\.count) == [50, 50, 20])
        #expect(SoundCloudLibrary.tracksAddress(ids: ["1", "2"], clientID: "abcdefghijklmnopqrstuvwxyz012345")?.absoluteString == "https://api-v2.soundcloud.com/tracks?ids=1,2&client_id=abcdefghijklmnopqrstuvwxyz012345")
        #expect(SoundCloudLibrary.tracksAddress(ids: ["1", "x/../"], clientID: "abcdefghijklmnopqrstuvwxyz012345") == nil)
        #expect(SoundCloudLibrary.playlistAddress(id: "1001", clientID: "abcdefghijklmnopqrstuvwxyz012345")?.absoluteString == "https://api-v2.soundcloud.com/playlists/1001?representation=full&client_id=abcdefghijklmnopqrstuvwxyz012345")
        #expect(SoundCloudLibrary.likesAddress(user: "42", clientID: "abcdefghijklmnopqrstuvwxyz012345")?.absoluteString == "https://api-v2.soundcloud.com/users/42/track_likes?limit=100&client_id=abcdefghijklmnopqrstuvwxyz012345")
        #expect(SoundCloudLibrary.libraryAddress(clientID: "abcdefghijklmnopqrstuvwxyz012345").absoluteString == "https://api-v2.soundcloud.com/me/library/all?limit=100&client_id=abcdefghijklmnopqrstuvwxyz012345")
    }

    @Test func credentialsAreChecked() {
        #expect(SoundCloudLibrary.clientID("abcdefghijklmnopqrstuvwxyz012345") == "abcdefghijklmnopqrstuvwxyz012345")
        #expect(SoundCloudLibrary.clientID("short") == nil)
        #expect(SoundCloudLibrary.clientID("abcdefghijklmnopqrstuvwxyz01234&") == nil, "only letters and digits")
        #expect(SoundCloudLibrary.clientID(fromAddress: "https://api-v2.soundcloud.com/me?client_id=abcdefghijklmnopqrstuvwxyz012345&app_version=1") == "abcdefghijklmnopqrstuvwxyz012345")
        #expect(SoundCloudLibrary.clientID(fromAddress: "https://evil.example/me?client_id=abcdefghijklmnopqrstuvwxyz012345") == nil, "only SoundCloud's own api")
        #expect(SoundCloudLibrary.authorization(from: "OAuth 2-123456-789-abc") == "OAuth 2-123456-789-abc")
        #expect(SoundCloudLibrary.authorization(from: "Bearer x") == nil)
        #expect(SoundCloudLibrary.authorization(from: "OAuth a b") == nil)
        #expect(SoundCloudLibrary.userID(Data(#"{"id":4242,"username":"me"}"#.utf8)) == "4242")
        #expect(SoundCloudLibrary.userID(Data(#"{"errors":[]}"#.utf8)) == nil)
    }

    @Test func junkIsNil() {
        #expect(SoundCloudLibrary.likes(Data("nope".utf8)) == nil)
        #expect(SoundCloudLibrary.libraryPlaylists(Data(#"{"errors":[{"error_message":"401"}]}"#.utf8)) == nil)
        #expect(SoundCloudLibrary.playlist(Data("[]".utf8)) == nil)
        #expect(SoundCloudLibrary.tracksByID(Data("{}".utf8)) == nil)
    }

    @Test func soundCloudSteps() {
        #expect(ImportService.soundcloud.webSite == .soundcloud)
        #expect(ImportService.soundcloud.steps.first?.contains("sign in") == true)
    }
}
