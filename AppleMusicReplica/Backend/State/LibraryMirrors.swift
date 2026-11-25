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

    private static func feed<P: Publisher>(_ publisher: P, _ change: @escaping @MainActor (P.Output) -> LibraryChange)
    where P.Failure == Never {
        feeds.append(publisher
            .sink { value in
                if Thread.isMainThread {
                    MainActor.assumeIsolated { LibraryState.shared.apply(change(value)) }
                } else {
                    Task { @MainActor in LibraryState.shared.apply(change(value)) }
                }
            })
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
        feed(player.$queue.combineLatest(player.$queuePosition)) { .queue($0.0, position: $0.1) }
    }
}
