import Foundation

@MainActor
enum StartPlayback {
    @MainActor static func album(_ given: [MediaItem], shuffled: Bool, onError: ((Error) -> Void)? = nil) {
        let items = SongVideoChoice.shared.queue(given).items
        guard !items.isEmpty else { return }
        let player = MusicBackend.shared.player
        let first = firstIndex(in: items, shuffled: shuffled, isMissing: player.isTrackMissing)
        start(items[first], queue: items, shuffle: shuffleMode(shuffled: shuffled), onError: onError)
    }

    static func song(_ item: MediaItem, in list: [MediaItem], onError: ((Error) -> Void)? = nil) {
        guard PlaybackRules.playsList(list, tapped: item.id) else { return song(item) }
        start(item, queue: list, shuffle: nil, onError: onError)
    }

    static func song(_ item: MediaItem) {
        let player = MusicBackend.shared.player
        let idle = player.currentTrack == nil || player.queue.isEmpty
        player.playNext([item])
        if !idle { player.playAtQueueIndex(player.queuePosition + 1) }
    }

    static func found(_ find: @escaping @MainActor () async -> MediaItem?) {
        Task {
            if let item = await find() { song(item) } else { WarningToast.shared.show("Couldn't find this song.") }
        }
    }

    private static func start(_ item: MediaItem, queue: [MediaItem], shuffle: Bool?, onError: ((Error) -> Void)?) {
        let player = MusicBackend.shared.player
        Task {
            do {
                try await player.play(item, queue: queue, shuffle: shuffle)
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
