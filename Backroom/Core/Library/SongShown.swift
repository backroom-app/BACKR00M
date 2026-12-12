import Foundation

struct SongShown: Equatable, Sendable {
    enum Rating: Equatable, Sendable { case plain, explicit, cleaned }

    enum Place: Equatable, Sendable { case onPhone, gone, historyOnly, saved, online }

    enum Playback: Equatable, Sendable { case idle, loading, playing, paused }

    enum Copy: Equatable, Sendable {
        case single
        case sameAlbum
        case otherAlbums([String])
    }

    struct NowPlaying: Equatable, Sendable {
        var id: String
        var showsPlaying: Bool
    }

    struct State: Equatable, Sendable {
        var library: Set<String> = []
        var goneFiles: Set<String> = []
        var favorites: Set<String> = []
        var playsClean: Set<String> = []
        var copies: [String: [VersionDuplicates.Copy]] = [:]
        var nowPlaying: NowPlaying? = nil
        var loadingID: String? = nil
    }

    let id: String
    let key: String
    let title: String
    let artist: String
    let album: String?
    let albumArtist: String?
    let length: TimeInterval?
    let number: Int?
    let disc: Int?
    let cover: URL?
    let rating: Rating
    let isVideo: Bool
    let place: Place
    let download: TrackDownloadStatus
    let isFavorite: Bool
    let playback: Playback
    let copy: Copy

    static func make(_ item: MediaItem, download: TrackDownloadStatus, savedOnPhone: Bool, in state: State) -> SongShown {
        let key = SongKey.stable(item.id)
        return SongShown(
            id: item.id,
            key: key,
            title: item.title,
            artist: item.artistName,
            album: item.albumTitle,
            albumArtist: item.albumArtistName,
            length: item.duration,
            number: item.trackNumber,
            disc: item.discNumber,
            cover: item.artworkURL,
            rating: rating(item, state),
            isVideo: item.isMusicVideo,
            place: place(item, key: key, savedOnPhone: savedOnPhone, state),
            download: savedOnPhone && download != .skipped ? .offline : download,
            isFavorite: state.favorites.contains(key),
            playback: playback(item.id, key: key, state),
            copy: copy(item.id, state)
        )
    }

    private static func rating(_ item: MediaItem, _ state: State) -> Rating {
        guard item.isExplicit else { return .plain }
        return state.playsClean.contains(item.id) ? .cleaned : .explicit
    }

    private static func place(_ item: MediaItem, key: String, savedOnPhone: Bool, _ state: State) -> Place {
        guard item.source.isLocalFile else { return savedOnPhone ? .saved : .online }
        if state.goneFiles.contains(key) { return .gone }
        return state.library.contains(key) ? .onPhone : .historyOnly
    }

    private static func playback(_ id: String, key: String, _ state: State) -> Playback {
        if let loading = state.loadingID, loading == id { return .loading }
        guard let now = state.nowPlaying, now.id == id || SongKey.stable(now.id) == key else { return .idle }
        return now.showsPlaying ? .playing : .paused
    }

    private static func copy(_ id: String, _ state: State) -> Copy {
        guard let others = state.copies[id] else { return .single }
        return others.isEmpty ? .sameAlbum : .otherAlbums(others.map(\.albumTitle))
    }
}
