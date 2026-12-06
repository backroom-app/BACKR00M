import TrackerKit
import AVFoundation
import Combine
import Foundation
import MediaPlayer
import os
import SwiftUI
import UIKit

extension PlaybackCoordinator {
    func windowTracks() -> (ahead: [MediaItem], behind: [MediaItem]) {
        guard queue.indices.contains(queuePosition) else { return ([], []) }
        let size = ModSettings.shared.preloadWindow
        guard size > 0 else { return ([], []) }
        let n = queue.count
        let wrap = repeatMode == .all
        var seen: Set<String> = [queue[queuePosition].id]
        func take(_ track: MediaItem, into list: inout [MediaItem]) {
            if seen.insert(track.id).inserted { list.append(track) }
        }
        var ahead: [MediaItem] = []
        if repeatMode != .one {
            for k in 1...size {
                let i = queuePosition + k
                if i < n { take(queue[i], into: &ahead) }
                else if wrap { take(queue[i % n], into: &ahead) }
                else { break }
            }
        }
        var behind: [MediaItem] = []
        for k in 1...size {
            let i = queuePosition - k
            if i >= 0 { take(queue[i], into: &behind) }
            else if wrap { take(queue[((i % n) + n) % n], into: &behind) }
            else { break }
        }
        return (ahead, behind)
    }

    func upcomingIndex() -> Int? {
        PlaybackRules.upcomingIndex(position: queuePosition, count: queue.count, repeatMode: repeatMode)
    }

    func previewNext() -> MediaItem? {
        guard let idx = upcomingIndex(), queue.indices.contains(idx) else { return nil }
        return queue[idx]
    }

    func previewPrevious() -> MediaItem? {
        guard !queue.isEmpty else { return nil }
        if queuePosition > 0 { return queue[queuePosition - 1] }
        return repeatMode == .all ? queue.last : nil
    }

    func canSkipNext() -> Bool {
        guard !queue.isEmpty else { return false }
        if repeatMode == .one { return true }
        return upcomingIndex() != nil
    }

    func canSkipPrevious() -> Bool {
        !queue.isEmpty
    }
}
