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
    func togglePlayPause() {
        setPlaying(!isPlaying)
    }

    func setPlaying(_ playing: Bool) {
        guard !currentTrackMissing else { return }
        if playing { resumePlaying() } else { pause() }
        SessionRecorder.shared.checkpoint(self)
    }

    private func resumePlaying() {
        forgetLiveScrub()
        pausedByUser = false
        isPlaying = true
        updateNowPlayingInfo(force: true)
        guard resolvingPlay == nil else { return }
        guard let player = avPlayer else {
            resumeRestoredTrack()
            return
        }
        do {
            try configureAudioSession()
        } catch {
            Self.log.error("Resume could not activate the audio session: \(SafeLog.error(error), privacy: .public)")
        }
        player.playImmediately(atRate: playbackRate)
        overlap?.incoming.playImmediately(atRate: playbackRate)
        updateNowPlayingInfo(force: true)
    }

    func pause() {
        pausedByUser = true
        forgetLiveScrub()
        endLoadingOfCurrentSong()
        isPlaying = false
        updateNowPlayingInfo(force: true)
        guard let player = avPlayer else { return }
        player.pause()
        overlap?.incoming.pause()
        persistSession()
    }

    func seek(to time: TimeInterval) {
        let ceiling = duration > 0 ? duration : time
        guard let player = avPlayer else {
            clock.time = max(0, min(time, ceiling))
            persistSession()
            return
        }
        cancelOverlap()
        let clamped = max(0, min(time, ceiling))
        let target = CMTime(seconds: clamped, preferredTimescale: 600)
        if scrubbing {
            forgetLiveScrub()
            player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
        } else {
            player.seek(to: target)
        }
        clock.time = clamped
        listen.jumped(to: clamped)
        pendingSeekTarget = clamped
        seekIssuedAt = Date()
        updateNowPlayingInfo(force: true)
    }

    func scrubLive(to time: TimeInterval) {
        guard avPlayer != nil else { return }
        if !scrubbing { cancelOverlap() }
        scrubbing = true
        scrubTarget = CMTime(seconds: max(0, time), preferredTimescale: 600)
        chaseScrub()
    }

    private func chaseScrub() {
        guard !scrubSeeking, let target = scrubTarget, let player = avPlayer else { return }
        scrubTarget = nil
        scrubSeeking = true
        Task { [weak self] in
            _ = await player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
            guard let self else { return }
            self.scrubSeeking = false
            if player === self.avPlayer { self.listen.jumped(to: target.seconds) }
            self.chaseScrub()
        }
    }

    func forgetLiveScrub() {
        scrubbing = false
        scrubTarget = nil
    }

    func setVolume(_ newValue: Float) {
        let value = min(max(newValue, 0), 1)
        lastUserVolumeAt = Date()
        volume = value
        avPlayer?.volume = SystemVolume.playerVolume(for: value)
        SystemVolume.set(value)
    }

    func syncVolumeFromSystem(reported: Float? = nil) {
        guard let live = SystemVolume.current else { return }
        let current = reported ?? live
        guard abs(current - volume) > 0.005,
              Date().timeIntervalSince(lastUserVolumeAt) > 0.5 else { return }
        Self.log.debug("Volume bar \(self.volume) -> device \(current)")
        withAnimation(.easeOut(duration: 0.3)) { volume = current }
    }

    func startVolumeWatch() {
        guard volumeWatch == nil else { return }
        volumeWatch = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.initial, .new]) { [weak self] _, change in
            let reported = change.newValue
            Work.onMain { [weak self] in self?.syncVolumeFromSystem(reported: reported) }
        }
    }

    func stopVolumeWatch() {
        volumeWatch = nil
    }

    func skipToNext() {
        guard !currentTrackMissing else { return }
        scrobbles.playbackEnded()
        guard !queue.isEmpty else { return }
        let isLast = repeatMode == .off && queuePosition >= queue.count - 1
        if isLast {
            stopAtQueueEnd()
            return
        }
        advance()
    }

    func skipToPrevious() {
        guard !currentTrackMissing else { return }
        guard !queue.isEmpty else { return }
        if currentTime > Self.restartThreshold && queuePosition < queue.count {
            restartCurrent()
            return
        }
        scrobbles.playbackEnded()
        let oldPosition = queuePosition
        let target: Int
        if queuePosition > 0 {
            target = queuePosition - 1
        } else if repeatMode == .all, !queue.isEmpty {
            target = queue.count - 1
        } else {
            target = 0
        }
        playQueueEntry(at: target, rollbackTo: oldPosition)
    }

    func playAtQueueIndex(_ index: Int) {
        guard queue.indices.contains(index) else {
            Self.log.error("Queue jump to \(index) ignored: queue holds \(self.queue.count) entries")
            return
        }
        scrobbles.playbackEnded()
        playQueueEntry(at: index, rollbackTo: queuePosition)
    }
}
