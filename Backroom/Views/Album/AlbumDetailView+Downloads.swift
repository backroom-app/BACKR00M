import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    // MARK: - album download state

    var downloadStatuses: [TrackDownloadStatus] {
        AlbumRowDownload.statuses(songs)
    }

    /// "Remove Download" behind the checkmark: delete this album's offline
    /// copies and forget their index entries so every row streams again.
    /// Only files the downloader made are touched — `isDownloadedCopy`
    /// refuses anything the owner put in the library, so a fully-local album
    /// is never erased by this button.
    func removeAlbumDownloads() {
        let ids = songs.compactMap(\.sourceID)
        Task { @MainActor in
            await AlbumDownloads.removeOwnCopies(ids: ids)
            withAnimation(.easeOut(duration: 0.2)) { downloadPhase = nil }
        }
    }

    /// Download, then the traced sequence: a spinning quarter ring while the
    /// app works out what it is fetching, the real arc plus the rounded
    /// square during the transfer (25% floor), a full ring, then the
    /// checkmark drawn on. The 1.5s estimating beat is the recording's own
    /// (ring at 00:01:23, the square joining at 00:01:53).
    func beginAlbumDownload() {
        guard onDownloadAlbum != nil else { return }
        downloadTask?.cancel()
        withAnimation(.easeOut(duration: 0.15)) { downloadPhase = .estimating }
        TouchLog.log("album download tapped \(album.title) songs=\(songs.count)")
        onDownloadAlbum?()
        downloadTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if Task.isCancelled || downloadPhase != .estimating { return }
            withAnimation(.easeOut(duration: 0.15)) { downloadPhase = .downloading }
        }
    }

    func endAlbumDownload() {
        downloadTask?.cancel()
        withAnimation(.easeOut(duration: 0.15)) { downloadPhase = nil }
    }

    func cancelAlbumDownload() {
        TouchLog.log("album download cancelled \(album.title)")
        onCancelAlbumDownload?()
        endAlbumDownload()
    }

    /// Mirrors the accessory HStack in `row(for:)`: dots ink (+28 past the
    /// row's 20pt pad), offline disc (+26) or progress ring (+36), duplicate
    /// badge (+38). Keep in step with that HStack.
    func tracksDownload(_ song: Song) -> Bool {
        song.sourceID.map(rowAccessories.ids.contains) == true
    }
}
