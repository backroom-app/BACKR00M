import QuartzCore
import Foundation

extension MusicNPSyncedLyricsLineLayer.Word {
    // 0x100e8b3c4
    func setCrossfadeProgress(time: Double) {
        guard let overlayLayer, let parameters = crossfadeAnimationParameters else {
            return
        }
        let syllables = correspondingLyricWord.syllables
        if let first = syllables.first {
            if time < first.startTime {
                overlayLayer.backgroundColor = parameters.defaultColor
                return
            }
        } else if time < 0 {
            overlayLayer.backgroundColor = parameters.defaultColor
            return
        }
        if let current = overlayLayer.backgroundColor, current == parameters.selectedColor {
            return
        }
        let duration = syllables.isEmpty ? 0 : syllables[syllables.count - 1].endTime - syllables[0].startTime
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [overlayLayer], animationCurve: .easeInOut(duration: duration))
        animator.addAnimations {
            // 0x100e8e40c
            overlayLayer.backgroundColor = parameters.selectedColor
        }
        animator.startAnimation(afterDelay: 0)
    }
}

extension MusicNPSyncedLyricsLineLayer.Word {
    // 0x100e8b74c
    func setEmphasisProgress(time: Double, specs: MusicNPLyricsSpecs) {
        let lyricSyllables = correspondingLyricWord.syllables
        let isBefore: Bool
        if let first = lyricSyllables.first {
            isBefore = time < first.startTime
        } else {
            isBefore = time < 0
        }
        if isBefore {
            if case .initialState = animationStatus {
                return
            }
            layer?.removeAllAnimations()
            deglowAnimator?.stopAnimation(keepingPresentation: false)
            deglowAnimator = nil
            fadeOutGlow()
            for glyph in syllables.flatMap(\.glyphs) {
                glyph.layer?.reset(to: glyph.frame)
            }
            animationStatus = .initialState
            return
        }
        guard case .initialState = animationStatus, case .factor(let factor) = correspondingLyricWord.emphasis else {
            return
        }
        let glyphs = syllables.flatMap(\.glyphs)
        let duration = lyricSyllables.isEmpty ? 0 : lyricSyllables[lyricSyllables.count - 1].endTime - lyricSyllables[0].startTime
        guard glyphs.count >= 1, duration > 0 else {
            return
        }
        animationStatus = .animating(nil)
        animateGlow(emphasis: factor, duration: duration, specs: specs)
        DispatchQueue.main.async {
            // 0x100e8e450
            self.scheduleDeglow(after: duration)
        }
        let stagger = min(duration / Double(glyphs.count) * 0.4, 0.4)
        let scale = specs.metric100 + factor * (specs.metric108 - specs.metric100)
        let spring = MusicNPSyncedLyricsSpring(dampingRatio: 1, response: min(duration, 3))
        let scaled = CGSize(width: frame.width * scale, height: frame.height * scale)
        let settleDelay = duration / (Double(glyphs.count) / 2)
        let heightLeft = frame.height - scaled.height
        let widthLeft = (frame.width - scaled.width) * 0.5
        for (offset, glyph) in glyphs.enumerated() {
            guard let glyphLayer = glyph.layer else {
                continue
            }
            let origin = glyph.frame.origin
            let lift = specs.metric2D0
            let y = (origin.y + (heightLeft + scale * origin.y)) * 0.25 - lift
            let x = (origin.x + (widthLeft + scale * origin.x)) * 0.5
            let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [glyphLayer], animationCurve: .spring(spring))
            animator.addAnimations {
                // 0x100e8e4dc, 0x100e68fe0
                glyphLayer.musicNPSetAnchorPoint(CGPoint(x: 0.5, y: 1.0), preservingFrame: true)
                var moved = glyphLayer.untransformedFrame
                moved.origin = CGPoint(x: x, y: y)
                glyphLayer.musicNPSetUntransformedFrame(moved)
                glyphLayer.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
            }
            animator.addCompletion { [weak glyphLayer] in
                // 0x100e8e55c, 0x100e694a8
                glyphLayer?.removeInactiveAnimators()
            }
            let delay = stagger * Double(offset + 1)
            animator.startAnimation(afterDelay: delay)
            glyphLayer.currentAnimators.append(animator)
            if let glyphLayer = glyph.layer {
                glyphLayer.animateEmphasis(spring: spring, x: origin.x, y: origin.y - lift, delay: settleDelay + delay)
            }
        }
    }

    // 0x100e8d6cc
    func fadeOutGlow() {
        guard let layer else {
            return
        }
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [layer], animationCurve: .spring(MusicNPSyncedLyricsSpring(dampingRatio: 1, response: 1.5)))
        animator.addAnimations {
            // 0x100e8eca4
            layer.shadowOpacity = 0
        }
        animator.startAnimation(afterDelay: 0)
    }

    // 0x100e8d904
    func animateGlow(emphasis factor: Double, duration: Double, specs: MusicNPLyricsSpecs) {
        guard let layer else {
            return
        }
        let opacity = Float(specs.metric240 + factor * (specs.metric248 - specs.metric240))
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [layer], animationCurve: .spring(MusicNPSyncedLyricsSpring(dampingRatio: 1, response: min(duration, 3))))
        animator.addAnimations {
            // 0x100e8ec7c
            layer.shadowOpacity = opacity
        }
        animator.startAnimation(afterDelay: 0)
    }

    // 0x100e8db6c
    func scheduleDeglow(after duration: Double) {
        guard let animator = makeDeglowAnimator(after: duration) else {
            return
        }
        animator.addCompletion {
            // 0x100e8ec24
            self.deglowDidFinish(animator)
        }
    }

    // 0x100e8e59c
    func makeDeglowAnimator(after duration: Double) -> MusicNPLayerPropertyAnimator? {
        guard let layer else {
            return nil
        }
        let settling = CASpringAnimation()
        settling.mass = 1
        settling.stiffness = 14
        settling.damping = 7
        let spring = MusicNPSyncedLyricsSpring(mass: 1, stiffness: 14, damping: 7, initialVelocity: 0, isEnabled: true, duration: settling.settlingDuration)
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [layer], animationCurve: .spring(spring))
        animator.addAnimations {
            // 0x100e8ec2c
            layer.shadowOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            // 0x100e8ec38
            animator.startAnimation(afterDelay: nil)
        }
        return animator
    }

    // 0x100e8dccc
    func deglowDidFinish(_ animator: MusicNPLayerPropertyAnimator) {
        if deglowAnimator === animator {
            deglowAnimator = nil
        }
        if case .initialState = animationStatus {
            return
        }
        animationStatus = .finalState
    }
}

@MainActor
extension MusicNPSyncedLyricsLineLayer.Glyph.GlyphLayer {
    // 0x100e68588
    func reset(to frame: CGRect) {
        for animator in currentAnimators {
            animator.stopAnimation(keepingPresentation: false)
        }
        removeInactiveAnimators()
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [self], animationCurve: .spring(MusicNPSyncedLyricsSpring(dampingRatio: 1, response: 1.5)))
        animator.addAnimations {
            // 0x100e696c0, 0x100e68bf4
            self.musicNPSetAnchorPoint(CGPoint(x: 0.5, y: 0.5), preservingFrame: true)
            self.setAffineTransform(.identity)
            self.musicNPSetUntransformedFrame(frame)
        }
        animator.startAnimation(afterDelay: 0)
    }

    // 0x100e68c90
    func removeInactiveAnimators() {
        currentAnimators.removeAll { $0.state == .inactive }
    }

    // 0x100e69088
    func animateEmphasis(spring: MusicNPSyncedLyricsSpring, x: CGFloat, y: CGFloat, delay: Double) {
        let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [self], animationCurve: .spring(spring))
        animator.addAnimations {
            // 0x100e69628, 0x100e69420
            self.musicNPSetAnchorPoint(CGPoint(x: 0.5, y: 0.5), preservingFrame: true)
            var moved = self.untransformedFrame
            moved.origin = CGPoint(x: x, y: y)
            self.musicNPSetUntransformedFrame(moved)
            self.setAffineTransform(.identity)
        }
        animator.addCompletion { [weak self] in
            // 0x100e696a4, 0x100e694a8
            self?.removeInactiveAnimators()
        }
        animator.startAnimation(afterDelay: delay)
        currentAnimators.append(animator)
    }
}
