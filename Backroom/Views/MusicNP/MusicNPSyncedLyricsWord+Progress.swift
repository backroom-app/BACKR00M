import QuartzCore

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
