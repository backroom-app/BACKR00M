import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// The art slot + its full flight chain (hide/show, geometry publish,
    /// shadow, play-zoom, queue choreography) WITHOUT the portrait top
    /// padding — portrait and landscape share it, each adding its own.
    var artFlight: some View {
            // gap dragBar.bottom(58) -> art.top(138.33) = 80.33
            // album art box: 211,415 748x748 -> 249.33pt; playing expands to 342pt (visual only)
            // ROUND 45U: the ambient artwork bleed is REMOVED.
            //
            // 45P added a blurred, scaled copy of the cover behind the art at
            // 1.16/26/0.9 — first-cut constants, never fitted. 45T tried to
            // calibrate it and got a null: the blurred-scaled-COPY model does
            // not explain the band (RMS 39.9 vs 40.9 for a flat field).
            //
            // The argument for removing it rather than retuning it: the layer
            // was never decoded from the original shaders. gs4/backgroundLayer have
            // no artwork texture and no UI-layer bleed term, so the only
            // evidence for it was a band diff that 45T showed the field model
            // cannot separate from its own residual. On device it read as the
            // cover's own white/amber shapes showing through as blobs.
            //
            // If a bleed is ever wanted again it needs a captured reference,
            // not a guess — see GOAL.md ROUND 45T for the blocked measurement.
            Group { if nativeMorphActive { Color.clear.frame(width: Design.NowPlaying.artSlotSide, height: Design.NowPlaying.artSlotSide) } else { artSlot } }
            // ANIMATION SPEC (now-playing-animation.md): during the open/
            // dismiss transition the art is carried by the window-level
            // ArtMorphController (curved path, never clipped, above glass and
            // blur) — the in-view art hides for that window and takes over
            // exactly at the fullscreen boundary. (The old framework
            // .popupTransitionTarget() hook never engaged for a SwiftUI
            // custom bar and is replaced by the custom morph.)
            .hiddenPastDismissLanding()
            // The morph's END frame: the art slot's REAL on-screen VISUAL
            // box. Round 7 root cause (device log): the reported global frame
            // ALREADY includes the play-zoom transform when playing (~342pt);
            // the old code multiplied AGAIN (→470pt), the npArtFrame
            // validator rejected those boxes, and the morph stranded at the
            // paused 249.33 size — "doesn't adapt to the expanded album art
            // size". Trust the larger of the reported size and the expected
            // play-zoom floor (queue state excluded: there the art is the
            // small ~98pt header slot and must land there).
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { f in
                lastArtFrame = f
                publishArtEndpoint()
            }
            .onChange(of: isPlaying) { _, _ in publishArtEndpoint() }
            .onChange(of: showQueue) { _, _ in publishArtEndpoint() }
            .onAppear { publishArtEndpoint() }
            // Shadow fades, never pops: mid-flight the overlay carries the
            // shadow (or none, when the tick path flies) — the in-view one
            // eases out at flight start and back in at landing, so the
            // handoff reads as one continuous shadow. Driven by a deferred
            // mirror (next frame), NOT by the flag directly: the flag flips
            // in the same tick as the art hide, and sharing that transaction
            // stretched the art's 1-frame hide into a visible fade-out.
            // TEST 1i (owner): with the framework transition the shadow rides the art and
            // never fades in. Minimized (paused) art = half the shadow (0.2 vs 0.4).
            // Flattened first: otherwise the static art and the animated cover each cast one, and
            // the doubled shadow (measured 0.38 for 0.2) jumped against the flight's at landing.
            .compositingGroup()
            // Paused values fitted to the reference screenshot; the flight mirrors both in amrRunArtShadow.
            .shadow(color: .black.opacity(amrFrameworkTransition
                                          ? (isPlaying ? 0.4 : 0.1)
                                          : (shadowLanded ? 0.4 : 0)),
                    radius: isPlaying ? 30 : 6, y: isPlaying ? 10 : 5)
            // 0.001, not 0: SwiftUI stops hit-testing at 0 and the tap on the cover opens Vitrine.
            .opacity(fullBleedActive && !tallExiting ? 0.001 : 1)
            // Faded with the tall cover only while Now Playing is open: a fade started while it was
            // closed froze part way off screen and left the art dim after the flight.
            .animation(isOpen ? Self.coverSwap : nil, value: fullBleedActive)
            .animation(isOpen ? Self.coverSwap : nil, value: tallExiting)
            .animation(.easeOut(duration: 0.35), value: shadowLanded)
            .animation(.bouncy, value: isPlaying)
            .onChange(of: transition.transitioning) { _, inFlight in
                shadowTask?.cancel()
                shadowTask = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 16_000_000)
                    guard !Task.isCancelled else { return }
                    shadowLanded = !inFlight
                }
            }
                // ONE scaleEffect only: nested scale effects multiply — with the
                // play-zoom (342/249.33) stacked on the queue shrink (72/249.33)
                // the art rendered ~99pt wide in queue state and overlapped the
                // header text.
                // Landscape shrink folds into the SAME scaleEffect (never a
                // second one — nested scales multiply invisibly).
                .scaleEffect((showQueue
                             ? 72.0 / 249.33
                             : (isPlaying ? 342.0 / 249.33 : 1)) * artScaleFactor)
                // Owner: a basic SwiftUI bounce on pause/unpause.
                .animation(.bouncy, value: isPlaying)
                .offset(x: showQueue ? queueArtShift.width : 0, y: showQueue ? queueArtShift.height : 0)
                // Vitrine entry: a plain tap on the cover opens the animated
                // fullscreen art + synced lyrics. Guarded to the Now Playing
                // state (queue owns taps while open) and to real tracks.
                // Safe beside the skip layer: taps never travel far enough to
                // arm a skip, and the art slot holds no other tap action.
                .onTapGesture {
                    if let videoPlayer, !showQueue {
                        MusicVideoScreen.open(videoPlayer)
                        return
                    }
                    #if DEBUG
                    if currentTrack != nil && !showQueue { showVitrineFullscreen = true }
                    #endif
                }

                // Scroll-collapse (IMG_2457): once the queue list scrolls down,
                // the compact header — including the flying album art — folds
                // away so the pills rise to the top and more rows show. The
                // art fades + slides up out of the way with the header.
                // FIX(queue-collapse): the art used to slide -72pt UP while
                // fading — it visibly flew across the (also collapsing)
                // header text and vanished mid-air. But when the header
                // collapses its slot EMPTIES (text/buttons fold away in the
                // same 0.22s), so the art can simply dissolve in place with
                // a small upward drift — no crossing, no clipping, and the
                // timing now matches every other collapse piece exactly.
                .opacity(showQueue && queueCollapsed ? 0 : 1)
                .offset(y: showQueue && queueCollapsed ? -8 : 0)
                .animation(.easeOut(duration: 0.22), value: queueCollapsed)
                // SILKY ART FLIGHT: a fast spring carries the art into the
                // header slot — gentle acceleration off the tap, and no hard
                // stop at the landing (the old linear glide snapped to rest).
                // Settles ~0.26s, matching the measured reference recording
                // ("t=0.26 art settles"). Damping 0.85 keeps any overshoot
                // under a pixel, so the art never visibly crosses the header
                // text. Scale + translation share ONE curve, so the cover
                // stays glued to the straight path between its big and
                // compact slots at every frame.
                .animation(.spring(response: 0.3, dampingFraction: 0.85), value: showQueue)
                // NOTE: the swipe-to-skip gesture no longer lives here. It
                // moved UP to a full-width layer spanning everything above the
                // song title (see `swipeToSkipLayer`), so a swipe anywhere in
                // that region skips — not just a tiny window over the art.
                .popupTransitionTarget()
    }
}
