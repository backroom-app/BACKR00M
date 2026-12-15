import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    private var metadataText: some View {
        Text(album.metadata)
            .font(.system(size: Design.TextSize.caption))
            .seeThrough(Palette.rowDots)
            .lineLimit(1)
            .frame(height: Design.Album.headerMetadataHeight, alignment: .top)
            .padding(.top, Design.Album.headerMetadataTop)
    }

    /// Album subtitle slot: the reference app's "Genre · Year" when the files carry
    /// tags, a visible shell until then (never the counts line — counts
    /// live in the footer). Playlists keep the counts line: the reference
    /// playlist header shows "39 Songs, 2 Hours" in this slot.
    func subtitleLine(light: Bool) -> some View {
        Group {
            if isPlaylist {
                metadataText
            } else {
                genreLine(album.genreLine ?? "", light: light)
            }
        }
    }

    /// "Genre · Year · Lossless" with the reference app's hand-drawn Lossless squiggle
    /// before the word.
    ///
    /// Reference ink (IMG_0175, 1170x2532 @3x): the whole line runs
    /// 105.33 -> 286.00 (180.67), the glyph alone 222.33-236.67 (14.33) and
    /// "Lossless" 242.00-286.00 (44.00). Ours had no glyph at all and ran
    /// 169.00 wide from 111.00 — 5.67pt right of the reference's and 11.67 short,
    /// which is most of why the line read as a placeholder rather than the
    /// real metadata row.
    /// Pixel knobs for the metadata line. Everything here is measured off
    /// IMG_0175 (1170x2532 @3x) so a nudge is a one-number edit instead of a
    /// re-derivation: the 1:1 string widths solve the tracking, and the badge
    /// box comes from its own ink.
    private enum GenreLineMetrics {
        static let size: CGFloat = Design.Album.genreLineFont
        static let weight: Font.Weight = .semibold
        /// Reference word inks: "Hip-Hop/Rap" 69.00, "2025" 27.00,
        /// "Lossless" 45.33; at 12pt semibold those solve to -0.60 (we were at
        /// -0.70, which left the whole line 3.00 narrow).
        ///
        /// 11.6 / -0.235: the line's HEIGHT was the giveaway — our ink ran
        /// 451.67-460.33 (8.66) against the reference's 452.00-460.00 (8.00),
        /// i.e. 12pt glyphs drawn bigger than the reference's, and because the ink is
        /// narrower at that size the whole line was tracking tight enough to
        /// pull "2025" 2.00 LEFT (182.33 vs 184.33). 11.6 restores the height
        /// and -0.235 holds the reference's 75.33 "Hip-Hop/Rap".
        /// -0.44: at -0.235 the line measured 4.33 too wide (102.00-288.33
        /// against 104.00-286.00), which with centred text pushed the first
        /// token 2.00 left and the last 2.33 right. -0.205 per glyph across
        /// ~21 glyphs returns the reference's own token positions.
        /// -0.32: at -0.35 the word "Hip-Hop/Rap" inked 75.00 where the
        /// reference has 75.67, which left the dot, "2025" and the second dot
        /// 1.00 left of the reference's.
        /// -0.25, not -0.32: against the fresh capture the line was 1.33 narrow
        /// (ours 105.00-285.67 vs the reference 104.00-286.00) with each of the three
        /// pieces ~0.33 short — head 107.00 (ref 107.33), glyph 14.33 (14.67),
        /// "Lossless" 45.34 (45.66). The ink CENTRE was exact, so this is
        /// tracking, not position: +0.07 a glyph over ~21 glyphs ≈ +1.4.
        static let tracking: CGFloat = -0.30
        /// Gaps inside the line, measured ink to ink: the badge sits 4.33
        /// after the second dot and "Lossless" 3.67 after the badge. The
        /// dotted glyphs and the image carry their own advance, so the pads
        /// are the ink targets MINUS that slack (0.67 and 1.00 measured).
        static let badgeGap: CGFloat = Design.Album.genreLineBadgeGap
        static let losslessGap: CGFloat = Design.Album.genreLineLosslessGap
        /// The badge's own ink box and offset live on LosslessGlyph
        /// (`inkWidth` / `inkHeight` / `inkYOffset`) — it is a separate type,
        /// so the numbers are kept there rather than copied here.
        ///
        /// There is deliberately no whole-line nudge here: the line's ink
        /// position is carried entirely by the top/bottom pads on
        /// `genreLine`, so the action row below keeps its reference 478.00
        /// and nothing has to be hand-shifted.
    }

    private func genreLine(_ line: String, light: Bool) -> some View {
        let color = Color(red: 196 / 255, green: 196 / 255, blue: 201 / 255)
        let quality = album.quality
        let words = HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(quality != nil && !line.isEmpty ? line + " ·" : line)
            if let quality {
                if quality.isLossless {
                    LosslessGlyph()
                        .foregroundStyle(color)
                        .padding(.leading, GenreLineMetrics.badgeGap)
                }
                Text(quality.label)
                    .padding(.leading, quality.isLossless ? GenreLineMetrics.losslessGap : GenreLineMetrics.badgeGap)
            }
        }
        return Group {
            if light {
                words
            } else {
                words
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard quality != nil else { return }
                        QualityTip().invalidate(reason: .actionPerformed)
                        showQuality = true
                    }
                    .anchoredTip(QualityTip(), works: quality != nil)
                    .popover(isPresented: $showQuality) {
                        if let quality {
                            QualityPopover(quality: quality)
                                .presentationCompactAdaptation(.popover)
                        }
                    }
            }
        }
        .font(.system(size: GenreLineMetrics.size, weight: GenreLineMetrics.weight))
        .tracking(GenreLineMetrics.tracking)
        .foregroundStyle(color)
        .lineLimit(1)
        .frame(height: Design.Album.genreLineHeight, alignment: .top)
        // Reference ink top 451.67; ours measured 453.67 on device. The 0.17
        // the ink needed to rise is taken off the top pad and handed back as a
        // bottom pad, so the line's total height (and everything under it)
        // stays where it was and no offset is involved.
        .padding(.top, Design.Album.genreLineTop)
        .padding(.bottom, Design.Album.genreLineBottom)
    }
}
