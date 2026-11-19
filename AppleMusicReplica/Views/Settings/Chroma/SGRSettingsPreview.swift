import UIKit

class SGRSettingsPreview: UIView {
    var _cardHeight: Double = 0
    var _screenHeight: Double = 0
    var _keys: NSArray!
    var _values: NSDictionary!
    var _changed: Any!
    var _shown: Bool = false
    var _readPending: Bool = false
    var _screen: UIView!
    var _pinFocus: Double = 0
    var _ring: UIView!
    var _ringTurn: UInt64 = 0

    required init?(coder: NSCoder) { fatalError() }

    init?(cardHeight: Double, screenHeight: Double, background: UIColor?) {
        super.init(frame: CGRect(x: 0, y: 0, width: 357.78000000000003, height: cardHeight))
        self._cardHeight = cardHeight
        self._screenHeight = screenHeight
        self.backgroundColor = background
        self.clipsToBounds = true
        self.isUserInteractionEnabled = false
        self.overrideUserInterfaceStyle = UIUserInterfaceStyle(rawValue: 2)!
        self._screen = UIView(frame: CGRect(x: 0, y: 0, width: 402.0, height: screenHeight))
        self._screen.backgroundColor = background
        self._screen.clipsToBounds = true
        self._screen.layer.anchorPoint = CGPoint.zero
        self.addSubview(self._screen)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func scale() -> Double {
        let w = self.bounds.size.width
        let q = w / 402.0
        return w > 0 ? q : 1.0
    }

    func shownScreenHeight() -> Double {
        let cardHeight = self._cardHeight
        let s = self.scale()
        return cardHeight / s
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let s = self.scale()
        let screenHeight = self._screenHeight
        self._screen.bounds = CGRect(x: 0, y: 0, width: 402.0, height: screenHeight)
        self._screen.layer.position = CGPoint.zero
        self._screen.transform = CGAffineTransform(scaleX: s, y: s)
    }

    func screen() -> UIView? {
        return self._screen
    }

    func pinFocus() -> Double {
        return self._pinFocus
    }

    func setPinFocus(_ focus: Double) {
        self._pinFocus = focus
    }

    func ring() -> UIView? {
        return self._ring
    }

    func ringTurn() -> UInt64 {
        return self._ringTurn
    }


    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        guard let sv = self.superview, sv.clipsToBounds else { return }
        guard sv.layer.cornerRadius > 0 else { return }
        sv.layer.borderWidth = 1.0
        let color = UIColor(red: 0.1803921568627451, green: 0.1803921568627451, blue: 0.19215686274509805, alpha: 1.0)
        sv.layer.borderColor = color.cgColor
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard self.window != nil else { return }
        if !self._shown {
            self._shown = true
            self.firstShown()
        }
    }

    func firstShown() {
    }

    @objc func ringOff() {
        _ringTurn += 1
        let ring = _ring
        UIView.animate(withDuration: 0.15, animations: {
            ring?.alpha = 0
        })
    }

    @objc func ringSoon(_ soon: @escaping () -> CGRect, in `in`: UIView) {
        ringOff()
        let oldTurn = _ringTurn
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + .nanoseconds(350000000)) { [weak self, weak `in`] in
            guard let self = self, let `in` = `in` else { return }
            guard self._ringTurn == oldTurn else { return }
            let rect = soon()
            if rect.isNull { return }
            if rect.height < 12.0 { return }
            if _ring == nil {
                _ring = UIView()
                _ring!.isUserInteractionEnabled = false
                _ring!.layer.borderWidth = 4.0
                _ring!.layer.cornerRadius = 18.0
                _ring!.layer.cornerCurve = CALayerCornerCurve.continuous
            }
            let ring = _ring!
            ring.layer.removeAllAnimations()
            ring.layer.borderColor = UIColor(ModSettings.shared.accentColor).cgColor
            ring.frame = rect
            ring.alpha = 0
            `in`.addSubview(ring)
            UIView.animate(withDuration: 0.2, animations: {
                ring.alpha = 1
            }, completion: { _ in
                UIView.animate(withDuration: 0.45, delay: 1.6, options: UIView.AnimationOptions(rawValue: 4), animations: {
                    if self._ringTurn == oldTurn {
                        ring.alpha = 0
                    }
                }, completion: nil)
            })
        }
    }


    @objc(watchKeys:changed:)
    func watchKeys(_ keys: NSArray, changed: Any) {
        _keys = NSArray(array: keys as [AnyObject])
        _values = readDefaults(for: keys)
        _changed = changed
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(defaultsChanged),
            name: UserDefaults.didChangeNotification,
            object: nil
        )
    }

    @objc func defaultsChanged() {
        DispatchQueue.main.async {
            if self._readPending { return }
            self._readPending = true
            DispatchQueue.main.async {
                self._readPending = false
                self.readKeys()
            }
        }
    }

    func readKeys() {
        let newValues = readDefaults(for: _keys)
        var changedKey: Any? = nil
        for key in _keys {
            let newValue = newValues[key]
            let oldValue = _values[key]
            let isEqual = (newValue as AnyObject?)?.isEqual(oldValue) ?? false
            if !isEqual {
                changedKey = key
            }
        }
        _values = newValues
        if let changedKey = changedKey {
            (_changed as? (Any) -> Void)?(changedKey)
        }
    }

    private func readDefaults(for keys: NSArray) -> NSMutableDictionary {
        let values = NSMutableDictionary()
        for case let key as String in keys {
            values[key] = UserDefaults.standard.object(forKey: key) ?? NSNull()
        }
        return values
    }
}
