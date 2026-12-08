import UIKit

final class SGRSettingsPreviewPlay: UIView {
    var _glyph: UIImageView!
    var _word: UILabel!
    var _glyphOnly: Bool = false
    var _rounded: Bool = false

    required init?(coder: NSCoder) { fatalError() }

    static var ain_x26: UIImage?

    func glyphOnly() -> Bool {
        return self._glyphOnly
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let x19 = self
        x19.isUserInteractionEnabled = false
        x19.backgroundColor = UIColor.white
        let d8 = frame.size.height * 0.5
        x19.layer.cornerRadius = d8
        x19.layer.cornerCurve = CALayerCornerCurve.continuous
        x19._word = UILabel()
        x19._word.font = UIFont.systemFont(ofSize: 17.0, weight: UIFont.Weight.semibold)
        x19.addSubview(x19._word)
    }

    @objc override func layoutSubviews() {
        super.layoutSubviews()
        let bounds = self.bounds
        var d10 = bounds.size.width
        var d8 = bounds.size.height
        var d9 = d8 * 0.5
        self.layer.cornerRadius = d9
        let target: UIView
        let d3: CGFloat
        if self.glyphOnly() {
            let rounded = self.rounded()
            let rounded115 = (d8 * 1.15).rounded(.toNearestOrAwayFromZero)
            d9 = rounded ? rounded115 : d8
            d10 = ((d10 - d9) * 0.5).rounded(.toNearestOrAwayFromZero)
            d8 = ((d8 - d9) * 0.5).rounded(.toNearestOrAwayFromZero)
            target = self._glyph
            d3 = d9
        } else {
            let x20: UILabel = self._word
            x20.sizeToFit()
            let wb1 = x20.bounds
            d9 = wb1.size.width.rounded(.up)
            var d0 = d9 + 42.0
            d0 = d0 + 20.0
            d0 = d10 - d0
            d0 = (d0 * 0.5).rounded(.toNearestOrAwayFromZero)
            d0 = max(d0, 0.0)
            d0 = d0 + 4.0
            let d1 = ((d8 + -44.0) * 0.5).rounded(.toNearestOrAwayFromZero)
            let glyph: UIImageView = self._glyph
            glyph.frame = CGRect(x: d0, y: d1, width: 44.0, height: 44.0)
            let gf = glyph.frame
            d10 = CGRectGetMaxX(gf) + -6.0
            let wb2 = x20.bounds
            d8 = ((d8 - wb2.size.height) * 0.5).rounded(.toNearestOrAwayFromZero)
            let wb3 = x20.bounds
            target = x20
            d3 = wb3.size.height
        }
        target.frame = CGRect(x: d10, y: d8, width: d9, height: d3)
    }

    func rounded() -> Bool {
        return self._rounded
    }

    func setContentColor(_ color: UIColor?) {
        let x20: UIImageView = self._glyph
        x20.tintColor = color
        self._word.textColor = color
    }

    func setFill(_ fill: UIColor?) {
        self.backgroundColor = fill
    }

    func setGlyphOnly(_ only: Bool) {
        self._glyphOnly = only
        self._word.isHidden = only
        self.sgr_takeGlyph()
    }

    func setRounded(_ rounded: Bool) {
        self._rounded = rounded
        self.sgr_takeGlyph()
    }

    func sgr_takeGlyph() {
        var imageSet = false
        if self.glyphOnly() {
            if self.rounded() {
                if let image = Self.ain_x26 {
                    self._glyph.image = image
                    imageSet = true
                }
            }
        }
        let contentModeRaw = imageSet ? 1 : 4
        self._glyph.contentMode = UIView.ContentMode(rawValue: contentModeRaw)!
        self.setNeedsLayout()
    }
}
