import UIKit

@MainActor
final class MusicNPNowPlayingBottomScrubber: UIControl {
    var trackingView: UIView
    var lazyStorageTimeObserver: MusicNPPlaybackTimeObserver?

    // 0x100926f6c
    override init(frame: CGRect) {
        trackingView = UIView()
        lazyStorageTimeObserver = nil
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

    // 0x100927224
    var timeObserver: MusicNPPlaybackTimeObserver {
        if let observer = lazyStorageTimeObserver { return observer }
        let observer = MusicNPPlaybackTimeObserver(name: "Bottom Player Scrubber", view: self)
        lazyStorageTimeObserver = observer
        return observer
    }

    // 0x1009272c4
    override func layoutSubviews() {
        super.layoutSubviews()
        var remaining = 1.0
        if let elapsed = timeObserver.effectiveElapsedTime {
            remaining = 1.0 - elapsed
        }
        let rect = CGRect(x: 0, y: 0, width: remaining * bounds.width, height: bounds.height)
        let flipped = effectiveUserInterfaceLayoutDirection == .rightToLeft
            ? CGRect(x: bounds.width - rect.maxX, y: rect.minY, width: rect.width, height: rect.height)
            : rect
        trackingView.frame = flipped
    }

    // 0x1009274d8
    override var isHidden: Bool {
        didSet {
            if oldValue != super.isHidden {
                updateTimeObserverAutomaticallyUpdates()
            }
        }
    }

    // 0x100927668
    override var alpha: CGFloat {
        didSet {
            if oldValue != super.alpha {
                updateTimeObserverAutomaticallyUpdates()
            }
        }
    }

    // 0x1009277f4
    override var intrinsicContentSize: CGSize {
        let scale = traitCollection.displayScale
        return CGSize(width: 1.0, height: scale <= 1.0 ? 3.0 : 2.5)
    }

    // 0x100927730
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        updateTimeObserverAutomaticallyUpdates()
    }

    // 0x100927730
    func updateTimeObserverAutomaticallyUpdates() {
        let observer = timeObserver
        var updates = false
        if superview != nil {
            updates = super.alpha > 0.0 && !super.isHidden
        }
        observer.automaticallyUpdates = updates
    }
}
