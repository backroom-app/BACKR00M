import SwiftUI

/// A capsule scrubber (playback position or volume) with the 44pt grab
/// catcher, finger-relative dragging, and the expand/collapse spring. Split
/// out of `NowPlayingView` so both bars share one implementation and so the
/// playback one can live next to the clock that drives it.
///
/// Bar UI is the ORIGINAL main-branch code: plain capsules redrawn at their
/// current size (perfectly round ends at rest and expanded) with a smooth
/// spring expansion on touch — nothing changed visually.
struct ProgressBarView: View {
    @Binding var progress: CGFloat

    @Binding var expanded: Bool
    let width: CGFloat
    let expandedWidth: CGFloat
    var expandedHeight: CGFloat = 17
    var commit: ((CGFloat) -> Void)? = nil
    var scrubActive: Binding<Bool>? = nil

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    /// Fill overhang (pt): the white fill is kept a hair TALLER and longer on
    /// the LEFT than the background capsule so hairline anti-aliasing seams
    /// can never show the grey track behind it while the bar springs between
    /// expanded and collapsed on release.
    private let barFillOverhang: CGFloat = Design.NowPlaying.progressFillOverhang
    /// Where a bar drag began: progress + touch x captured on the FIRST change.
    /// The finger then only nudges the EXISTING position by its delta, so a
    /// tap or a stray landing never teleports the knob to the touch point.
    @State private var dragStartProgress: CGFloat?
    @State private var dragStartX: CGFloat = 0

    var body: some View {
        let w: CGFloat = expanded ? expandedWidth : width
        let h: CGFloat = expanded ? expandedHeight : 7
        return Capsule()
            // Additive like the icons: the reference app's tracks add a constant 0.184 white over backgrounds
            // from 18 to 157 (IMG_0396, IMG_0404); a plain opacity drifted 0.20-0.32 across them.
            .fill(.white.opacity(0.184))
            .blendMode(.plusLighter)
            .frame(width: w, height: h)
            // The fill is an OVERLAY, not a ZStack sibling: its layout width
            // is 40 + w*progress, which passes the track width at ~85% and
            // used to widen the stack, so the centering frame below slid the
            // whole track left (up to ~20pt at 100%). An overlay never changes
            // the track's size.
            .overlay(alignment: .leading) {
            // The fill's moving edge is a straight vertical cut (the reference
            // app's collapsed scrubber), NOT a rounded cap: the capsule mask
            // below rounds only the ends that touch the track's own caps.
            // Idle opacity is exactly 0.65; it goes full white while pressed.
            // The fill overhangs the track by barFillOverhang (taller both
            // sides, wider left): while the bar springs between states the
            // track is masked, and a fill that matched its height exactly let
            // the grey capsule peek through hairline AA seams at the edges on
            // release. Bigger underneath, clipped by the same capsule mask,
            // the fill always wins at the boundary — and the RIGHT moving
            // edge stays a straight cut at exactly `w * progress`.
            // The LEFT edge is pinned 40pt past the track start (past the
            // screen edge in both states) and never animates: only the right
            // edge moves. A same-width fill could separate from the mask's
            // left cap for a frame during the expand/collapse spring (a
            // hairline unfilled sliver); buried this deep, the left end is
            // covered no matter how the spring overshoots. Visually identical
            // — the mask contains everything — minus the sliver.
            Rectangle()
                .fill(expanded ? .white : .white.opacity(0.65))
                .frame(
                    // The overhang fades to 0 with the fill: at 0:00 / 0% a full
                    // 1.5pt of it stuck out past the track start as a sliver.
                    width: Design.NowPlaying.progressBarViewWidth + min(max(w * progress, 0), w) + min(barFillOverhang, max(w * progress, 0)),
                    height: h + barFillOverhang * 2
                )
                .offset(x: -40)
            }
        // FIX(bar-push): the layout slot is ALWAYS the expanded size — the
        // capsule grows visually inside it in ALL directions (symmetric
        // around a fixed center, exactly like the trace: collapsed 7pt
        // visual top 554, expanded 17pt top 549, center 557.5 both ways).
        // Neighbors never move. Width stays state-sized (centered, so it
        // can't push).
        .frame(width: w, height: expandedHeight, alignment: .center)
        // Crop everything to the background bar's exact shape: the spring
        // release can momentarily overshoot past 0 or 1, and a mask synced to
        // the track guarantees the white fill can never render a pixel outside
        // the background bar's capsule ends (horizontal overflow only).
        .mask {
            Capsule().frame(width: w, height: h)
        }
        // FIX(vol-push): the slot a bar OCCUPIES in its row is fixed at the
        // expanded width. The state-sized slot above made the volume row's
        // HStack 13.4pt wider the instant you grabbed the bar, which shoved
        // the whole stack sideways (name left, buttons right, instantly — no
        // animation scopes layout). With a fixed slot the capsule grows
        // symmetrically inside it and the row is width-stable forever. The
        // expanded geometry is the traced one, so collapsed-state speaker
        // gaps come out of the centering (14.7/13.0 = 8/6.33 + 6.68/side).
        .frame(width: max(width, expandedWidth), height: expandedHeight,
               alignment: .center)
        // Animation only scopes the capsule's own geometry (no gesture below
        // it anymore — see the catcher).
        .animation(spring, value: expanded)
        // FIX(bar-grab): the drag lives on an invisible 44pt catcher
        // OVERLAY, not on the 7pt capsule — the thin bar was nearly
        // ungrabbable and plain taps missed it entirely (no expand, no
        // white). Overlays don't affect layout so nothing moves; the slop
        // sits inside untappable gaps (times/artists), never over buttons.
        // Deltas normalize by the catcher's own constant width.
        .overlay(alignment: .center) {
            Color.clear
                .frame(width: expandedWidth + 16, height: Design.Control.tap)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let wasExpanded = expanded
                            expanded = true
                            scrubActive?.wrappedValue = true
                            // First change = touch down: capture where the touch
                            // landed relative to the CURRENT position. Every later
                            // change moves the value by the finger's DELTA — never by
                            // where the finger happens to be — so the knob is nudged
                            // from where it is, not teleported to the touch point.
                            if dragStartProgress == nil {
                                dragStartProgress = progress
                                dragStartX = value.location.x
                            }
                            let delta = (value.location.x - dragStartX) / (expandedWidth + 16)
                            let p = min(max((dragStartProgress ?? 0) + delta, 0), 1)
                            // FIX(time-flip): on touch-down the expansion flip carries
                            // the bar's spring — a same-transaction number change
                            // inherits it (time-label crossfade). Deferring the first
                            // write one runloop out of the flip transaction keeps
                            // digits instant; the 1-frame delay is invisible mid-drag.
                            if !wasExpanded {
                                DispatchQueue.main.async { progress = p }
                            } else {
                                progress = p
                            }
                        }
                        .onEnded { _ in
                            scrubActive?.wrappedValue = false
                            dragStartProgress = nil
                            dragStartX = 0
                            if commit != nil {
                                // Play bar: commitScrub seeks, collapses, and glides.
                                commit?(progress)
                            } else {
                                // Volume bar: spring closed on release (main behavior).
                                expanded = false
                            }
                        }
                )
        }
    }
}

/// The playback scrubber + elapsed/remaining labels.
///
/// This is the only view that observes `PlaybackClock`, so the player's 0.2s
/// tick redraws just these few views instead of the entire Now Playing tree
/// (and the popup content, which ContentView used to rebuild on every
/// `currentTime` publish).
struct PlaybackBarRow: View {
    @ObservedObject var clock: PlaybackClock
    let duration: TimeInterval
    let isPlaying: Bool
    let onScrub: (TimeInterval) -> Void
    var audioFileURL: URL? = nil
    var songKey: String = ""
    var showsComments = false
    var hidesCommentBubble = false
    var onOpenComment: (String) -> Void = { _ in }

    @ObservedObject private var modSettings = ModSettings.shared
    @ObservedObject private var songComments = SongComments.shared
    @ObservedObject private var loudness = SongLoudness.shared
    @State private var scrub: TimeInterval?
    @State private var playExpanded = false
    @State private var isScrubbing = false
    @State private var waveformBars: [Float] = []
    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)

    /// Fraction shown while the finger is down; falls back to live playback.
    private var playFraction: CGFloat {
        guard duration > 0 else { return 0 }
        let seconds = scrub ?? clock.time
        return CGFloat(min(max(seconds / duration, 0), 1))
    }

    /// Seconds shown by the time labels (live, or the scrub position).
    private var displayTime: TimeInterval {
        scrub ?? clock.time
    }

    private var usesWaveform: Bool { showsComments || modSettings.waveformScrubber }

    static let commentWaveHeight: CGFloat = Design.NowPlaying.commentWaveHeight
    static let commentWaveExpandedHeight: CGFloat = Design.NowPlaying.commentWaveExpandedHeight
    private static let barTop: CGFloat = Design.NowPlaying.progressBarTop
    private static let barSlotWidth: CGFloat = Design.NowPlaying.progressBarSlotWidth
    private static let barWidth: CGFloat = Design.NowPlaying.progressBarWidth
    private static let timeColumn: CGFloat = Design.NowPlaying.progressTimeColumn

    var body: some View {
        VStack(spacing: 0) {
            // During a scrub the bar follows the finger smoothly (no grid
            // snapping of the knob); on release it animates to the snapped
            // whole-second position and the player seeks there.
            Group {
                if usesWaveform {
                    WaveformScrubBarView(
                        progress: Binding(
                            get: { playFraction },
                            set: { scrub = Double($0) * duration }
                        ),
                        expanded: $playExpanded,
                        bars: loudness.waveform(for: songKey) ?? (waveformBars.isEmpty
                            ? AudioEnvelope.syntheticBars(seed: songKey)
                            : waveformBars),
                        width: 326,
                        expandedWidth: 342,
                        collapsedHeight: showsComments ? Self.commentWaveHeight : 9.5,
                        expandedHeight: showsComments ? Self.commentWaveExpandedHeight : 17,
                        commit: { fraction in commitScrub(fraction: fraction) },
                        scrubActive: Binding(
                            get: { isScrubbing },
                            set: { isScrubbing = $0 }
                        )
                    )
                } else {
                    ProgressBarView(
                        progress: Binding(
                            get: { playFraction },
                            set: { scrub = Double($0) * duration }
                        ),
                        expanded: $playExpanded,
                        width: 326,
                        expandedWidth: 342,
                        commit: { fraction in commitScrub(fraction: fraction) },
                        scrubActive: Binding(
                            get: { isScrubbing },
                            set: { isScrubbing = $0 }
                        )
                    )
                }
            }
            .padding(.top, Self.barTop)
            .task(id: usesWaveform ? songKey : nil) {
                guard usesWaveform else {
                    waveformBars = []
                    return
                }
                loudness.want()
                var bars: [Float] = []
                if let url = audioFileURL, let env = await AudioEnvelope.load(url: url) { bars = env.waveformBars }
                guard !Task.isCancelled else { return }
                waveformBars = bars.isEmpty ? AudioEnvelope.syntheticBars(seed: songKey) : bars
            }

            // gap bar slot bottom(566) -> times line-box top(571.73) = 5.73;
            // the capsule grows centered (all directions) inside its fixed
            // slot while the times shift down 4.27 visually on expand, so
            // the ink gap holds ~13.6 in both states (trace: ink top 579).
            // digits have no descenders: trace box bottom (1750px) IS the baseline ->
            // times baseline 583.33pt; line box = ascent 11.602 + descent 2.531 = 14.133pt tall
            // Times row shares the bar's EXACT width (326 <-> 342, same spring,
            // same flip) and centers like the bar — its outer edges stay glued
            // to the bar's ends through the whole expansion. One width, one spring:
            // they can't run apart.
            HStack {
                // Times bloom OUTWARD + down (left label pinned top-trailing,
                // right label top-leading): the inner edges never move, so the
                // two labels can never grow toward each other and visually
                // collide mid-row. Tops are pinned so the bar-to-text gap stays
                // exactly 5.73 in both states — nothing ever grows up into it.
                Text(SongLength.clock(displayTime))
                    .font(.system(size: Design.TextSize.caption, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    // Digits NEVER animate on content change: identity content
                    // transition + tabular figures kill the old/new-number
                    // crossfade ghost and the per-second layout jitter.
                    // Brightness rides the row's spring below, so it FADES to
                    // white on expand.
                    .contentTransition(.identity)
                    .foregroundStyle(.white.opacity(playExpanded ? 1.0 : 0.25))
                    .blendMode(.plusLighter)
                    // Trace "Expanded Playback Bar.svg" (1171x2534 @3x):
                    // "1:25" ink box h29px = 9.67pt; 9.67 / SF cap 0.696 =
                    // 13.5pt visual from the 12pt base => scale 1.125.
                    .scaleEffect(playExpanded ? 1.125 : 1, anchor: UnitPoint(x: 1, y: 0))
                    .frame(height: Design.NowPlaying.progressTimeHeight, alignment: .top)
                Spacer()
                Text("\u{2212}\(SongLength.clock(max(0, duration - displayTime)))")
                    .font(.system(size: Design.TextSize.caption, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .contentTransition(.identity)
                    .foregroundStyle(.white.opacity(playExpanded ? 1.0 : 0.25))
                    .blendMode(.plusLighter)
                    .scaleEffect(playExpanded ? 1.125 : 1, anchor: UnitPoint(x: 0, y: 0))
                    .frame(height: Design.NowPlaying.progressTimeHeight, alignment: .top)
            }
            .frame(width: playExpanded ? 342 : 326)
            // Trace verticals: bar slot bottom 1696px = 565.33pt, times ink
            // top 1737px = 579pt => expanded visual gap 13.67. The expanded
            // line top must be 575.35 — 4.27 below the collapsed 571.06. That
            // 4.27 rides as OFFSET (visual only), never padding. Same
            // spring/value as the width, so offset and width can't desync.
            .padding(.top, Design.NowPlaying.progressLabelTop)
            .offset(y: playExpanded ? 4.27 : 0)
            .animation(spring, value: playExpanded)
        }
        .overlay(alignment: .topLeading) {
            if showsComments {
                commentBubble
            }
        }
    }

    private var commentBubble: some View {
        let moment = hidesCommentBubble || isScrubbing || playExpanded || duration <= 0 ? nil : songComments.moment(at: clock.time)
        let barLeft = (Self.barSlotWidth - Self.barWidth) / 2
        let fraction = CGFloat(min(max((moment?.time ?? 0) / max(duration, 1), 0), 1))
        return SongCommentBubbleLane(anchorX: barLeft + Self.barWidth * fraction,
                                     top: Self.barTop + Self.commentWaveExpandedHeight + 3,
                                     low: barLeft + Self.timeColumn,
                                     high: barLeft + Self.barWidth - Self.timeColumn) {
            if let moment {
                SongCommentTail()
                    .fill(Palette.commentBubble)
                    .transition(.opacity)
                SongCommentBubble(comment: moment.comment, time: moment.comment.time ?? moment.time,
                                  likes: songComments.likes(of: moment.comment)) {
                    onOpenComment(moment.comment.id)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.94, anchor: .top)))
            }
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.3), radius: 9, y: 5)
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: moment?.comment.id)
    }

    /// Release a scrub: seek immediately, then let go. The snapped value jumps
    /// in UNANIMATED (a <=0.5s hop, truly invisible) and only the collapse
    /// animates — setting scrub inside the spring used to crossfade old/new
    /// digits against each other (ghost fragments on release).
    private func commitScrub(fraction: CGFloat) {
        guard duration > 0 else { return }
        let seconds = fraction * duration
        let snapped = seconds.rounded()
        onScrub(snapped)
        scrub = snapped
        withAnimation(spring) {
            playExpanded = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            guard !isScrubbing else { return } // grabbed again before it settled
            scrub = nil // live position (already at the snapped seek) takes over
        }
    }
}

/// Interactive waveform scrubber that replaces `ProgressBarView` in `PlaybackBarRow`
/// when `ModSettings.shared.waveformScrubber` is enabled.
/// Preserves the exact same outer slot (`342 × 17`), collapsed/expanded widths
/// (`326 ↔ 342`), spring animation, and finger-relative delta drag gesture.
private struct WaveformScrubBarView: View {
    @Binding var progress: CGFloat
    @Binding var expanded: Bool
    let bars: [Float]
    let width: CGFloat
    let expandedWidth: CGFloat
    var collapsedHeight: CGFloat = 9.5
    var expandedHeight: CGFloat = 17
    var commit: ((CGFloat) -> Void)? = nil
    var scrubActive: Binding<Bool>? = nil

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    @State private var dragStartProgress: CGFloat?
    @State private var dragStartX: CGFloat = 0

    var body: some View {
        let w: CGFloat = expanded ? expandedWidth : width
        let h: CGFloat = expanded ? expandedHeight : collapsedHeight
        return ZStack(alignment: .leading) {
            WaveformShape(bars: bars)
                .fill(.white.opacity(0.25))
                .frame(width: w, height: h)

            // Press/release reads exactly like the plain bar: the played
            // fill goes full white while the finger is down and eases back
            // to 0.65 on release, on the same spring as the geometry — so
            // brightness and size can't desync mid-flight.
            WaveformShape(bars: bars)
                .fill(.white)
                .opacity(expanded ? 1.0 : 0.65)
                .animation(spring, value: expanded)
                .frame(width: w, height: h)
                .mask(alignment: .leading) {
                    Rectangle()
                        .frame(width: min(max(w * progress, 0), w), height: h + 4)
                }
        }
        // No outer mask: both layers are the same shape at the same animated
        // frame, so the played fill can't leave the track. The old mask grew on
        // the spring around bars already drawn at full size (a fixed Path),
        // which cropped them into a pill and made them snap (owner).
        .frame(width: w, height: expandedHeight, alignment: .center)
        .frame(width: max(width, expandedWidth), height: expandedHeight, alignment: .center)
        .animation(spring, value: expanded)
        .overlay(alignment: .center) {
            Color.clear
                .frame(width: expandedWidth + 16, height: Design.Control.tap)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let wasExpanded = expanded
                            expanded = true
                            scrubActive?.wrappedValue = true
                            if dragStartProgress == nil {
                                dragStartProgress = progress
                                dragStartX = value.location.x
                            }
                            let delta = (value.location.x - dragStartX) / (expandedWidth + 16)
                            let p = min(max((dragStartProgress ?? 0) + delta, 0), 1)
                            if !wasExpanded {
                                DispatchQueue.main.async { progress = p }
                            } else {
                                progress = p
                            }
                        }
                        .onEnded { _ in
                            scrubActive?.wrappedValue = false
                            dragStartProgress = nil
                            dragStartX = 0
                            if commit != nil {
                                commit?(progress)
                            } else {
                                expanded = false
                            }
                        }
                )
        }
    }

}

/// The waveform's bars, laid out from the frame it's given, so an animated
/// frame redraws them at every in-between size (a fixed `Path` jumped to the
/// final size at once).
private struct WaveformShape: Shape {
    let bars: [Float]

    func path(in rect: CGRect) -> Path {
        Path { path in
            guard !bars.isEmpty else { return }
            let count = bars.count
            let gap: CGFloat = Design.NowPlaying.waveBarGap
            let barW = max(1.6, (rect.width - CGFloat(count - 1) * gap) / CGFloat(count))
            let step = barW + gap
            for i in 0..<count {
                let amp = CGFloat(min(max(bars[i], 0.16), 1.0))
                let barH = max(2.5, rect.height * amp)
                let bar = CGRect(x: rect.minX + CGFloat(i) * step, y: rect.midY - barH / 2.0,
                                 width: barW, height: barH)
                path.addRoundedRect(in: bar, cornerSize: CGSize(width: barW / 2, height: barW / 2))
            }
        }
    }
}
