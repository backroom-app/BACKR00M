import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import os
import SwiftUI
import UIKit

extension PlaybackCoordinator {
    func isTrackMissing(_ track: MediaItem) -> Bool {
        guard case .localFile(let url) = track.source else { return false }
        return !FileManager.default.fileExists(atPath: url.path)
    }

    static func libraryTwin(for track: MediaItem, in library: [MediaItem]) -> MediaItem? {
        let files = library.filter { $0.source.isLocalFile }
        let found = LibraryTwin.matches(OfflineDownloadManager.twinSong(track),
                                        in: files.map(OfflineDownloadManager.twinSong),
                                        title: OfflineDownloadManager.sanitizedDownloadTitle,
                                        version: OfflineDownloadManager.versionNumber,
                                        editionKey: AlbumEditionKey.key)
        return found.lazy.map { files[$0] }.first { candidate in
            candidate.localFileURL.map { FileManager.default.fileExists(atPath: $0.path) } == true
        }
    }

    func displayTitle(for track: MediaItem) -> String {
        isTrackMissing(track) ? "Now Playing" : track.title
    }
    func displayArtist(for track: MediaItem) -> String {
        if isTrackMissing(track) { return "" }
        if !track.artistName.isEmpty { return track.artistName }
        if let albumArtist = track.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return track.albumTitle ?? ""
    }
    func displayCover(for track: MediaItem) -> SongCover.Shown {
        let gone = track.id == currentTrack?.id ? currentTrackMissing : isTrackMissing(track)
        return SongCover.known(SongCover.latest(track, in: { LibraryState.shared.song($0) }).artworkURL, audioGone: gone)
    }

    static func pruningMissingFiles(_ items: [MediaItem]) -> [MediaItem] {
        items.filter {
            guard case .localFile(let url) = $0.source else { return true }
            return FileManager.default.fileExists(atPath: url.path)
        }
    }
}
