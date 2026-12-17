import UIKit

@MainActor
final class MusicNPNowPlayingQueueFooterView: UICollectionReusableView {
    let separator: UIView
    var _topPaddingConstraint: NSLayoutConstraint?
    var _bottomPaddingConstraint: NSLayoutConstraint?

    // 0x100454740
    var topPaddingConstraint: NSLayoutConstraint {
        if let _topPaddingConstraint {
            return _topPaddingConstraint
        }
        let constraint = separator.topAnchor.constraint(equalTo: topAnchor)
        _topPaddingConstraint = constraint
        return constraint
    }

    // 0x1004547f4
    var bottomPaddingConstraint: NSLayoutConstraint {
        if let _bottomPaddingConstraint {
            return _bottomPaddingConstraint
        }
        let constraint = separator.bottomAnchor.constraint(equalTo: bottomAnchor)
        constraint.priority = UILayoutPriority(750.0)
        _bottomPaddingConstraint = constraint
        return constraint
    }

    // 0x1004542a0
    override init(frame: CGRect) {
        _topPaddingConstraint = nil
        _bottomPaddingConstraint = nil
        separator = UIView()
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.backgroundColor = MusicNPQueueValues.source!.DAT_1014d2db0
        super.init(frame: frame)
        addSubview(separator)
        NSLayoutConstraint.activate([
            topPaddingConstraint,
            bottomPaddingConstraint,
            separator.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1.0 / traitCollection.displayScale),
        ])
        let highlight = MusicNPQueueValues.source!.trait_10131a360(traitCollection)
        separator.layer.compositingFilter = highlight ? "plusL" : nil
        registerForTraitChanges([MusicNPQueueValues.source!.traitDefinition_10131a360]) { (self: MusicNPNowPlayingQueueFooterView, _) in
            let highlight = MusicNPQueueValues.source!.trait_10131a360(self.traitCollection)
            self.separator.layer.compositingFilter = highlight ? "plusL" : nil
        }
    }

    // 0x1004546cc
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

@MainActor
final class MusicNPNowPlayingQueueAutoPlayBackgroundView: UICollectionReusableView {
    static let reuseIdentifier = "AutoPlayBackgroundView"

    let backgroundView: MusicNPQueueGradientView

    // 0x100453dfc
    override init(frame: CGRect) {
        backgroundView = MusicNPQueueGradientView()
        backgroundView.configureVertical(colors: [UIColor.black.withAlphaComponent(0.1), UIColor.black.withAlphaComponent(0)])
        super.init(frame: frame)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(backgroundView)
        let height = backgroundView.heightAnchor.constraint(equalToConstant: 150.0)
        height.priority = UILayoutPriority(750.0)
        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            height,
            backgroundView.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor),
        ])
    }

    // 0x1004541e4
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

@MainActor
final class MusicNPNowPlayingQueuePlayingHeaderView: UICollectionReusableView {
    var didUpdateAttributes: (() -> Void)?
    let footer: MusicNPNowPlayingQueueFooterView

    // 0x100452080
    override init(frame: CGRect) {
        didUpdateAttributes = nil
        footer = MusicNPNowPlayingQueueFooterView(frame: .zero)
        footer.layoutMargins = .zero
        super.init(frame: frame)
        addSubview(footer)
        footer.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            footer.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor),
            footer.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            footer.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
        ])
    }

    // 0x1004520a4
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100452110
    func updateFooterSeparator(_ footer: MusicNPNowPlayingQueueFooterView) {
        let flag = MusicNPQueueValues.source!.trait_10131a380(traitCollection)
        footer.separator.isHidden = !flag
    }
}
