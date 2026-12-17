import UIKit

extension MusicNPSBSTextContentLayer.TextLayer {
    // 0x100e792e8
    func makeTranslationText(_ text: String) -> NSAttributedString {
        let font = transliteratedText == nil ? specs.title3Font : specs.calloutFont
        let color = specs.color1C0 ?? lineBackgroundColor
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: 3)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .languageIdentifier: translationLanguage?.languageCode?.identifier ?? "",
            .paragraphStyle: paragraph
        ]
        return NSAttributedString(string: text, attributes: attributes)
    }

    // 0x100e79904
    func updateTranslationLabel(width: CGFloat, force: Bool) {
        guard let container = textBuilder.textContainer,
              let translated = translatedText,
              translated.lowercased() != text.lowercased() else {
            pendingTranslationUpdate = .remove
            return
        }
        if let label = translationLabel, label.attributedText?.string == translated, !force {
            return
        }
        let label: MusicNPTextKitLabel
        if let existing = translationLabel {
            label = existing
        } else {
            label = MusicNPTextKitLabel()
            label.contentsScale = specs.metric08
            addSublayer(label)
            translationLabel = label
            pendingTranslationUpdate = .insert
        }
        let attributed = makeTranslationText(translated)
        let measured = attributed.boundingRect(with: CGSize(width: width, height: .infinity), options: .usesLineFragmentOrigin, context: nil)
        let y = container.frame.height + specs.metric128
        let frame = CGRect(x: 0, y: y, width: max(container.frame.width, measured.width), height: measured.height)
        if case .insert = pendingTranslationUpdate {
            label.attributedText = attributed
            label.frame = frame
        } else {
            pendingTranslationUpdate = .update(attributed, frame)
        }
    }

    // 0x100e71b08
    func applyTranslationLabelUpdate(_ update: TranslationLabelUpdate, animator: MusicNPLayerPropertyAnimator?) {
        guard let label = translationLabel else {
            return
        }
        switch update {
        case .remove:
            let move = MusicNPLayerPropertyAnimator(delay: 0, layers: [label], animationCurve: .spring(Self.settledSpring(stiffness: 130)))
            move.addAnimations {
                label.setAffineTransform(CGAffineTransform(translationX: 0, y: -20)) // 0x100e896f8
            }
            let fade = MusicNPLayerPropertyAnimator(delay: 0, layers: [label], animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.67, c2y: 1, duration: 0.14))
            fade.addAnimations {
                label.opacity = 0 // 0x100e89718
            }
            move.completionHandlers.append { [weak self] in
                label.removeFromSuperlayer() // 0x100e89724
                self?.translationLabel = nil
            }
            track(move)
            track(fade)
            move.startAnimation(afterDelay: nil)
            fade.startAnimation(afterDelay: nil)
        case .insert:
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            label.setAffineTransform(CGAffineTransform(translationX: 0, y: -20)) // 0x100e72a68
            label.opacity = 0
            CATransaction.commit()
            let move = MusicNPLayerPropertyAnimator(delay: 0, layers: [label], animationCurve: .spring(Self.settledSpring(stiffness: 150)))
            move.addAnimations {
                label.setAffineTransform(.identity) // 0x100e89774
            }
            let fade = MusicNPLayerPropertyAnimator(delay: 0, layers: [label], animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.67, c2y: 1, duration: 0.4))
            fade.addAnimations {
                label.opacity = 1 // 0x100e897ac
            }
            track(move)
            track(fade)
            move.startAnimation(afterDelay: nil)
            fade.startAnimation(afterDelay: nil)
        case .update(let attributed, let rect):
            guard let copy = label.copy() as? MusicNPTextKitLabel else {
                return
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            copy.frame = label.frame // 0x100e72ac8
            addSublayer(copy)
            label.opacity = 0
            label.attributedText = attributed
            label.frame = CGRect(origin: label.frame.origin, size: rect.size)
            CATransaction.commit()
            animator?.addAnimations(to: [copy, copy]) {
                copy.frame = CGRect(x: copy.frame.origin.x, y: rect.origin.y, width: copy.frame.width, height: copy.frame.height) // 0x100e89684
                label.frame = rect
            }
            let fadeOut = MusicNPLayerPropertyAnimator(delay: 0, layers: [copy], animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.67, c2y: 1, duration: 0.15))
            let fadeIn = MusicNPLayerPropertyAnimator(delay: 0, layers: [label], animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.67, c2y: 1, duration: 0.15))
            fadeOut.addAnimations {
                copy.opacity = 0 // 0x100e89718
            }
            fadeOut.completionHandlers.append {
                copy.removeFromSuperlayer() // 0x100e8963c
            }
            fadeIn.addAnimations {
                label.opacity = 1 // 0x100e897ac
            }
            track(fadeOut)
            track(fadeIn)
            fadeOut.startAnimation(afterDelay: nil)
            fadeIn.startAnimation(afterDelay: 0.1)
        }
    }

    static func settledSpring(stiffness: Double) -> MusicNPSyncedLyricsSpring {
        let settling = CASpringAnimation()
        settling.mass = 1
        settling.stiffness = stiffness
        settling.damping = 30
        return MusicNPSyncedLyricsSpring(mass: 1, stiffness: stiffness, damping: 30, initialVelocity: 0, isEnabled: true, duration: settling.settlingDuration)
    }
}
