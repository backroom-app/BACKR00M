import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    private func firePulse(_ keyPath: ReferenceWritableKeyPath<NowPlayingView, Bool>) {
        self[keyPath: keyPath] = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 140_000_000)
            self[keyPath: keyPath] = false
        }
    }

    func transportRow(compact: Bool = false) -> some View {
            HStack(spacing: 0) {
                Button(action: { firePulse(\.pulsePrev); onPrevious() }) {
                    BigIcon(name: "backward.fill", size: Design.NowPlaying.transportSkipFont)
                        .frame(width: Design.NowPlaying.transportSkipWidth, height: Design.NowPlaying.transportSkipHeight)
                        // Same tap pulse as play/pause (shrink on tap, spring
                        // back on release) — no travel, no press circle, no
                        // icon swap.
                        .scaleEffect(pulsePrev ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulsePrev)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
                .padding(.trailing, Design.NowPlaying.transportPrevGap) // gives the reference app's 73 ink gap, play and pause alike
                Button(action: { firePulse(\.pulsePlay); onTogglePlay() }) {
                    BigIcon(name: isPlaying ? "pause.fill" : "play.fill",
                            size: isPlaying ? Design.NowPlaying.transportPauseFont : Design.NowPlaying.transportPlayFont)
                        // FIX(np-pause): official pause ink 39.67pt -> 49.0. Frame stays
                        // 35.7 (no clip, layout-neutral). Play is smaller: the reference
                        // app's ink is 31.67 x 35.67, and 49 drew it 36 x 40.33.
                        .frame(width: Design.NowPlaying.playGlyphWidth, height: Design.NowPlaying.playGlyphHeight)
                        // Built-in play↔pause morph (the disappear/appear):
                        // the replace symbol effect at 2x (the reference app's
                        // snappier timing), plus the tap pulse. The explicit
                        // animation only fires on isPlaying flips, so the
                        // pulse's own spring is untouched.
                        .contentTransition(.symbolEffect(.replace))
                        .animation(.default.speed(2), value: isPlaying)
                        .scaleEffect(pulsePlay ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulsePlay)
                }
                // PLAY-PRESS CIRCLE (NowPlayingButton.svg, traced from the
                // official app at 3x): pressing blooms a 172px/3 = 57.33pt
                // #D9D9D9 @10% circle BEHIND the glyph while the glyph itself
                // shrinks to the SVG's pressed size (77x85px ≈ 0.80 of our
                // 31.7x35.7 frame). At rest the circle is scaled back UP to
                // 71.5pt (the same glyph:circle ratio, unshrunk) at 0% — so on
                // touch-down the circle SHRINKS while fading in, in sync with
                // the glyph shrink; on release both ease back out. One spring
                // on isPressed drives all three values together, and the
                // circle lives in .background so the traced 31.7x35.7 layout
                // slot (and the 73/69.33 ink gaps) never move.
                .buttonStyle(PlayCirclePressStyle())
                .padding(.trailing, Design.NowPlaying.transportPlayGap) // gives the reference app's 69.33 ink gap
                Button(action: { firePulse(\.pulseNext); onNext() }) {
                    BigIcon(name: "forward.fill", size: Design.NowPlaying.transportSkipFont)
                        .frame(width: Design.NowPlaying.transportSkipWidth, height: Design.NowPlaying.transportSkipHeight)
                        // Same tap pulse as play/pause (shrink on tap, spring
                        // back on release) — no travel, no press circle, no
                        // icon swap.
                        .scaleEffect(pulseNext ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulseNext)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .disabled(currentTrack == nil) // placeholder: nothing to play
            .padding(.top, compact ? 0 : Design.NowPlaying.transportTop)
    }
}
