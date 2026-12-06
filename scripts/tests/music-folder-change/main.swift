import Foundation

var failures = 0
let root = URL(fileURLWithPath: "/docs", isDirectory: true)
let audio: Set<String> = ["mp3", "m4a", "flac"]
let app = ["Archive", "Favorites", "Artwork", "Lyrics"]
func check(_ path: String, _ expected: Bool, _ name: String) {
    let got = MusicFolderChange.matters(URL(fileURLWithPath: path), in: root, audio: audio, appFolders: app)
    if got != expected { print("FAIL \(name): \(path) got \(got)"); failures += 1 }
}

check("/docs/Song.mp3", true, "a song dropped in the music folder")
check("/docs/Album/01 Song.FLAC", true, "a song inside an album folder, any letter case")
check("/docs/New Album", true, "a new album folder")
check("/docs/Greatest Hits Vol.2/", true, "an album folder with a dot in its name")
check("/docs/Library Database.json", false, "the app's own library file")
check("/docs/settings.json", false, "the app's own settings")
check("/docs/Artwork/cover.mp3", false, "anything in the app's own folders")
check("/docs/.Trash/Song.mp3", false, "hidden folders")
check("/docs/Album/.Song.mp3.download", false, "a hidden half-copied file")
check("/docs/Album/cover.jpg", false, "a picture")
check("/docs", false, "the music folder itself")
check("/other/Song.mp3", false, "a file outside the music folder")

if failures > 0 { exit(1) }
print("music folder change: ok")
