struct Row {
    func tap(_ song: MediaItem, _ list: [MediaItem]) {
        StartPlayback.song(song, in: list)
        StartPlayback.song(song)
        StartPlayback.found { nil }
        avPlayer.play()
        p.play()
        Task { await MusicVideoPlayer.play(id: id) }
    }
    let queue: [MediaItem] = []
}
