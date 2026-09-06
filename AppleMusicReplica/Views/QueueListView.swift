import SwiftUI

// In-place queue state of Now Playing (Frame 3, ~/Downloads/Frame 3.svg,
// 1170x2532 px @3x = 390x844 pt). Layout flows from the top:
//   header HStack (top 79): [art 72x72] [VStack song/artist] [Spacer] [star, 3dot]
//   4 mode pills sit right below the header (top 166, 15pt below the art)
//   empty-queue text sits below the pills (106pt gap, top 310)
// The song block, playback bar, times, transport, volume row and bottom row
// are shared with the normal state and stay untouched (untraced in Frame 3).
struct QueueHeaderOverlay: View {
    let song: Song
    let artists: String
    let visible: Bool

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    // Timings measured frame-by-frame (60fps) off an official-Apple screen
    // recording, tap at t=0 (clip 5.34s->5.83s):
    //   t=0.00 art starts flying to the header; old song row slides up+fades out
    //   t=0.12 pills first visible (still under the fading old row)
    //   t=0.26 art settles; new header text/circles start fading in
    //   t=0.40 header text + pills fully faded in
    //   t=0.46 pills finish sliding up
    @State private var pillsShown = false
    @State private var textShown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // --- header: art | (song/artist) | (star, 3dot) ---
            HStack(alignment: .center, spacing: 0) {
                // art slot: the big artwork animates into this spot
                Color.clear.frame(width: 72, height: 72)

                VStack(alignment: .leading, spacing: 9) {
                    Text(song.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(artists)
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                }
                // text left edge aligns with the loop pill's left edge (116.67):
                // pills row spans 32..358, shuffle pill ends 103.67, +13 gap
                .padding(.leading, 12.67) // art right edge 104 -> text 116.67
                .offset(y: 3.33)

                Spacer(minLength: 0)

                HStack(spacing: 16) {
                    Button(action: {}) {
                        Image(systemName: "star")
                            .font(.system(size: 19))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(.white.opacity(0.15)))
                    }
                    .buttonStyle(.plain)
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16.3))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(.white.opacity(0.15)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 32)
            // header texts + circles: fade in only once the art has settled
            // (measured: fade starts ~0.26s after the tap, done ~0.40s);
            // on close they fade back out immediately with everything else
            .opacity(visible ? 1 : 0)
            // slide UP into place (start below, rise to final position)
            .offset(y: visible ? 0 : 10)
            .animation(visible ? .easeInOut(duration: 0.14).delay(0.26) : .easeInOut(duration: 0.18), value: visible)

            // --- 4 mode pills, right below the header ---
            HStack(spacing: 13) {
                pill(icon: "shuffle", size: 19, height: 15.3)
                pill(icon: "repeat", size: 18, height: 15)
                pill(icon: "repeat.1", size: 22, height: 10.3)
                pill(icon: "waveform", size: 17.3, height: 12.7)
            }
            .padding(.horizontal, 32)
            .padding(.top, 15) // header art bottom 151 -> pills top 166
            .opacity(pillsShown ? 1 : 0)
            .offset(y: pillsShown ? 0 : 40) // slide up while fading in
            // measured: first visible 0.12s after the tap, fade done ~0.40s,
            // slide lands ~0.46s; on close they drop back with everything else
            .animation(pillsShown ? .easeOut(duration: 0.28).delay(0.12) : .easeOut(duration: 0.2), value: pillsShown)

            // --- empty queue text, positioned relative to the pills ---
            Text("There's no music in the queue.")
                .font(.system(size: 17))
                .foregroundStyle(.white.opacity(0.65))
                .frame(maxWidth: .infinity)
                .padding(.top, 106) // pills bottom 204 -> text top 310
                .opacity(textShown ? 1 : 0)
                .offset(y: textShown ? 0 : 40)
                .animation(textShown ? .easeOut(duration: 0.28).delay(0.22) : .easeOut(duration: 0.2), value: textShown)
        }
        .padding(.top, 79) // header top at trace 237px / 3
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .allowsHitTesting(visible)
        .onChange(of: visible) { _, shown in
            // timing lives in the per-element .animation modifiers above
            pillsShown = shown
            textShown = shown
        }
    }

    private func pill(icon: String, size: CGFloat, height: CGFloat) -> some View {
        Image(systemName: icon)
            .font(.system(size: size))
            .foregroundStyle(.white.opacity(0.5))
            .frame(width: 71.67, height: height)
            .frame(maxWidth: .infinity, maxHeight: 38)
            .background(Capsule().fill(.white.opacity(0.15)))
    }
}
