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
    func persistSession() {
        SessionRecorder.shared.checkpoint(self)
        lastSessionFingerprint = sessionFingerprint
        lastSessionSaveAt = Date()
        guard let track = currentTrack else {
            PlaybackSessionStore.shared.clear()
            return
        }
        PlaybackSessionStore.shared.save(
            SavedPlaybackSession(track: track,
                                 queue: queue.isEmpty ? [track] : queue,
                                 queuePosition: queue.isEmpty ? 0 : queuePosition,
                                 elapsed: clock.time,
                                 queueDuration: duration > 0 ? duration : nil,
                                 shuffled: isShuffled,
                                 listOrder: isShuffled ? listOrder : [])
        )
    }

    var sessionFingerprint: String {
        "\(queue.count):\(queue.first?.id ?? "-"):\(queue.last?.id ?? "-"):\(queuePosition):\(currentTrack?.id ?? "-")"
    }

    @discardableResult
    func restoreLastSession() -> Bool {
        guard currentTrack == nil, queue.isEmpty else { return false }
        guard let saved = PlaybackSessionStore.shared.load() else { return false }

        let restored = saved.queue.isEmpty ? [saved.track] : saved.queue
        guard !restored.isEmpty else { return false }
        queue = restored
        queuePosition = min(max(saved.queuePosition, 0), queue.count - 1)
        isShuffled = saved.shuffled
        listOrder = saved.listOrder
        currentTrack = queue[queuePosition].id == saved.track.id ? queue[queuePosition] : saved.track
        revalidateCurrentTrack()
        let knownDuration = saved.queueDuration ?? currentTrack?.duration ?? 0
        let elapsed = max(0, min(saved.elapsed, knownDuration > 0 ? knownDuration - 0.5 : saved.elapsed))
        clock.time = elapsed
        duration = knownDuration
        isPlaying = false
        listen = ListenClock(at: elapsed)
        wireRemoteCommandsIfNeeded()
        republishNowPlaying()
        return true
    }

    func resumeRestoredTrack() {
        guard let track = currentTrack else { return }
        let resumeAt = clock.time
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await self.play(track, startAt: resumeAt)
            } catch {
                Self.log.error("Resume of restored session failed: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
                self.reportPlayFailure(error, for: track)
            }
        }
    }

    func resume(queue items: [MediaItem], position: Int, listOrder order: [MediaItem], shuffled: Bool,
                repeatMode mode: RepeatMode, startAt: TimeInterval) async throws {
        guard items.indices.contains(position) else { return }
        cancelOverlap()
        queue = items
        queuePosition = position
        isShuffled = shuffled
        listOrder = shuffled && !order.isEmpty ? order : items
        repeatMode = mode
        try await play(items[position], startAt: startAt)
    }
}
