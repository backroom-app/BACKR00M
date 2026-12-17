import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// Drag grabber, split out of `body` (solver timeout). Always visible,
    /// including the queue state — hiding it left the queue with no grabber.
    private var dragBarOpacity: CGFloat {
        // Native morph: LNPopup progress is never driven (stays 0); body's style gate fades it.
        if nativeMorphActive { return 1 }
        let p = transition.progress
        guard transition.isDismissing else { return max(0, min(1, (p - 0.5) / 0.5)) }
        if transition.interactiveDragActive { return 1 }
        return max(0, min(1, p / dragBarReleaseP))
    }

    var dragBar: some View {
        RoundedRectangle(cornerRadius: Design.NowPlaying.dragBarCorner, style: .continuous)
            .fill(.white.opacity(0.28))
            .frame(width: Design.NowPlaying.dragBarWidth, height: Design.NowPlaying.dragBarHeight)
            .blendMode(.plusLighter)
            .padding(.top, Design.NowPlaying.dragBarTop)
            // Open: hidden until halfway. Dismiss: solid while the finger is down, then
            // fades over the remaining travel after release (owner).
            .opacity(Double(dragBarOpacity))
            .onChange(of: transition.interactiveDragActive) { _, down in
                if !down, transition.isDismissing { dragBarReleaseP = max(transition.progress, 0.001) }
            }
            .onChange(of: transition.transitioning) { _, inFlight in
                if inFlight { dragBarReleaseP = 1 }
            }
    }
}
