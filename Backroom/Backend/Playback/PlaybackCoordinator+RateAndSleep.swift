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
    func setPlaybackRate(_ newRate: Float) {
        let clamped = min(max((newRate * 20).rounded() / 20, 0.5), 2.0)
        playbackRate = clamped
        if isPlaying {
            avPlayer?.rate = clamped
            overlap?.incoming.rate = clamped
        }
        updateNowPlayingInfo(rate: isPlaying ? clamped : 0)
    }

    func setSleepTimer(minutes: Int?) {
        endSleepTimer()
        guard let minutes, minutes > 0 else { return }
        sleepTimerMode = .untilDate(Date().addingTimeInterval(TimeInterval(minutes * 60)))
    }

    func endSleepTimer() {
        sleepTimerMode = .off
        sleepFadeStartedAt = nil
        if overlap == nil {
            avPlayer?.volume = SystemVolume.playerVolume(for: volume)
        }
    }

    func sleepTimeIsUp() {
        guard isPlaying else { endSleepTimer(); return }
        cancelOverlap()
        let songRemaining: TimeInterval? = duration > 0 ? max(0, duration - currentTime) : nil
        switch PlaybackRules.sleepEnding(songRemaining: songRemaining) {
        case .stopAtSongEnd:
            sleepTimerMode = .endOfCurrentTrack
        case .fadeNow:
            sleepFadeStartedAt = Date()
        }
    }

    func continueSleepFade(since start: Date) {
        let progress = Date().timeIntervalSince(start) / Self.sleepFadeLength
        guard progress < 1 else {
            pause()
            endSleepTimer()
            return
        }
        avPlayer?.volume = SystemVolume.playerVolume(for: volume) * Float(1 - progress)
    }
}
