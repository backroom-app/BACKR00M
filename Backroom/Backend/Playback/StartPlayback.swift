import Combine
import Foundation
import Observation

@MainActor
enum StartPlayback {
    @MainActor static func album(_ given: [MediaItem], shuffled: Bool, from list: String? = nil,
                                 onError: ((Error) -> Void)? = nil) {
        let items = SongVideoChoice.shared.queue(given).items
        guard !items.isEmpty else { return }
        PlayOrigin.shared.started(list, items)
        let player = MusicBackend.shared.player
        let first = firstIndex(in: items, shuffled: shuffled, isMissing: player.isTrackMissing)
        start(items[first], queue: items, shuffle: shuffleMode(shuffled: shuffled), onError: onError)
    }

    static func song(_ item: MediaItem, in list: [MediaItem], from origin: String? = nil,
                     onError: ((Error) -> Void)? = nil) {
        let player = MusicBackend.shared.player
        switch PlaybackRules.rowTap(tapped: item.id, current: player.currentTrack?.id, showsPlaying: player.isPlaying,
                                    at: player.currentTime, playingFrom: player.listOrder.map(\.id),
                                    tappedIn: list.map(\.id)) {
        case .resume:
            player.setPlaying(true)
            return
        case .resumeInList(let time):
            PlayOrigin.shared.started(origin, list)
            start(item, queue: list, startAt: time, onError: onError)
            return
        case .start:
            break
        }
        guard PlaybackRules.playsList(list, tapped: item.id) else {
            song(item)
            PlayOrigin.shared.started(origin, [item])
            return
        }
        PlayOrigin.shared.started(origin, list)
        MiniBarSlide.arm(for: item, in: list, player: MusicBackend.shared.player)
        start(item, queue: list, shuffle: nil, onError: onError)
    }

    static func song(_ item: MediaItem) {
        PlayOrigin.shared.started(nil, [])
        let player = MusicBackend.shared.player
        let idle = player.currentTrack == nil || player.queue.isEmpty
        player.playNext([item])
        if !idle { player.playAtQueueIndex(player.queuePosition + 1) }
    }

    static func found(title: String, artist: String, _ find: @escaping @MainActor () async -> MediaItem?) {
        let player = MusicBackend.shared.player
        let lookUp = player.lookUp(title: title, artist: artist)
        Task {
            let item = await find()
            guard player.endLookUp(lookUp) else { return }
            if let item { song(item) } else { Toast.show("Couldn't find this song.") }
        }
    }

    private static func start(_ item: MediaItem, queue: [MediaItem], startAt: TimeInterval = 0, shuffle: Bool? = nil,
                              onError: ((Error) -> Void)?) {
        let player = MusicBackend.shared.player
        Task {
            do {
                try await player.play(item, queue: queue, startAt: startAt, shuffle: shuffle)
            } catch {
                if let onError { onError(error) } else { player.reportPlayFailure(error, for: item) }
            }
        }
    }

    static func shuffleMode(shuffled: Bool) -> Bool? {
        shuffled
    }

    static func firstIndex(in items: [MediaItem], shuffled: Bool,
                           isMissing: (MediaItem) -> Bool) -> Int {
        let playable = items.indices.filter { !isMissing(items[$0]) }
        return (shuffled ? playable.randomElement() : playable.first) ?? 0
    }
}

@MainActor @Observable
final class PlayOrigin {
    static let shared = PlayOrigin()
    private(set) var current: ListPlayOrigin?

    func started(_ list: String?, _ queue: [MediaItem]) {
        let next = list.map { ListPlayOrigin(list: $0, songIDs: Set(queue.map(\.id))) }
        if current != next { current = next }
    }
}

@MainActor
final class SongLoading: ObservableObject {
    static let shared = SongLoading()

    enum Match: Equatable {
        case id(String?)
        case song(title: String, artist: String)
        case anySong
    }

    @Published private(set) var song: LoadingSong?
    @Published private(set) var claims = RingClaims()
    private var lastClaim = 0

    var rowsShowing: Int { claims.rows }

    func set(_ next: LoadingSong?) {
        if song != next { song = next }
    }

    func nextClaim() -> Int {
        lastClaim += 1
        return lastClaim
    }

    func claim(_ id: Int, at place: RingClaims.Place) {
        claims.claim(id, at: place)
        #if DEBUG
        TouchLog.log("loading ring claim \(place) id=\(id) rows=\(claims.rows) draws=\(claims.shows(id))")
        #endif
    }

    func release(_ id: Int) {
        claims.release(id)
    }

    func shows(_ match: Match) -> Bool {
        guard let song else { return false }
        switch match {
        case .id(let id): return song.shows(rowID: id, rowKey: nil)
        case .song(let title, let artist): return song.shows(rowID: nil, rowKey: CatalogMerge.matchKey(title: title, artist: artist))
        case .anySong: return LoadingSong.barShows(song, rowsShowing: rowsShowing)
        }
    }
}
