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
    func networkChanged() {
        if waitingForNetwork, NetworkPath.isOnline == true {
            waitingForNetwork = false
            cacheTries.forgetAll()
            cacheRefused.forgetAll()
            schedulePreload()
        }
        pumpCache()
    }

    func handleInterruption(_ note: Notification) {
        guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
        switch type {
        case .began:
            pausedByInterruption = isPlaying
            pause()
        case .ended:
            guard pausedByInterruption else { return }
            pausedByInterruption = false
            let options = AVAudioSession.InterruptionOptions(
                rawValue: note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0)
            guard options.contains(.shouldResume) else { return }
            do {
                try configureAudioSession()
            } catch {
                Self.log.error("Resume after interruption failed: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
                return
            }
            setPlaying(true)
        @unknown default:
            break
        }
    }

    func handleRouteChange(_ note: Notification) {
        guard let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
              AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable, isPlaying else { return }
        pause()
    }

    func followStall(_ player: AVPlayer, engine: PlaybackRules.Engine) {
        guard overlap == nil, let item = player.currentItem, let track = currentTrack else {
            stall = StallWatch()
            return
        }
        let playhead = player.currentTime().seconds
        let atEnd = item.status == .failed || (duration > 0 && playhead >= duration - 0.5)
        let wants = !pausedByUser && resolvingPlay == nil && !currentTrackMissing && !scrubbing
        switch stall.step(engine: engine, wantsToPlay: wants, buffered: item.isPlaybackLikelyToKeepUp,
                          atEnd: atEnd, now: CFAbsoluteTimeGetCurrent()) {
        case .none, .wait:
            break
        case .retry:
            TouchLog.log("stall retry \(stall.tries) at \(Int(playhead))s")
            player.playImmediately(atRate: playbackRate)
        case .giveUp:
            TouchLog.log("stall gave up at \(Int(playhead))s")
            streamGaveUp?(track)
            dropEngine()
            reportPlayFailure(StallError(), for: track)
        }
    }

    func revalidateCurrentTrack() {
        currentTrackMissing = currentTrack.map(isTrackMissing) ?? false
    }
}
