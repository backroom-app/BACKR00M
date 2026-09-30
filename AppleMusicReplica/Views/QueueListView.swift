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
// SCROLL COLLAPSE (IMG_2457 trace): once the user scrolls the list, the
// compact header (art + song/artist + star/3-dot) hides and the 4 pills rise
// to the top (79..117), so further-upcoming rows become reachable. The pills
// stay pinned/visible the whole time; the list keeps its edge fades and just
// cuts off under the pills and above the playback bar.
//
// The list enters exactly like the empty-queue text does (same fade + 40pt
// slide, same 0.22s delay) — one animated slot, content by data. History is
// the same slot: its own subhead ("History" + Clear) and rows, switched from
// the Continue Playing subhead's control — you can't see both at once, it
// jumps between them (Apple's behavior).
struct QueueHeaderOverlay: View {
    let song: Song
    let artists: String
    let visible: Bool
    /// Scroll-collapse state is owned UPSTREAM (NowPlayingView) so the album
    /// art — which lives in NowPlayingView, not here — hides with the header
    /// on scroll. The overlay's own header text/circles mirror it.
    @Binding var collapsed: Bool
    /// Upcoming queue entries (AFTER the current track), in play order.
    var upNext: [MediaItem] = []
    /// Source label under "Continue Playing" ("From 16*29", …).
    var sourceLabel: String? = nil
    /// Called with the tapped row's index in `upNext`.
    var onPlayUpNext: (Int) -> Void = { _ in }
    /// Recently listened tracks (History mode), newest first.
    var history: [PlayHistoryEntry] = []
    /// History header "Clear" — empties the store.
    var onClearHistory: () -> Void = {}
    /// Called when a History row is tapped (play that track).
    var onPlayHistory: (MediaItem) -> Void = { _ in }
    /// Live playback state for the mode pills (shuffle / repeat / crossfade).
    @ObservedObject private var player = MusicBackend.shared.player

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
    /// Which list fills the slot below the pills.
    @State private var showingHistory = false
    // FIX(queue-fade): track scroll edges so the fade mask lets go at the
    // top/bottom — the last row's artist no longer sits in a permanent fade.
    @State private var listAtTop = true
    @State private var listAtBottom = false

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
                        .truncationMode(.tail)
                    Text(artists)
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.65))
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                // FIX(queue-cutoff): bound the text column so long titles
                // truncate with … instead of overflowing into the circles
                // and getting clipped mid-letter by the header .clipped().
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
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
                            // FIX(star-center): match the Now Playing star —
                            // nudge up so the glyph reads centered.
                            .offset(y: -0.75)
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
            // CHOREOGRAPHY: the compact header fades in at the top right after
            // the original song/artist/2-dot row starts flying up + fading out.
            // Delay 0.12: lands the text ~0.24s, right as the (spring) artwork
            // settles into the header slot (~0.26s) — text never races the art.
            .animation(visible
                       ? .easeInOut(duration: 0.12).delay(0.12)
                       : .easeOut(duration: 0.12), value: visible)
            // Scroll-collapse: this whole block (72pt + the pills' 15pt gap)
            // folds to nothing so the pills below land at the top (79).
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .allowsHitTesting(!collapsed)
            .animation(.easeOut(duration: 0.2), value: collapsed)

            // --- 4 mode pills, right below the header. Real controls, not
            // placeholders: shuffle, repeat-all, repeat-one, crossfade.
            // Active pills read full-white on deeper fill; inactive dim.
            HStack(spacing: 13) {
                modePill(icon: "shuffle", size: 19, height: 15.3,
                         active: player.isShuffled,
                         label: player.isShuffled ? "Disable shuffle" : "Enable shuffle") {
                    player.toggleShuffle()
                }
                modePill(icon: "repeat", size: 18, height: 15,
                         active: player.repeatMode == .all,
                         label: "Repeat all") {
                    player.setRepeatMode(player.repeatMode == .all ? .off : .all)
                }
                modePill(icon: "repeat.1", size: 22, height: 10.3,
                         active: player.repeatMode == .one,
                         label: "Repeat one") {
                    player.setRepeatMode(player.repeatMode == .one ? .off : .one)
                }
                modePill(icon: "waveform", size: 17.3, height: 12.7,
                         active: player.isCrossfadeEnabled,
                         label: player.isCrossfadeEnabled ? "Disable crossfade" : "Enable crossfade") {
                    player.toggleCrossfade()
                }
            }
            .padding(.horizontal, 32)
            // expanded: 15pt below the header art (pills top 166); collapsed:
            // no gap — the row itself sits at the content top (79).
            .padding(.top, collapsed ? 0 : 15)
            .opacity(pillsShown ? 1 : 0)
            .offset(y: pillsShown ? 0 : 40) // slide up while fading in
            // CHOREOGRAPHY: pills fade in + slide up from the bottom, starting
            // when the song/artist/2-dot row is ~50% faded out (~0.075s), and
            // reaching their position as the art settles.
            .animation(pillsShown
                       ? .easeOut(duration: 0.18).delay(0.05)
                       : .easeOut(duration: 0.16), value: pillsShown)
            .animation(.easeOut(duration: 0.2), value: collapsed)

            // --- below the pills: Continue Playing list, History, or the
            // empty text --- Both live in ONE animated slot (same fade + slide,
            // same 0.22s delay), so switching between data states never
            // re-animates. History vs Continue Playing jump (opacity crossfade)
            // inside the same slot — you never see both at once.
            Group {
                if showingHistory {
                    historyList
                        .transition(.opacity)
                } else if hasUpNext {
                    continuePlayingList
                        .transition(.opacity)
                } else {
                    // empty-queue text, positioned relative to the pills
                    Text("There's no music in the queue.")
                        .font(.system(size: 17))
                        .foregroundStyle(.white.opacity(0.65))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 106) // pills bottom 204 -> text top 310
                        .transition(.opacity)
                }
            }
            .opacity(textShown ? 1 : 0)
            .offset(y: textShown ? 0 : 40)
            // CHOREOGRAPHY: the list (or no-queue text) fades in when the pills
            // are ~50% faded in / 50% up (~0.14s into the transition).
            .animation(textShown
                       ? .easeOut(duration: 0.18).delay(0.14)
                       : .easeOut(duration: 0.16), value: textShown)
            .animation(.easeInOut(duration: 0.18), value: showingHistory)
        }
        .padding(.top, 79) // header top at trace 237px / 3
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(visible)
        .onChange(of: visible) { _, shown in
            // INSTANT TOGGLE: the queue button is a hard switch, so the overlay
            // content snaps in/out with no fade. (The .animation(nil) modifiers
            // above already suppress it; keep the state flips plain too.)
            pillsShown = shown
            textShown = shown
            if !shown {
                collapsed = false
                showingHistory = false
            }
        }
    }

    // MARK: - Shared subhead chrome (Continue Playing ⇄ History)

    /// The subhead row used by both lists: leading title, trailing controls.
    /// Continue Playing → a History toggle; History → Clear + back. Controls
    /// are 16pt tall so the measured subhead→list geometry never drifts.
    private func subheadRow(title: String,
                            @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: 8) {
            // FIX(queue-cutoff): was height 16 for a 17pt font — descenders
            // (p/y) clipped. 21 fits the line box; row stays 21.
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: 21, alignment: .top)
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.leading, 33)
        .padding(.trailing, 33)
        .frame(height: 21, alignment: .top)
    }

    /// One compact control in a subhead row (16pt tall — never grows the row).
    private func subheadButton(icon: String, title: String? = nil,
                               color: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 3) {
                if let title {
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                }
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(color)
            .frame(height: 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func historyToggle() -> some View {
        subheadButton(icon: showingHistory ? "chevron.left" : "clock.arrow.circlepath",
                      title: showingHistory ? "Up Next" : nil,
                      color: showingHistory ? Palette.secondaryText : .white.opacity(0.85)) {
            withAnimation(.easeInOut(duration: 0.18)) { showingHistory.toggle() }
        }
        .accessibilityLabel(showingHistory ? "Back to Continue Playing" : "Show History")
    }

    private func clearHistoryButton() -> some View {
        subheadButton(icon: "trash", title: "Clear", color: Palette.pillIcon) {
            onClearHistory()
        }
        .accessibilityLabel("Clear history")
    }

    // MARK: - Continue Playing list

    /// "Continue Playing" + "From <album>" subheads and the scrollable
    /// up-next list, positioned below the pills (pills bottom 204) per the
    /// queue trace. Rows: 56pt pitch, no dividers, tap = play that entry.
    private var continuePlayingList: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Subheads fold away during scroll-collapse (IMG_2457) so the
            // freed space turns into visible rows; the ScrollView below is
            // NOT folded, only its frame grows.
            Group {
                // gap pills bottom 204 -> subhead cap-top 224.3 = 20.3
                subheadRow(title: "Continue Playing") { historyToggle() }
                    .padding(.top, 20.3)

                if let sourceLabel {
                    // gap subhead box bottom 240.3 -> From cap-top 245.3 = 5
                    // FIX(queue-cutoff): was height 9 for a 13pt font —
                    // descenders clipped. 16 fits the line box.
                    Text(sourceLabel)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(height: 16, alignment: .top)
                        .padding(.leading, 33)
                        .padding(.top, 5)
                }
            }
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .animation(.easeOut(duration: 0.2), value: collapsed)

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
            // bar, which starts ~549); 56pt rows -> ~4.8 rows visible. When
            // the header collapses the viewport grows (rows reachable further
            // into the future, per IMG_2457) — expanded keeps the traced size.
            .frame(height: collapsed ? 398 : 272)
            .animation(.easeOut(duration: 0.22), value: collapsed)
            .scrollCollapseDetector(onCollapseChange: { self.collapsed = $0 })
            .scrollEdgeTracker(onEdgeChange: { top, bottom in
                self.listAtTop = top
                self.listAtBottom = bottom
            })
            .mask(listFadeMask)
        }
    }

    // MARK: - History list

    /// History subhead ("History" + Clear + back toggle) over the recently
    /// listened rows — same row geometry, same fades, same slot.
    private var historyList: some View {
        VStack(alignment: .leading, spacing: 0) {
            // History subhead row: title left, Clear + back right. Folds with
            // the collapse like Continue Playing's subheads.
            Group {
                subheadRow(title: "History") {
                    clearHistoryButton()
                    historyToggle()
                }
                .padding(.top, 20.3)
            }
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .animation(.easeOut(duration: 0.2), value: collapsed)

            if history.isEmpty {
                Text("Nothing played yet.")
                    .font(.system(size: 17))
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 106) // keep the empty state's geometry
                Spacer(minLength: 0)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(history) { entry in
                            Button {
                                onPlayHistory(entry.item)
                            } label: {
                                UpNextRow(item: entry.item,
                                          artists: artistsText(for: entry.item))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 18.7)
                }
                .frame(height: collapsed ? 398 : 272)
                .animation(.easeOut(duration: 0.22), value: collapsed)
                .scrollCollapseDetector(onCollapseChange: { self.collapsed = $0 })
                .scrollEdgeTracker(onEdgeChange: { top, bottom in
                    self.listAtTop = top
                    self.listAtBottom = bottom
                })
                .mask(listFadeMask)
            }
        }
    }

    // MARK: - Shared helpers

    /// Edge fades: content disappears under the pills (top) and above the
    /// playback bar (bottom). Each fade lets go when the list rests at that
    /// edge, so rows at rest render at full opacity — never dimmed by a
    /// permanent mask.
    private var listFadeMask: some View {
        VStack(spacing: 0) {
            Group {
                if listAtTop {
                    Color.black
                } else {
                    LinearGradient(stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
            }
            .frame(height: 24)
            Color.black
            Group {
                if listAtBottom {
                    Color.black
                } else {
                    LinearGradient(stops: [
                        .init(color: .black, location: 0),
                        .init(color: .clear, location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
            }
            .frame(height: 40)
        }
    }

    private func artistsText(for item: MediaItem) -> String {
        if !item.artistName.isEmpty { return item.artistName }
        if let albumArtist = item.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return item.albumTitle ?? ""
    }

    /// A mode pill: capsule button with active/inactive states and instant
    /// press feedback. Same traced geometry as the old placeholder.
    private func modePill(icon: String, size: CGFloat, height: CGFloat,
                          active: Bool, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size, weight: active ? .semibold : .regular))
                .foregroundStyle(active ? .white : .white.opacity(0.5))
                .frame(width: 71.67, height: height)
                .frame(maxWidth: .infinity, maxHeight: 38)
                .background(Capsule().fill(.white.opacity(active ? 0.3 : 0.15)))
                .contentShape(Capsule())
        }
        .buttonStyle(InstantPressStyle())
        .accessibilityLabel(label)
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

/// Reports when the user starts scrolling a queue list down (past a 6pt
/// threshold) so the chrome can collapse; expanding back at the top restores
/// the compact header. iOS 18 scroll geometry, used on every visible frame.
private extension View {
    func scrollCollapseDetector(onCollapseChange: @escaping (Bool) -> Void) -> some View {
        onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.y
        } action: { _, offsetY in
            onCollapseChange(offsetY > 6)
        }
    }

    /// FIX(queue-fade): reports whether the list rests at its top / bottom
    /// edge so the fade mask can let go there.
    func scrollEdgeTracker(onEdgeChange: @escaping (Bool, Bool) -> Void) -> some View {
        onScrollGeometryChange(for: EdgeScrollState.self) { geometry in
            EdgeScrollState(
                offsetY: geometry.contentOffset.y,
                contentHeight: geometry.contentSize.height,
                containerHeight: geometry.containerSize.height
            )
        } action: { _, state in
            onEdgeChange(state.offsetY <= 1,
                         state.offsetY + state.containerHeight >= state.contentHeight - 1)
        }
    }
}

/// Equatable snapshot of a queue list's scroll position for edge tracking.
private struct EdgeScrollState: Equatable {
    var offsetY: CGFloat
    var contentHeight: CGFloat
    var containerHeight: CGFloat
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

            // FIX(queue-cutoff): bound the text column so long titles
            // truncate with … instead of overflowing under the drag
            // handle and clipping mid-letter.
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(artists)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .padding(.leading, 13)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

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
