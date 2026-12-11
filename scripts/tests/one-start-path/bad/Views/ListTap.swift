struct ListTap {
    func tap(_ item: MediaItem, _ items: [MediaItem]) {
        Task { try? await player.play(item, queue: items) }
    }
}
