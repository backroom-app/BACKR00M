import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    var deletePromptTitle: String {
        let name = songPendingDeletion?.title ?? ""
        return isPlaylist ? "Remove \"\(name)\" from this playlist?" : "Move \"\(name)\" to Archive?"
    }

    var deletePromptButton: String {
        isPlaylist ? "Remove" : "Move to Archive"
    }

    func confirmDelete() {
        guard let pending = songPendingDeletion else { return }
        if isPlaylist {
            onDeleteSong?(pending)
        } else {
            archiveRow(pending)
        }
        songPendingDeletion = nil
    }

    /// Archives the row's OWN copy — shared by the swipe-confirm dialog and
    /// the row menu's "Move to Archive (from this album)". The owner moves
    /// the file into Documents/Archive (see LibraryScanner.archiveFile);
    /// on success the row hides immediately while the library rescan lands,
    /// on failure the row stays (silent-safe, e.g. non-file tracks).
    func archiveRow(_ song: Song) {
        if onArchiveSong?(song) == true,
           let index = songs.firstIndex(where: { $0.id == song.id }) {
            songs.remove(at: index)
        }
    }
}
