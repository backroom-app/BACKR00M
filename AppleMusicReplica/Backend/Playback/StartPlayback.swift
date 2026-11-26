import Foundation

@MainActor
enum StartPlayback {
    static func album(_ items: [MediaItem], shuffled: Bool, onError: ((Error) -> Void)? = nil) {
        guard !items.isEmpty else { return }
        let player = MusicBackend.shared.player
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = firstIndex(in: items, shuffled: shuffled, isMissing: player.isTrackMissing)
        Task {
            do {
                try await player.play(items[first], queue: items)
            } catch {
                onError?(error)
            }
        }
    }

    static func firstIndex(in items: [MediaItem], shuffled: Bool,
                           isMissing: (MediaItem) -> Bool) -> Int {
        shuffled ? Int.random(in: 0..<items.count) : 0
    }
}
