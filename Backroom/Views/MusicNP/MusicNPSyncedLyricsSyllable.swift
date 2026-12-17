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
