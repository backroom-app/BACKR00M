import Combine
import Foundation

@MainActor
enum LibraryMirrors {
    private static var feeds: [AnyCancellable] = []

    static func start() {
        _ = FavoritesStore.shared
        _ = PlaylistStore.shared
        _ = OfflineDownloadManager.shared
    }

    private static func feed<P: Publisher>(
        _ publisher: P,
        after: (@MainActor (LibraryChange) -> Void)? = nil,
        _ change: @escaping @MainActor (P.Output) -> LibraryChange
    ) where P.Failure == Never {
        feeds.append(publisher
            .sink { value in
                if Thread.isMainThread {
                    MainActor.assumeIsolated { applied(change(value), after) }
                } else {
                    Task { @MainActor in applied(change(value), after) }
                }
            })
    }

    private static func applied(_ change: LibraryChange, _ after: (@MainActor (LibraryChange) -> Void)?) {
        LibraryState.shared.apply(change)
        after?(change)
    }

    static func watch(_ store: FavoritesStore) {
        feed(store.$songIDs.combineLatest(store.$storedItems)) { .favorites($0.0, kept: $0.1) }
    }

    static func watch(_ store: PlaylistStore) {
        feed(store.$playlists) { .playlists($0) }
    }

    static func watch(_ manager: OfflineDownloadManager) {
        feed(manager.$jobs) { .downloads($0) }
    }

    static func watch(_ player: PlaybackCoordinator) {
        #if DEBUG
        let check: @MainActor (LibraryChange) -> Void = { [weak player] change in
            guard case .queue(let items, let position) = change else { return }
            TouchLog.log("state queue mirrored n=\(items.count) pos=\(position)")
            Task { @MainActor in
                guard let player else { return }
                let playerID = player.currentTrack?.id
                let stateID = LibraryState.shared.nowPlaying?.id
                if playerID != stateID {
                    TouchLog.log("state queue MISMATCH player=\(playerID ?? "nil") state=\(stateID ?? "nil")")
                }
            }
        }
        feed(player.$queue.combineLatest(player.$queuePosition), after: check) { .queue($0.0, position: $0.1) }
        #else
        feed(player.$queue.combineLatest(player.$queuePosition)) { .queue($0.0, position: $0.1) }
        #endif
    }
}
