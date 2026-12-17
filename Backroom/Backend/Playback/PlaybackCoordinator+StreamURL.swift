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
        return AlbumDownloads.isSaved(track)
    }

    func playbackURL(for track: MediaItem, bypassPreload: Bool = false, localMatches: Bool = true,
                     fromWeb: Bool = false) async throws -> URL {
        var url = try await foundURL(for: track, bypassPreload: bypassPreload, localMatches: localMatches, fromWeb: fromWeb)
        if url.isFileURL, !track.source.isLocalFile, !track.isMusicVideo, await Self.isPreviewFile(url, of: track) {
            TouchLog.log("preview file refused for \(track.id)")
            url = try await foundURL(for: track, bypassPreload: true, localMatches: false, fromWeb: true)
        }
        guard PreviewAudio.mayPlay(url, musicVideo: track.isMusicVideo) else {
            TouchLog.log("preview stream refused for \(track.id)")
            throw PreviewRefused()
        }
        PlayedSources.record(playedSource(of: track, at: url), for: track.id)
        return url
    }

    nonisolated private static func isPreviewFile(_ url: URL, of track: MediaItem) async -> Bool {
        guard let expected = track.duration, expected >= PreviewAudio.shortestFullSong else { return false }
        let seconds = try? await AVURLAsset(url: url).load(.duration).seconds
        return PreviewAudio.isPreviewLength(seconds, expected: expected)
    }

    private func playedSource(of track: MediaItem, at url: URL) -> PlayedSource {
        if url.isFileURL { return PlayedSource(kind: .file, address: url) }
        if track.isMusicVideo { return PlayedSource(kind: .musicVideo, address: url) }
        switch track.source {
        case .createTrack:
            return PlayedSource(kind: .upload, address: url)
        case .moduleTrack(let moduleID, _):
            let name = ModuleRegistry.shared.installed.first { $0.moduleID == moduleID }?.name ?? moduleID
            return PlayedSource(kind: .module(name: name), address: url)
        case .catalogTrack where track.isTrackerStream:
            return PlayedSource(kind: .tracker, address: url)
        case .catalogTrack:
            guard let module = ModuleRegistry.shared.playbackSource else { return PlayedSource(kind: .web, address: url) }
            return PlayedSource(kind: .module(name: module.name), address: url)
        case .localFile:
            return PlayedSource(kind: .web, address: url)
        }
    }

    private func foundURL(for track: MediaItem, bypassPreload: Bool, localMatches: Bool,
                          fromWeb: Bool) async throws -> URL {
        if !fromWeb, let clean = CleanLibrary.shared.cleanURL(for: track.id) {
            return clean
        }
        if fromWeb || !localMatches {
            if !fromWeb, case .catalogTrack(_, let trackID, _) = track.source,
               let own = AlbumDownloads.ownFile(id: trackID) {
                return own
            }
        } else if case .catalogTrack = track.source {
            if let local = AlbumDownloads.savedFile(for: track) {
                return local
            }
            if let local = await AlbumDownloads.matchFromLibrary(for: track) {
                return local
            }
        } else if let local = AlbumDownloads.ownFile(id: track.id) {
            return local
        } else if track.source.isModuleTrack,
                  let local = AlbumDownloads.savedFile(for: track) {
            return local
        } else if track.source.isModuleTrack,
                  let local = await AlbumDownloads.matchFromLibrary(for: track) {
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
