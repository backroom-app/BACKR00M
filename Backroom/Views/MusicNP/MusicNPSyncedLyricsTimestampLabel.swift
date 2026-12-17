import UIKit

@MainActor
final class MusicNPSyncedLyricsTimestampLabel: UIView {
    var containerView: UIView = UIView()
    var label: UILabel = UILabel()
    var secondsFormatter: DateComponentsFormatter = DateComponentsFormatter()
    var minutesFormatter: DateComponentsFormatter = DateComponentsFormatter()
    var line: (any MusicNPSyncedLyricsLine)?
    var isInFocusedState: Bool = true

    static let focusedShadowOpacity: Float = 0.25

    override init(frame: CGRect) {
        super.init(frame: frame)
        secondsFormatter.zeroFormattingBehavior = .pad
        secondsFormatter.allowedUnits = [.minute, .second]
        label.font = UIFont.preferredFont(forTextStyle: .caption2)
        addSubview(containerView)
        containerView.addSubview(label)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 2.0, height: 8.0)
        updateBackground()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x100ee384c
    func updateBackground() {
        if isInFocusedState {
            containerView.backgroundColor = UIColor.white
        } else {
            containerView.backgroundColor = UIColor.systemFill
        }
        layer.shadowOpacity = isInFocusedState ? Self.focusedShadowOpacity : 0
    }

    // 0x100ee2b3c
    func updateText() {
        guard let line = line else {
            label.text = nil
            return
        }
        let time = line.startTime
        if time >= 60.0 {
            label.text = minutesFormatter.string(from: time)
        } else {
            var components = DateComponents()
            components.second = Int(time)
            label.text = secondsFormatter.string(from: components)
        }
    }
}
