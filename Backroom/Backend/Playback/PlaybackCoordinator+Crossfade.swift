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
    private func beginOverlap(track: MediaItem, index: Int, url: URL, window: TimeInterval) throws {
        guard let old = avPlayer else { throw PlaybackError(reason: "No current engine") }
        cancelOverlap()
        try configureAudioSession()
        let item = Equalizer.shared.attach(makePlayerItem(for: url))
        item.audioTimePitchAlgorithm = .varispeed
        let player = AVPlayer(playerItem: item)
        player.allowsExternalPlayback = false
        player.volume = 0
        overlapEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: item)
            .sink { [weak self, item] _ in
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        overlap = OverlapState(
            incoming: player, incomingItem: item, track: track, index: index,
            elapsed: 0, window: window,
            oldBaseVolume: old.volume,
            newTargetVolume: SystemVolume.playerVolume(for: volume),
            url: url
        )
        player.playImmediately(atRate: playbackRate)
    }

    func cancelOverlap() {
        overlaps.next()
        guard let st = overlap else { return }
        overlap = nil
        overlapEndObserver = nil
        st.incoming.pause()
        if avPlayer !== st.incoming {
            avPlayer?.volume = SystemVolume.playerVolume(for: volume)
        }
    }

    func completeOverlap() {
        guard let st = overlap else { return }
        overlap = nil
        overlapEndObserver = nil
        if let prev = currentTrack { recordListen(of: prev) }
        scrobbles.playbackEnded()
        avPlayer?.pause()
        avPlayer = st.incoming
        currentPlayerItem = st.incomingItem
        currentTrack = st.track
        SongLoudness.shared.follow(st.track.id, playing: st.url)
        revalidateCurrentTrack()
        queuePosition = st.index
        duration = st.track.duration ?? 0
        clock.time = st.incoming.currentTime().seconds
        listen = ListenClock(at: currentTime)
        pendingSeekTarget = nil
        seekIssuedAt = nil
        schedulePreload()
        st.incoming.volume = SystemVolume.playerVolume(for: volume)
        avEndObserver?.cancel()
        avEndObserver = NotificationCenter.default
            .publisher(for: AVPlayerItem.didPlayToEndTimeNotification, object: st.incomingItem)
            .sink { [weak self, item = st.incomingItem] _ in
                Task { @MainActor in self?.trackDidFinish(item: item) }
            }
        Task {
            let seconds = (try? await st.incomingItem.asset.load(.duration).seconds) ?? 0
            if seconds.isFinite, seconds > 0, st.incomingItem === self.currentPlayerItem { self.duration = seconds }
        }
        isPlaying = true
        pausedByUser = false
        watchLink(st.incomingItem, track: st.track, url: st.url)
        updateNowPlayingInfo(force: true)
        scrobbles.playbackStarted(track: st.track)
        onPlaybackStarted?(self, st.track)
    }

    func crossfadeTick() {
        if var st = overlap {
            guard isPlaying else { return }
            st.elapsed += 0.2
            let t = min(1.0, st.elapsed / max(0.01, st.window))
            avPlayer?.volume = st.oldBaseVolume * Float(1.0 - t)
            st.incoming.volume = st.newTargetVolume * Float(t)
            overlap = st
            if t >= 1.0 { completeOverlap() }
            return
        }
        guard resolvingPlay == nil,
              isCrossfadeEnabled, isPlaying, repeatMode != .one,
              sleepTimerMode != .endOfCurrentTrack, sleepFadeStartedAt == nil,
              let track = currentTrack, duration > 0,
              overlapExhaustedTrackID != track.id else { return }
        guard let idx = upcomingIndex(), queue.indices.contains(idx) else { return }
        let window = min(5.0, max(1.5, duration - 1.0))
        let remaining = duration - currentTime
        guard remaining <= window, remaining > 0.3 else { return }
        guard !overlapResolving else { return }
        let target = queue[idx]
        let gen = overlaps.next()
        overlapResolving = true
        Task {
            defer { overlapResolving = false }
            do {
                let url = try await playbackURL(for: target)
                guard overlaps.holds(gen), overlap == nil, avPlayer != nil else { return }
                try beginOverlap(track: target, index: idx, url: url, window: window)
            } catch {
                overlapExhaustedTrackID = track.id
            }
        }
    }

    func toggleCrossfade() {
        isCrossfadeEnabled.toggle()
        FileDefaults.shared.set(isCrossfadeEnabled, forKey: Self.crossfadeKey)
    }
}
