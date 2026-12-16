import UIKit

@MainActor
protocol MusicNPBottomScrubberSource: AnyObject {
    var automaticallyUpdates: Bool { get set }
    var effectiveElapsedFraction: Double? { get }
}

@MainActor
final class MusicNPNowPlayingBottomScrubber: UIControl {
    var trackingView: UIView
    var timeObserver: (any MusicNPBottomScrubberSource)?
    var makeTimeObserver: (() -> (any MusicNPBottomScrubberSource))?

    // 0x100926f6c
    override init(frame: CGRect) {
        trackingView = UIView()
        timeObserver = nil
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        backgroundColor = UIColor.clear
        trackingView.backgroundColor = UIColor { traitCollection in
            // 0x100927100
            if traitCollection.userInterfaceStyle == .dark {
                return UIColor(white: 1.0, alpha: 0.24)
            }
            return UIColor(white: 0.0, alpha: 0.25)
        }
        addSubview(trackingView)
    }

    convenience init() {
        self.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func ensureTimeObserver() -> (any MusicNPBottomScrubberSource)? {
        if timeObserver == nil { timeObserver = makeTimeObserver?() }
        return timeObserver
    }

    // 0x1009272c4
    override func layoutSubviews() {
        super.layoutSubviews()
        let observer = ensureTimeObserver()
        var remaining = 1.0
        if let elapsed = observer?.effectiveElapsedFraction {
            remaining = 1.0 - elapsed
        }
        let rect = CGRect(x: 0, y: 0, width: remaining * bounds.width, height: bounds.height)
        let flipped = effectiveUserInterfaceLayoutDirection == .rightToLeft
            ? CGRect(x: bounds.width - rect.maxX, y: rect.minY, width: rect.width, height: rect.height)
            : rect
        trackingView.frame = flipped
    }

    // 0x1009277f4
    override var intrinsicContentSize: CGSize {
        let scale = traitCollection.displayScale
        return CGSize(width: 1.0, height: scale <= 1.0 ? 3.0 : 2.5)
    }

    // 0x100927730
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        let observer = ensureTimeObserver()
        var updates = false
        if superview != nil {
            updates = alpha > 0.0 && !isHidden
        }
        observer?.automaticallyUpdates = updates
    }
}
