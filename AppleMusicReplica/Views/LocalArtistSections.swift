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

    private struct Matcher {
        let target: String
        let primary: String

        init(_ artist: String) {
            target = artist.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            primary = ArtistCredits.primary(artist).lowercased()
        }

        func callAsFunction(_ track: MediaItem) -> Bool {
            track.libraryArtist.lowercased() == primary
                || track.artistName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target
                || (track.albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target)
        }
    }

    static func build(artist: String, songs: [MediaItem], albums: [LocalAlbum], version: Int) -> LocalArtistSections {
        let isBy = Matcher(artist)
        var matches: [String: AlbumMatch] = [:]
        for album in albums where matches[album.title] == nil && album.tracks.contains(where: { isBy($0) }) {
            matches[album.title] = AlbumMatch(id: album.id, group: ArtistAlbumGroup.of(album, artist: artist))
        }
        let tracks = songs.filter { isBy($0) }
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

@MainActor
enum LocalArtistSectionsCache {
    static let store = Store<String, LocalArtistSections>(StorePolicy(
        name: "LocalArtistSections",
        version: 1,
        memoryLimit: 40,
        isFresh: { _, _ in true },
        shouldSave: { _ in false }))

    private static func key(_ artist: String, _ version: Int, _ search: String) -> String {
        "\(version)|\(search)|\(artist)"
    }

    private static func snapshot(_ state: LibraryState) -> ([MediaItem], [LocalAlbum]) {
        (LibraryListsMemo.shared.libraryTracks(state), state.albumIDs.compactMap { state.album($0) })
    }

    static func now(artist: String, state: LibraryState) -> LocalArtistSections {
        let version = state.contentVersion
        let id = key(artist, version, "")
        if let hit = store.cached(id).value { return hit }
        let started = CFAbsoluteTimeGetCurrent()
        let (songs, albums) = snapshot(state)
        let built = LocalArtistSections.build(artist: artist, songs: songs, albums: albums, version: version)
        store.put(built, for: id)
        log(built, started, cached: false)
        return built
    }

    static func load(artist: String, state: LibraryState) async -> LocalArtistSections {
        let version = state.contentVersion
        let id = key(artist, version, "")
        let started = CFAbsoluteTimeGetCurrent()
        if let hit = store.cached(id).value {
            log(hit, started, cached: true)
            return hit
        }
        let (songs, albums) = snapshot(state)
        let built = await Work.background {
            LocalArtistSections.build(artist: artist, songs: songs, albums: albums, version: version)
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
