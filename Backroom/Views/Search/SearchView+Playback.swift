import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    func playLocal(_ song: MediaItem) {
        playbackError = nil
        let albumTracks = LibraryState.shared.holdingAlbum(ofSong: song.id)?.tracks
        play(song, queue: albumTracks ?? [song], errorSink: { playbackError = $0 })
    }

    func playModule(_ song: MediaItem, in section: ModuleSearchSection) {
        playbackError = nil
        // Queue the whole result page for that source so next/previous flows
        // through those search results (stream URLs resolve lazily per track).
        play(song, queue: section.hits, errorSink: { playbackError = $0 })
    }

    func playCatalog(_ song: MediaItem, queue: [MediaItem]) {
        playbackError = nil
        rememberSearch(query)
        // Resolution happens inside the player (see PlaybackCoordinator), so
        // the queue keeps the catalog rows and every skip resolves the same
        // way this tap does.
        StartPlayback.song(song, in: queue) { error in
            playbackError = Notice.error(error)
        }
    }

    private func play(_ song: MediaItem, queue: [MediaItem],
                      errorSink: @escaping (Notice?) -> Void) {
        rememberSearch(query)
        StartPlayback.song(song, in: queue) { error in
            errorSink(Notice.error(error))
        }
    }

    /// The songs in the unified list, in list order — what a tap queues.
    var playableSongs: [MediaItem] {
        catalog.rows.compactMap { row -> MediaItem? in
            if case .song(let song) = row { return song }
            return nil
        }
    }
}
