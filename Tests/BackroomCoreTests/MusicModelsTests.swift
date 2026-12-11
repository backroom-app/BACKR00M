import Foundation
import Testing
@testable import BackroomCore

struct MusicModelsTests {
    func decode<T: Decodable>(_ type: T.Type, _ json: String) -> T? {
        do { return try JSONDecoder().decode(type, from: Data(json.utf8)) } catch {
            return nil
        }
    }

    func catalog(_ id: String, provider: String = "tracker", trackID: String = "abc", host: String = "e.com",
                 album: String? = nil) -> MediaItem {
        MediaItem(id: id, title: "t", artistName: "a", albumTitle: album, albumArtistName: nil, duration: nil, artworkURL: nil,
                  source: .catalogTrack(provider: provider, trackID: trackID, streamURL: URL(string: "https://\(host)/s")!))
    }

    let local = MediaItem(id: "local./x", title: "t", artistName: "a", albumTitle: "Era", albumArtistName: nil, duration: nil,
                          artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/x")))

    let full = MediaItem(id: "local./f", title: "T", artistName: "A", albumTitle: "Al", albumArtistName: "AA",
                         duration: 12, artworkURL: URL(string: "file:///c.jpg"),
                         source: .catalogTrack(provider: "p", trackID: "t", streamURL: URL(string: "https://e.com/s")!),
                         discNumber: 2, trackNumber: 3, genre: "G", year: 1999,
                         dateAdded: Date(timeIntervalSince1970: 1000), isExplicit: true, isrc: "ISRC")

    @Test func savedRows() {
        let old = #"{"id":"local./x","title":"t","artistName":"a","source":{"localFile":{"fileURL":"file:///x"}}}"#
        let oldItem = decode(MediaItem.self, old)
        #expect(oldItem?.isExplicit == false, "an old row still loads with explicit off")
        #expect(oldItem?.isrc == nil, "an old row has no isrc")
        #expect(oldItem?.albumTitle == nil, "an old row has no album")

        let wrongFlag = #"{"id":"local./x","title":"t","artistName":"a","isExplicit":"yes","source":{"localFile":{"fileURL":"file:///x"}}}"#
        #expect(decode(MediaItem.self, wrongFlag)?.isExplicit == false, "a wrong explicit value does not lose the row")

        let roundTrip = (try? JSONEncoder().encode(full)).flatMap { try? JSONDecoder().decode(MediaItem.self, from: $0) }
        #expect(roundTrip == full, "every field survives save and load")
        #expect(Mirror(reflecting: full).children.count == 15, "a new track field must join this fixture")

        #expect(decode(TrackSource.self, #"{"localFile":{"fileURL":"file:///x"}}"#) == .localFile(fileURL: URL(string: "file:///x")!), "saved local source")
        #expect(decode(TrackSource.self, #"{"moduleTrack":{"moduleID":"m","trackID":"t"}}"#) == .moduleTrack(moduleID: "m", trackID: "t"), "saved module source")
        #expect(decode(TrackSource.self, #"{"catalogTrack":{"provider":"p","trackID":"t","streamURL":"https://e.com/s"}}"#)
                == .catalogTrack(provider: "p", trackID: "t", streamURL: URL(string: "https://e.com/s")!), "saved catalog source")
        #expect(decode(TrackSource.self, #"{"createTrack":{"trackID":"t"}}"#) == .createTrack(trackID: "t"), "saved upload source")
    }

    @Test func trackerAndVideoRows() {
        #expect(catalog("c", host: "video-ssl.itunes.apple.com").isMusicVideo == true, "music video host")
        #expect(catalog("c", host: "audio-ssl.itunes.apple.com").isMusicVideo == false, "song preview host")
        #expect(local.isMusicVideo == false, "a local file is not a music video")
        #expect(MediaItem.isTrackerProvider("tracker") == true, "tracker provider")
        #expect(MediaItem.isTrackerProvider("artistgrid") == true, "old tracker provider in debug")
        #expect(MediaItem.isTrackerProvider("apple") == false, "apple is not a tracker")
        #expect(catalog("tracker.SHEET.abc").trackerSheetID == "SHEET", "sheet id")
        #expect(catalog("tracker.SHEET.d2.abc", trackID: "d2.abc").trackerSheetID == "SHEET", "sheet id with a dotted track id")
        #expect(catalog("tracker.example.net.abc").trackerSheetID == "example.net", "a sheet id that is a web address keeps its dots")
        #expect(catalog(MediaItem.trackerID(sheet: "example.net", trackID: "abc")).trackerSheetID == "example.net", "built ids read back")
        #expect(catalog("tracker.S.abc", album: "Era").trackerEraName == "Era", "era name")
        #expect(local.trackerEraName == nil, "a local row has no era")
    }

    @Test func displayNames() {
        #expect(MediaItem.artistOrUnknown(nil) == "Unknown Artist", "missing artist")
        #expect(MediaItem.artistOrUnknown("  ") == "Unknown Artist", "blank artist")
        #expect(MediaItem.artistOrUnknown(" A ") == "A", "artist is trimmed")
        #expect(MediaItem.coalesce(nil, "", "b") == "b", "coalesce picks the first filled")
        #expect(MediaItem.coalesce(nil, "") == nil, "coalesce of nothing")
        var blank = local
        blank.title = " "; blank.albumTitle = " "; blank.albumArtistName = " "
        #expect(blank.displayTitle == "Unknown Title", "blank title")
        #expect(blank.displayAlbum == "Unknown Album", "blank album")
        #expect(blank.displayAlbumArtist == "a", "blank album artist falls back to the artist")

        let cover = URL(string: "file:///new.jpg")!
        var expected = full
        expected.artworkURL = cover
        #expect(full.withArtwork(cover) == expected, "a new cover copy changes only the cover")
    }

    @Test func lyricsAndSources() {
        #expect(Lyrics(lines: [LyricLine(time: nil, text: "a")]).isSynced == false, "untimed lines")
        #expect(Lyrics(lines: [LyricLine(time: 1, text: "a")]).isSynced == true, "timed lines")
        #expect(Lyrics(lines: [LyricLine(time: 1, text: "a")]).isWordSynced == false, "no words")
        #expect(Lyrics(lines: [LyricLine(time: 1, text: "a", words: [LyricWord(start: 1, end: 2, text: "a")])]).isWordSynced == true, "a line with words")
        let sheet = #"{"lines":[{"id":"6B8A2E64-1C2B-4D3E-9F00-000000000000","time":1,"text":"hi","words":[{"start":1,"end":2,"text":"hi"}]}],"source":"File","altSources":["QQ Music"]}"#
        let loaded = decode(Lyrics.self, sheet)
        #expect(loaded?.lines.first?.text == "hi", "a saved sheet loads its text")
        #expect(loaded?.source == "File", "a saved sheet keeps its credit")
        #expect(loaded?.altSources == ["QQ Music"], "a saved sheet keeps its sibling credits")

        #expect(TrackSource.localFile(fileURL: URL(fileURLWithPath: "/x")).isStream == false, "a local file is not a stream")
        #expect(TrackSource.moduleTrack(moduleID: "m", trackID: "t").isStream == true, "a module track is a stream")
        #expect(TrackSource.catalogTrack(provider: "p", trackID: "t", streamURL: URL(string: "https://e.com")!).isStream == true, "a catalog track is a stream")
        #expect(TrackSource.createTrack(trackID: "t").isStream == false, "an upload is not a stream")
        #expect(local.coverArtist == "a", "cover artist falls back to the artist")

        #expect(catalog("c").remoteIDs == ["c", "abc"], "a catalog row is found by its id and its track id")
        #expect(catalog("abc").remoteIDs == ["abc"], "the same id is listed once")
        #expect(local.remoteIDs == ["local./x"], "a local row has only its id")
    }
}
