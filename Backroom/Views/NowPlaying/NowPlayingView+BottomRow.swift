import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// Bottom action row, split out of `body` (solver timeout).
    /// Lyrics button — bottom row and the landscape rail share it (outer
    /// padding stays at the call site so the portrait trace is untouched).
    private var lyricsButton: some View {
        let lyricsActive = showQueue && queueTab == .lyrics
        return Button(action: {
                    // Lyrics live in the queue slot, not a sheet, so the screen
                    // keeps one set of chrome and the header follows along.
                    showPane(.lyrics)
                }) {
                    lyricsGlyph("quote.bubble")
                        // Dimmed to a ghost when the track has no lyrics, the
                        // same as any other unavailable control. The state is
                        // known in advance because lookups are warmed for the
                        // playing track and its neighbours.
                        .foregroundStyle(.white.opacity(lyricsOpacity))
                        .blendMode(.plusLighter)
                        .opacity(lyricsActive ? 0 : 1)
                        // Active (reference app): the disc and the quotes are filled; the bubble, outline
                        // and all, is open.
                        .background(
                            Circle()
                                .fill(.white.opacity(0.6))
                                .frame(width: Design.NowPlaying.buttonCircle, height: Design.NowPlaying.buttonCircle)
                                .mask {
                                    // The whole bubble (outline included) is cut out of the disc;
                                    // the fill glyph's quotes are its holes, so they stay filled.
                                    ZStack {
                                        Rectangle()
                                        lyricsGlyph("quote.bubble.fill").blendMode(.destinationOut)
                                    }
                                    .compositingGroup()
                                }
                                .opacity(lyricsActive ? 1 : 0)
                        )
                        // The reference app swaps the two states instantly; showPane's animation faded them.
                        .transaction { $0.animation = nil }
                        // FIX(lyrics-tap): the glyph frame (~22x21) was the
                        // whole hit area, next to the queue button's 44pt
                        // circle — the button felt dead. The hit shape expands
                        // past its bounds WITHOUT any overlay: an overlaying
                        // Color.clear hit-tests ABOVE the button and steals
                        // every tap (that's what broke the button outright).
                        // Inset(-11) widens the shape to ~44pt with zero
                        // layout change.
                        .tapZone(growBy: 11)
                }
                .buttonStyle(DimPressStyle())
                .disabled(currentTrack == nil)
    }

    /// Semibold: the reference app's bubble stroke measured 1.34x ours at regular (IMG_0404).
    private func lyricsGlyph(_ name: String) -> some View {
        Image(icon: name)
            .font(.system(size: Design.NowPlaying.lyricsGlyphFont, weight: .semibold))
            .frame(width: Design.NowPlaying.lyricsGlyphWidth, height: Design.NowPlaying.lyricsGlyphHeight)
    }

    private var airplayButton: some View {
                // glyph — taps open the system AirPlay menu. The picker is
                // near-invisible (opacity keeps hit-testing alive) so the
                // traced glyph stays pixel-exact.
                ZStack {
                    Image(icon: "airplay.audio")
                        .font(.system(size: Design.NowPlaying.airplayFont))
                        .foregroundStyle(.white.opacity(0.56))
                        .blendMode(.plusLighter)
                        .frame(width: Design.Control.tap, height: Design.Control.tap)
                        .opacity(airplayPressed ? DimPressStyle.pressedOpacity : 1)
                        .animation(.easeOut(duration: 0.08), value: airplayPressed)
                    AirPlayRoutePicker(pressed: $airplayPressed)
                        .frame(width: Design.Control.tap, height: Design.Control.tap)
                        .opacity(0.02)
                }
                .contentShape(Rectangle())
                .accessibilityLabel("AirPlay")
    }

    private var queueButton: some View {
                Button(action: { showPane(.queue) }) {
                    Image(icon: "list.bullet")
                        .font(.system(size: Design.NowPlaying.queueGlyphFont))
                        .foregroundStyle(showQueue && queueTab == .queue
                                         ? .black.opacity(0.75) : .white.opacity(0.45))
                        .blendMode(showQueue && queueTab == .queue ? .normal : .plusLighter)
                                                .frame(width: Design.Control.tap, height: Design.Control.tap)
                        .background(
                            Circle()
                                .fill(.white.opacity(showQueue && queueTab == .queue ? 0.6 : 0))
                                .frame(width: Design.NowPlaying.buttonCircle, height: Design.NowPlaying.buttonCircle)
                        )
                        .transaction { $0.animation = nil }
                        .contentShape(Circle())
                }
                .buttonStyle(DimPressStyle())
                .sensoryFeedback(.impact(weight: .light), trigger: showQueue)
    }

    private func bottomRow(compact: Bool = false) -> some View {
            HStack(spacing: 0) {
                // Which pane the overlay is showing decides which bottom-row
                // button reads as pressed — the circle follows the pane you're
                // actually looking at, not just "the queue is open".
                lyricsButton
                airplayButton
                .padding(.leading, Design.NowPlaying.controlRowAirplayGap) // FIX(np-row): left-centre ink gap
                queueButton
                .padding(.leading, Design.NowPlaying.controlRowQueueGap) // FIX(np-row): centre-right ink gap
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .padding(.leading, Design.NowPlaying.controlRowLeading) // FIX(np-row): re-centre asymmetric row
            // FIX(bar-push): matches the 1.8pt shave above the volume row.
            // FIX(np-gap2): measured volume->bottom centre gap 54.0 vs 43.85
            // official -> -10.15 here (was 23.37, already incl. 1.8 bar-push shave).
            .padding(.top, compact ? Design.Space.m : Design.NowPlaying.controlRowTop)
            .padding(.bottom, compact ? 0 : Design.NowPlaying.controlRowBottom) // trace bottom row ends 2362px; screen 2532px
    }
}
