import SwiftUI
import TipKit
import UniformTypeIdentifiers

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
// jumps between them (the reference app's behavior).
/// Which pane fills the slot below the mode pills. Lyrics live here rather
/// than in a sheet so the screen keeps one set of chrome — the header, the mode
/// pills and the scrolling slot are shared, exactly as Queue and History share
/// them.
enum QueueTab: Hashable {
    case queue
    case history
    case lyrics
    case comments
}

struct QueueHeaderOverlay: View {
    let song: Song
    let artists: String
    let visible: Bool
    /// Scroll-collapse state is owned UPSTREAM (NowPlayingView) so the album
    /// art — which lives in NowPlayingView, not here — hides with the header
    /// on scroll. The overlay's own header text/circles mirror it.
    @Binding var collapsed: Bool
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
    /// Which pane fills the slot below the pills. Owned by NowPlayingView so the
    /// lyrics button on the bottom row can open straight into lyrics.
    @Binding var tab: QueueTab
    /// The playing item, for lyric lookup (nil when nothing is loaded).
    var currentTrack: MediaItem? = nil
    /// Live playback position — observed ONLY by the lyrics pane, which is the
    /// one thing here that changes continuously.
    let clock: PlaybackClock
    /// Tap-a-lyric-line → seek there.
    var onSeek: (TimeInterval) -> Void = { _ in }
    /// Now Playing's Go to Album / Go to Artist rows, so this ⋯ menu matches its own.
    var menuNavRows: (() -> [UIMenuElement])? = nil
    var showsComments = false
    var onComments: () -> Void = {}
    var onOpenFullHistory: (() -> Void)? = nil
    /// Live playback state for the mode pills (shuffle / repeat / crossfade).
    @ObservedObject private var player = MusicBackend.shared.player

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    // Timings measured frame-by-frame (60fps) off a reference-app screen
    // recording, tap at t=0 (clip 5.34s->5.83s):
    //   t=0.00 art starts flying to the header; old song row slides up+fades out
    //   t=0.12 pills first visible (still under the fading old row)
    //   t=0.26 art settles; new header text/circles start fading in
    //   t=0.40 header text + pills fully faded in
    //   t=0.46 pills finish sliding up
    @State private var pillsShown = false
    @State private var textShown = false
    // FIX(queue-fade): track scroll edges so the fade mask lets go at the
    // top/bottom — the last row's artist no longer sits in a permanent fade.
    @State private var listAtTop = true
    @State private var listAtBottom = false
    // MENU OVERHAUL: the header 3-dot (next to the favorite star) carries
    // the Now Playing track menu, so the overlay needs the same
    // add-to-playlist / album-view sheets the rest of the app uses, plus
    // live favorite state.
    @ObservedObject private var favorites = FavoritesStore.shared
    @State private var pendingAdd: PendingPlaylistAdd?

    private var hasUpNext: Bool { LibraryState.shared.hasUpNext }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // --- header: art | (song/artist) | (star, 3dot) ---
            HStack(alignment: .center, spacing: 0) {
                // art slot: the big artwork animates into this spot
                Color.clear.frame(width: Design.NowPlaying.queueHeaderArt, height: Design.NowPlaying.queueHeaderArt)

                VStack(alignment: .leading, spacing: Design.NowPlaying.queueHeaderTextGap) {
                    Text(song.title)
                        .font(.system(size: Design.TextSize.body, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Text(artists)
                        .font(.system(size: Design.TextSize.subheadline))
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
                .padding(.leading, Design.NowPlaying.queueHeaderTextLead) // art right edge 104 -> text 116.67
                .offset(y: 3.33)

                Spacer(minLength: 0)

                HStack(spacing: Design.Space.xl) {
                    let isFav = currentTrack.map { favorites.isFavorite(songID: $0.id) } ?? false
                    if showsComments {
                        SongCommentCountButton(isOn: tab == .comments, action: onComments)
                            .padding(.leading, Design.Space.l)
                    }
                    Button {
                        if let track = currentTrack {
                            favorites.toggle(track)
                        }
                    } label: {
                        Image(systemName: FavoriteSymbol.state(isFav))
                            .font(.system(size: Design.NowPlaying.queueFavoriteIcon))
                            .foregroundStyle(.white)
                            // Queue star = Now Playing star: 17.5pt glyph in
                            // the 32pt circle, same -0.75 nudge so it reads
                            // centered.
                            .offset(y: -0.75)
                            .frame(width: Design.Control.small, height: Design.Control.small)
                            .background(Circle().fill(.white.opacity(0.15)))
                    }
                    .buttonStyle(.plain)
                    .disabled(currentTrack == nil)
                    // MENU OVERHAUL (relocated): the track menu lives HERE —
                    // the 3-dot next to the favorite star, the reference app's Now Playing
                    // pattern — not on the shuffle pill. Tap opens it; items
                    // act on the PLAYING track.
                    PlayerDotMenuButton(
                        track: currentTrack,
                        favorited: isFav,
                        onToggleFavorite: {
                            if let track = currentTrack {
                                favorites.toggle(track)
                            }
                        },
                        onAddToPlaylist: { track in
                            pendingAdd = PendingPlaylistAdd(items: [track])
                        },
                        navRows: menuNavRows
                    )
                    // Track Info covers tags — the Edit Tags row is gone.
                }
            }
            .padding(.horizontal, Design.NowPlaying.queueHeaderSide)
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
            // FIX(queue-collapse): fold + FADE THROUGH A WHITE MASK — a plane
            // opacity drop read as "the art and song blink out mid-air"; with
            // the mask the sliding edge dissolves the content away like the
            // list does at its viewport edges. The 12pt gap folds too, so the
            // pills land at the TRUE top rather than 12pt past it.
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .allowsHitTesting(!collapsed)
            .mask(ListFadeMask(atTop: true, atBottom: true))
            .animation(.easeOut(duration: 0.22), value: collapsed)

            // --- 4 mode pills, right below the header. Real controls, not
            // placeholders: shuffle, repeat-all, repeat-one, crossfade.
            // Active pills read full-white on deeper fill; inactive dim.
            // They're queue controls, so they belong to the queue panes — the
            // lyrics pane is just the header and the words.
            if tab != .lyrics && tab != .comments {
                HStack(spacing: Design.NowPlaying.queueModePillGap) {
                    modePill(icon: "shuffle", size: 19, height: 15.3,
                             active: player.isShuffled,
                             label: player.isShuffled ? "Disable shuffle" : "Enable shuffle") {
                        player.toggleShuffle()
                    }
                    // MENU OVERHAUL (relocated): the shuffle pill is a plain
                    // toggle again — the track menu moved to the header 3-dot
                    // (next to the favorite star), the reference app's Now Playing spot.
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
                .padding(.horizontal, Design.NowPlaying.queueHeaderSide)
                // FIX(queue-collapse): the 15pt gap lives with the header and
                // folds to 0 during collapse (restored by the 12pt above).
                // expanded: 15pt below the header art (pills top 166); collapsed:
                // no gap — the row itself sits at the content top (79).
                .padding(.top, collapsed ? 0 : Design.NowPlaying.queuePillsTop)
                .opacity(pillsShown ? 1 : 0)
                .offset(y: pillsShown ? 0 : 40) // slide up while fading in
                // CHOREOGRAPHY: pills fade in + slide up from the bottom, starting
                // when the song/artist/2-dot row is ~50% faded out (~0.075s), and
                // reaching their position as the art settles.
                .animation(pillsShown
                           ? .easeOut(duration: 0.18).delay(0.05)
                           : .easeOut(duration: 0.16), value: pillsShown)
                .animation(.easeOut(duration: 0.22), value: collapsed)
                .transition(.opacity)
            }

            // --- below the pills: Continue Playing list, History, Lyrics, or
            // the empty text --- All live in ONE animated slot (same fade +
            // slide, same 0.22s delay), so switching between panes never
            // re-animates the chrome. The panes jump (opacity crossfade) inside
            // the same slot — you never see two at once.
            Group {
                switch tab {
                case .history:
                    historyList
                        .transition(.opacity)
                case .comments:
                    SongCommentsPane(clock: clock, onSeek: onSeek)
                        .transition(.opacity)
                case .lyrics:
                    LyricsPane(track: currentTrack,
                               clock: clock,
                               onSeek: onSeek,
                               onEdges: { top, bottom in
                                   listAtTop = top
                                   listAtBottom = bottom
                               })
                        .transition(.opacity)
                case .queue:
                    if hasUpNext {
                        continuePlayingList
                            .transition(.opacity)
                    } else {
                        // empty-queue text, positioned relative to the pills
                        Text("There's no music in the queue.")
                            .font(.system(size: Design.TextSize.body))
                            .foregroundStyle(.white.opacity(0.65))
                            .frame(maxWidth: .infinity)
                            .padding(.top, Design.NowPlaying.queueEmptyTextTop) // pills bottom 204 -> text top 310
                            .overlay(alignment: .top) {
                                subheadRow(title: "Continue Playing") {
                                    historyToggle()
                                }
                                .padding(.top, Design.NowPlaying.queueSubheadTop)
                            }
                            .transition(.opacity)
                    }
                }
            }
            .opacity(textShown ? 1 : 0)
            .offset(y: textShown ? 0 : 40)
            // CHOREOGRAPHY: the list (or no-queue text) fades in when the pills
            // are ~50% faded in / 50% up (~0.14s into the transition).
            .animation(textShown
                       ? .easeOut(duration: 0.18).delay(0.14)
                       : .easeOut(duration: 0.16), value: textShown)
            .animation(.easeInOut(duration: 0.18), value: tab)
        }
        .padding(.top, Design.NowPlaying.queueHeaderTop) // header top at trace 237px / 3
        .frame(maxWidth: .infinity, alignment: .top)
        .allowsHitTesting(visible)
        // The mode pills row (queue controls) is inserted and removed as the
        // pane changes, which shifts everything below it — animate that slide so
        // the lyrics don't jump when the pills disappear.
        .animation(.easeInOut(duration: 0.18), value: tab)
        // Pane switches tick: the bottom-row buttons are silent, so the
        // selection haptic lives here and covers every path (buttons,
        // subhead toggles, auto-reset on close).
        .sensoryFeedback(.selection, trigger: tab)
        .onChange(of: visible) { _, shown in
            // INSTANT TOGGLE: the queue button is a hard switch, so the overlay
            // content snaps in/out with no fade. (The .animation(nil) modifiers
            // above already suppress it; keep the state flips plain too.)
            pillsShown = shown
            textShown = shown
            if !shown {
                collapsed = false
                tab = .queue
            }
        }
        .onChange(of: tab) { _, newTab in
            // The lyrics pane never folds the header away, so make sure it's
            // open when the pane is entered — the queue list may have been
            // scrolled down (header collapsed) before the lyrics button was
            // tapped, and the artwork row must be on screen for lyrics.
            if newTab == .lyrics || newTab == .comments { collapsed = false }
        }
        // MENU OVERHAUL: the shuffle pill's menu presents the same flows as
        // the rest of the app — AddToPlaylistSheet for "Add to a Playlist"
        // and the full LocalAlbumView (traced album detail with working
        // play/shuffle/archive wiring) for "Go to Album".
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

}

extension QueueHeaderOverlay {

    // MARK: - Shared subhead chrome (Continue Playing ⇄ History)

    /// The subhead row used by both lists: leading title, trailing controls.
    /// Continue Playing → a History toggle; History → Clear + back. Controls
    /// are 16pt tall so the measured subhead→list geometry never drifts.
    private func subheadRow(title: String,
                            @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: Design.Space.m) {
            // FIX(queue-cutoff): was height 16 for a 17pt font — descenders
            // (p/y) clipped. 21 fits the line box; row stays 21.
            Text(title)
                .font(.system(size: Design.TextSize.body, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: Design.NowPlaying.queueSubheadHeight, alignment: .top)
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.leading, Design.NowPlaying.queueSubheadSide)
        .padding(.trailing, Design.NowPlaying.queueSubheadSide)
        .frame(height: Design.NowPlaying.queueSubheadHeight, alignment: .top)
    }

    /// One compact control in a subhead row (16pt tall — never grows the row).
    private func subheadButton(icon: String, title: String? = nil,
                               color: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Design.NowPlaying.iconGap) {
                if let title {
                    Text(title)
                        .font(.system(size: Design.TextSize.caption, weight: .semibold))
                }
                Image(systemName: icon)
                    .font(.system(size: Design.TextSize.caption2, weight: .semibold))
            }
            .foregroundStyle(color)
            .frame(height: Design.NowPlaying.queueTextLineHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func historyToggle() -> some View {
        subheadButton(icon: tab == .history ? "chevron.left" : "clock.arrow.circlepath",
                      title: tab == .history ? "Up Next" : nil,
                      color: tab == .history ? Palette.secondaryText : .white.opacity(0.85)) {
            withAnimation(.easeInOut(duration: 0.18)) {
                tab = tab == .history ? .queue : .history
            }
        }
        .accessibilityLabel(tab == .history ? "Back to Continue Playing" : "Show History")
    }

    private func clearHistoryButton() -> some View {
        Button(action: onClearHistory) {
            Label("Clear", systemImage: "trash")
        }
        .buttonStyle(.universalCompact)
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
                // FIX(queue-lyrics-btn): the subhead lyrics toggle is gone —
                // the bottom-row lyrics button already opens the pane and the
                // lyrics subhead has its own "Up Next" way back.
                subheadRow(title: "Continue Playing") {
                    historyToggle()
                }
                    .padding(.top, Design.NowPlaying.queueSubheadTop)

                if let sourceLabel {
                    // gap subhead box bottom 240.3 -> From cap-top 245.3 = 5
                    // FIX(queue-cutoff): was height 9 for a 13pt font —
                    // descenders clipped. 16 fits the line box.
                    Text(sourceLabel)
                        .font(.system(size: Design.TextSize.footnote))
                        .foregroundStyle(.white.opacity(0.6))
                        .frame(height: Design.NowPlaying.queueTextLineHeight, alignment: .top)
                        .padding(.leading, Design.NowPlaying.queueSubheadSide)
                        .padding(.top, Design.NowPlaying.queueSourceTop)
                }
            }
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .animation(.easeOut(duration: 0.22), value: collapsed)

            // gap From box bottom ~254.3 -> first row art-top 273 = 18.7
            UpNextList(onPlayUpNext: onPlayUpNext, onEdges: { top, bottom in
                self.listAtTop = top
                self.listAtBottom = bottom
            })
            // viewport: 273 -> 545 (list cuts off just above the playback
            // bar, which starts ~549); 56pt rows -> ~4.8 rows visible. When
            // the header collapses the viewport grows (rows reachable further
            // into the future, per IMG_2457) — expanded keeps the traced size.
            // FIX(queue-collapse): bottom-ANCHORED growth — 272 -> 421 keeps
            // the viewport bottom at the same traced cutoff while the chrome
            // above folds away (see continuePlayingList).
            .frame(height: collapsed ? 413 : 264)
            .animation(.easeOut(duration: 0.22), value: collapsed)
            // FIX(lyrics-collapse): only the queue pane's own scroll folds
            // the header — the outgoing pane's detector firing mid-transition
            // is what carried a hidden header into lyrics.
            .scrollCollapseDetector(onCollapseChange: { if tab == .queue { self.collapsed = $0 } })
            .mask(ListFadeMask(atTop: listAtTop, atBottom: listAtBottom))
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
                    if let onOpenFullHistory {
                        subheadButton(icon: "calendar.badge.clock", title: "Sessions",
                                      color: .white.opacity(0.85), action: onOpenFullHistory)
                            .accessibilityLabel("Open listening sessions")
                    }
                    clearHistoryButton()
                    historyToggle()
                }
                .padding(.top, Design.NowPlaying.queueSubheadTop)
            }
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .animation(.easeOut(duration: 0.22), value: collapsed)

            if history.isEmpty {
                Text("Nothing played yet.")
                    .font(.system(size: Design.TextSize.body))
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(maxWidth: .infinity)
                    .padding(.top, Design.NowPlaying.queueEmptyTextTop) // keep the empty state's geometry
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
                    .padding(.top, Design.NowPlaying.upNextListTop)
                }
                // FIX(queue-collapse): bottom-ANCHORED growth. Collapsing
            // frees 72 (header) + 15 (pills gap) + 62.3 (subheads) = 149.3pt,
            // so growing 272 -> 421 keeps the viewport BOTTOM at the traced
            // ~537 cutoff while only its top rises. The old 398 let the
            // bottom ride UP 23pt mid-collapse — the list visibly jumped to
            // its new position instead of the chrome folding away beneath it.
            // FIX(lyrics-collapse): same gate as the queue list — a hidden
            // header never leaks into the lyrics pane mid-transition.
            .frame(height: collapsed ? 413 : 264)
                .animation(.easeOut(duration: 0.22), value: collapsed)
                .scrollCollapseDetector(onCollapseChange: { if tab == .history { self.collapsed = $0 } })
                .scrollEdgeTracker(onEdgeChange: { top, bottom in
                    self.listAtTop = top
                    self.listAtBottom = bottom
                })
                .mask(ListFadeMask(atTop: listAtTop, atBottom: listAtBottom))
            }
        }
    }

    // MARK: - Shared helpers

    private func artistsText(for item: MediaItem) -> String {
        UpNextList.artistsText(for: item)
    }

    /// A mode pill: capsule button with active/inactive states and instant
    /// press feedback. Same traced geometry as the old placeholder.
    private func modePill(icon: String, size: CGFloat, height: CGFloat,
                          active: Bool, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size, weight: active ? .semibold : .regular))
                .foregroundStyle(active ? .white : .white.opacity(0.5))
                .frame(width: Design.NowPlaying.queueModePillWidth, height: height)
                .frame(maxWidth: .infinity, maxHeight: Design.NowPlaying.queueModePillMaxHeight)
                .background(Capsule().fill(.white.opacity(active ? 0.3 : 0.15)))
                .contentShape(Capsule())
        }
        .buttonStyle(InstantPressStyle())
        .accessibilityLabel(label)
    }
}

extension LibraryState {
    var queueSongs: [MediaItem] {
        queue.compactMap { song($0) }
    }

    var upNextSongs: [MediaItem] {
        guard queue.indices.contains(queuePosition + 1) else { return [] }
        return queue[(queuePosition + 1)...].compactMap { song($0) }
    }

    var hasUpNext: Bool {
        queue.indices.contains(queuePosition + 1) && queue[(queuePosition + 1)...].contains { song($0) != nil }
    }

    var barSongs: [MediaItem] {
        PlaybackRules.barWindow(position: queuePosition, count: queue.count).compactMap { song(queue[$0]) }
    }
}
