import SwiftUI

// In-place queue state of Now Playing (Frame 3, ~/Downloads/Frame 3.svg,
// 1170x2532 px @3x = 390x844 pt). Layout flows from the top:
//   header HStack (top 79): [art 72x72] [VStack song/artist] [Spacer] [star, 3dot]
//   4 mode pills sit right below the header (top 166, 15pt below the art)
//   then either the Continue Playing list (real up-next rows, "Queue View
//   (Continue Playing)" trace) or the empty-queue text.
// The song block, playback bar, times, transport, volume row and bottom row
// are shared with the normal state and stay untouched.
//
// Continue Playing geometry (measured from the user traces + OCR, all px/3):
//   pills row bottom is at y=204; subhead cap-top 224.3 ("Continue Playing"),
//   "From <album>" cap-top 245.3, first row art-top 273, row pitch 56pt, list
//   viewport ends ~545 (just above the playback bar) with fades at both edges.
//   Row: 48x48 art at x32 (rx5), title/artist text at x93, drag handle 22pt
//   wide whose right edge sits 35pt from the screen edge. No dividers.
//
// The list enters exactly like the empty-queue text does (same fade + 40pt
// slide, same 0.22s delay) — one animated slot, content by data.
struct QueueHeaderOverlay: View {
    let song: Song
    let artists: String
    let visible: Bool
    /// Upcoming queue entries (AFTER the current track), in play order.
    var upNext: [MediaItem] = []
    /// Source label under "Continue Playing" ("From 16*29", …).
    var sourceLabel: String? = nil
    /// Called with the tapped row's index in `upNext`.
    var onPlayUpNext: (Int) -> Void = { _ in }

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

    private var hasUpNext: Bool { !upNext.isEmpty }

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

            // --- below the pills: Continue Playing list OR empty text ---
            // Both live in ONE animated slot (same fade + slide, same 0.22s
            // delay), so switching between data states never re-animates.
            Group {
                if hasUpNext {
                    continuePlayingList
                } else {
                    // empty-queue text, positioned relative to the pills
                    Text("There's no music in the queue.")
                        .font(.system(size: 17))
                        .foregroundStyle(.white.opacity(0.65))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 106) // pills bottom 204 -> text top 310
                }
            }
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

    // MARK: - Continue Playing list

    /// "Continue Playing" + "From <album>" subheads and the scrollable
    /// up-next list, positioned below the pills (pills bottom 204) per the
    /// queue trace. Rows: 56pt pitch, no dividers, tap = play that entry.
    private var continuePlayingList: some View {
        VStack(alignment: .leading, spacing: 0) {
            // gap pills bottom 204 -> subhead cap-top 224.3 = 20.3
            Text("Continue Playing")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: 16, alignment: .top)
                .padding(.leading, 33)
                .padding(.top, 20.3)

            if let sourceLabel {
                // gap subhead box bottom 240.3 -> From cap-top 245.3 = 5
                Text(sourceLabel)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.6))
                    .frame(height: 9, alignment: .top)
                    .padding(.leading, 33)
                    .padding(.top, 5)
            }

            // gap From box bottom ~254.3 -> first row art-top 273 = 18.7
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(upNext.enumerated()), id: \.element.id) { index, item in
                        Button {
                            onPlayUpNext(index)
                        } label: {
                            UpNextRow(item: item, artists: artistsText(for: item))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 18.7)
            }
            // viewport: 273 -> 545 (list cuts off just above the playback
            // bar, which starts ~549); 56pt rows -> ~4.8 rows visible.
            .frame(height: 272)
            .mask {
                // soft fades at both edges: content disappears under the
                // pills (top) and above the playback bar (bottom)
                VStack(spacing: 0) {
                    LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                        .frame(height: 24)
                    Color.black
                    LinearGradient(stops: [
                        .init(color: .black, location: 0),
                        .init(color: .clear, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                        .frame(height: 40)
                }
            }
        }
    }

    private func artistsText(for item: MediaItem) -> String {
        if !item.artistName.isEmpty { return item.artistName }
        if let albumArtist = item.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return item.albumTitle ?? ""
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

// One Continue Playing / History row. Traced geometry (Queue View svg):
//   art 48x48 at x32 (rx 15px/3 = 5), text column at x93 (art right edge 80
//   + 13 gap), drag handle 66x34 px = 22x11.33 whose right edge is 35pt from
//   the screen edge; row pitch 56pt, no divider lines.
private struct UpNextRow: View {
    let item: MediaItem
    let artists: String

    var body: some View {
        HStack(spacing: 0) {
            Group {
                if let url = item.artworkURL {
                    ArtworkView(url: url, size: 48)
                } else {
                    Image("CoverArt")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 5))

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(artists)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
            }
            .padding(.leading, 13)

            Spacer(minLength: 0)

            // drag handle (≡) — right edge 35pt from the screen edge
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.35))
                .frame(width: 22, height: 11.33)
        }
        .padding(.leading, 32)  // art left edge x32
        .padding(.trailing, 35) // handle right edge 355 = 390 - 35
        .frame(height: 56)
        .contentShape(Rectangle())
        .foregroundStyle(.white)
    }
}
