import CoreText
import QuartzCore

struct MusicNPLyricsSyllable: Equatable {
    let startTime: Double
    let endTime: Double
    let text: String
    let range: NSRange
    let wordLength: Int
}

extension MusicNPSyncedLyricsLineLayer {
    @MainActor
    final class Syllable {
        final class SyllableLayer: MusicNPPartialRunLayer {}

        let correspondingLyricSyllable: MusicNPLyricsSyllable
        let text: String
        let glyphs: [Glyph]
        let range: NSRange
        let run: CTRun
        let textPosition: CGPoint
        var startTime: Double
        var endTime: Double
        var frame: CGRect
        var layer: SyllableLayer?
        var xOffset: CGFloat = 0
        var originalFrame: CGRect
        // 0x100e7ad4c
        var animationStatus: MusicNPLyricsAnimationStatus = .initialState

        init(correspondingLyricSyllable: MusicNPLyricsSyllable, text: String, glyphs: [Glyph], range: NSRange, run: CTRun, textPosition: CGPoint, startTime: Double, endTime: Double, frame: CGRect) {
            self.correspondingLyricSyllable = correspondingLyricSyllable
            self.text = text
            self.glyphs = glyphs
            self.range = range
            self.run = run
            self.textPosition = textPosition
            self.startTime = startTime
            self.endTime = endTime
            self.frame = frame
            self.originalFrame = frame
        }

        // 0x100e8a5b0
        func makeLayer(specs: MusicNPLyricsSpecs, animator: MusicNPLayerPropertyAnimator?, frame newFrame: CGRect?) -> SyllableLayer {
            if let layer {
                guard let animator else {
                    layer.frame = newFrame ?? frame
                    return layer
                }
                // 0x100e64538
                animator.addAnimations(to: [layer]) {
                    // 0x100e8aafc
                    layer.frame = newFrame ?? self.frame
                }
                return layer
            }
            let created = SyllableLayer(run: run, range: range, textPosition: textPosition, displayScale: specs.metric08)
            created.contentsFormat = MusicNPSyncedLyricsLineLayer.Glyph.a8
            created.name = "SyllableLayer " + text
            created.frame = newFrame ?? frame
            layer = created
            return created
        }

        // 0x100e89e08
        func setAnimationState(isBefore: Bool, specs: MusicNPLyricsSpecs) {
            guard let layer else {
                return
            }
            switch animationStatus {
            case .initialState where isBefore, .finalState where !isBefore:
                return
            default:
                break
            }
            let animator: MusicNPLayerPropertyAnimator
            switch animationStatus {
            case .animating(let running?) where isBefore, .reverseAnimating(let running?) where !isBefore:
                running.stopAnimation(keepingPresentation: true)
                animator = running
            default:
                let settling = CASpringAnimation()
                settling.mass = 1
                settling.stiffness = 14
                settling.damping = 7
                let spring = MusicNPSyncedLyricsSpring(mass: 1, stiffness: 14, damping: 7, initialVelocity: 0, isEnabled: true, duration: settling.settlingDuration)
                animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [layer], animationCurve: .spring(spring))
            }
            animator.addAnimations {
                // 0x100e8ac88
                Self.applyAnimationState(to: layer, isBefore: isBefore, specs: specs)
            }
            animator.addCompletion { [weak self] in
                // 0x100e8ad08
                self?.animationStatus = isBefore ? .initialState : .finalState
            }
            animationStatus = isBefore ? .reverseAnimating(animator) : .animating(animator)
            animator.startAnimation(afterDelay: nil)
        }

        // 0x100e8a25c
        static func applyAnimationState(to layer: CALayer, isBefore: Bool, specs: MusicNPLyricsSpecs) {
            layer.setAffineTransform(isBefore ? .identity : CGAffineTransform(translationX: 0, y: -specs.metric2D0))
        }
    }

    @MainActor
    final class Glyph {
        static let a8 = PrivateSymbol.caContentsFormatA8.resolved({ CALayerContentsFormat(rawValue: $0.assumingMemoryBound(to: NSString.self).pointee as String) }, absent: .automatic)

        final class GlyphLayer: MusicNPPartialRunLayer {
            var currentAnimators: [MusicNPLayerPropertyAnimator] = []
        }

        let glyphIndex: Int
        let textPosition: CGPoint
        let run: CTRun
        let text: String
        var frame: CGRect
        var layer: GlyphLayer?
        var xOffset: CGFloat = 0
        var originalFrame: CGRect

        init(glyphIndex: Int, textPosition: CGPoint, run: CTRun, text: String, frame: CGRect) {
            self.glyphIndex = glyphIndex
            self.textPosition = textPosition
            self.run = run
            self.text = text
            self.frame = frame
            self.originalFrame = frame
        }

        // 0x100e68164
        func makeLayer(specs: MusicNPLyricsSpecs, animator: MusicNPLayerPropertyAnimator?) -> GlyphLayer {
            if let layer {
                guard let animator else {
                    layer.frame = frame
                    return layer
                }
                animator.addAnimations(to: [layer]) {
                    // 0x100e695e0
                    layer.frame = self.frame
                }
                return layer
            }
            let created = GlyphLayer(run: run, range: NSRange(location: glyphIndex, length: 1), textPosition: textPosition, displayScale: specs.metric08)
            created.currentAnimators = []
            created.contentsFormat = MusicNPSyncedLyricsLineLayer.Glyph.a8
            created.name = "GlyphLayer " + text
            created.frame = frame
            layer = created
            return created
        }
    }
}
