import Foundation

struct LibraryAlbumIndex: Sendable {
    let version: Int
    private static let railLimit = 10
    private let byID: [String: LocalAlbum]
    private let byArtist: [String: [LocalAlbum]]
    private let byFoldedTitle: [String: [LocalAlbum]]
    private let candidates: MediaLibrary.DuplicateCandidates

    static let empty = LibraryAlbumIndex(albums: [], version: -1)

    init(albums: [LocalAlbum], version: Int) {
        var byID: [String: LocalAlbum] = [:]
        var byArtist: [String: [LocalAlbum]] = [:]
        var byFoldedTitle: [String: [LocalAlbum]] = [:]
        for album in albums {
            if byID[album.id] == nil { byID[album.id] = album }
            if let artist = Self.artistKey(album.artistName) { byArtist[artist, default: []].append(album) }
            let edition = AlbumEditionKey.key(album.title)
            if !edition.isEmpty { byFoldedTitle[edition, default: []].append(album) }
        }
        self.version = version
        self.byID = byID
        self.byArtist = byArtist
        self.byFoldedTitle = byFoldedTitle
        self.candidates = MediaLibrary.duplicateCandidates(in: albums)
    }

    private static func artistKey(_ name: String) -> String? {
        let key = name.tagFolded
        guard !key.isEmpty, key != "various artists" else { return nil }
        return key
    }

    static func artistKeys(_ name: String) -> Set<String> {
        Set(ArtistCredits.names(name).compactMap(artistKey))
    }

    func album(id: String) -> LocalAlbum? { byID[id] }

    func versions(of album: LocalAlbum) -> [LocalAlbum] {
        guard let ids = candidates.versions[album.id] else { return [byID[album.id] ?? album] }
        return ids.compactMap { byID[$0] }
    }

    private func others(_ list: [LocalAlbum]?, than id: String) -> [LocalAlbum] {
        Array((list ?? []).lazy.filter { $0.id != id }.prefix(Self.railLimit))
    }

    func sameArtist(as album: LocalAlbum) -> [LocalAlbum] {
        guard let artist = Self.artistKey(album.artistName) else { return [] }
        let unrelated = AlbumEditions.otherAlbums(byArtist[artist] ?? [], besides: album, title: \.title,
                                                  artists: { Self.artistKeys($0.artistName) },
                                                  editionKey: AlbumEditionKey.key)
        return others(unrelated, than: album.id)
    }

    func sameTitle(as album: LocalAlbum) -> [LocalAlbum] {
        let artists = Self.artistKeys(album.artistName)
        guard !artists.isEmpty else { return [] }
        let versions = byFoldedTitle[AlbumEditionKey.key(album.title)]?.filter {
            !Self.artistKeys($0.artistName).isDisjoint(with: artists)
        }
        return others(versions, than: album.id)
    }

    func copies(of tracks: [MediaItem], same: (String, String) -> Bool) -> [String: [MediaLibrary.DuplicateCopy]] {
        let entries = candidates.entries(for: tracks)
        guard !entries.isEmpty else { return [:] }
        let wanted = Set(tracks.map(\.id))
        return VersionDuplicates.copies(entries, release: candidates.release, titleBefore: AlbumOrder.titleBefore, same: same)
            .filter { wanted.contains($0.key) }
            .mapValues { $0.map { MediaLibrary.DuplicateCopy(sourceID: $0.sourceID, albumTitle: $0.albumTitle) } }
    }

    func recordings(same: (String, String) -> Bool) -> [[String]] {
        VersionDuplicates.recordings(candidates.allEntries, release: candidates.release, same: same)
    }

    func allSoundPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] {
        sameNamePairs().filter { !versionsOfOneAlbum($0.0, $0.1) }
    }

    func versionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] {
        sameNamePairs().filter { versionsOfOneAlbum($0.0, $0.1) }
    }

    private func sameNamePairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] {
        VersionDuplicates.candidates(candidates.allEntries).flatMap { group in
            group.enumerated().flatMap { i, a in group[(i + 1)...].map { (a, $0) } }
        }
    }

    private func versionsOfOneAlbum(_ a: VersionDuplicates.Entry, _ b: VersionDuplicates.Entry) -> Bool {
        guard a.albumID != b.albumID, let release = candidates.release[a.albumID] else { return false }
        return release == candidates.release[b.albumID]
    }

    func soundPairs(of tracks: [MediaItem]) -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] {
        let wanted = Set(tracks.map(\.id))
        let entries = candidates.entries(for: tracks)
        var pairs: [(VersionDuplicates.Entry, VersionDuplicates.Entry)] = []
        for group in VersionDuplicates.candidates(entries) {
            for mine in group where wanted.contains(mine.trackID) {
                for other in group where other.trackID != mine.trackID
                    && !(wanted.contains(other.trackID) && other.trackID < mine.trackID) {
                    pairs.append((mine, other))
                }
            }
        }
        return pairs
    }
}
