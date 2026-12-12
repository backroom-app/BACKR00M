import Foundation

struct SongShown: Equatable, Sendable {
    enum Rating: Equatable, Sendable { case plain, explicit, cleaned }

    enum Place: Equatable, Sendable { case onPhone, gone, historyOnly, online }

    enum Playback: Equatable, Sendable { case idle, loading(showsPlaying: Bool), playing, paused }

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

    static func make(_ item: MediaItem, download: TrackDownloadStatus, audioGone: Bool = false,
                     in state: State) -> SongShown {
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
            place: place(item, key: key, audioGone: audioGone, state),
            download: download,
            isFavorite: state.favorites.contains(key),
            playback: playback(item.id, key: key, state),
            copy: copy(item.id, state)
        )
    }

    static func list(_ items: [MediaItem], download: (MediaItem) -> TrackDownloadStatus, audioGone: (MediaItem) -> Bool,
                     inLibrary: (String) -> Bool, isFavorite: (String) -> Bool, playsClean: (String) -> Bool,
                     copies: [String: [VersionDuplicates.Copy]], nowPlaying: NowPlaying?, loadingID: String?) -> [SongShown] {
        let keys = items.map { SongKey.stable($0.id) }
        let state = State(
            library: Set(keys.filter(inLibrary)),
            favorites: Set(keys.filter(isFavorite)),
            playsClean: Set(items.map(\.id).filter(playsClean)),
            copies: copies,
            nowPlaying: nowPlaying,
            loadingID: loadingID
        )
        return items.map { make($0, download: download($0), audioGone: audioGone($0), in: state) }
    }

    private static func rating(_ item: MediaItem, _ state: State) -> Rating {
        guard item.isExplicit else { return .plain }
        return state.playsClean.contains(item.id) ? .cleaned : .explicit
    }

    private static func place(_ item: MediaItem, key: String, audioGone: Bool, _ state: State) -> Place {
        guard item.source.isLocalFile else { return .online }
        if audioGone { return .gone }
        return state.library.contains(key) ? .onPhone : .historyOnly
    }

    private static func playback(_ id: String, key: String, _ state: State) -> Playback {
        let now = state.nowPlaying.flatMap { $0.id == id || SongKey.stable($0.id) == key ? $0 : nil }
        if let loading = state.loadingID, loading == id { return .loading(showsPlaying: now?.showsPlaying ?? false) }
        guard let now else { return .idle }
        return now.showsPlaying ? .playing : .paused
    }

    private static func copy(_ id: String, _ state: State) -> Copy {
        guard let others = state.copies[id] else { return .single }
        return others.isEmpty ? .sameAlbum : .otherAlbums(others.map(\.albumTitle))
    }
}
