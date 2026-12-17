import UIKit

@MainActor
final class MusicNPNowPlayingAttributionView: UIView {
    static let DAT_1014369f8: CGFloat = 4
    static let DAT_101436a08: CGFloat = 10
    static let DAT_101436a18: CGFloat = 5

    var displayName: String?
    var artwork: UIImage?
    var artworkCachingReference = NSObject() // guess

    private var __lazy_storage___backgroundView: UIView?
    private var __lazy_storage___artworkView: UIImageView?
    private var __lazy_storage___displayNameLabel: UILabel?

    var backgroundView: UIView {
        if let view = __lazy_storage___backgroundView { return view }
        let view = Self.makeBackgroundView(self)
        __lazy_storage___backgroundView = view
        return view
    }

    var artworkView: UIImageView {
        if let view = __lazy_storage___artworkView { return view }
        let view = UIImageView() // guess
        view.contentMode = .scaleAspectFill // guess
        view.clipsToBounds = true // guess
        __lazy_storage___artworkView = view
        return view
    }

    var displayNameLabel: UILabel {
        if let label = __lazy_storage___displayNameLabel { return label }
        let label = Self.makeDisplayNameLabel()
        __lazy_storage___displayNameLabel = label
        return label
    }

    // 0x10048428c
    static func makeBackgroundView(_ owner: UIView) -> UIView {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        view.layer.borderWidth = 1.0 / owner.traitCollection.displayScale
        view.layer.borderColor = UIColor.white.withAlphaComponent(0.04).cgColor
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.02).cgColor
        view.layer.setValue(true, forKey: "shadowPathIsBounds")
        return view
    }

    // 0x1004845c0
    static func makeDisplayNameLabel() -> UILabel {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .caption1, weight: .semibold)
        label.setContentHuggingPriority(UILayoutPriority(1000), for: .vertical)
        label.adjustsFontForContentSizeCategory = true
        label.maximumContentSizeCategory = .extraExtraExtraLarge
        return label
    }

    // 0x10048467c
    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(backgroundView)
        addSubview(artworkView)
        addSubview(displayNameLabel)
    }

    required init?(coder: NSCoder) { nil }

    // 0x100484854
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let inset = Self.DAT_1014369f8
        let height = size.height - (inset + inset)
        let width = size.width - (height - Self.DAT_101436a08)
        let label = displayNameLabel.sizeThatFits(CGSize(width: width, height: size.height))
        return CGSize(
            width: Self.DAT_101436a08 + label.width + inset + height + Self.DAT_101436a18,
            height: size.height
        )
    }

    // 0x1004849b8
    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundView.frame = bounds
        let inset = Self.DAT_1014369f8
        let side = frame.height - (inset + inset)
        artworkView.frame = CGRect(x: inset, y: inset, width: side, height: side)
        let available = frame.width - artworkView.frame.maxX - Self.DAT_101436a08
        let label = displayNameLabel.sizeThatFits(CGSize(width: available, height: frame.height))
        displayNameLabel.frame = CGRect(
            x: artworkView.frame.maxX + Self.DAT_101436a18,
            y: (frame.height - label.height) * 0.5,
            width: label.width,
            height: label.height
        )
        cornerConfiguration = .capsule()
    }
}
