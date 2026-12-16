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
    func startTicker() {
        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Work.onMain { self?.tick() }
        }
        tickTimer?.tolerance = 0.05
    }

    private func tick() {
        guard currentTrack != nil else { return }
        guard let player = avPlayer else { return }
        let engine: PlaybackRules.Engine
        switch player.timeControlStatus {
        case .playing: engine = .playing
        case .waitingToPlayAtSpecifiedRate: engine = .waiting
        case .paused: engine = .paused
        @unknown default: engine = .paused
        }
        followStall(player, engine: engine)
        let playing = PlaybackRules.showsPlaying(engine: engine,
                                                 starting: resolvingPlay != nil || loadingTrackID != nil || stall.isStalled,
                                                 pausedByUser: pausedByUser)
        if playing != isPlaying {
            isPlaying = playing
            updateNowPlayingInfo(advancing: engine == .playing)
        }
        if let tapAt = timingTapAt, player.timeControlStatus != .playing {
            amrTimingLog("tick \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms waiting: \(player.reasonForWaitingToPlay?.rawValue ?? "paused")")
        }
        if let tapAt = timingTapAt, player.timeControlStatus == .playing {
            timingTapAt = nil
            amrTimingLog("audible at \(Int((CFAbsoluteTimeGetCurrent() - tapAt) * 1000))ms")
        }

        syncVolumeFromSystem()

        if isPlaying {
            if volume <= 0.001 {
                silentElapsed += 0.2
                if silentElapsed >= 15 {
                    silentElapsed = 0
                    pause()
                }
            } else {
                silentElapsed = 0
            }
        } else {
            silentElapsed = 0
        }

        if let target = pendingSeekTarget {
            let real = player.currentTime().seconds
            let stalled = Date().timeIntervalSince(seekIssuedAt ?? .distantPast) > 1.0
            if real >= target - 0.2 || stalled {
                pendingSeekTarget = nil
                seekIssuedAt = nil
            } else {
                return
            }
        }

        guard player.currentItem?.status != .failed else { return }
        let playhead = player.currentTime().seconds
        if isPlaying || playhead != clock.time { clock.time = playhead }
        updateNowPlayingInfo(advancing: engine == .playing)

        if isPlaying {
            let before = listen.heard
            listen.played(to: currentTime)
            if listen.heard > before { scrobbles.playbackProgress(secondsPlayed: listen.heard - before) }
        } else {
            listen.jumped(to: currentTime)
        }

        switch sleepTimerMode {
        case .off, .endOfCurrentTrack:
            break
        case .untilDate(let target):
            let rem = target.timeIntervalSinceNow
            if let started = sleepFadeStartedAt {
                continueSleepFade(since: started)
            } else if rem <= 0 {
                sleepTimeIsUp()
            }
        }

        if isPlaying, sessionFingerprint != lastSessionFingerprint || Date().timeIntervalSince(lastSessionSaveAt) >= 60 {
            persistSession()
        }

        if isCrossfadeEnabled {
            crossfadeTick()
        }
    }
}
