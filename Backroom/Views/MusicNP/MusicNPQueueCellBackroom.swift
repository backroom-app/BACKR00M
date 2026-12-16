import UIKit

@MainActor
extension MusicNPNowPlayingQueueCell {
    static let reuseIdentifier = "MusicNPNowPlayingQueueCell"

    func configure(with song: MediaItem) {
        title = song.title
        subtitle = AttributedString(song.artistName)
        artwork = MusicNPSources.artwork(for: song)
    }
}
