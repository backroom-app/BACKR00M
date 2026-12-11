import UIKit

final class SGRMenuRow: UIControl {
    var _glyph: UIImageView!
    var _word: UILabel!
    var _pill: UIView!

    required init?(coder: NSCoder) { fatalError() }

    override init(frame: CGRect) {
        super.init(frame: frame)
        if self != nil {
            _glyph = UIImageView()
            _glyph.contentMode = UIView.ContentMode(rawValue: 1)!
            _glyph.tintColor = UIColor.white
            _glyph.isUserInteractionEnabled = false
            self.addSubview(_glyph)
            _word = UILabel()
            _word.textColor = UIColor.white
            let font = UIFont.preferredFont(forTextStyle: UIFont.TextStyle.body)
            let pointSize = font.pointSize
            _word.font = UIFont.systemFont(ofSize: pointSize, weight: UIFont.Weight.regular)
            _word.isUserInteractionEnabled = false
            self.addSubview(_word)
            self.isAccessibilityElement = true
            self.accessibilityTraits = UIAccessibilityTraits.button
            self.addTarget(self, action: #selector(sgr_down), for: UIControl.Event(rawValue: 1))
            self.addTarget(self, action: #selector(sgr_up), for: UIControl.Event(rawValue: 0x1c0))
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let selfBounds = self.bounds
        let selfWidth = selfBounds.size.width
        let selfHeight = selfBounds.size.height
        let glyphY = ((selfHeight + (-24.0)) * 0.5).rounded()
        _glyph.frame = CGRect(x: 16.0, y: glyphY, width: 24.0, height: 24.0)
        _word.sizeToFit()
        let wordBounds1 = _word.bounds
        let wordY = ((selfHeight - wordBounds1.size.height) * 0.5).rounded()
        let wordWidth = max((selfWidth + (-56.0)) + (-16.0), 0.0)
        let wordBounds2 = _word.bounds
        _word.frame = CGRect(x: 56.0, y: wordY, width: wordWidth, height: wordBounds2.size.height)
    }

    func pill() -> UIView? {
        return _pill
    }

    func setPill(_ pill: UIView?) {
        _pill = pill
    }

    @objc func sgr_down() {
        self.backgroundColor = UIColor(white: 1.0, alpha: 0.1)
    }

    @objc func sgr_up() {
        self.backgroundColor = UIColor.clear
    }

    @objc func showWord(_ word: NSString, symbol: NSString) {
        let isSame = (_word.text as NSString?)?.isEqual(to: word as String) ?? false
        if !isSame {
            _word.text = word as String
            self.accessibilityLabel = word as String
        }
        if _glyph.image == nil {
            _glyph.image = UIImage.icon(systemName: symbol as String)
        }
    }
}
