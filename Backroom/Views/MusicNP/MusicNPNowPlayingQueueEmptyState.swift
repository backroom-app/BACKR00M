import UIKit

@MainActor
protocol MusicNPQueueEmptyStateSource: AnyObject {
    var emptyStateAttributedText: NSAttributedString { get }
    var emptyStateAccessibilityText: String { get }
    var emptyStateHeaderSpacing: CGFloat { get }
    var upNextSectionMinY: CGFloat { get }
    var traitBoolIsSet: Bool { get }
    var queueView: UIView { get }
    var queueCollectionView: UICollectionView { get }
    var layoutSectionSource: (any MusicNPQueueLayoutSectionSource)? { get }
    func sectionKindDidChangeContentSize()
}

@MainActor
final class MusicNPNowPlayingQueueEmptyStateLabel: UILabel {

    // 0x1002d56f0
    init(source: any MusicNPQueueEmptyStateSource) {
        super.init(frame: .zero)
        attributedText = source.emptyStateAttributedText
        accessibilityLabel = source.emptyStateAccessibilityText.replacingOccurrences(of: "{{symbol}}", with: "")
        numberOfLines = 0
        textColor = UIColor.white.withAlphaComponent(0.45)
        layer.compositingFilter = "plusL"
        textAlignment = .center
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1002dadf0
    func layoutEmptyState(source: any MusicNPQueueEmptyStateSource, sizesToFit: Bool) {
        attributedText = source.emptyStateAttributedText
        accessibilityLabel = source.emptyStateAccessibilityText.replacingOccurrences(of: "{{symbol}}", with: "")
        let view = source.queueView
        let area = view.bounds.inset(by: UIEdgeInsets(top: 0, left: view.layoutMargins.left, bottom: 0, right: view.layoutMargins.right))
        let scale = view.traitCollection.displayScale
        var size = frame.size
        if sizesToFit {
            size = sizeThatFits(CGSize(width: area.width, height: .greatestFiniteMagnitude))
        }
        var centered = CGRect(origin: .zero, size: size)
        centered.origin.x = area.minX + ((area.width - size.width) / 2 * scale).rounded() / scale
        centered.origin.y = area.minY + ((area.height - size.height) / 2 * scale).rounded() / scale
        let collectionView = source.queueCollectionView
        if let layoutSource = source.layoutSectionSource,
           let section = layoutSource.sectionIndex(forKind: source.traitBoolIsSet ? 3 : 5),
           let header = collectionView.collectionViewLayout.layoutAttributesForSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, at: IndexPath(item: 0, section: section)) {
            let delta = source.upNextSectionMinY - collectionView.contentOffset.y
            let proposedY = delta >= 0 ? centered.origin.y : centered.origin.y + delta
            let headerFrame = view.convert(header.frame, from: collectionView)
            var y = headerFrame.maxY + source.emptyStateHeaderSpacing
            if y < proposedY { y = proposedY }
            frame = CGRect(x: centered.origin.x, y: y, width: size.width, height: size.height)
        }
        _ = collectionView.contentSize
        source.sectionKindDidChangeContentSize()
    }
}

@MainActor
final class MusicNPNowPlayingQueueAutoPlayBackgroundView: UICollectionReusableView {

    var backgroundView: UIView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundView.frame = bounds
        backgroundView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(backgroundView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1002e1510
    func updateVisibility(queueIsEmpty: Bool, traitValue: UInt8) {
        if queueIsEmpty {
            backgroundView.isHidden = true
        } else {
            backgroundView.isHidden = (traitValue & 0xfe) == 2
        }
    }
}
