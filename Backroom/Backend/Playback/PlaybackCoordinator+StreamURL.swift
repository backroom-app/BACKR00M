import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import os
import SwiftUI
import UIKit

extension PlaybackCoordinator {
    func resolveStreamURL(for track: MediaItem, fromWeb: Bool = false) async throws -> URL {
        try await playbackURL(for: track, bypassPreload: true, localMatches: false, fromWeb: fromWeb)
    }

    func savedOnPhone(_ track: MediaItem) -> Bool {
        if track.source.isLocalFile || CleanLibrary.shared.cleanURL(for: track.id) != nil { return true }
        if freshPreload(track.id)?.url.isFileURL == true { return true }
        var ids = [track.id]
        if case .catalogTrack(_, let trackID, _) = track.source { ids.append(trackID) }
        return ids.contains {
            OfflineDownloadManager.localURL(forRemoteID: $0) != nil
                || OfflineDownloadManager.fallbackMatchURL(forRemoteID: $0) != nil
        }
    }

    func playbackURL(for track: MediaItem, bypassPreload: Bool = false, localMatches: Bool = true,
                             fromWeb: Bool = false) async throws -> URL {
        if !fromWeb, let clean = CleanLibrary.shared.cleanURL(for: track.id) {
            return clean
        }
        if fromWeb || !localMatches {
            if !fromWeb, case .catalogTrack(_, let trackID, _) = track.source,
               let own = OfflineDownloadManager.localURL(forRemoteID: trackID) {
                return own
            }
        } else if case .catalogTrack(_, let trackID, _) = track.source {
            if let local = OfflineDownloadManager.localURL(forRemoteID: trackID)
                ?? OfflineDownloadManager.localURL(forRemoteID: track.id) {
                return local
            }
            if let local = OfflineDownloadManager.fallbackMatchURL(forRemoteID: trackID)
                ?? OfflineDownloadManager.fallbackMatchURL(forRemoteID: track.id) {
                return local
            }
            if let local = await OfflineDownloadManager.localFallback(for: track) {
                OfflineDownloadManager.recordFallbackMatch(remoteID: trackID, localURL: local)
                OfflineDownloadManager.recordFallbackMatch(remoteID: track.id, localURL: local)
                return local
            }
        } else if let local = OfflineDownloadManager.localURL(forRemoteID: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = OfflineDownloadManager.fallbackMatchURL(forRemoteID: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = await OfflineDownloadManager.localFallback(for: track) {
            OfflineDownloadManager.recordFallbackMatch(remoteID: track.id, localURL: local)
            return local
        }
        if !bypassPreload, !track.source.isLocalFile {
            if let file = await PreloadStore.fileURLInBackground(for: track.id) {
                Self.log.debug("Preload disk hit for \(track.title, privacy: .private)")
                return file
            }
            if let hit = freshPreload(track.id) {
                Self.log.debug("Preload used resolved link for \(track.title, privacy: .private)")
                return hit.url
            }
        }
        switch track.source {
        case .localFile(let url):
            return url
        case .moduleTrack:
            guard let resolver = streamResolver else {
                throw PlaybackError(reason: "No music source is set up for this song.")
            }
            return try await resolver(track)
        case .createTrack(let trackID):
            return try await CreateService.shared.playURL(trackID: trackID)
        case .catalogTrack(let provider, _, let streamURL):
            if track.isMusicVideo { return streamURL }
            // Same for Tracker: the tracker row was resolved to a
            // full-length direct audio URL (pillows/R2/…) at tap time.
            // The mainstream catalog providers (iTunes/Deezer) only license a
            // 30-second preview, and a preview is not playback — those rows go
            // through the resolver to be matched to a full-length source.
            if MediaItem.isTrackerProvider(provider) { return streamURL }
            guard let resolver = streamResolver else {
                throw PlaybackError(reason: "No music source is set up to play the full song.")
            }
            return try await resolver(track)
        }
    }
}
