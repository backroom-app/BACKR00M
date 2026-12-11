import Foundation

var failures = 0

@MainActor func check(_ condition: Bool, _ what: String, line: Int = #line) {
    if !condition {
        failures += 1
        print("FAIL line \(line): \(what)")
    }
}

@MainActor func read(_ text: String, _ name: String) -> [ImportedList] {
    LibraryImportFile.lists(Data(text.utf8), fileName: name)
}

let exportify = "\u{FEFF}\"Track URI\",\"Track Name\",\"Artist Name(s)\",\"Album Name\"\r\n\"spotify:track:1\",\"Bohemian Rhapsody - Remastered 2011\",\"Queen\",\"A Night at the Opera\"\r\n\"spotify:track:2\",\"Hello, Goodbye\",\"The Beatles\",\"Magical Mystery Tour\"\r\n"
let spotifyCSV = read(exportify, "Road_Trip.csv")
check(spotifyCSV.count == 1 && spotifyCSV.first?.name == "Road Trip", "an Exportify CSV is one playlist named after the file")
check(spotifyCSV.first?.songs.map(\.title) == ["Bohemian Rhapsody - Remastered 2011", "Hello, Goodbye"], "quoted CSV cells keep their commas")
check(spotifyCSV.first?.songs.first?.album == "A Night at the Opera", "the album column is read")

let tunemymusic = "Track name;Artist name;Album;Playlist name\nYellow;Coldplay;Parachutes;Chill\nClocks;Coldplay;A Rush of Blood;Chill\nOne;U2;Achtung Baby;Rock\n"
let grouped = read(tunemymusic, "export.csv")
check(grouped.map(\.name) == ["Chill", "Rock"], "a CSV with a playlist column makes one playlist per name, semicolons too")
check(grouped.first?.songs.count == 2, "each playlist keeps its own songs")

let takeout = "Video ID,Song Title,Album Title,Artist Name 1\nabc,Blinding Lights,After Hours,The Weeknd\n"
check(read(takeout, "music library songs.csv").first?.songs.first?.artist == "The Weeknd", "YouTube Music Takeout songs are read")

let library = #"{"tracks":[{"artist":"Queen","album":"Jazz","track":"Don't Stop Me Now"}],"albums":[]}"#
check(read(library, "YourLibrary.json").first?.name == "Liked Songs", "Spotify's YourLibrary.json is Liked Songs")
let playlists = #"{"playlists":[{"name":"Gym","items":[{"track":{"trackName":"Stronger","artistName":"Kanye West","albumName":"Graduation"}},{"episode":{}}]}]}"#
let gym = read(playlists, "Playlist1.json")
check(gym.first?.name == "Gym" && gym.first?.songs.count == 1, "Spotify playlist files keep the playlist's name and skip podcast episodes")
let apple = #"[{"Title":"Halo","Artist":"Beyoncé","Album":"I Am... Sasha Fierce"},{"Title":"","Artist":"x"}]"#
check(read(apple, "Apple Music Library Tracks.json").first?.songs.count == 1, "Apple's library export is read and empty rows dropped")
check(read("Queen - Under Pressure\nQueen - Under Pressure\nnot a song\n", "list.txt").first?.songs.count == 1, "plain Artist - Title lines are read once each")
check(read("Video ID,Time\nabc,1\n", "playlist.csv").isEmpty, "a file with no titles gives nothing")

check(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M?si=abc") == "37i9dQZF1DXcBWIGoYBM5M", "a Spotify share link gives its playlist id")
check(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/intl-de/playlist/abc123") == "abc123", "a localized Spotify link works")
check(LibraryImportFile.spotifyPlaylistID("spotify:playlist:abc123") == "abc123", "a Spotify URI works")
check(LibraryImportFile.spotifyPlaylistID("https://evil.com/playlist/abc") == nil, "only Spotify links are read")
check(LibraryImportFile.spotifyPlaylistID("https://open.spotify.com/playlist/../me") == nil, "an id is letters and numbers only")

let song = ImportedSong(title: "Bohemian Rhapsody - Remastered 2011", artist: "Queen")
check(ImportMatch.best(song, among: [("Bohemian Rhapsody (Live)", "Queen"), ("Bohemian Rhapsody", "Queen")]) == 1, "the same recording is picked, not the live one")
check(ImportMatch.best(ImportedSong(title: "Stronger", artist: "Kanye West"), among: [("Stronger", "Kelly Clarkson")]) == nil, "another artist's song of the same name is never picked")
check(ImportMatch.best(ImportedSong(title: "Stay", artist: "The Kid LAROI, Justin Bieber"), among: [("STAY", "The Kid LAROI & Justin Bieber")]) == 0, "credits written differently still match")

exit(failures == 0 ? 0 : 1)
