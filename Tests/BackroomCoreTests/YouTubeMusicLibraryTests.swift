import Foundation
import Testing
@testable import BackroomCore

struct YouTubeMusicLibraryTests {
    static let playlists = #"""
    {"contents":{"singleColumnBrowseResultsRenderer":{"tabs":[{"tabRenderer":{"content":{"sectionListRenderer":{"contents":[{"gridRenderer":{"items":[
      {"musicTwoRowItemRenderer":{"title":{"runs":[{"text":"New playlist"}]},"navigationEndpoint":{"createPlaylistEndpoint":{}}}},
      {"musicTwoRowItemRenderer":{"title":{"runs":[{"text":"Gym"}]},"navigationEndpoint":{"browseEndpoint":{"browseId":"VLPL111"}}}},
      {"musicTwoRowItemRenderer":{"title":{"runs":[{"text":"Episodes for Later"}]},"navigationEndpoint":{"browseEndpoint":{"browseId":"VLSE"}}}},
      {"musicTwoRowItemRenderer":{"title":{"runs":[{"text":"Road Trip"}]},"navigationEndpoint":{"browseEndpoint":{"browseId":"VLPL222"}}}}
    ],"continuations":[{"nextContinuationData":{"continuation":"CONT1"}}]}}]}}}}]}}}
    """#

    static let songs = #"""
    {"contents":{"twoColumnBrowseResultsRenderer":{"secondaryContents":{"sectionListRenderer":{"contents":[{"musicPlaylistShelfRenderer":{"contents":[
      {"musicResponsiveListItemRenderer":{"flexColumns":[
        {"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Halo"}]}}},
        {"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Beyoncé","navigationEndpoint":{"browseEndpoint":{"browseId":"UCaaa"}}},{"text":" & "},{"text":"Kelly","navigationEndpoint":{"browseEndpoint":{"browseId":"UCbbb"}}}]}}},
        {"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"I Am... Sasha Fierce","navigationEndpoint":{"browseEndpoint":{"browseId":"MPREb_x"}}}]}}}]}},
      {"musicResponsiveListItemRenderer":{"flexColumns":[
        {"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Clocks"}]}}},
        {"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Coldplay"}]}}}]}},
      {"musicResponsiveListItemRenderer":{"flexColumns":[
        {"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Song deleted"}]}}}]}},
      {"musicResponsiveListItemRenderer":{"flexColumns":[]}},
      {"continuationItemRenderer":{"continuationEndpoint":{"continuationCommand":{"token":"TOKEN2"}}}}
    ]}}]}}}}}
    """#

    @Test func libraryPlaylistsAreReadFromTheGrid() {
        let page = YouTubeMusicLibrary.playlists(Data(Self.playlists.utf8))
        #expect(page?.items.map(\.title) == ["Gym", "Road Trip"], "tiles without a playlist address and the episodes list are skipped")
        #expect(page?.items.map(\.browseID) == ["VLPL111", "VLPL222"])
        #expect(page?.next == "CONT1")
    }

    @Test func songRowsGiveTitleArtistsAndAlbum() {
        let page = YouTubeMusicLibrary.songs(Data(Self.songs.utf8))
        #expect(page?.items.map(\.title) == ["Halo", "Clocks"], "a row with no artist and an empty row are skipped")
        #expect(page?.items.first?.artist == "Beyoncé, Kelly", "linked artist runs join, the & between them is dropped")
        #expect(page?.items.first?.album == "I Am... Sasha Fierce")
        #expect(page?.items.last?.artist == "Coldplay", "a plain run is the artist when nothing is linked")
        #expect(page?.next == "TOKEN2")
    }

    @Test func continuationPageKeepsReading() {
        let more = #"{"continuationContents":{"musicPlaylistShelfContinuation":{"contents":[{"musicResponsiveListItemRenderer":{"flexColumns":[{"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Yellow"}]}}},{"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"Coldplay","navigationEndpoint":{"browseEndpoint":{"browseId":"UCccc"}}}]}}}]}}],"continuations":[{"nextContinuationData":{"continuation":"CONT3"}}]}}}"#
        let page = YouTubeMusicLibrary.songs(Data(more.utf8))
        #expect(page?.items.map(\.title) == ["Yellow"] && page?.next == "CONT3")
    }

    @Test func lastPageHasNoNext() {
        let last = #"{"contents":{"x":{"musicResponsiveListItemRenderer":{"flexColumns":[{"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"A"}]}}},{"musicResponsiveListItemFlexColumnRenderer":{"text":{"runs":[{"text":"B"}]}}}]}}}}"#
        #expect(YouTubeMusicLibrary.songs(Data(last.utf8))?.next == nil)
    }

    @Test func notJSONOrLoggedOutIsNil() {
        #expect(YouTubeMusicLibrary.songs(Data("nope".utf8)) == nil)
        #expect(YouTubeMusicLibrary.playlists(Data("[]".utf8)) == nil)
        #expect(YouTubeMusicLibrary.songs(Data(#"{"error":{"code":401}}"#.utf8)) == nil)
    }

    @Test func likedMusicIsItsOwnList() {
        #expect(YouTubeMusicLibrary.likedBrowseID == "VLLM")
        #expect(YouTubeMusicLibrary.likedName == "Liked Music")
        #expect(YouTubeMusicLibrary.playlistsBrowseID == "FEmusic_liked_playlists")
    }
}
