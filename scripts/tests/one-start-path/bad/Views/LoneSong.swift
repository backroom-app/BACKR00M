struct LoneSong {
    func tap(_ item: MediaItem) {
        Task { try? await MusicBackend.shared.player.play(item, queue: [item]) }
    }
}
