import UIKit

@MainActor
final class MusicNPLyricsTextKitManager {
    struct LineWithFrame {
        let line: NSTextLineFragment
        let frame: CGRect
        let range: NSRange
    }

    let layoutManager: NSTextLayoutManager
    let contentStorage: NSTextContentStorage
    let container: NSTextContainer
    var fragments: [NSTextLayoutFragment]

    // 0x100e2c79c
    init(text: NSAttributedString, size: CGSize) {
        fragments = []
        let layoutManager = NSTextLayoutManager()
        layoutManager.usesFontLeading = false
        layoutManager.setValue(true, forKey: "requiresCTLineRef")
        self.layoutManager = layoutManager
        let contentStorage = NSTextContentStorage()
        contentStorage.attributedString = text
        contentStorage.addTextLayoutManager(layoutManager)
        self.contentStorage = contentStorage
        let container = NSTextContainer(size: CGSize(width: size.width, height: 0))
        container.lineFragmentPadding = 0
        layoutManager.textContainer = container
        self.container = container
        enumerateFragments()
    }

    // 0x100e2c9f0
    private func enumerateFragments() {
        layoutManager.enumerateTextLayoutFragments(from: nil, options: .ensuresLayout) { fragment in
            self.fragments.append(fragment)
            return true
        }
    }

    // 0x100e2ca94
    func update(with attributedString: NSAttributedString) {
        contentStorage.attributedString = attributedString
        layoutManager.invalidateLayout(for: layoutManager.documentRange)
        fragments = []
        enumerateFragments()
    }

    // 0x100e2cc20
    func update(with size: CGSize) {
        container.size.width = size.width
        layoutManager.invalidateLayout(for: layoutManager.documentRange)
        fragments = []
        enumerateFragments()
    }

    // 0x100e2cde0
    func linesWithFrames() -> [LineWithFrame] {
        var result: [LineWithFrame] = []
        for fragment in fragments {
            for line in fragment.textLineFragments {
                let typographicBounds = line.typographicBounds
                let bounds = Self.bounds(of: line, type: 2, options: 0)
                let height = typographicBounds.height
                let fragmentFrame = fragment.layoutFragmentFrame
                let characterRange = line.characterRange
                let location = characterRange.location + (Self.countableRange(of: fragment.rangeInElement)?.location ?? 0)
                let frame = CGRect(
                    x: typographicBounds.origin.x + fragmentFrame.origin.x,
                    y: typographicBounds.origin.y + fragmentFrame.origin.y - (bounds.height - height),
                    width: typographicBounds.width,
                    height: bounds.height
                )
                if frame.width > 0 {
                    result.append(LineWithFrame(line: line, frame: frame, range: NSRange(location: location, length: characterRange.length)))
                }
            }
        }
        return result
    }

    static func countableRange(of range: NSTextRange) -> NSRange? {
        guard let countable = NSClassFromString("NSCountableTextRange"), range.isKind(of: countable) else {
            return nil
        }
        return range.value(forKey: "range") as? NSRange
    }

    static func bounds(of line: NSTextLineFragment, type: Int, options: Int) -> CGRect {
        let selector = NSSelectorFromString("boundsWithType:options:")
        guard let method = class_getInstanceMethod(object_getClass(line), selector) else {
            return .zero
        }
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyObject, Selector, Int, Int) -> CGRect).self)
        return function(line, selector, type, options)
    }

    static func lineRef(of line: NSTextLineFragment) -> CTLine {
        let selector = NSSelectorFromString("lineRef")
        let method = class_getInstanceMethod(object_getClass(line), selector)!
        let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyObject, Selector) -> Unmanaged<CTLine>).self)
        return function(line, selector).takeUnretainedValue()
    }
}
