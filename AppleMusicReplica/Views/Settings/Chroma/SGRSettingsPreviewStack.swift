import UIKit

final class SGRSettingsPreviewStack: NSObject {
    var _page: UIView?
    var _top: Double = 0
    var _parts: NSMutableArray?
    var _heights: NSMutableArray?


    init(page: UIView, top: Double) {
        super.init()
        _page = page
        _top = top
        _parts = NSMutableArray()
        _heights = NSMutableArray()
    }

    func setTop(_ top: Double) {
        _top = top
    }

    func addPart(_ part: UIView, height: @escaping () -> Double) {
        _parts.add(part)
        let heightCopy = height
        _heights.add(heightCopy)
        _page.addSubview(part)
    }

    func layoutFocus(_ focus: AnyObject, rest: Double, shown: Double, animated: Bool, also: Any) {
        let count = _parts.count
        let tops = NSMutableArray(capacity: count)
        let flags = NSMutableArray(capacity: count)
        var top = _top
        var focusTop: Double = -1.0
        var extra: Double
        if count > 0 {
            for i in 0..<count {
                let height = (_heights[i] as? () -> Double)?() ?? 0
                let part = _parts[i] as AnyObject
                if part === focus {
                    focusTop = top
                }
                tops.add(NSNumber(value: top))
                flags.add(NSNumber(value: Int32(height > 0 ? 1 : 0)))
                let clamped = height > 0 ? height : 0
                top += clamped
            }
            extra = max(rest - shown, 0)
            if focusTop >= 0 {
                var t = top - shown
                t = max(extra, t)
                t = min(focusTop, t)
                extra = max(extra, t)
            }
        } else {
            extra = max(rest - shown, 0)
        }
        let partsCopy = _parts.copy()
        let page = _page
        let animations: () -> Void = { }
        if animated {
            UIView.animate(withDuration: 0.7, delay: 0, usingSpringWithDamping: 1.0, initialSpringVelocity: 0, options: UIView.AnimationOptions(rawValue: 4), animations: animations, completion: nil)
        } else {
            animations()
        }
    }
}
