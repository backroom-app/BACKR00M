import CoreText
import QuartzCore

class MusicNPPartialRunLayer: CALayer {
    let run: CTRun
    let range: NSRange
    var textPosition: CGPoint
    var offset: CGFloat = 0

    // 0x100e064c8
    init(run: CTRun, range: NSRange, textPosition: CGPoint, displayScale: CGFloat) {
        self.run = run
        self.range = range
        self.textPosition = textPosition
        super.init()
        needsDisplayOnBoundsChange = true
        contentsScale = displayScale
        isOpaque = false
    }

    // 0x100e0667c
    override init(layer: Any) {
        guard let other = layer as? Self else {
            fatalError("Can't initialize with different type of layer \(layer)")
        }
        run = other.run
        range = other.range
        textPosition = other.textPosition
        super.init(layer: layer)
    }

    // 0x100e06890
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100e06960
    override func action(forKey event: String) -> (any CAAction)? {
        nil
    }

    // 0x100e06968
    override func draw(in ctx: CGContext) {
        super.draw(in: ctx)
        ctx.setFillColor(CGColor(gray: 1, alpha: 1))
        ctx.textMatrix = CGAffineTransform(translationX: textPosition.x, y: frame.height + textPosition.y)
            .scaledBy(x: 1, y: -1)
        CTRunDraw(run, ctx, CFRange(location: range.location, length: range.length))
    }
}
