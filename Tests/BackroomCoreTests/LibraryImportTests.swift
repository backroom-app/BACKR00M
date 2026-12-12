import Foundation
import Testing
@testable import BackroomCore

struct LibraryImportTests {
    func read(_ text: String, _ name: String) -> [ImportedList] {
        LibraryImportFile.lists(Data(text.utf8), fileName: name)
    }

    @Test func importFiles() {
        let exportify = "\u{FEFF}\"Track URI\",\"Track Name\",\"Artist Name(s)\",\"Album Name\"\r\n\"spotify:track:1\",\"Bohemian Rhapsody - Remastered 2011\",\"Queen\",\"A Night at the Opera\"\r\n\"spotify:track:2\",\"Hello, Goodbye\",\"The Beatles\",\"Magical Mystery Tour\"\r\n"
        let spotifyCSV = read(exportify, "Road_Trip.csv")
        #expect(spotifyCSV.count == 1 && spotifyCSV.first?.name == "Road Trip", "an Exportify CSV is one playlist named after the file")
        #expect(spotifyCSV.first?.songs.map(\.title) == ["Bohemian Rhapsody - Remastered 2011", "Hello, Goodbye"], "quoted CSV cells keep their commas")
        #expect(spotifyCSV.first?.songs.first?.album == "A Night at the Opera", "the album column is read")

        let tunemymusic = "Track name;Artist name;Album;Playlist name\nYellow;Coldplay;Parachutes;Chill\nClocks;Coldplay;A Rush of Blood;Chill\nOne;U2;Achtung Baby;Rock\n"
        let grouped = read(tunemymusic, "export.csv")
        #expect(grouped.map(\.name) == ["Chill", "Rock"], "a CSV with a playlist column makes one playlist per name, semicolons too")
        #expect(grouped.first?.songs.count == 2, "each playlist keeps its own songs")

        let takeout = "Video ID,Song Title,Album Title,Artist Name 1\nabc,Blinding Lights,After Hours,The Weeknd\n"
        #expect(read(takeout, "music library songs.csv").first?.songs.first?.artist == "The Weeknd", "YouTube Music Takeout songs are read")

        let library = #"{"tracks":[{"artist":"Queen","album":"Jazz","track":"Don't Stop Me Now"}],"albums":[]}"#
        #expect(read(library, "YourLibrary.json").first?.name == "Liked Songs", "Spotify's YourLibrary.json is Liked Songs")
        let playlists = #"{"playlists":[{"name":"Gym","items":[{"track":{"trackName":"Stronger","artistName":"Kanye West","albumName":"Graduation"}},{"episode":{}}]}]}"#
        let gym = read(playlists, "Playlist1.json")
        #expect(gym.first?.name == "Gym" && gym.first?.songs.count == 1, "Spotify playlist files keep the playlist's name and skip podcast episodes")
        let apple = #"[{"Title":"Halo","Artist":"Beyoncé","Album":"I Am... Sasha Fierce"},{"Title":"","Artist":"x"}]"#
        #expect(read(apple, "Apple Music Library Tracks.json").first?.songs.count == 1, "Apple's library export is read and empty rows dropped")
        #expect(read("Queen - Under Pressure\nQueen - Under Pressure\nnot a song\n", "list.txt").first?.songs.count == 1, "plain Artist - Title lines are read once each")
        #expect(read("Video ID,Time\nabc,1\n", "playlist.csv").isEmpty, "a file with no titles gives nothing")

        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M?si=abc") == "37i9dQZF1DXcBWIGoYBM5M", "a Spotify share link gives its playlist id")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/intl-de/playlist/abc123") == "abc123", "a localized Spotify link works")
        #expect(LibraryImportFile.spotifyPlaylistID("spotify:playlist:abc123") == "abc123", "a Spotify URI works")
        #expect(LibraryImportFile.spotifyPlaylistID("https://evil.com/playlist/abc") == nil, "only Spotify links are read")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com.evil.example/playlist/abc") == nil, "a host that only starts with spotify.com is not Spotify")
        #expect(LibraryImportFile.spotifyPlaylistID("https://notspotify.com/playlist/abc") == nil, "a host that only ends in the letters spotify.com is not Spotify")
        #expect(LibraryImportFile.spotifyPlaylistID("https://spotify.com/playlist/abc123") == "abc123", "spotify.com itself is Spotify")
        #expect(LibraryImportFile.spotifyPlaylistID("https://OPEN.Spotify.COM/playlist/abc123") == "abc123", "the host is compared ignoring case")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/../me") == nil, "an id is letters and numbers only")

        let song = ImportedSong(title: "Bohemian Rhapsody - Remastered 2011", artist: "Queen")
        #expect(ImportMatch.best(song, among: [("Bohemian Rhapsody (Live)", "Queen"), ("Bohemian Rhapsody", "Queen")]) == 1, "the same recording is picked, not the live one")
        #expect(ImportMatch.best(ImportedSong(title: "Stronger", artist: "Kanye West"), among: [("Stronger", "Kelly Clarkson")]) == nil, "another artist's song of the same name is never picked")
        #expect(ImportMatch.best(ImportedSong(title: "Stay", artist: "The Kid LAROI, Justin Bieber"), among: [("STAY", "The Kid LAROI & Justin Bieber")]) == 0, "credits written differently still match")
    }

    @Test func spotifyLinksAreReadOnlyFromWebSpotifyHosts() {
        #expect(LibraryImportFile.spotifyPlaylistID("  https://open.spotify.com/playlist/abc123\n") == "abc123", "a pasted link with spaces or a newline around it still gives its id")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/abc\u{E9}") == nil, "an id with a letter outside ASCII is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("ftp://open.spotify.com/playlist/abc") == nil, "an ftp link is not a Spotify link")
        #expect(LibraryImportFile.spotifyPlaylistID("javascript://open.spotify.com/playlist/abc") == nil, "a script link is not a Spotify link")
        #expect(LibraryImportFile.spotifyPlaylistID("http://open.spotify.com/playlist/abc") == "abc", "an http link is read like an https one")
        #expect(LibraryImportFile.spotifyPlaylistID("HTTP://open.spotify.com/playlist/abc") == "abc", "an http scheme in capitals is read")
        #expect(LibraryImportFile.spotifyPlaylistID("HTTPS://open.spotify.com/playlist/abc") == "abc", "an https scheme in capitals is read")
        #expect(LibraryImportFile.spotifyPlaylistID("hTtPs://open.spotify.com/playlist/abc") == "abc", "an https scheme in mixed case is read")
        #expect(LibraryImportFile.spotifyPlaylistID("open.spotify.com/playlist/abc") == nil, "a link with no scheme is refused, as before")
        #expect(LibraryImportFile.spotifyPlaylistID("httpx://open.spotify.com/playlist/abc") == nil, "a scheme that only starts with http is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/" + String(repeating: "a", count: 64)) == String(repeating: "a", count: 64), "an id of 64 letters is read")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/" + String(repeating: "a", count: 65)) == nil, "an id of 65 letters is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/abc-123") == nil, "an id with a dash is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("spotify:playlist:") == nil, "a Spotify URI with no id is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/") == nil, "a link with no id after playlist is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/abc/playlist/def") == "abc", "the id follows the first playlist in the path")
        #expect(LibraryImportFile.spotifyPlaylistID("https://.spotify.com/playlist/abc") == nil, "a host with an empty first label is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://a..spotify.com/playlist/abc") == nil, "a host with an empty label in the middle is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com./playlist/abc") == nil, "a host ending in a dot is refused")
        #expect(LibraryImportFile.spotifyPlaylistID("https://spotify.com/playlist/abc") == "abc", "spotify.com itself is Spotify")
    }
}
