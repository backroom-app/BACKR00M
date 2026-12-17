import CoreText
import SwiftUI
import TipKit
import UIKit

// MARK: - subviews

struct SongRow: View {
    let song: Song
    let shown: SongShown?
    @ObservedObject private var loading = SongLoading.shared
    var dividerStyle: DividerStyle = .indented
    /// True when this row is the currently playing song: the number
    /// column becomes the wavetable.
    var isActive: Bool = false
    /// Animates the wavetable while playing; frozen low bars on pause.
    var isPlaying: Bool = true
    /// Width the trailing accessories (offline disc / ring, duplicate badge,
    /// dots) cover beyond the row's own 20pt pad. They are layered OVER the
    /// row, so the title must stop short of them or it runs underneath.
    var trailingReserve: CGFloat = 0
    /// Onboarding: this row's title carries the "swipe to remove" tip.
    var showSwipeTip: Bool = false
    var light: Bool = false
    /// Height a wrapped title adds over one line. The row grows by exactly
    /// this, so the gap under the text matches a one-line row.
    @State private var titleExtra: CGFloat = 0
    /// The measured extra title height, kept across row rebuilds: Song.id is a fresh
    /// UUID each time the list is rebuilt (every play), so @State reset to 0 and
    /// two-line rows jumped to one line and back (owner).
    @MainActor private static var extraCache: [String: CGFloat] = [:]
    private var extraKey: String { "\(song.title)|\(trailingReserve)|\(showsExplicit)|\(showsVideo)" }
    private var shownExtra: CGFloat { Self.extraCache[extraKey] ?? titleExtra }
    private var showsExplicit: Bool { shown.map { $0.rating != .plain } ?? false }
    private var showsVideo: Bool { !song.pending && song.isMusicVideo }
    private var subtitle: String? { song.artists }

    enum DividerStyle { case indented, full }

    private var numberTop: CGFloat {
        if song.coverInRow { return .zero }
        return isActive ? Design.Album.dividerActiveNumberTop : Design.Album.dividerNumberTop
    }

    private var textTop: CGFloat {
        if song.coverInRow { return .zero }
        return subtitle == nil ? Design.Album.dividerTopPadNoSubtitle : Design.Album.dividerTopPadSubtitle
    }

    private var textBottom: CGFloat {
        if song.coverInRow { return .zero }
        return subtitle == nil ? Design.Album.dividerBottomPadNoSubtitle : Design.Album.dividerBottomPadSubtitle
    }

    var body: some View {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer { AlbumDrawClock.addRow(since: started, counted: false) }
        #endif
        return content
    }

    private var content: some View {
        VStack(spacing: 0) {
            // 13.0: measured on build 20, our title column started at 53.67
            // against the reference's 52.33 (the number's own ink was already
            // within 0.33), so the gap between the number and the title is
            // 1.33 too wide.
            // .top, not .center: a two-line row (title + feature subtitle)
            // is 9.00 taller than a one-line one, and centring the number
            // against that block dropped it to 677.00 where the reference
            // keeps it on the title's line at 668.00. 0.6 puts a 15pt
            // digit's ink back where .center had it on a single-line row.
            HStack(alignment: song.coverInRow ? .center : .top, spacing: Design.Album.dividerNumberGap) {
                // Number column: a 14pt box at the trace's x24pt with the digit
                // CENTRED in it. The reference app centres the track number, so each
                // digit sits on its own side bearing — the trace's "1" ink
                // starts at 85px and "2" at 83px, 2px to its left. (A leading
                // frame puts every digit on one origin, which is why "1"
                // matched while "2" read 3px right.) Column centre = 24 + 7 =
                // 31pt, so ink lands at 31 - advance/2 + inkX: 85.4px for "1",
                // 82.5px for "2". The 13pt stack gap puts the title column at
                // 24 + 14 + 13 = 51pt, exactly where it already measured.
                // Three overrides on the blank/number rule: the ACTIVE song's
                // number is replaced by the red/blue wavetable, and unnumbered
                // rows stay blank.
                let mark = SongMark.of(loading: loading.shows(.id(song.sourceID)), active: isActive)
                Group {
                    if song.coverInRow {
                        ArtworkView(url: song.artworkURL, size: 40)
                            .overlay {
                                switch mark {
                                case .ring:
                                    FittedLoadingRing()
                                case .bars:
                                    ZStack {
                                        RoundedRectangle(cornerRadius: Picture.corner(40), style: .continuous)
                                            .fill(.black.opacity(0.45))
                                        EqualizerBars(playing: isPlaying)
                                    }
                                case .number:
                                    EmptyView()
                                }
                            }
                    } else {
                        switch mark {
                        case .ring:
                            LoadingRingView()
                                .countsAsLoadingRing()
                        case .bars:
                            EqualizerBars(playing: isPlaying)
                        case .number:
                            // 15.33: the digits inked 6.67 x 10.67 against the
                            // reference's 7.00 x 11.33 — a third narrow on both
                            // axes, i.e. the same glyph at a slightly larger size.
                            Text(song.unnumbered ? "" : "\(song.number)")
                                .font(.system(size: Design.Album.dividerNumberFontSize))
                                .seeThrough(Palette.trackNumber)
                        }
                    }
                }
                .animation(nil, value: mark)
                // 0.1, not 0.6: the digits measured +1.00 against the reference's
                // 668.00/731.00 on rows 2 and 3 (x was exact), i.e. 0.33 low
                // inside the row on top of the block's own +0.5.
                .padding(.top, numberTop)
                .frame(minWidth: Design.Album.dividerNumberWidth, alignment: .center)
                // 1.67, not 2: CRUSH's feature line inked 688.67-700.33
                // against the reference's 688.00-699.67 — 0.67 low while the title in
                // the same row is only +0.33, so the gap between them was 0.33
                // too wide. The row's frame is pinned, so this moves the
                // subtitle only and leaves the 60.67 pitch alone.
                VStack(alignment: .leading, spacing: Design.Album.dividerSubtitleGap) {
                    // 5.66, not 6.0: at 5.33 the badge's left edge inked on
                    // 125.67 against the reference's 126.00.
                    HStack(spacing: Design.Album.dividerBadgeGap) {
                        // Title at its natural line height so both glyphs centre on
                        // one line (the traced row note); a fixed-height top-aligned
                        // frame pushed the title visibly off the number's centre.
                        // Regular weight, not semibold: the reference's
                        // track titles ink 12.00pt tall at a 0.32-0.35
                        // fill ratio, ours 11.67pt at 0.38-0.41 — the same
                        // height at a clearly heavier stroke. The reference
                        // tracklist has never been bold (owner).
                        // UILabel, not Text: SwiftUI's line breaking pushes a word
                        // down to avoid a one-word last line ("Bring Me" /
                        // "The Horizon)"); the reference tracklist doesn't, and only
                        // UIKit exposes that switch (lineBreakStrategy).
                        if light {
                            Text(song.pending ? "" : song.title)
                                .font(Font(TrackTitleLabel.titleFont as CTFont))
                                .lineLimit(2)
                                .frame(minHeight: TrackTitleLabel.oneLineHeight, alignment: .topLeading)
                                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                    titleExtra = max(0, $0 - TrackTitleLabel.oneLineHeight)
                                }
                        } else {
                        TrackTitleLabel(text: song.pending ? "" : song.title)
                            // A UIKit view takes the touch itself, so taps on the title
                            // never reached the row's Button (owner: track number plays,
                            // title doesn't). Let them fall through to the row.
                            .allowsHitTesting(false)
                            // The tip points at the title TEXT (an invisible copy at the
                            // label's 16pt), not the whole row or the label's full width.
                            .overlay(alignment: .topLeading) {
                                if showSwipeTip, !song.pending {
                                    Text(song.title)
                                        .font(.system(size: Design.Album.trackTitleFontSize))
                                        .lineLimit(1)
                                        .fixedSize()
                                        .opacity(0)
                                        .allowsHitTesting(false)
                                        .anchoredTip(TrackSwipeTip())
                                }
                            }
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                titleExtra = max(0, $0 - TrackTitleLabel.oneLineHeight)
                                Self.extraCache[extraKey] = titleExtra
                            }
                        }
                        if showsVideo {
                            Image(icon: "tv.music.note")
                                .font(.subheadline)
                                .seeThrough(Palette.trackNumber)
                        }
                        if showsExplicit {
                            // Baseline-anchored, not line-box centred: in a
                            // two-line row the centred chip landed on 667.67
                            // against the reference's 668.33.
                            // No bottom pad: on the baseline the chip's ink
                            // lands 0.33 lower than the 0.33-padded version
                            // did, which splits the reference's own slack
                            // between a one-line row (0.34 low) and a
                            // two-line one (0.33 high) instead of 0.33/0.66.
                            ExplicitBadge.song(shown: shown)
                                // The 0.33 that used to be an offset on the
                                // badge itself, folded into the baseline the
                                // chip is anchored by — same ink, but the
                                // anchor now carries the correction, so the
                                // chip keeps it at any text size.
                                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 0.33 }
                        }
                    }
                    // The reference app's feature rule: no subtitle for bare
                    // album-artist tracks; the track's own artists when it
                    // carries a feature.
                    if let artists = subtitle, !song.pending {
                        Text(artists)
                            .font(.system(size: Design.TextSize.footnote))
                            .seeThrough(Palette.rowDots)
                            .lineLimit(1)
                    }
                }
                // A pending row is a shell, not a song: its real title is
                // still on the wire. Trailing clearance is only for the
                // duplicate badge (a tappable Menu sibling).
                .padding(.trailing, trailingReserve)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(.white)
            // Trace gaps are measured to the text INK, but padding sits against
            // the LINE BOX: single-line rows centre the title in a 52pt cell,
            // two-line rows put the title ink at divider+18.7 with a 56.7pt
            // pitch (IMG_0175, 1170x2532 @3x).
            // Reference row geometry, ink-to-ink: divider -> title ink
            // 21.0 for a one-line row, title ink bottom -> next divider
            // 19.33 (52.0 pitch, divider to divider), and 62.67 pitch when
            // the row carries a subtitle. The old 16 / 4.5 bottoms made a
            // one-line row 53.33 and a two-line row far too short.
            // Measured on device after the 17.0 / 15.0 pass: the title ink
            // still sat 27.34 under the divider on a 58.00 pitch (reference:
            // 20.99 on 52.00), i.e. the text's own line box carries 10.34 of
            // slack above the caps and only 3.00 below — so the pads that land
            // the INK correctly are 10.65 / 15.35.
            // Build 21 at 5.53 / 14.44: the title ink landed at 20.67 under
            // the divider (reference 20.67) but measured 0.67 low overall,
            // and this time the pad moved the ink 1:1 — so -0.67 top, +0.67
            // bottom holds the 52.00 row and lifts the ink onto the line.
            // Two-line rows: the pair was 5.00 high (title ink 14.00 under
            // the divider against the reference's 19.00; its subtitle was
            // 4.67 high too, so the title->subtitle gap was already right).
            // +5 top, -5 bottom moves both and holds the row pitch.
            // 51.00 and TOP aligned, with the pads re-derived for it:
            // bottom alignment put every row's text 6.00 low, and plain top
            // alignment overshot the other way (one-line title ink 612.33
            // against the reference's 618.00, K POP 725.33 against 730.67 —
            // 5.67 and 5.34 high — while the dots, which hang off the row's
            // centre, stayed exact). +5.50 on the one-line top pad and +0.67
            // on the two-line one (row 2 measured 667.33 against 668.00)
            // lands the ink on the reference's lines and keeps every row height
            // pinned, so K POP cannot go short again.
            .padding(.top, textTop)
            .padding(.bottom, textBottom)
            .padding(.leading, Design.Album.dividerLeadingInset)
            .padding(.trailing, Design.Page.side)
            // Pinned content height, bottom-aligned: row 3 (K POP) came out
            // 46.00 tall with its title 15.66 under the divider where every
            // other one-line row measures 51.67/21.00 — one row behaving
            // differently from its siblings with identical code. Forcing the
            // content box means a one-line row is always 51.67 + its 1pt
            // divider, and the extra height lands ABOVE the text, which is
            // where the reference has it.
            // 51.00 and TOP aligned. Bottom alignment put every row's text
            // 6.00 low (row 1 title 624.00 against the reference's 618.00,
            // rows 2 and 3 the same 6.00/6.33), because the fixed frame's
            // slack was landing above the text. Top alignment pins the text
            // to the frame's top, which is where the 4.86 pad + line-box
            // slack already measured 21.00 — and keeps the row's height
            // fixed regardless of how the row's own content sizes itself.
            .frame(height: (subtitle == nil ? 51.0 : 59.65) + shownExtra, alignment: song.coverInRow ? .center : .top)
            // The row's 1pt rule is no longer drawn here: it is the LIST's own
            // separator (see `row(for:)`), because UIKit paints separators
            // outside the cell. That is what keeps the long-press highlight
            // and the swipe pill from swallowing the rule and the dead band
            // under it. The 1pt that the old Rectangle occupied (and that
            // keeps the 52.00 / 60.67 pitch intact) is this bottom pad, so
            // every measured landmark stays where build 42 put it.
            .padding(.bottom, Design.Line.hairline)
        }
    }

}

/// The active song's number-column replacement: 5 theme-tint bars that
/// dance while playing and freeze as low dots while paused (the "....."
/// in trace 0175 — a paused song's wavetable, not a button).
struct EqualizerBars: View {
    let playing: Bool
    @ObservedObject private var player = MusicBackend.shared.player
    private let loudness = SongLoudness.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let moving = playing && player.isPlaying
        TimelineView(.animation(minimumInterval: nil, paused: !moving || scenePhase != .active)) { context in
            let levels = moving ? loudness.bars(at: playhead(at: context.date)) : nil
            // 5 bars of 2 with 1pt gaps = 14.00, the number column's own
            // width. At 3/2 the bars measured 23 wide, so the column grew
            // and the ACTIVE row's title started at 61.33 instead of the
            // reference's 52.33 (owner: row 1 title not where the reference's is).
            // The reference keeps the title column fixed and swaps only the glyph.
            HStack(alignment: .center, spacing: Design.Album.equalizerBarGap) {
                ForEach(0..<LoudnessBars.count, id: \.self) { bar in
                    RoundedRectangle(cornerRadius: Design.Album.equalizerBarCorner, style: .continuous)
                        .fill(ModSettings.accent)
                        .frame(width: Design.Album.equalizerBarWidth, height: barHeight(bar, levels: levels, moving: moving))
                }
            }
            .frame(width: Design.Album.equalizerWidth, height: Design.Album.equalizerHeight, alignment: .center)
        }
        .onAppear { loudness.want() }
    }

    private func playhead(at date: Date) -> Double {
        LoudnessBars.playhead(clock: player.clock.time, stampedAt: player.clock.stampedAt, now: date,
                              playing: true, rate: Double(player.playbackRate))
    }

    private func barHeight(_ bar: Int, levels: [Double]?, moving: Bool) -> CGFloat {
        guard moving else { return Design.Album.equalizerRestHeight }
        guard let levels, levels.indices.contains(bar) else { return Design.Album.equalizerStillHeight }
        let rest = Design.Album.equalizerRestHeight
        return rest + (Design.Album.equalizerHeight - rest) * CGFloat(min(max(levels[bar], 0), 1))
    }
}

struct SongFooter: View {
    let text: String

    var body: some View {
        Text(text)
            // 15.67 not 16: the overlay showed our footer glyphs 1px taller
            .font(.system(size: Design.Album.songFooterFontSize)) // footer box 356x34 px = 118.67x11.33
            .seeThrough(Palette.trackNumber)
            .frame(height: Design.Album.songFooterHeight, alignment: .top)
            .frame(maxWidth: .infinity, alignment: .leading)
            // gap divider -> footer box = 20, minus 0.33 (1px high in overlay)
            .padding(.top, Design.Album.songFooterTopPad)
            .padding(.bottom, Design.Space.m)
            .padding(.leading, Design.Album.songFooterLeadingInset)
    }
}

/// Track title as a plain UILabel: SF 16 white, up to 2 lines, with UIKit's
/// orphan "push-out" turned off so it wraps exactly like the reference app's list.
private struct TrackTitleLabel: UIViewRepresentable {
    let text: String

    static let titleFont = UIFont.systemFont(ofSize: Design.Album.trackTitleFontSize)

    /// One line's height, measured the same way the label sizes itself.
    static let oneLineHeight: CGFloat = {
        let label = UILabel()
        label.font = titleFont
        label.text = "A"
        return label.sizeThatFits(CGSize(width: 1000, height: 1000)).height
    }()

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.font = Self.titleFont
        label.textColor = .white
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        label.lineBreakStrategy = []
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }

    func updateUIView(_ label: UILabel, context: Context) {
        label.text = text
    }

    @MainActor private static var fits: [String: CGSize] = [:]

    func sizeThatFits(_ proposal: ProposedViewSize, uiView label: UILabel, context: Context) -> CGSize? {
        let width = proposal.width ?? .greatestFiniteMagnitude
        let key = "\(width)|\(text)"
        if let hit = Self.fits[key] { return hit }
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer { AlbumDrawClock.addTitleMeasure(since: started) }
        #endif
        label.text = text
        let fit = label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        let size = CGSize(width: min(fit.width, width), height: fit.height)
        if Self.fits.count > 4000 { Self.fits.removeAll() }
        Self.fits[key] = size
        return size
    }
}
