import SwiftUI

/// The reference app's own Lossless wave, shipped as a template image (Assets.xcassets ›
/// LosslessGlyph) so the real artwork is what renders — no SF Symbol is that
/// glyph (`waveform` is a bar chart, `waveform.path` an angular ECG line) and
/// a hand-drawn stand-in overshot its 8pt frame by 2x, which is why our genre
/// row measured 15.33 tall against the reference's 10.33. The reference inks
/// the badge 14.33 wide; the artwork's own aspect (1.555) puts it at 9.21 high.
struct LosslessGlyph: View {
    /// The reference inline badge inks 14.33 x 7.67 (aspect 1.87); the shipped
    /// artwork's own aspect is 1.555, so it is FILLED into that box — the ink
    /// box is what has to line up with the reference (it measured 1.33 too
    /// tall and 0.67 low before).
    /// 14.67 x 8.00, from the fresh trace: the reference glyph inks 14.67 x 7.67
    /// (222.33-237.00 / 452.00-459.67); at the old 14.33 x 7.67 box ours
    /// measured 14.33 x 7.33.
    static let inkWidth: CGFloat = Design.Album.losslessGlyphInkWidth
    static let inkHeight: CGFloat = Design.Album.losslessGlyphInkHeight

    var body: some View {
        Image("LosslessGlyph")
            .renderingMode(.template)
            .resizable()
            .frame(width: Self.inkWidth, height: Self.inkHeight)
            // Sits its own bottom on the text's baseline instead of being
            // nudged up 0.67 from a centre alignment. The baseline is a
            // property of the font, so this holds for any size or weight the
            // line is drawn at, and it is why the old `inkYOffset` is gone.
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.bottom] }
            .accessibilityHidden(true)
    }
}

/// Left-aligned editorial paragraph; MORE (popover with the full text) shows
/// only when the copy is cut off at 2 lines.
struct AlbumDescription: View {
    let text: String
    @State private var full: CGFloat = 0
    @State private var shown: CGFloat = 0
    @State private var showFull = false
    /// MORE only when the 2-line copy is shorter than the whole text.
    private var truncated: Bool { full > shown + 1 }

    /// The copy with inline markdown applied, so an emphasised album name
    /// ("since *Whole Lotta Red*, appearing" — the reference italicises the
    /// title inside the sentence) renders the way the reference shows it. Falls back
    /// to the plain string when the markdown cannot be parsed.
    private var attributed: AttributedString {
        (try? AttributedString(
            markdown: DescriptionText.shown(text) ?? text,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(text)
    }

    /// The paragraph exactly as drawn, optionally clamped. Used twice: the
    /// visible 2-line copy and an unclamped hidden copy whose height says
    /// whether anything is cut off.
    private func copy(lines: Int?, color: Color = Palette.rowDots) -> some View {
        Text(attributed)
            // 15.1, not 15.5: at 15.5 the first word drifted right of the
            // reference and line 1 wrapped before "roughly" (ref 14.00pt ink).
            // Leading 1.97 holds the reference's own 20.00 line pitch.
            .font(.system(size: Design.Album.descriptionFont))
            .foregroundStyle(color)
            .lineSpacing(Design.Album.descriptionLineSpacing)
            // -0.041: removes the accumulated rightward drift along line 1.
            .tracking(-0.041)
            .lineLimit(lines)
            .multilineTextAlignment(.leading)
    }

    var body: some View {
        Group {
            // Preview + MORE are ONE target (system plain style = the reference app's press
            // dim), opening the full notes in a popover whose arrow points at
            // the block's centre.
            if !truncated {
                preview // nothing more to show: plain text, never a greyed button
            } else {
                Button { showFull = true } label: { preview }
                .buttonStyle(.plain)
                .popover(isPresented: $showFull) {
                    ScrollView {
                        copy(lines: nil, color: .white) // popover body is white, like the reference's
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(Design.Space.xl)
                    }
                    .frame(idealWidth: Design.Album.descriptionPopoverWidth, maxHeight: Design.Album.descriptionPopoverMaxHeight)
                    .arrowPopoverStyle(padding: 0)
                }
            }
        }
        .seeThrough(Palette.rowDots)
    }

    private var preview: some View {
        ZStack(alignment: .bottomTrailing) {
            copy(lines: 2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .top) {
                    copy(lines: nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .hidden()
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { full = $0 }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { shown = $0 }
                // Fade the text itself out into whatever is behind it (the
                // page background is a cover-tinted gradient, so a coloured
                // overlay can't match it): 40pt ramp to clear, then clear
                // under the chip. Reference ramp ends ~4pt before the chip.
                .mask {
                    VStack(spacing: 0) {
                        Color.black
                        if truncated {
                            HStack(spacing: 0) {
                                Color.black
                                LinearGradient(stops: [
                                    .init(color: .black, location: 0),
                                    .init(color: .clear, location: 0.9)
                                ], startPoint: .leading, endPoint: .trailing)
                                    .frame(width: Design.Album.descriptionFadeWidth)
                                // Chip-width gap, sized by the chip's own font.
                                Text("MORE").font(.system(size: Design.TextSize.footnote, weight: .bold)).hidden()
                            }
                            .frame(height: Design.Album.descriptionMoreRowHeight)
                        }
                    }
                }
            if truncated {
                Text("MORE")
                    .font(.system(size: Design.TextSize.footnote, weight: .bold))
                    .foregroundStyle(.white)
                    // 1.33 up puts the ink on the reference's 566.67-576.00
                    // (a bottom pad, not an offset, so re-wrapping can't drift it).
                    .padding(.bottom, Design.Album.descriptionMoreBottomPad)
            }
        }
    }
}

/// One entry in an album/playlist header … menu. Owners (LocalAlbumView,
/// PlaylistDetailView) pass these so the shared detail screen keeps its
/// ellipsis without the base view knowing about playlists.
///
/// `id` defaults to the title: owners build this array inline in `body`,
/// so a fresh `UUID()` per render would churn every entry's identity on
/// each render (notably every second while playing, from player ticks) and
/// collapse an open menu / eat its taps. Titles are unique within a menu,
/// so they are stable keys; pass an explicit id only if yours repeat.
struct AlbumMenuAction: Identifiable {
    let id: String
    let title: String
    let icon: String
    var role: ButtonRole? = nil
    let action: () -> Void

    init(id: String? = nil, title: String, icon: String,
         role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.id = id ?? title
        self.title = title
        self.icon = icon
        self.role = role
        self.action = action
    }
}

/// Per-track quality of the album's own files (opens from the header quality).
struct QualityPopover: View {
    let quality: AlbumQuality

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Design.Space.ml) {
                ForEach(Array(quality.rows.enumerated()), id: \.offset) { _, row in
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(row.title).font(.system(size: Design.TextSize.subheadline, weight: .semibold)).lineLimit(1)
                        Text(row.detail).font(.system(size: Design.TextSize.footnote)).foregroundStyle(.secondary)
                    }
                }
            }
            .padding(Design.Space.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: Design.Album.popoverWidth)
        .frame(maxHeight: Design.Album.popoverMaxHeight)
        // Popover content inherits the genre line's gray and tracking (they're
        // applied after `.popover` there); this popover is white text.
        .foregroundStyle(.white)
        .tracking(0)
        .arrowPopoverStyle(padding: 0)
    }
}

struct PlayingMark<Content: View>: View {
    @ObservedObject private var player = MusicBackend.shared.player
    private let content: (String?, Bool) -> Content

    init(@ViewBuilder content: @escaping (_ activeSourceID: String?, _ activeIsPlaying: Bool) -> Content) {
        self.content = content
    }

    var body: some View {
        content(player.currentTrack?.id, player.isPlaying)
    }
}
