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
    func restartCurrent() {
        guard let track = currentTrack else { return }
        recordListen(of: track)
        seek(to: 0)
        listen = ListenClock()
        scrobbles.playbackEnded()
        scrobbles.playbackStarted(track: track)
    }

    func stopAtQueueEnd() {
        if let track = currentTrack { recordListen(of: track) }
        pausedByUser = true
        cancelOverlap()
        avPlayer?.pause()
        isPlaying = false
        seek(to: 0)
        listen = ListenClock()
        updateNowPlayingInfo(force: true)
        persistSession()
    }

    func playQueueEntry(at index: Int, rollbackTo oldPosition: Int) {
        let item = queue[index]
        queuePosition = index
        Task {
            do {
                try await play(item)
            } catch {
                Self.log.error("Queue entry \(index) \"\(item.title, privacy: .private)\" failed to play: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
                reportPlayFailure(error, for: item)
                if queuePosition == index {
                    let near = min(oldPosition, queue.count - 1)
                    let currentID = currentTrack?.id
                    queuePosition = stride(from: near, through: 0, by: -1).first { queue[$0].id == currentID } ?? max(near, 0)
                }
            }
        }
    }

    private func startIfIdle(_ items: [MediaItem]) -> Bool {
        guard currentTrack == nil || queue.isEmpty else { return false }
        Task {
            do { try await play(items[0], queue: items) } catch { reportPlayFailure(error, for: items[0]) }
        }
        return true
    }

    func playNext(_ items: [MediaItem]) {
        let items = AlbumFactsStore.resolved(items)
        guard !items.isEmpty else { return }
        if startIfIdle(items) { return }
        let at = min(queuePosition + 1, queue.count)
        queue.insert(contentsOf: items, at: at)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func playAfter(_ items: [MediaItem]) {
        let items = AlbumFactsStore.resolved(items)
        guard !items.isEmpty else { return }
        if startIfIdle(items) { return }
        queue.append(contentsOf: items)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func addFromSwipe(_ items: [MediaItem]) {
        let items = AlbumFactsStore.resolved(items)
        guard !items.isEmpty else { return }
        switch swipeChain.step(currentID: currentTrack?.id, position: queuePosition,
                               queueCount: queue.count, adding: items.count) {
        case .hold:
            hold(items)
        case .insert(let at):
            queue.insert(contentsOf: items, at: min(at, queue.count))
            cancelOverlap()
            schedulePreload()
            persistSession()
        }
    }

    private func hold(_ items: [MediaItem]) {
        if avPlayer != nil { reset() }
        cancelOverlap()
        queue = items
        queuePosition = 0
        currentTrack = items[0]
        currentTrackMissing = false
        isPlaying = false
        pausedByUser = true
        clock.time = 0
        duration = items[0].duration ?? 0
        listen = ListenClock()
        wireRemoteCommandsIfNeeded()
        republishNowPlaying()
        schedulePreload()
        persistSession()
    }

    func moveUpNext(from sourceIndex: Int, to destIndex: Int) {
        let nextStart = queuePosition + 1
        let a = nextStart + sourceIndex
        let b = nextStart + destIndex
        guard a != b, queue.indices.contains(a), queue.indices.contains(b) else { return }
        let item = queue.remove(at: a)
        queue.insert(item, at: b)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func removeFromUpNext(at upNextOffset: Int) {
        let idx = queuePosition + 1 + upNextOffset
        guard queue.indices.contains(idx) else { return }
        queue.remove(at: idx)
        cancelOverlap()
        schedulePreload()
        persistSession()
    }

    func setQueue(_ tracks: [MediaItem], position: Int) {
        queue = tracks
        queuePosition = min(max(position, 0), max(tracks.count - 1, 0))
        cancelOverlap()
        schedulePreload()
    }

    func toggleShuffle() {
        isShuffled.toggle()
        if isShuffled {
            listOrder = queue
            queue = PlaybackRules.shuffleUpNext(queue, after: queuePosition, order: shuffleOrder)
        } else {
            (queue, queuePosition) = PlaybackRules.unshuffled(queue, original: listOrder, position: queuePosition)
        }
        cancelOverlap()
        schedulePreload()
    }

    func setRepeatMode(_ mode: RepeatMode) {
        repeatMode = mode
        cancelOverlap()
        schedulePreload()
    }

    func trackDidFinish(item: AVPlayerItem? = nil) {
        if let st = overlap {
            if let item, item === st.incomingItem {
                completeOverlap()
                scrobbles.playbackEnded()
                advance()
                return
            }
            completeOverlap()
            return
        }
        if let item, let current = currentPlayerItem, item !== current { return }
        if resolvingPlay != nil {
            Self.log.info("Track end held: a new song is still loading")
            endHeldDuringResolve = currentPlayerItem
            return
        }
        if let track = currentTrack { recordListen(of: track) }
        scrobbles.playbackEnded()
        if sleepTimerMode == .endOfCurrentTrack {
            pause()
            endSleepTimer()
            return
        }
        advance()
    }

    func advance() {
        guard !queue.isEmpty else { return }
        let pruned = Self.pruningMissingFiles(queue)
        var startOver = false
        if pruned.count != queue.count {
            let currentID = currentTrack?.id
            let keptThrough = Self.pruningMissingFiles(Array(queue.prefix(queuePosition + 1))).count
            queue = pruned
            guard !queue.isEmpty else { currentTrack = nil; currentTrackMissing = false; pause(); return }
            if let id = currentID, let i = queue.firstIndex(where: { $0.id == id }) {
                queuePosition = i
            } else {
                queuePosition = max(keptThrough - 1, 0)
                startOver = keptThrough == 0
            }
        }
        if repeatMode == .one, let track = currentTrack {
            Task {
                do { try await play(track) } catch { reportPlayFailure(error, for: track) }
            }
            return
        }
        guard let nextIndex = startOver ? 0 : upcomingIndex() else {
            stopAtQueueEnd()
            return
        }
        playQueueEntry(at: nextIndex, rollbackTo: queuePosition)
    }
}
