import UIKit
import Combine

extension MusicNPNowPlayingQueueViewController {
    // 0x1002d8914
    func observeContentSize() {
        contentSizeSubscription = collectionView.publisher(for: \.contentSize).sink { [weak self] size in
            guard let self, !self.updateContext.isUpdating, self.dataSource?.snapshot().sectionIdentifiers.isEmpty == false else { return } // guess
            self.contentSizeDidChange(size)
        }
    }

    // 0x1002ec01c
    func applyUpdating(_ snapshot: NSDiffableDataSourceSnapshot<MusicNPNowPlayingQueueSectionType, MusicNPNowPlayingQueueSnapshotIdentifier>) {
        updateContext.isUpdating = true
        dataSource?.apply(snapshot, animatingDifferences: didAppearOnce) { [weak self] in
            guard let self else { return }
            self.updateContext.isUpdating = false
            self.contentSizeDidChange(self.collectionView.contentSize)
            let completions = self.updateContext.pendingCompletions
            self.updateContext.pendingCompletions = []
            completions.forEach { $0() }
            if let pending = self.updateContext.pendingQueue, let player = self._playerResponse {
                self.updateContext.pendingQueue = nil
                self.applySnapshot(queue: pending, position: player.queuePosition)
            }
        }
    }

    // 0x1002ef79c
    func collectionView(_ collectionView: UICollectionView, targetContentOffsetForProposedContentOffset proposedContentOffset: CGPoint) -> CGPoint {
        if !(self.collectionView.hasInteractiveMovement && upNextSectionMinY > proposedContentOffset.y) {
            if !updateContext.isUpdating { return proposedContentOffset }
        } else if currentSection == 3 {
            return .zero
        }
        return self.collectionView.contentOffset
    }

    // 0x1002dc3dc
    func contentSizeDidChange(_ size: CGSize) {
        guard abs(size.width - previousContentSize.width) > 0.01 || abs(size.height - previousContentSize.height) > 0.01 else { return } // guess
        previousContentSize = size
        let sections = dataSource?.snapshot().sectionIdentifiers ?? []
        if let history = sections.firstIndex(of: .history),
           let footer = collectionView.collectionViewLayout.layoutAttributesForSupplementaryView(ofKind: _UICollectionViewListLayoutElementKindSectionFooter, at: IndexPath(item: 0, section: history)) {
            upNextSectionMinY = footer.frame.maxY
        } else {
            upNextSectionMinY = 0
        }
        upNextHeaderDidChange()
        updateContentInset(contentHeight: size.height, isInitial: false)
        scrollToUpNextIfNeeded()
    }

    // 0x1002d4288
    func upNextHeaderDidChange() {
        (collectionView.collectionViewLayout as? MusicNPNowPlayingQueueCompositionalLayout)?.upNextHeaderMaxY = upNextSectionMinY + headerHeight(for: .upNext)
        if !updateContext.isUpdating {
            let old = currentSection
            currentSection = Int(collectionView.contentOffset.y) < Int(upNextSectionMinY) ? 0 : 3
            sectionDidChange(from: old)
        }
        delegate?.queueDidScroll(offset: upNextSectionMinY - collectionView.contentOffset.y)
    }

    // 0x1002dc178
    func updateContentInset(contentHeight: CGFloat, isInitial: Bool) {
        var minY = upNextSectionMinY
        if needsEmptyState {
            minY += _emptyStateLabel?.frame.height ?? 0
        }
        var height = contentHeight
        if isInitial {
            previousContentSize = .zero
            height = minY + headerHeight(for: .upNext)
        }
        let safeBottom = collectionView.safeAreaInsets.bottom
        let total = height + bottomContentInset + safeBottom
        let extra = max(0, minY - (total - collectionView.frame.height))
        let bottom = bottomContentInset + extra + safeBottom
        let inset = UIEdgeInsets(top: 0, left: 0, bottom: bottom, right: 0)
        guard collectionView.contentInset != inset else { return }
        collectionView.contentInset = inset
        collectionView.scrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: bottomContentInset, right: 0)
    }

    // 0x1002dc6c8
    func scrollToUpNextIfNeeded() {
        guard let snapshot = dataSource?.snapshot() else { return }
        let historyIsEmpty = !snapshot.sectionIdentifiers.contains(.history) || snapshot.numberOfItems(inSection: .history) < 1
        guard !didScrollToUpNext, upNextSectionMinY > 0 || historyIsEmpty else { return }
        collectionView.setContentOffset(CGPoint(x: 0, y: upNextSectionMinY), animated: false)
        didScrollToUpNext = true
    }

    // 0x1002f8e1c
    @objc(_collectionView:indexPathOfReferenceItemToPreserveContentOffsetWithProposedReference:)
    func collectionView(_ collectionView: UICollectionView, indexPathOfReferenceItemToPreserveContentOffsetWithProposedReference proposed: NSIndexPath?) -> NSIndexPath? {
        nil
    }

    // 0x1002da85c
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !didAppearOnce {
            let old = currentSection
            currentSection = 3
            sectionDidChange(from: old)
            didAppearOnce = true
        }
    }

    // 0x1002dab94
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if isBeingDismissed {
            historyRequestController.endAutomaticResponseLoading()
        }
    }

    // 0x1002dac14
    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        updateContentInset(contentHeight: collectionView.contentSize.height, isInitial: false)
    }

    // 0x1002db734
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        scrollView.decelerationRate = .normal
        initialDraggingOffset = scrollView.contentOffset
        shouldPlayHapticFeedback = true
    }

    // 0x1002dc0e4
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        willEndDragging(scrollView, velocityY: velocity.y, target: targetContentOffset, originalTarget: targetContentOffset.pointee)
    }

    // 0x1002dbadc
    private func willEndDragging(_ scrollView: UIScrollView, velocityY: CGFloat, target: UnsafeMutablePointer<CGPoint>, originalTarget: CGPoint) {
        let minY = upNextSectionMinY
        let initialY = initialDraggingOffset.y
        let height = collectionView.frame.height
        let anchor = height < minY ? minY - height : 0
        let threshold = MusicNPNowPlayingQueueViewControllerValues.DAT_10142ef10
        var done = false
        if Self.greater(initialY, minY), !Self.equal(velocityY, 0), velocityY < 0 {
            let offsetY = scrollView.contentOffset.y
            if Self.less(offsetY, minY) {
                target.pointee.y = anchor
            } else if !Self.equal(target.pointee.y, minY), target.pointee.y < minY {
                target.pointee.y = minY
            }
            done = true
        }
        if !done, !Self.equal(initialY, minY), initialY < minY, !Self.equal(velocityY, 0), velocityY > 0 {
            if Self.greater(target.pointee.y + scrollView.frame.height, minY) {
                target.pointee.y = minY
            }
            done = true
        }
        if !done {
            let offsetY = scrollView.contentOffset.y
            if !Self.equal(offsetY, minY), offsetY < minY {
                let offsetY = scrollView.contentOffset.y
                if !Self.equal(offsetY, anchor), offsetY > anchor {
                    if Self.greater(initialY, minY) {
                        target.pointee.y = Self.greater(minY - target.pointee.y, threshold) ? anchor : minY
                    } else {
                        target.pointee.y = Self.greater(offsetY - anchor, threshold) ? minY : anchor
                    }
                }
            }
        }
        let playingHeader = wantsPlayingItemHeader ? headerHeight(for: .playing) : 0
        if Self.equal(originalTarget.x, target.pointee.x), Self.equal(originalTarget.y, target.pointee.y) {
            scrollView.decelerationRate = .fast
        } else if !Self.equal(target.pointee.y, minY), minY < target.pointee.y {
            let limit = playingHeader + minY
            if !Self.equal(target.pointee.y, limit), target.pointee.y < limit {
                target.pointee.y = playingHeader + minY
            }
        }
    }

    private static func equal(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }
    private static func greater(_ a: CGFloat, _ b: CGFloat) -> Bool { !equal(a, b) && a > b }
    private static func less(_ a: CGFloat, _ b: CGFloat) -> Bool { !equal(a, b) && a < b }

    // 0x1002db7d4
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        delegate?.queueDidScroll(offset: upNextSectionMinY - scrollView.contentOffset.y)
        if !updateContext.isUpdating {
            let old = currentSection
            currentSection = Int(collectionView.contentOffset.y) < Int(upNextSectionMinY) ? 0 : 3
            sectionDidChange(from: old)
        }
        let distance: CGFloat
        if upNextSectionMinY <= initialDraggingOffset.y {
            distance = upNextSectionMinY - scrollView.contentOffset.y
        } else {
            let anchor = collectionView.frame.height < upNextSectionMinY ? upNextSectionMinY - collectionView.frame.height : 0
            distance = scrollView.contentOffset.y - anchor
        }
        if distance >= MusicNPNowPlayingQueueViewControllerValues.DAT_10142ef10 {
            if shouldPlayHapticFeedback {
                feedbackGenerator.impactOccurred()
                shouldPlayHapticFeedback = false
            }
        } else if !shouldPlayHapticFeedback {
            shouldPlayHapticFeedback = true
        }
    }
}

extension MusicNPNowPlayingQueueViewController: MusicNPHistoryRequestControllerDelegate {
    // 0x1002f9238
    func requestController(_ controller: MusicNPHistoryRequestController, didLoad response: MusicNPHistoryResponse) {
        // 0x1002d3ea0
        guard isViewLoaded else {
            _historyResponse = response
            return
        }
        // 0x100301c54
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            _historyResponse = response
            guard let player = _playerResponse else { return }
            applySnapshot(queue: player.queue, position: player.queuePosition)
        }
    }
}
