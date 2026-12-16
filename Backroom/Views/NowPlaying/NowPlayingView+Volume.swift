import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    private var volumeDragBinding: Binding<CGFloat> {
        Binding(
            get: { volumeDrag ?? volumeProgress.wrappedValue },
            set: { v in
                volumeDrag = v
                // 20 Hz to the device is still a smooth ramp to the ear.
                if Date().timeIntervalSince(volumePushedAt) > 0.05 {
                    volumePushedAt = Date()
                    volumeProgress.wrappedValue = v
                }
            })
    }

    /// Volume row, split out of `body` (solver timeout).
    func volumeRow(compact: Bool = false) -> some View {
            HStack(spacing: 0) {
                Image(icon: "speaker.fill")
                    .font(.system(size: Design.NowPlaying.speakerIconFont))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced reference-app behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.45))
                    .blendMode(.plusLighter)
                    // Grow OUTWARD, away from the bar: the bar-facing edge stays
                    // put (anchor trailing) so expansion pushes toward the screen
                    // edge, not into the slider.
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 1, y: 0.5))
                    .frame(width: Design.NowPlaying.speakerIconWidth, height: Design.NowPlaying.speakerIconHeight)
                ProgressBarView(
                    progress: volumeDragBinding,
                    expanded: $volExpanded,
                    width: 267.3,
                    expandedWidth: 278.6667,
                    expandedHeight: 17.3333
                )
                // FIX(np-vol): gaps are traced against the FIXED 278.67 slot —
                // 8/6.33 in the expanded geometry (the slot never changes now,
                // see FIX(vol-push)). The collapsed capsule centers inside it,
                // which is what makes its own gaps read 14.7/13.0.
                .padding(.leading, Design.Space.m)
                .padding(.trailing, Design.NowPlaying.volumeTrailing)
                Image(icon: "speaker.wave.3.fill")
                    .font(.system(size: Design.NowPlaying.speakerWaveFont))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced reference-app behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.45))
                    .blendMode(.plusLighter)
                    // Grow OUTWARD, away from the bar (anchor leading here so
                    // the bar-facing edge stays put and it pushes right).
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 0, y: 0.5))
                    .frame(width: Design.NowPlaying.speakerWaveWidth, height: Design.NowPlaying.speakerWaveHeight)
            }
            .padding(.leading, Design.NowPlaying.volumeGroupLeading)
            .padding(.trailing, Design.NowPlaying.volumeGroupTrailing)
            // FIX(bar-push): the bar slot is now always 17.33 tall (was 13.7
            // when collapsed) — shave 1.8pt here and 1.8pt above the bottom
            // row so every row keeps its traced position.
            // FIX(np-gap1): measured transport->volume centre gap 83.5 vs 85.5
            // official -> +2.0 here (was 56.37).
            .padding(.top, compact ? 0 : Design.NowPlaying.volumeRowTop)
            .animation(spring, value: volExpanded)
            // Release: land the exact final value, then hand the bar back to the device volume.
            .onChange(of: volExpanded) { _, expanded in
                if !expanded, let v = volumeDrag {
                    volumeProgress.wrappedValue = v
                    volumeDrag = nil
                }
            }
    }
}
