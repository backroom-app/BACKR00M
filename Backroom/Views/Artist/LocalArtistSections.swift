import Foundation

extension ArtistAlbumGroup: Codable {}

struct LocalArtistSection: Identifiable, Equatable, Sendable, Codable {
    let id: String
    let name: String
    let subtitle: String
    let coverURL: URL?
    let tracks: [MediaItem]
    let group: ArtistAlbumGroup
    let albumID: String?
    var online: OnlineAlbum? = nil
}

struct LocalArtistSections: Equatable, Sendable, Codable {
    struct AlbumMatch: Equatable, Sendable, Codable {
        let id: String
        let group: ArtistAlbumGroup
    }

    static let unsorted = "Singles & Unsorted"

    let version: Int
    let tracks: [MediaItem]
    let sections: [LocalArtistSection]
    let albums: [String: AlbumMatch]

    static func build(artist: String, lookup: LibraryArtistLookup, index: ArtistSongIndex,
                      version: Int) -> LocalArtistSections {
        let found = index.songs(by: artist, primary: ArtistCredits.primary(artist))
        var matches: [String: AlbumMatch] = [:]
        var lastOwner: Int?
        for position in found where lookup.albumOfSong[position] != lastOwner {
            let owner = lookup.albumOfSong[position]
            lastOwner = owner
            let album = lookup.albums[owner]
            if matches[album.title] == nil {
                matches[album.title] = AlbumMatch(id: album.id, group: ArtistAlbumGroup.of(album, artist: artist))
            }
        }
        let tracks = found.map { lookup.songs[$0] }
        return LocalArtistSections(version: version, tracks: tracks,
                                   sections: sections(from: tracks, albums: matches), albums: matches)
    }

    func searched(_ text: String) -> LocalArtistSections {
        let needle = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return self }
        let found = tracks.filter { track in
            track.title.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
                || (track.albumTitle?.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil)
        }
        return LocalArtistSections(version: version, tracks: found,
                                   sections: Self.sections(from: found, albums: albums), albums: albums)
    }

    private static func sections(from tracks: [MediaItem], albums: [String: AlbumMatch]) -> [LocalArtistSection] {
        let grouped = Dictionary(grouping: tracks) { track -> String in
            let trimmed = track.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? unsorted : trimmed
        }
        let sortedKeys = grouped.keys.sorted { a, b in
            if a == unsorted { return false }
            if b == unsorted { return true }
            let yearA = grouped[a]?.compactMap(\.year).first ?? 9999
            let yearB = grouped[b]?.compactMap(\.year).first ?? 9999
            if yearA != yearB { return yearA < yearB }
            return a.localizedStandardCompare(b) == .orderedAscending
        }
        return sortedKeys.compactMap { key in
            guard let rawTracks = grouped[key], !rawTracks.isEmpty else { return nil }
            let ordered = AlbumPresentation.canonicalOrder(rawTracks)
            let cover = ordered.compactMap(\.artworkURL).first
            let genre = ordered.compactMap(\.genre).first { !$0.isEmpty }
            let year = ordered.compactMap(\.year).first.map(String.init)
            let countLabel = "\(ordered.count) \(ordered.count == 1 ? "song" : "songs")"
            let sub = [genre, year, countLabel].compactMap { $0 }.joined(separator: " · ")
            let album = albums[key]
            return LocalArtistSection(id: key, name: key, subtitle: sub, coverURL: cover, tracks: ordered,
                                      group: album?.group ?? .albums, albumID: album?.id)
        }
    }
}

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

    func songs(named artist: String) -> [MediaItem] {
        (named[artist] ?? []).map { songs[$0] }
    }

    func firstSong(named artist: String) -> MediaItem? {
        named[artist]?.first.map { songs[$0] }
    }
}

@MainActor
enum LocalArtistSectionsCache {
    static let store = Store<String, LocalArtistSections>(StorePolicy(
        name: "LocalArtistSections",
        version: 1,
        memoryLimit: 40,
        isFresh: { _, _ in true },
        persistence: .memory))

    private static func key(_ artist: String, _ version: Int, _ search: String) -> String {
        "\(version)|\(search)|\(artist)"
    }

    static func now(artist: String, state: LibraryState) -> LocalArtistSections {
        let version = state.contentVersion
        let id = key(artist, version, "")
        if let hit = store.cached(id).value { return hit }
        let started = CFAbsoluteTimeGetCurrent()
        let memo = LibraryListsMemo.shared
        let built = LocalArtistSections.build(artist: artist, lookup: memo.artistLookup(state),
                                              index: memo.artistIndex(state), version: version)
        store.put(built, for: id)
        log(built, started, cached: false)
        return built
    }

    static func peek(artist: String, state: LibraryState) -> LocalArtistSections? {
        store.cached(key(artist, state.contentVersion, "")).value
    }

    static func load(artist: String, state: LibraryState) async -> LocalArtistSections {
        let version = state.contentVersion
        let id = key(artist, version, "")
        let started = CFAbsoluteTimeGetCurrent()
        if let hit = store.cached(id).value {
            log(hit, started, cached: true)
            return hit
        }
        let lookup = LibraryListsMemo.shared.artistLookup(state)
        let index = LibraryListsMemo.shared.artistIndex(state)
        let built = await Work.background {
            LocalArtistSections.build(artist: artist, lookup: lookup, index: index, version: version)
        }
        store.put(built, for: id)
        log(built, started, cached: false)
        return built
    }

    static func searched(_ base: LocalArtistSections, artist: String, search: String) -> LocalArtistSections {
        let needle = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return base }
        let id = key(artist, base.version, needle)
        if let hit = store.cached(id).value { return hit }
        let found = base.searched(needle)
        store.put(found, for: id)
        return found
    }

    private static func log(_ value: LocalArtistSections, _ started: CFAbsoluteTime, cached: Bool) {
        #if DEBUG
        let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
        TouchLog.log("local artist sections \(ms)ms tracks=\(value.tracks.count) sections=\(value.sections.count) cached=\(cached)")
        #endif
    }
}
