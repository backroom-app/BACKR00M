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
    var collapsedHeight: CGFloat = 7
    var expandedHeight: CGFloat = 17
    var bars: [Float]? = nil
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
    @State private var snap: ScrubSnap?
    @State private var snaps = 0

    var body: some View {
        let w: CGFloat = expanded ? expandedWidth : width
        let h: CGFloat = expanded ? expandedHeight : collapsedHeight
        return ScrubTrack(bars: bars, restWidth: width)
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
            ScrubTrack(bars: bars, restWidth: width).frame(width: w, height: h)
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
                .frame(width: expandedWidth + 16,
                       height: max(Design.Control.tap, expandedHeight + Design.NowPlaying.scrubCatcherReach))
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
                                snap = commit == nil ? nil : ScrubSnap(start: Double(progress),
                                                                       reach: Double(Design.NowPlaying.scrubSnapReach / (expandedWidth + 16)))
                            }
                            let delta = (value.location.x - dragStartX) / (expandedWidth + 16)
                            var p = min(max((dragStartProgress ?? 0) + delta, 0), 1)
                            if var held = snap {
                                let step = held.follow(Double(p))
                                snap = held
                                p = CGFloat(step.value)
                                if step.buzz { snaps += 1 }
                            }
                            // FIX(time-flip): on touch-down the expansion flip carries
                            // the bar's spring — a same-transaction number change
                            // inherits it (time-label crossfade). Deferring the first
                            // write one runloop out of the flip transaction keeps
                            // digits instant; the 1-frame delay is invisible mid-drag.
                            if !wasExpanded {
                                Work.onMain { progress = p }
                            } else {
                                progress = p
                            }
                        }
                        .onEnded { _ in
                            scrubActive?.wrappedValue = false
                            dragStartProgress = nil
                            dragStartX = 0
                            snap = nil
                            if commit != nil {
                                // Play bar: commitScrub seeks, collapses, and glides.
                                commit?(progress)
                            } else {
                                // Volume bar: spring closed on release (main behavior).
                                expanded = false
                            }
                        }
                )
                .sensoryFeedback(.selection, trigger: snaps)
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
    var onLiveScrub: ((TimeInterval) -> Void)? = nil
    var audioFileURL: URL? = nil
    var songKey: String = ""
    var showsComments = false
    var hidesCommentBubble = false
    var onOpenComment: (String) -> Void = { _ in }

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

    private var shownBars: [Float] {
        if let shared = loudness.waveform(for: songKey) { return shared }
        return waveformBars.isEmpty ? AudioEnvelope.syntheticBars(seed: songKey) : waveformBars
    }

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
            barPages
                .padding(.top, Self.barTop)
                .task(id: songKey) {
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
            Group {
                if showsVersions, !songComments.shelf.viewsPlaying {
                    otherVersionTimes
                } else {
                    playingTimes
                }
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
            if showsComments, !showsVersions || songComments.shelf.viewsPlaying {
                commentBubble
            }
        }
    }

    private var showsVersions: Bool { showsComments && songComments.versions.count > 1 }

    private var playingBar: some View {
        Group {
            ProgressBarView(
                progress: Binding(
                    get: { playFraction },
                    set: { fraction in
                        let seconds = Double(fraction) * duration
                        scrub = seconds
                        onLiveScrub?(seconds)
                    }
                ),
                expanded: $playExpanded,
                width: 326,
                expandedWidth: 342,
                collapsedHeight: showsComments ? Self.commentWaveHeight : 9.5,
                expandedHeight: showsComments ? Self.commentWaveExpandedHeight : 17,
                bars: shownBars,
                commit: { fraction in commitScrub(fraction: fraction) },
                scrubActive: Binding(
                    get: { isScrubbing },
                    set: { isScrubbing = $0 }
                )
            )
        }
    }

    @ViewBuilder
    private var barPages: some View {
        if showsVersions {
            let swipe = SongCommentVersionSwipe.state
            let viewed = songComments.shelf.viewed
            ZStack {
                versionBar(viewed)
                    .pageSwipeShift(swipe)
                if let next = swipe.neighbor, next != viewed {
                    versionBar(next)
                        .pageSwipeShift(swipe, side: CGFloat(next - viewed))
                }
            }
            .frame(maxWidth: .infinity)
            .clipped()
        } else {
            playingBar
        }
    }

    @ViewBuilder
    private func versionBar(_ index: Int) -> some View {
        if index == songComments.shelf.playing {
            playingBar
        } else {
            ProgressBarView(progress: .constant(0), expanded: .constant(false), width: Self.barWidth,
                            expandedWidth: Self.barSlotWidth,
                            collapsedHeight: Self.commentWaveHeight, expandedHeight: Self.commentWaveExpandedHeight,
                            bars: songComments.waveBars(for: index, count: AudioEnvelope.barCount))
                .allowsHitTesting(false)
                .accessibilityLabel("\(songComments.versions[index]), not playing")
        }
    }

    private var otherVersionTimes: some View {
        let index = songComments.shelf.viewed
        return HStack {
            Text(songComments.versions.indices.contains(index) ? songComments.versions[index] : "")
                .font(.system(size: Design.TextSize.caption, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(.white.opacity(0.6))
            Spacer()
            Text(songComments.length(of: index).map { SongLength.clock($0) } ?? "")
                .font(.system(size: Design.TextSize.caption, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .foregroundStyle(.white.opacity(0.25))
                .blendMode(.plusLighter)
        }
        .frame(height: Design.NowPlaying.progressTimeHeight, alignment: .top)
    }

    private var playingTimes: some View {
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
        let landing = onLiveScrub == nil ? seconds.rounded() : seconds
        onScrub(landing)
        scrub = nil
        withAnimation(spring) {
            playExpanded = false
        }
    }
}

private struct ScrubTrack: Shape {
    let bars: [Float]?
    let restWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        guard let bars else { return Capsule().path(in: rect) }
        return WaveformShape(bars: bars, restWidth: restWidth).path(in: rect)
    }
}

/// The waveform's bars, laid out from the frame it's given, so an animated
/// frame redraws them at every in-between size (a fixed `Path` jumped to the
/// final size at once).
private struct WaveformShape: Shape {
    let bars: [Float]
    let restWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        Path { path in
            for bar in WaveformBars.frames(bars, in: rect, restWidth: restWidth) {
                path.addRoundedRect(in: bar, cornerSize: CGSize(width: bar.width / 2, height: bar.width / 2))
            }
        }
    }
}
