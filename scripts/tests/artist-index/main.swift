import Foundation

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let known: Set<String> = ["playboi carti", "lil uzi vert", "kanye west", "tyler, the creator"]
func primary(_ credit: String) -> String { ArtistCredits.primary(credit, known: known) }

struct Track {
    let artistName: String
    let albumArtistName: String?

    var libraryArtist: String {
        let aa = albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let useAA = !aa.isEmpty && aa.caseInsensitiveCompare("Various Artists") != .orderedSame
        return primary(useAA ? aa : artistName)
    }
}

struct OldMatcher {
    let target: String
    let primaryName: String

    init(_ artist: String) {
        target = artist.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        primaryName = primary(artist).lowercased()
    }

    func callAsFunction(_ track: Track) -> Bool {
        track.libraryArtist.lowercased() == primaryName
            || track.artistName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target
            || (track.albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target)
    }
}

func indexed(_ tracks: [Track]) -> ArtistSongIndex {
    ArtistSongIndex(tracks.map {
        ArtistSongIndex.Song(libraryArtist: $0.libraryArtist, artistName: $0.artistName, albumArtistName: $0.albumArtistName)
    })
}

let names = ["Kanye West", "kanye west", " Kanye West ", "KANYE WEST", "Playboi Carti", "Playboi Carti, Lil Uzi Vert",
             "Lil Uzi Vert", "Tyler, The Creator", "Various Artists", "various artists", "", "  ", "Beyoncé", "BEYONCÉ",
             "Kanye West, Ty Dolla Sign", "Ty Dolla Sign"]
let albumArtists: [String?] = [nil, nil, "", "Various Artists", "Kanye West", " kanye west", "Playboi Carti",
                               "Tyler, The Creator", "Beyoncé", "Lil Uzi Vert, Playboi Carti"]

var seed: UInt64 = 0x2545F4914F6CDD1D
@MainActor func next(_ bound: Int) -> Int {
    seed = seed &* 6364136223846793005 &+ 1442695040888963407
    return Int((seed >> 33) % UInt64(bound))
}

let fixed = [
    Track(artistName: "Kanye West", albumArtistName: nil),
    Track(artistName: "Playboi Carti, Kanye West", albumArtistName: "Playboi Carti"),
    Track(artistName: "kanye west ", albumArtistName: "Various Artists"),
    Track(artistName: "Drake", albumArtistName: nil),
]
let fixedIndex = indexed(fixed)
let fixedNamed = ArtistSongIndex.positions(of: fixed.map(\.libraryArtist))
check(fixedIndex.songs(by: "Kanye West", primary: primary("Kanye West")) == [0, 2], "Kanye's own and lower-case songs")
check(fixedIndex.songs(by: "Playboi Carti", primary: primary("Playboi Carti")) == [1], "album artist decides the library artist")
check(fixedNamed["Kanye West"] == [0], "exact library artist positions")
check(fixedNamed["kanye west"] == [2], "exact names keep their case")
check(fixedNamed["KANYE WEST"] == nil, "another spelling is another exact name")
check(fixedNamed["Nobody"] == nil, "an unknown artist has no songs")

for round in 0..<300 {
    let tracks = (0..<next(30)).map { _ in
        Track(artistName: names[next(names.count)], albumArtistName: albumArtists[next(albumArtists.count)])
    }
    let index = indexed(tracks)
    let named = ArtistSongIndex.positions(of: tracks.map(\.libraryArtist))
    for artist in names + tracks.map(\.libraryArtist) {
        let matcher = OldMatcher(artist)
        let old = tracks.indices.filter { matcher(tracks[$0]) }
        let new = index.songs(by: artist, primary: primary(artist))
        if old != new { check(false, "round \(round) artist '\(artist)': scan \(old) index \(new)") }
        let exactOld = tracks.indices.filter { tracks[$0].libraryArtist == artist }
        if exactOld != named[artist] ?? [] {
            check(false, "round \(round) exact '\(artist)': scan \(exactOld) index \(named[artist] ?? [])")
        }
    }
    var counts: [String: Int] = [:]
    for track in tracks { counts[track.libraryArtist, default: 0] += 1 }
    if counts != named.mapValues(\.count) { check(false, "round \(round): artist counts differ") }
}

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: artist index")
