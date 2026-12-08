import SwiftUI

/// Where the artist menu goes: the library page when the library has it, else the store page,
/// found exactly through the song's store id (search plays).
enum TrackDestination: Identifiable, Hashable {
    case localAlbum(LocalAlbum)
    case onlineAlbum(OnlineAlbum)
    case localArtist(String)
    case onlineArtist(OnlineArtist)

    var id: String {
        switch self {
        case .localAlbum(let a): "la:\(a.id)"
        case .onlineAlbum(let a): "oa:\(a.id)"
        case .localArtist(let n): "lr:\(n)"
        case .onlineArtist(let a): "or:\(a.id)"
        }
    }

    static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    @MainActor @ViewBuilder var page: some View {
        switch self {
        case .localAlbum(let a): LocalAlbumView(album: a)
        case .onlineAlbum(let a): OnlineAlbumView(album: a)
        case .localArtist(let n): LocalArtistCatalogView(artistName: n)
        case .onlineArtist(let a): OnlineArtistView(artist: a)
        }
    }

    @MainActor static func album(for track: MediaItem) async -> TrackDestination? {
        if let local = MediaLibrary.shared.album(containing: track) {
            return .localAlbum(local)
        }
        guard let song = await appleSong(track), let id = song["collectionId"] else { return nil }
        return .onlineAlbum(OnlineAlbum(
            provider: .itunes, albumID: "\(id)",
            title: song["collectionName"] as? String ?? track.albumTitle ?? "",
            artistName: song["artistName"] as? String ?? track.artistName,
            artworkURL: track.artworkURL, trackCount: song["trackCount"] as? Int, year: track.year))
    }

    @MainActor static func artist(for track: MediaItem) async -> TrackDestination? {
        if let local = MediaLibrary.shared.artistName(for: track) { return .localArtist(local) }
        let name = track.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let id = await appleSong(track)?["artistId"].map({ "\($0)" }) else { return nil }
        return .onlineArtist(OnlineArtist(provider: .itunes, artistID: id, name: name,
                                          artworkURL: nil, subtitle: "Artist"))
    }

    /// The iTunes `lookup` row for a catalog song, or nil (library files, other providers).
    private static func appleSong(_ track: MediaItem) async -> [String: Any]? {
        guard let storeID = track.appleStoreID,
              let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return (json["results"] as? [[String: Any]])?.first
    }
}
