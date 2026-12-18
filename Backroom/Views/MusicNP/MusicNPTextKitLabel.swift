import UIKit

@MainActor
final class MusicNPTextKitLabel: MusicNPNoAnimationLayer {
    nonisolated(unsafe) var textKitManager: MusicNPLyricsTextKitManager
    nonisolated(unsafe) var isUpdatingText = false
    nonisolated(unsafe) var textContainsExcessiveHeightCharacters = false
    nonisolated(unsafe) var attributedText: NSAttributedString? {
        // 0x100ea4a6c
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.attributedTextDidChange() }
        }
    }
    nonisolated(unsafe) var text: String? {
        // 0x100ea4b18
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.textDidChange() }
        }
    }
    nonisolated(unsafe) var textColor: CGColor? {
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.updateText() }
        }
    }
    nonisolated(unsafe) var textAlignment: NSTextAlignment = .natural {
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.updateText() }
        }
    }
    nonisolated(unsafe) var font: CTFont? {
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.updateText() }
        }
    }
    nonisolated(unsafe) var language: Locale.Language? {
        didSet {
            nonisolated(unsafe) let layer = self
            MainActor.assumeIsolated { layer.updateText() }
        }
    }

    // 0x100ea4ba0
    override init() {
        textKitManager = MainActor.assumeIsolated { MusicNPLyricsTextKitManager(text: NSAttributedString(), size: .zero) } // 0x100ea4ba0
        super.init()
        needsDisplayOnBoundsChange = true
    }

    // 0x100ea4d0c
    override init(layer: Any) {
        textKitManager = MainActor.assumeIsolated { MusicNPLyricsTextKitManager(text: NSAttributedString(), size: .zero) } // 0x100ea4d0c
        super.init(layer: layer)
    }

    // 0x100ea6798
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func attributedTextDidChange() {
        if isUpdatingText {
            return
        }
        isUpdatingText = true
        text = nil
        updateText()
        isUpdatingText = false
    }

    func textDidChange() {
        if isUpdatingText {
            return
        }
        isUpdatingText = true
        attributedText = nil
        updateText()
        isUpdatingText = false
    }

    // 0x100ea5394
    func updateText() {
        if let attributedText {
            let mutable = NSMutableAttributedString(attributedString: attributedText)
            mutable.enumerateAttributes(in: NSRange(location: 0, length: mutable.length), options: []) { attributes, range, _ in
                self.fillAttributes(attributes, range: range, in: mutable) // 0x100ea5c9c
            }
            textContainsExcessiveHeightCharacters = MusicNPTrackTitleStackViewLabel.containsExcessiveHeightCharacters(mutable.string)
            textKitManager.update(with: mutable)
            setNeedsDisplay()
            return
        }
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = textAlignment
        paragraph.lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: 3)
        var attributes: [NSAttributedString.Key: Any] = [.paragraphStyle: paragraph]
        if let textColor {
            attributes[.foregroundColor] = textColor
        }
        if let font {
            attributes[.font] = font
            if let text {
                textContainsExcessiveHeightCharacters = MusicNPTrackTitleStackViewLabel.containsExcessiveHeightCharacters(text)
                if textContainsExcessiveHeightCharacters {
                    var left: CGFloat = 0
                    var top: CGFloat = 0
                    var right: CGFloat = 0
                    var bottom: CGFloat = 0
                    _ = MusicNPPrivateUIKit.fontGetLanguageAwareOutsets(font, &left, &top, &right, &bottom)
                    paragraph.lineSpacing += top + bottom
                }
            } else {
                textContainsExcessiveHeightCharacters = false
            }
        }
        if let language {
            attributes[.languageIdentifier] = language.languageCode?.identifier ?? ""
        }
        textKitManager.update(with: NSAttributedString(string: text ?? "", attributes: attributes))
        setNeedsDisplay()
    }

    // 0x100ea5c9c
    func fillAttributes(_ existing: [NSAttributedString.Key: Any], range: NSRange, in mutable: NSMutableAttributedString) {
        var attributes = existing
        if attributes[.foregroundColor] == nil {
            attributes[.foregroundColor] = textColor ?? CGColor(red: 1, green: 1, blue: 1, alpha: 1)
        }
        if attributes[.languageIdentifier] == nil, let language {
            attributes[.languageIdentifier] = language.languageCode?.identifier ?? ""
        }
        if attributes[.paragraphStyle] == nil {
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = textAlignment
            attributes[.paragraphStyle] = paragraph
        }
        mutable.setAttributes(attributes, range: range)
    }

    // 0x100ea532c
    override func draw(in ctx: CGContext) {
        nonisolated(unsafe) let layer = self
        nonisolated(unsafe) let context = ctx
        MainActor.assumeIsolated { layer.drawOnMain(in: context) }
    }

    // 0x100ea5168
    func drawOnMain(in ctx: CGContext) {
        super.draw(in: ctx)
        if textKitManager.container.size.width != bounds.width {
            textKitManager.update(with: bounds.size)
        }
        for fragment in textKitManager.fragments {
            fragment.draw(at: fragment.layoutFragmentFrame.origin, in: ctx)
        }
    }

    // 0x100ea6224
    override func copy() -> Any {
        nonisolated(unsafe) let layer = self
        nonisolated(unsafe) var result: Any = self
        MainActor.assumeIsolated { result = layer.copyLabel() }
        return result
    }

    func copyLabel() -> MusicNPTextKitLabel {
        let label = MusicNPTextKitLabel()
        label.frame = frame
        if let attributedText {
            label.attributedText = attributedText
        } else if let text {
            label.text = text
        }
        label.textColor = textColor
        label.textAlignment = textAlignment
        label.font = font
        label.language = language
        return label
    }
}
