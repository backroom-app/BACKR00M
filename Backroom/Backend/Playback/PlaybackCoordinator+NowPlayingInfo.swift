import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import Observation
import os
import SwiftUI
import UIKit

extension PlaybackCoordinator {
    func republishNowPlaying() {
        guard currentTrack != nil else { return }
        updateNowPlayingInfo(force: true)
    }

    func updateNowPlayingInfo(force: Bool = false, advancing: Bool = true) {
        guard let track = currentTrack else { return }
        syncFavoriteCommand()
        let state = LockScreenSync.state(trackID: track.id, showsPlaying: isPlaying, playbackRate: playbackRate, elapsed: currentTime)
        guard force || LockScreenSync.pushesOnTick(state, over: lastLockScreen, showsPlaying: isPlaying, advancing: advancing) else { return }
        lastLockScreen = state
        let rate = state.rate
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artistName,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: rate,
        ]
        if let album = track.albumTitle { info[MPMediaItemPropertyAlbumTitle] = album }
        let syncedLyrics = LyricLockScreenService.shared.syncedLyrics(for: track)
        if let artwork = Covers.lockScreenStill(for: track, cover: displayCover(for: track), lyrics: syncedLyrics, at: currentTime) {
            info[MPMediaItemPropertyArtwork] = artwork
        }
        // iOS 26 animated artwork: the key is written on EVERY push with the
        // same memoized object per id — omitting it is what made the video
        // flash and vanish, because setting nowPlayingInfo WITHOUT the key
        // drops the artwork instead of keeping it. (The old resets came from
        // building a FRESH object per push; re-writing the same instance is
        // a no-op to the system. The provider still runs each push so the
        // drift anchor stays fresh.)
        if let provider = animatedArtworkProvider,
           let animated = provider(self, track),
           let key = Self.preferredAnimatedArtworkKey {
            info[key] = animated
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    static var preferredAnimatedArtworkKey: String? {
        let keys = MPNowPlayingInfoCenter.supportedAnimatedArtworkKeys
        if keys.contains(animated3x4Key) { return animated3x4Key }
        if keys.contains(animated1x1Key) { return animated1x1Key }
        return keys.first
    }

    func remote(_ command: LockScreenSync.Command) {
        setPlaying(LockScreenSync.wantsPlaying(after: command, showsPlaying: isPlaying))
        updateNowPlayingInfo(force: true)
    }

    func wireRemoteCommandsIfNeeded() {
        guard !remoteCommandsWired else { return }
        remoteCommandsWired = true
        let center = MPRemoteCommandCenter.shared()

        // MPRemoteCommand handlers are invoked on the main thread, so
        // assumeIsolated is safe here.
        center.playCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.remote(.play) }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.remote(.pause) }
            return .success
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.remote(.toggle) }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.skipToNext() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            MainActor.assumeIsolated { self.skipToPrevious() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let self,
                  let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            MainActor.assumeIsolated { self.seek(to: event.positionTime) }
            return .success
        }
        center.likeCommand.localizedTitle = "Favorite"
        center.likeCommand.localizedShortTitle = "Favorite"
        center.likeCommand.isEnabled = true
        center.likeCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            return MainActor.assumeIsolated {
                guard let track = self.currentTrack else { return .noActionableNowPlayingItem }
                LibraryState.shared.apply(.favoriteToggled(track))
                self.syncFavoriteCommand()
                return .success
            }
        }
        watchFavoritesForLockScreen()
    }

    private func syncFavoriteCommand() {
        MPRemoteCommandCenter.shared().likeCommand.isActive = currentTrack.map { LibraryState.shared.isFavorite($0.id) } ?? false
    }

    private func watchFavoritesForLockScreen() {
        withObservationTracking { _ = LibraryState.shared.favorites } onChange: {
            Work.onMain { [weak self] in
                self?.syncFavoriteCommand()
                self?.watchFavoritesForLockScreen()
            }
        }
    }
}
