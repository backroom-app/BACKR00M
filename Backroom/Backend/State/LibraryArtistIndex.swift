import Foundation

struct ArtistSongIndex: Sendable {
    struct Song: Sendable {
        let libraryArtist: String
        let artistName: String
        let albumArtistName: String?
    }

    private let byLowercased: [String: [Int]]
    private let byCredit: [String: [Int]]

    init(_ songs: [Song]) {
        var byLowercased: [String: [Int]] = [:]
        var byCredit: [String: [Int]] = [:]
        for (position, song) in songs.enumerated() {
            byLowercased[song.libraryArtist.lowercased(), default: []].append(position)
            let name = Self.credit(song.artistName)
            byCredit[name, default: []].append(position)
            if let album = song.albumArtistName.map(Self.credit), album != name {
                byCredit[album, default: []].append(position)
            }
        }
        self.byLowercased = byLowercased
        self.byCredit = byCredit
    }

    static func positions(of names: [String]) -> [String: [Int]] {
        var found: [String: [Int]] = [:]
        for (position, name) in names.enumerated() {
            found[name, default: []].append(position)
        }
        return found
    }

    private static func credit(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    func songs(by artist: String, primary: String) -> [Int] {
        Set((byLowercased[primary.lowercased()] ?? []) + (byCredit[Self.credit(artist)] ?? [])).sorted()
    }
}

struct LibraryArtistLookup: Sendable {
    let songs: [MediaItem]
    let albums: [LocalAlbum]
    let albumOfSong: [Int]
    let libraryArtists: [String]
    let named: [String: [Int]]

    init(albums: [LocalAlbum], song: (MediaItem) -> MediaItem?) {
        var songs: [MediaItem] = []
        var albumOfSong: [Int] = []
        for (owner, album) in albums.enumerated() {
            for track in album.tracks {
                guard let found = song(track) else { continue }
                songs.append(found)
                albumOfSong.append(owner)
            }
        }
        let libraryArtists = songs.map(\.libraryArtist)
        self.songs = songs
        self.albums = albums
        self.albumOfSong = albumOfSong
        self.libraryArtists = libraryArtists
        named = ArtistSongIndex.positions(of: libraryArtists)
    }

    @MainActor
    static func make(_ state: LibraryState) -> LibraryArtistLookup {
        LibraryArtistLookup(albums: state.albumIDs.compactMap { state.album($0) }) { state.song($0.id) }
    }

    func matchIndex() -> ArtistSongIndex {
        ArtistSongIndex(songs.indices.map {
            ArtistSongIndex.Song(libraryArtist: libraryArtists[$0], artistName: songs[$0].artistName,
                                 albumArtistName: songs[$0].albumArtistName)
        })
    }

    func songs(creditedTo artist: String, index: ArtistSongIndex) -> [(song: MediaItem, album: LocalAlbum)] {
        index.songs(by: artist, primary: ArtistCredits.primary(artist)).map {
            (song: songs[$0], album: albums[albumOfSong[$0]])
        }
    }

    func songs(named artist: String) -> [MediaItem] {
        (named[artist] ?? []).map { songs[$0] }
    }
}
