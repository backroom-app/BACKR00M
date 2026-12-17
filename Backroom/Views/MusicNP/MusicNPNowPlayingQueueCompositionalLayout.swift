import UIKit
import ObjectiveC

@MainActor
protocol MusicNPQueueLayoutSectionSource: AnyObject {
    func sectionIndex(forKind kind: Int) -> Int?
}

@MainActor
final class MusicNPNowPlayingQueueCompositionalLayout: UICollectionViewCompositionalLayout {

    nonisolated(unsafe) static let headerAtTopKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

    var upNextHeaderMaxY: CGFloat = 0
    weak var dataSource: (any MusicNPQueueLayoutSectionSource)?

    // 0x10060f088
    override func layoutAttributesForSupplementaryView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        let result = super.layoutAttributesForSupplementaryView(ofKind: elementKind, at: indexPath)
        if let result {
            pinHeader(result)
        }
        return result
    }

    // 0x10060f1f0
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard let superResult = super.layoutAttributesForElements(in: rect) else { return nil }
        var attributes = superResult
        guard let dataSource, let upNext = dataSource.sectionIndex(forKind: 5) else { return attributes }
        var found = false
        for attribute in attributes {
            if attribute.representedElementKind == _UICollectionViewListLayoutElementKindSectionHeader {
                found = attribute.indexPath.section == upNext || found
                pinHeader(attribute)
            }
        }
        if found { return attributes }
        if let header = layoutAttributesForSupplementaryView(ofKind: _UICollectionViewListLayoutElementKindSectionHeader, at: IndexPath(item: 0, section: upNext)) {
            header.zIndex = Int.max
            attributes.append(header)
        }
        return attributes
    }

    // 0x10060ea94
    func pinHeader(_ attributes: UICollectionViewLayoutAttributes) {
        guard let dataSource, let collectionView else { return }
        guard let upNext = dataSource.sectionIndex(forKind: 5) else { return }
        let section = attributes.indexPath.section
        let sectionFrame = frame(forSection: section)
        let isAtTop = attributes.frame.minY <= sectionFrame.minY
        objc_setAssociatedObject(attributes, Self.headerAtTopKey, NSNumber(value: isAtTop), .OBJC_ASSOCIATION_COPY_NONATOMIC)
        attributes.alpha = 1.0
        let bounds = collectionView.bounds
        if section == upNext && section >= 1 {
            let previousFrame = frame(forSection: section - 1)
            var skip = false
            if bounds.minY <= previousFrame.maxY {
                skip = bounds.minY <= attributes.frame.minY
            }
            if !skip {
                var frame = attributes.frame
                frame.origin.y = bounds.minY
                attributes.frame = frame
            }
            attributes.zIndex = Int.max
            return
        }
        if section > upNext {
            guard let upNextHeader = layoutAttributesForSupplementaryView(ofKind: _UICollectionViewListLayoutElementKindSectionHeader, at: IndexPath(item: 0, section: upNext)) else { return }
            let sectionFrame = frame(forSection: section)
            if attributes.frame.minY - bounds.minY < upNextHeader.frame.height {
                var frame = attributes.frame
                frame.origin.y = bounds.minY + upNextHeader.frame.height
                attributes.frame = frame
            }
            if sectionFrame.maxY < attributes.frame.maxY {
                var frame = attributes.frame
                frame.origin.y = sectionFrame.maxY - frame.height
                attributes.frame = frame
            }
        }
    }

    func frame(forSection section: Int) -> CGRect {
        guard let collectionView else { return .zero }
        var result = super.layoutAttributesForSupplementaryView(ofKind: _UICollectionViewListLayoutElementKindSectionHeader, at: IndexPath(item: 0, section: section))?.frame ?? .null
        let count = collectionView.numberOfItems(inSection: section)
        for item in 0..<count {
            if let itemFrame = super.layoutAttributesForItem(at: IndexPath(item: item, section: section))?.frame {
                result = result.union(itemFrame)
            }
        }
        return result.isNull ? .zero : result
    }
}
