import SwiftUI

/// Where the artist menu goes: the library page when the library has it, else the store page,
/// found exactly through the song's store id (search plays).
enum TrackDestination: Identifiable, Hashable {
    case localAlbum(LocalAlbum)
    case onlineAlbum(OnlineAlbum)
    case localArtist(String)
    case onlineArtist(OnlineArtist)
    case lookingUp(MediaItem, LookUp)

    enum LookUp: String { case album, artist }

    var id: String {
        switch self {
        case .localAlbum(let a): "la:\(a.id)"
        case .onlineAlbum(let a): "oa:\(a.id)"
        case .localArtist(let n): "lr:\(n)"
        case .onlineArtist(let a): "or:\(a.id)"
        case .lookingUp(let track, let kind): "lu:\(kind.rawValue):\(track.id)"
        }
    }

    static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    @MainActor @ViewBuilder var page: some View {
        switch self {
        case .localAlbum(let a): LocalAlbumView(album: a)
        case .onlineAlbum(let a): OnlineAlbumView(album: a)
        case .localArtist(let n): ArtistPageView(name: n)
        case .onlineArtist(let a): OnlineArtistView(artist: a)
        case .lookingUp(let track, let kind): TrackJumpPage(track: track, kind: kind)
        }
    }

    @MainActor static func album(for track: MediaItem) -> TrackDestination? {
        let local = LibraryState.shared.holdingAlbum(of: track)
        switch TrackJump.album(inLibrary: local != nil, storeID: track.appleStoreID) {
        case .library: return local.map { .localAlbum($0) }
        case .openThenLookUp: return .lookingUp(track, .album)
        case .byName, .nothing: return nil
        }
    }

    @MainActor static func artist(for track: MediaItem) -> TrackDestination? {
        let local = LibraryState.shared.libraryArtist(of: track)
        switch TrackJump.artist(inLibrary: local != nil, storeID: track.appleStoreID, name: track.artistName) {
        case .library: return local.map { .localArtist($0) }
        case .openThenLookUp: return .lookingUp(track, .artist)
        case .byName(let name): return .localArtist(name)
        case .nothing: return nil
        }
    }

    @MainActor static func lookUpAlbum(for track: MediaItem) async -> TrackDestination? {
        guard let song = await appleSong(track), let id = song["collectionId"] else { return nil }
        return .onlineAlbum(OnlineAlbum(
            provider: .itunes, albumID: "\(id)",
            title: song["collectionName"] as? String ?? track.albumTitle ?? "",
            artistName: song["artistName"] as? String ?? track.artistName,
            artworkURL: track.artworkURL, trackCount: song["trackCount"] as? Int, year: track.year))
    }

    @MainActor static func lookUpArtist(for track: MediaItem) async -> TrackDestination? {
        let name = track.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let id = await appleSong(track)?["artistId"].map({ "\($0)" }) else { return nil }
        return .onlineArtist(OnlineArtist(provider: .itunes, artistID: id, name: name,
                                          artworkURL: nil, subtitle: "Artist"))
    }

    /// The iTunes `lookup` row for a catalog song, or nil (library files, other providers).
    private static func appleSong(_ track: MediaItem) async -> [String: Any]? {
        guard let storeID = track.appleStoreID,
              let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)") else { return nil }
        NetworkActivity.note(url, "Search")
        guard let (data, _) = try? await URLSession.shared.data(for: URLRequest(url: url, timeoutInterval: 8)),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return (json["results"] as? [[String: Any]])?.first
    }
}

struct TrackJumpPage: View {
    let track: MediaItem
    let kind: TrackDestination.LookUp
    @State private var found: TrackDestination?
    @State private var missed = false

    var body: some View {
        ZStack {
            if let found {
                found.page
            } else if missed {
                Text(kind == .album ? "Couldn't find this album." : "Couldn't find this artist.")
            } else {
                VStack(spacing: Design.Space.xl) {
                    if kind == .album {
                        ArtworkView(url: track.artworkURL, size: ArtworkView.albumHeaderSide)
                    }
                    Text(kind == .album ? track.albumTitle ?? "" : track.artistName)
                        .font(.system(size: Design.TextSize.title2, weight: .bold))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: track.id) {
            guard found == nil else { return }
            let answer = kind == .album
                ? await TrackDestination.lookUpAlbum(for: track)
                : await TrackDestination.lookUpArtist(for: track)
            if let answer { found = answer } else { missed = true }
        }
    }
}
