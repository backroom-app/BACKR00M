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

    // 0x1ce47f918
    func limitedDisplayIndexPath(forMoving original: IndexPath, toProposed proposed: IndexPath, in player: PlaybackCoordinator) -> IndexPath {
        if original == proposed { return original }
        let step = proposed.item > original.item ? 1 : -1
        var index = original.item
        while step > 0 ? index <= proposed.item : index >= proposed.item {
            let movable = index > player.queuePosition && index < player.queue.count
            if !(movable && index >= 0) {
                return IndexPath(item: index - step, section: original.section)
            }
            index += step
        }
        return proposed
    }
}
