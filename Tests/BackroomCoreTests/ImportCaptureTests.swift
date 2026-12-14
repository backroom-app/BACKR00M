import Foundation
import Testing
@testable import BackroomCore

struct ImportCaptureTests {
    static let exportify = "\u{FEFF}\"Track URI\",\"Track Name\",\"Artist Name(s)\",\"Album Name\"\r\n\"spotify:track:1\",\"Halo\",\"Beyoncé\",\"I Am... Sasha Fierce\"\r\n\"spotify:track:2\",\"Clocks\",\"Coldplay\",\"A Rush of Blood\"\r\n"

    static func le16(_ v: Int) -> [UInt8] { [UInt8(v & 255), UInt8((v >> 8) & 255)] }
    static func le32(_ v: Int) -> [UInt8] { le16(v & 0xFFFF) + le16((v >> 16) & 0xFFFF) }

    static func storedZip(_ files: [(String, String)], method: Int = 0) -> Data {
        var body = [UInt8](), central = [UInt8]()
        for (name, text) in files {
            let nameBytes = Array(name.utf8), content = Array(text.utf8)
            let offset = body.count
            body += le32(0x04034b50) + le16(20) + le16(0) + le16(method) + le16(0) + le16(0) + le32(0) + le32(content.count) + le32(content.count) + le16(nameBytes.count) + le16(0) + nameBytes + content
            central += le32(0x02014b50) + le16(20) + le16(20) + le16(0) + le16(method) + le16(0) + le16(0) + le32(0) + le32(content.count) + le32(content.count) + le16(nameBytes.count) + le16(0) + le16(0) + le16(0) + le16(0) + le32(0) + le32(offset) + nameBytes
        }
        let end = le32(0x06054b50) + le16(0) + le16(0) + le16(files.count) + le16(files.count) + le32(central.count) + le32(body.count) + le16(0)
        return Data(body + central + end)
    }

    @Test func whichDownloadsCount() {
        #expect(ImportCapture.accepts(mimeType: "text/csv", fileName: "Road_Trip.csv"))
        #expect(ImportCapture.accepts(mimeType: "application/zip", fileName: "spotify_playlists.zip"))
        #expect(ImportCapture.accepts(mimeType: "application/octet-stream", fileName: "export.csv"), "a name that says csv counts whatever the type says")
        #expect(ImportCapture.accepts(mimeType: "application/json", fileName: "YourLibrary.json"))
        #expect(ImportCapture.accepts(mimeType: "text/csv", fileName: nil), "no name: the type decides")
        #expect(ImportCapture.accepts(mimeType: "application/x-zip-compressed", fileName: nil))
        #expect(!ImportCapture.accepts(mimeType: "text/html", fileName: "index.html"))
        #expect(!ImportCapture.accepts(mimeType: "text/csv", fileName: "photo.png"), "a name with another extension wins over the type")
        #expect(!ImportCapture.accepts(mimeType: "application/octet-stream", fileName: nil))
        #expect(!ImportCapture.accepts(mimeType: nil, fileName: nil))
    }

    @Test func exportifyCSVGoesThroughTheParser() {
        let lists = ImportCapture.lists(Data(Self.exportify.utf8), fileName: "Road_Trip.csv")
        #expect(lists.count == 1 && lists.first?.name == "Road Trip")
        #expect(lists.first?.songs.map(\.title) == ["Halo", "Clocks"])
    }

    @Test func exportAllZipMakesOnePlaylistPerCSV() {
        let zip = Self.storedZip([
            ("liked_songs.csv", Self.exportify),
            ("gym.csv", "Track Name,Artist Name(s)\nStronger,Kanye West\n"),
            ("__MACOSX/._gym.csv", "junk"),
            ("folder/", ""),
            ("readme.txt", "hello"),
        ])
        let lists = ImportCapture.lists(zip, fileName: "spotify_playlists.zip")
        #expect(lists.map(\.name) == ["liked songs", "gym"], "csv entries in order; junk, folders and notes skipped")
        #expect(lists.last?.songs.first?.artist == "Kanye West")
    }

    @Test func zipThatCannotBeReadGivesNothing() {
        #expect(ImportCapture.lists(Data("PK not really".utf8), fileName: "x.zip").isEmpty)
        #expect(ImportCapture.lists(Self.storedZip([("a.csv", Self.exportify)], method: 8), fileName: "x.zip").isEmpty, "compressed entries are skipped, never misread")
        #expect(ImportCapture.lists(Data(), fileName: "x.zip").isEmpty)
    }

    @Test func everyServiceButWhichSite() {
        #expect(ImportService.spotify.webSite == .exportify)
        #expect(ImportService.appleMusic.webSite == nil)
        #expect(ImportService.tidal.webSite == .tuneMyMusic && ImportService.youtubeMusic.webSite == .tuneMyMusic)
        #expect(ImportService.deezer.steps.first?.contains("Import from Deezer") == true)
    }

    @Test func spotifyStepsStartWithTheButton() {
        #expect(ImportService.spotify.steps.first?.contains("Import from Spotify") == true)
    }
}
