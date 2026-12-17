import UIKit

extension MusicNPNowPlayingQueueViewController {
    // 0x10007a9f4
    func limitedMoveTarget(original: IndexPath, proposed: IndexPath) -> IndexPath {
        if let dragDropController, dragDropController.activeDropContext != nil {
            return proposed
        }
        guard let dataSource else { return original }
        let sections = dataSource.snapshot().sectionIdentifiers
        guard sections.indices.contains(original.section) else { return original }
        if sections[original.section].rawValue == 0 {
            return IndexPath(item: 0, section: original.section)
        }
        guard case let .playerResponseItem(originalEntry)? = dataSource.itemIdentifier(for: original) else { return original }
        guard case let .playerResponseItem(proposedEntry)? = dataSource.itemIdentifier(for: proposed) else { return original }
        guard let player = _playerResponse else { return original }
        let limited = limitedDisplayIndexPath(forMoving: originalEntry, toProposed: proposedEntry, in: player)
        return dataSource.indexPath(for: .playerResponseItem(indexPath: limited)) ?? original
    }

    // guess
    func limitedDisplayIndexPath(forMoving original: IndexPath, toProposed proposed: IndexPath, in player: PlaybackCoordinator) -> IndexPath {
        let first = min(player.queuePosition + 1, player.queue.count)
        let last = player.queue.count - 1
        guard first <= last else { return original }
        return IndexPath(item: min(max(proposed.item, first), last), section: proposed.section)
    }
}
