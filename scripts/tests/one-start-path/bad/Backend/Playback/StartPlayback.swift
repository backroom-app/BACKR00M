enum StartPlayback {
    static func start(_ item: MediaItem) {
        Task { try await player.play(item, queue: [item]) }
    }
}
