import SwiftUI

// MARK: - Edge fades

/// Content disappears under the pills (top) and above the playback bar
/// (bottom). Each fade lets go when the list rests at that edge, so rows at rest
/// render at full opacity — never dimmed by a permanent mask. Shared by the
/// queue/history lists and the lyrics pane, which sit in the same slot.
struct ListFadeMask: View {
    let atTop: Bool
    let atBottom: Bool

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if atTop {
                    Color.black
                } else {
                    LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
            }
            .frame(height: Design.NowPlaying.listFadeTopHeight)
            Color.black
            Group {
                if atBottom {
                    Color.black
                } else {
                    LinearGradient(stops: [
                        .init(color: .black, location: 0),
                        .init(color: .clear, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
            }
            .frame(height: Design.NowPlaying.listFadeBottomHeight)
        }
    }
}
