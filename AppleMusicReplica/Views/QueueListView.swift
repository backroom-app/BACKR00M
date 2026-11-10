import ArtistGridKit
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
// jumps between them (Apple's behavior).
/// Which pane fills the slot below the mode pills. Lyrics live here rather
/// than in a sheet so the screen keeps one set of chrome — the header, the mode
/// pills and the scrolling slot are shared, exactly as Queue and History share
/// them.
enum QueueTab: Hashable {
    case queue
    case history
    case lyrics
}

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
    @State private var albumSheet: LocalAlbum?
    @State private var localArtistSheet: String?
    @State private var onlineArtistSheet: OnlineArtist?
    /// ArtistGrid tracker destination for "Go to Album" on a streaming row:
    /// the linked artist plus the era to jump to once the tracker loads.
    @State private var artistGridSheet: ArtistGridDestination?

    /// Local row identities for Continue Playing. The player queue can hold
    /// the same song twice, so rows can't key on item id — and keying on
    /// offset (the old code) meant reorders swapped content in place with no
    /// animation and chased stale indices mid-drag, which read as "reorder
    /// doesn't work". These mirror the player's upNext order exactly (see
    /// syncQueueRows) and give every row a stable identity, so drags move
    /// the row the finger holds with real SwiftUI move animations.
    @State private var queueRows: [QueueRow] = []
    @State private var draggedRowID: UUID?
    /// The dragged row's index when the drag STARTED. Steps during the drag
    /// move local rows only (one cheap array edit + row animation); the
    /// player — whose every move republishes the queue, rebuilds shuffle
    /// state, and writes the session to disk — is committed ONCE here on
    /// release. Committing per step is what made reorder lag while delete
    /// (one commit by construction) stayed smooth.
    @State private var dragStartIndex: Int?
    /// The dragged row's LIVE index, cached at grab and re-based on every
    /// committed step — so each 120 Hz gesture callback is O(1) instead of
    /// two O(n) identity scans over the whole up-next list (the per-frame
    /// hitch behind reorder lag on long queues).
    @State private var dragCurrentIndex: Int?
    /// Single-open swipe reveal: only one row's delete may stand open.
    @State private var openRowID: UUID?
    /// Gesture translation at the last committed reorder step. Deltas are
    /// measured against this — not against the gesture start — so each
    /// 56pt step commits once and exactly once while the finger keeps moving.
    @State private var dragBaseY: CGFloat = 0

    private var hasUpNext: Bool { !upNext.isEmpty }

    /// The current track's library album, for the menu's Go to Album. Nil for
    /// streaming rows (they have no local album view to open) — those fall
    /// through to the ArtistGrid tracker destination below instead.
    private var currentAlbum: LocalAlbum? {
        guard let track = currentTrack else { return nil }
        let key = ArtworkStore.albumKey(for: track) ?? ""
        return MediaLibrary.shared.albums.first(where: { $0.id == "album.\(key)" })
    }

    /// One ArtistGrid tracker to open: the linked artist + the era to jump
    /// to. Identifiable so it can own a sheet.
    private struct ArtistGridDestination: Identifiable {
        let artist: Artist
        let eraName: String?
        var id: String { artist.id + "#" + (eraName ?? "") }
    }

    /// True when the playing row is an ArtistGrid stream with a recoverable
    /// artist link — "Go to Album" stays enabled for it and opens the
    /// artist's tracker at the right era.
    private var canGoToArtistGrid: Bool {
        currentTrack?.isArtistGridStream == true
    }

    /// "Delete from Library" only applies to the current track when its file
    /// actually lives in the library — streaming/module rows have nothing to
    /// remove, so the menu disables itself for them (the swipe machinery in
    /// MusicViews follows the same rule).
    private var canDeleteCurrent: Bool {
        if case .localFile = currentTrack?.source { return true }
        return false
    }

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
                    let isFav = currentTrack.map { favorites.isFavorite(songID: $0.id) } ?? false
                    Button {
                        if let track = currentTrack {
                            favorites.toggle(songID: track.id)
                        }
                    } label: {
                        Image(systemName: isFav ? "star.fill" : "star")
                            .font(.system(size: 17.5))
                            .foregroundStyle(.white)
                            // Queue star = Now Playing star: 17.5pt glyph in
                            // the 32pt circle, same -0.75 nudge so it reads
                            // centered.
                            .offset(y: -0.75)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(.white.opacity(0.15)))
                    }
                    .buttonStyle(.plain)
                    .disabled(currentTrack == nil)
                    // MENU OVERHAUL (relocated): the track menu lives HERE —
                    // the 3-dot next to the favorite star, Apple's Now Playing
                    // pattern — not on the shuffle pill. Tap opens it; items
                    // act on the PLAYING track.
                    PlayerDotMenuButton(
                        track: currentTrack,
                        favorited: isFav,
                        onToggleFavorite: {
                            if let track = currentTrack {
                                favorites.toggle(songID: track.id)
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
            if tab != .lyrics {
                HStack(spacing: 13) {
                    modePill(icon: "shuffle", size: 19, height: 15.3,
                             active: player.isShuffled,
                             label: player.isShuffled ? "Disable shuffle" : "Enable shuffle") {
                        player.toggleShuffle()
                    }
                    // MENU OVERHAUL (relocated): the shuffle pill is a plain
                    // toggle again — the track menu moved to the header 3-dot
                    // (next to the favorite star), Apple's Now Playing spot.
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
                // FIX(queue-collapse): the 15pt gap lives with the header and
                // folds to 0 during collapse (restored by the 12pt above).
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
                case .lyrics:
                    LyricsPane(track: currentTrack,
                               clock: clock,
                               onSeek: onSeek,
                               onEdges: { top, bottom in
                                   listAtTop = top
                                   listAtBottom = bottom
                               },
                               onBack: {
                                   withAnimation(.easeInOut(duration: 0.18)) { tab = .queue }
                               })
                        .transition(.opacity)
                case .queue:
                    if hasUpNext {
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
        .padding(.top, 79) // header top at trace 237px / 3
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
            if newTab == .lyrics { collapsed = false }
        }
        // MENU OVERHAUL: the shuffle pill's menu presents the same flows as
        // the rest of the app — AddToPlaylistSheet for "Add to a Playlist"
        // and the full LocalAlbumView (traced album detail with working
        // play/shuffle/archive wiring) for "Go to Album".
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
        .sheet(item: $albumSheet) { local in
            NavigationStack {
                LocalAlbumView(album: local)
            }
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: Binding(
            get: { localArtistSheet != nil },
            set: { if !$0 { localArtistSheet = nil } }
        )) {
            if let artistName = localArtistSheet {
                NavigationStack {
                    LocalArtistCatalogView(artistName: artistName)
                }
                .preferredColorScheme(.dark)
            }
        }
        .sheet(item: $onlineArtistSheet) { online in
            NavigationStack {
                OnlineArtistView(artist: online)
            }
            .preferredColorScheme(.dark)
        }
        .sheet(item: $artistGridSheet) { dest in
            NavigationStack {
                ArtistCatalogView(artist: dest.artist, jumpToEra: dest.eraName)
            }
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Shuffle-pill menu actions

    /// "Go to Album" for an ArtistGrid stream: resolve the linked artist
    /// (by sheet id from the row, falling back to a name match over the
    /// cached catalog) and open the tracker, jumping to the row's era.
    private func openArtistGridForCurrentTrack() async {
        guard let track = currentTrack, track.isArtistGridStream else { return }
        let artists = (try? await ArtistGridAPI.shared.fetchArtists()) ?? []
        guard !artists.isEmpty else { return }
        // Broken into steps on purpose: the one-expression version (nil-
        // coalescing a sheet-id match with a name-match closure) blew the
        // type-checker past its limit on device builds.
        if let sheet = track.artistGridSheetID,
           let bySheet = artists.first(where: { $0.sheetId == sheet }) {
            artistGridSheet = ArtistGridDestination(artist: bySheet,
                                                    eraName: track.artistGridEraName)
            return
        }
        let names: [String] = [track.albumArtistName, track.artistName].compactMap { $0 }
        for candidate in artists {
            let nameHit = names.contains(where: {
                $0.caseInsensitiveCompare(candidate.name) == .orderedSame
            })
            let baseHit = names.contains(where: {
                $0.caseInsensitiveCompare(candidate.baseName) == .orderedSame
            })
            if nameHit || baseHit {
                artistGridSheet = ArtistGridDestination(artist: candidate,
                                                        eraName: track.artistGridEraName)
                return
            }
        }
    }

    /// Mirror the player's upNext into stable local rows, preserving each
    /// continuing row's identity so reorders animate instead of swapping
    /// content in place. New arrivals get fresh identities; departures drop.
    /// Skipped mid-drag: the drag owns both orders until it ends.
    private func syncQueueRows() {
        guard draggedRowID == nil else { return }
        var carried = queueRows
        var fresh: [QueueRow] = []
        fresh.reserveCapacity(upNext.count)
        for item in upNext {
            if let i = carried.firstIndex(where: { $0.item.id == item.id }) {
                var row = carried.remove(at: i)
                row.item = item
                fresh.append(row)
            } else {
                fresh.append(QueueRow(item: item))
            }
        }
        queueRows = fresh
        if let open = openRowID, !fresh.contains(where: { $0.uid == open }) {
            openRowID = nil
        }
    }

    /// One drag-changed step from the handle of `rowUID`. The dragged row is
    /// found by identity in the LIVE local order, so repeated steps compose
    /// even as earlier steps mutate the array. Local rows move ONLY — the
    /// player commit waits for release (see queueDragEnded + dragStartIndex).
    private func queueDragChanged(rowUID: UUID, dy: CGFloat) {
        if draggedRowID == nil {
            draggedRowID = rowUID
            dragBaseY = 0
            let start = queueRows.firstIndex(where: { $0.uid == rowUID })
            dragStartIndex = start
            dragCurrentIndex = start
        }
        guard draggedRowID == rowUID else { return }
        // Cached live index — no scan. If the rows changed under the drag
        // (track ended mid-gesture) the cache misses and we re-resolve once;
        // a nil resolve stands down until release, which resyncs.
        let currentIdx: Int
        if let cached = dragCurrentIndex,
           queueRows.indices.contains(cached),
           queueRows[cached].uid == rowUID {
            currentIdx = cached
        } else if let resolved = queueRows.firstIndex(where: { $0.uid == rowUID }) {
            currentIdx = resolved
            dragCurrentIndex = resolved
        } else {
            return
        }
        // Visual offset is only the SINCE-LAST-STEP remainder, so the row
        // tracks the finger instead of jumping on every commit.
        let step: CGFloat = 56
        let deltaRows = Int(((dy - dragBaseY) / step).rounded())
        if deltaRows != 0 {
            let target = min(max(currentIdx + deltaRows, 0), queueRows.count - 1)
            if target != currentIdx {
                // Deliberately UNANIMATED: each step used to spring all rows
                // (0.25 s), so a normal drag stacked dozens of overlapping
                // springs and the list stuttered under the finger. The slot
                // swap is instant; the dragged row itself still tracks the
                // finger smoothly via dragTranslationY, and release keeps
                // its spring (see queueDragEnded).
                queueRows.move(fromOffsets: IndexSet(integer: currentIdx),
                               toOffset: target > currentIdx ? target + 1 : target)
                dragCurrentIndex = target
                // Rebase: the committed steps are consumed; only the
                // remainder stays visible.
                dragBaseY += CGFloat(target - currentIdx) * step
            }
        }
    }

    /// Release: the ONE player commit for the whole drag — a single
    /// remove+insert from the drag-start index to the drop index — then the
    /// local rows resync to whatever the player holds. Skipped when the
    /// queue changed underneath the drag (track ended mid-drag), where a
    /// stale start index would corrupt the order; the resync then just
    /// snaps the rows back to the player's truth.
    private func queueDragEnded() {
        let start = dragStartIndex
        // Live index needs no rescan — but if the queue changed under the
        // drag it may disagree with the rows; resolve then, and only commit
        // when the count still matches the player (else resync snaps back).
        let end: Int? = {
            if let droppedUID = draggedRowID,
               let cached = dragCurrentIndex,
               queueRows.indices.contains(cached),
               queueRows[cached].uid == droppedUID { return cached }
            if let droppedUID = draggedRowID {
                return queueRows.firstIndex(where: { $0.uid == droppedUID })
            }
            return nil
        }()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
            draggedRowID = nil
            dragBaseY = 0
            dragStartIndex = nil
            dragCurrentIndex = nil
        }
        if let start,
           let end,
           end != start,
           queueRows.count == playerUpNextCount {
            player.moveUpNext(from: start, to: end)
        }
        syncQueueRows()
    }

    /// The player's live up-next length, for validating a drag commit.
    private var playerUpNextCount: Int {
        max(0, player.queue.count - (player.queuePosition + 1))
    }

    private func openArtistForCurrentTrack() {
        guard let track = currentTrack else { return }
        let artist = track.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !artist.isEmpty else { return }
        let hasLocal = LocalSearchIndex.shared.songs.contains {
            $0.artistName.caseInsensitiveCompare(artist) == .orderedSame
            || ($0.albumArtistName?.caseInsensitiveCompare(artist) == .orderedSame)
        }
        if hasLocal {
            localArtistSheet = artist
        } else {
            onlineArtistSheet = OnlineArtist(
                provider: .itunes,
                artistID: artist,
                name: artist,
                artworkURL: track.artworkURL,
                subtitle: "Artist"
            )
        }
    }

    /// Delete from Library: the app's delete semantic is ARCHIVE — the file
    /// moves to Documents/Archive (never trashed) and the library rescans, so
    /// the playing row disappears without losing data. Streaming/module rows
    /// are unreachable here (the menu disables itself via canDeleteCurrent).
    private func deleteCurrentFromLibrary() {
        guard let track = currentTrack,
              case .localFile(let fileURL) = track.source,
              (try? LibraryScanner.archiveFile(at: fileURL)) != nil else { return }
        Task { await MediaLibrary.shared.refresh() }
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
        subheadButton(icon: tab == .history ? "chevron.left" : "clock.arrow.circlepath",
                      title: tab == .history ? "Up Next" : nil,
                      color: tab == .history ? Palette.secondaryText : .white.opacity(0.85)) {
            withAnimation(.easeInOut(duration: 0.18)) {
                tab = tab == .history ? .queue : .history
            }
        }
        .accessibilityLabel(tab == .history ? "Back to Continue Playing" : "Show History")
    }

    private func backToQueueButton() -> some View {
        subheadButton(icon: "chevron.left", title: "Up Next", color: Palette.secondaryText) {
            withAnimation(.easeInOut(duration: 0.18)) { tab = .queue }
        }
        .accessibilityLabel("Back to Continue Playing")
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
                // FIX(queue-lyrics-btn): the subhead lyrics toggle is gone —
                // the bottom-row lyrics button already opens the pane and the
                // lyrics subhead has its own "Up Next" way back.
                subheadRow(title: "Continue Playing") {
                    historyToggle()
                }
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
            .animation(.easeOut(duration: 0.22), value: collapsed)

            // gap From box bottom ~254.3 -> first row art-top 273 = 18.7
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(queueRows) { row in
                        UpNextInteractiveRow(
                            item: row.item,
                            artists: artistsText(for: row.item),                                isDragging: draggedRowID == row.uid,
                                reorderActive: draggedRowID != nil,
                                dragBase: draggedRowID == row.uid ? dragBaseY : 0,
                            isOpen: openRowID == row.uid,
                            onOpenChange: { open in
                                if open { QueueSwipeTip().invalidate(reason: .actionPerformed) }
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                    if open {
                                        openRowID = row.uid
                                    } else if openRowID == row.uid {
                                        openRowID = nil
                                    }
                                }
                            },
                            onTap: {
                                if let i = queueRows.firstIndex(where: { $0.uid == row.uid }) {
                                    onPlayUpNext(i)
                                }
                            },
                            onDelete: {
                                if let i = queueRows.firstIndex(where: { $0.uid == row.uid }) {
                                    withAnimation(.easeOut(duration: 0.2)) {
                                        queueRows.remove(at: i)
                                        player.removeFromUpNext(at: i)
                                        if openRowID == row.uid { openRowID = nil }
                                    }
                                }
                            },
                            onDragChanged: { dy in queueDragChanged(rowUID: row.uid, dy: dy) },
                            onDragEnded: { queueDragEnded() },
                            showSwipeTip: row.uid == queueRows.first?.uid
                        )
                        .zIndex(draggedRowID == row.uid ? 10 : 0)
                    }
                }
                .padding(.top, 18.7)
            }
            // A reorder drag owns the vertical axis — the list must not
            // scroll under the finger mid-drag.
            .scrollDisabled(draggedRowID != nil)
            .onAppear { syncQueueRows() }
            .onChange(of: upNext) { _, _ in syncQueueRows() }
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
            .scrollEdgeTracker(onEdgeChange: { top, bottom in
                self.listAtTop = top
                self.listAtBottom = bottom
            })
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
                    clearHistoryButton()
                    historyToggle()
                }
                .padding(.top, 20.3)
            }
            .opacity(collapsed ? 0 : 1)
            .frame(height: collapsed ? 0 : nil, alignment: .top)
            .clipped()
            .animation(.easeOut(duration: 0.22), value: collapsed)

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
        if !item.artistName.isEmpty { return item.artistName }
        if let albumArtist = item.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return item.displayAlbum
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
//   art 48x48 at x32 (rx 8.5: the drag highlight's 10 flipped to art
//   proportions, 10 × 48/56), text column at x93 (art right edge 80
//   + 13 gap), drag handle 66x34 px = 22x11.33 whose right edge is 35pt from
//   the screen edge; row pitch 56pt, no divider lines.
private struct UpNextRow: View {
    let item: MediaItem
    let artists: String
    var showSwipeTip: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            Group {
                if let url = item.artworkURL {
                    ArtworkView(url: url, size: 48)
                } else {
                    RoundedRectangle(cornerRadius: 8.5)
                        .fill(Palette.controlBackground)
                        .frame(width: 48, height: 48)
                        .overlay(Image(systemName: "music.note")
                            .font(.system(size: 48 * 0.3))
                            .foregroundStyle(.white.opacity(0.4)))
                        .artworkOutline(size: 48, cornerRadius: 8.5)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8.5))

            // FIX(queue-cutoff): bound the text column so long titles
            // truncate with … instead of overflowing under the drag
            // handle and clipping mid-letter.
            VStack(alignment: .leading, spacing: 2) {
                Text(item.displayTitle)
                    .font(.system(size: 17, weight: .semibold))
                    .popoverTip(showSwipeTip ? QueueSwipeTip() : nil, arrowEdge: .top)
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

/// One Continue Playing row with a stable identity across reorders (the
/// player queue can hold the same song twice, so item id alone can't key
/// rows — see syncQueueRows).
private struct QueueRow: Identifiable {
    let uid = UUID()
    var item: MediaItem
    var id: UUID { uid }
}

/// Interactive wrapper around `UpNextRow` providing:
/// 1. Swipe-left to reveal a red trash action and remove the row from Up Next.
/// 2. Vertical drag on the trailing `line.3.horizontal` handle to reorder rows
///    in place while preserving 100% of the traced `UpNextRow` pixel geometry.
///
/// Tap-vs-gesture arbitration is timestamp-based: ANY drag travel past tap
/// slop (a reorder drag, a swipe, even one that snaps back) stamps
/// `lastNonTap`, and taps landing within 0.35 s of it are swallowed. The old
/// bool flag missed two paths — a reorder drag ending on the row played the
/// song it just moved, and a diagonal swipe that never crossed the
/// horizontal-only threshold did the same — which is where the "slide to
/// delete keeps playing songs" reports came from. Timestamps are stale-safe:
/// a cancelled touch can't eat a later legitimate tap.
/// The open reveal is parent-coordinated (`isOpen`/`onOpenChange`) so only
/// one row's delete stands open at a time.
private struct UpNextInteractiveRow: View {
    let item: MediaItem
    let artists: String
    let isDragging: Bool
    /// True while ANY row is being reordered — gates the swipe gesture so a
    /// grab can't flash the delete reveal on this or any other row.
    let reorderActive: Bool
    /// Travel the parent already consumed into steps (its dragBaseY, updated
    /// on step commits only). The row shows the remainder, so it never
    /// detaches from the finger when a step lands.
    let dragBase: CGFloat
    let isOpen: Bool
    let onOpenChange: (Bool) -> Void
    let onTap: () -> Void
    let onDelete: () -> Void
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: () -> Void
    /// Onboarding: this row's song name carries the swipe-to-remove tip.
    var showSwipeTip: Bool = false

    @State private var swipeX: CGFloat = 0
    @State private var swipedOpen = false
    @State private var lastNonTap = Date.distantPast
    /// The finger's live vertical travel, owned HERE — the parent used to
    /// hold it, which re-rendered the whole list on every frame of travel
    /// (the drag lag + grab stutter). Only this row re-renders now.
    @State private var localY: CGFloat = 0
    private let deleteRevealWidth: CGFloat = 74
    /// Travel past this in any direction means "gesture, not a tap".
    private let tapSlop: CGFloat = 10
    /// A tap landing within this of a gesture's travel is the gesture's own
    /// touch-up — swallow it instead of playing the song.
    private let tapQuietPeriod: TimeInterval = 0.35

    private var tapIsGestureEcho: Bool {
        Date().timeIntervalSince(lastNonTap) < tapQuietPeriod
    }

    private func closeReveal() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            swipeX = 0
            swipedOpen = false
        }
        onOpenChange(false)
    }

    private func openReveal() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            swipeX = -deleteRevealWidth
            swipedOpen = true
        }
        onOpenChange(true)
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            if swipeX < -4 || swipedOpen {
                Button(role: .destructive) {
                    withAnimation(.easeOut(duration: 0.18)) {
                        swipeX = 0
                        swipedOpen = false
                    }
                    onOpenChange(false)
                    onDelete()
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 46)
                        .background(Capsule().fill(Color(hex: 0xFF3B30)))
                }
                .buttonStyle(.plain)
                .padding(.trailing, 24)
                .transition(.opacity)
            }

            ZStack(alignment: .trailing) {
                Button {
                    // A gesture just travelled here (reorder drag ending on
                    // the row, a swipe, a snap-back) — this touch-up is its
                    // echo, not a tap. Swallow it.
                    if tapIsGestureEcho { return }
                    if swipedOpen {
                        closeReveal()
                    } else {
                        onTap()
                    }
                } label: {
                    UpNextRow(item: item, artists: artists, showSwipeTip: showSwipeTip)
                }
                .buttonStyle(.plain)

                // Dedicated 44×56 touch target over the trailing drag handle
                Color.clear
                    .frame(width: 52, height: 56)
                    .contentShape(Rectangle())
                    .padding(.trailing, 18)
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 2)
                            .onChanged { value in
                                // A reorder drag is never a tap — stamp it so
                                // the touch-up can't play the moved song.
                                if abs(value.translation.height) > tapSlop {
                                    lastNonTap = Date()
                                }
                                localY = value.translation.height
                                onDragChanged(value.translation.height)
                            }
                            .onEnded { _ in
                                onDragEnded()
                            }
                    )
            }
            .offset(x: swipeX, y: localY - dragBase)
            .scaleEffect(isDragging ? 1.02 : 1.0)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isDragging ? Color.white.opacity(0.12) : Color.clear)
                    .padding(.horizontal, 18)
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 14)
                    .onChanged { value in
                        // A reorder owns all gestures — ignore the swipe while
                        // any row is grabbed so it can't flash open mid-drag.
                        guard !reorderActive else { return }
                        // Any travel past slop — horizontal OR diagonal — is a
                        // gesture, even if it snaps back or fails the
                        // horizontal-dominance check below.
                        if hypot(value.translation.width, value.translation.height) > tapSlop {
                            lastNonTap = Date()
                        }
                        guard abs(value.translation.width) > abs(value.translation.height) * 1.2 else { return }
                        let base: CGFloat = swipedOpen ? -deleteRevealWidth : 0
                        let next = base + value.translation.width
                        swipeX = min(0, max(-140, next))
                    }
                    .onEnded { value in
                        // A reorder owned this touch — land shut, never open.
                        if reorderActive {
                            swipeX = 0
                            swipedOpen = false
                            onOpenChange(false)
                            return
                        }
                        if hypot(value.translation.width, value.translation.height) > tapSlop {
                            lastNonTap = Date()
                        }
                        guard abs(value.translation.width) > abs(value.translation.height) else { return }
                        // No instant delete on a far swipe: it fired while
                        // the finger was still down and felt out of control.
                        // A far swipe lands on the open reveal; the red trash
                        // button is the only thing that deletes.
                        if swipeX < -deleteRevealWidth * 0.5 || value.translation.width < -100 {
                            openReveal()
                        } else {
                            closeReveal()
                        }
                    }
            )
            // Parent opened another row's reveal — stand down.
            .onChange(of: isOpen) { _, open in
                if !open, swipedOpen {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        swipeX = 0
                        swipedOpen = false
                    }
                }
            }
            // FIX(drag-local): release lands home through the parent's
            // spring (isDragging flips inside it); a grab snaps any swipe
            // reveal shut instantly (the finger is down) so it can't flash.
            .onChange(of: isDragging) { _, dragging in
                if dragging {
                    swipeX = 0
                    swipedOpen = false
                    onOpenChange(false)
                } else {
                    localY = 0
                }
            }
            .onChange(of: reorderActive) { _, active in
                // Another row got grabbed while this one's swipe stood
                // half-open — land shut instead of hovering offset.
                if active, swipeX != 0 {
                    swipeX = 0
                    swipedOpen = false
                    onOpenChange(false)
                }
            }
        }
        .frame(height: 56)
    }
}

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
            .frame(height: 24)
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
            .frame(height: 40)
        }
    }
}

// MARK: - Lyrics

/// Synced lyrics in the queue/history slot.
///
/// The pane observes the playback clock itself (nothing else in the overlay
/// does) and walks the lyric list instead of running a per-line timer: the
/// active line is simply the last one whose timestamp has passed, which stays
/// correct through seeks, pauses and scrubs for free.
///
/// Lyrics come from `LyricsService`, which falls through LRCLIB's line-level
/// entries to Unison's word-level TTML where the community has them. Unsynced
/// results (plain text, no timestamps) render as a static, dimmed block with no
/// highlighting.
///
/// A second, non-blocking pass (`LyricsService.GeniusMeanings`) stamps Genius
/// annotations onto the resolved lines: annotated lines get a dotted underline
/// and tapping one opens the meaning in a bubble instead of seeking.
///
/// Unlike the queue and history lists, this pane never collapses the header:
/// the overlay is opened straight into lyrics and the artwork row is the only
/// context on screen, so it stays put instead of folding away on scroll.
private struct LyricsPane: View {
    let track: MediaItem?
    // FIX(lyrics-clock): must OBSERVE the clock, not just hold it. As a
    // plain `let` the pane never subscribed to the 0.2s tick, so activeIndex
    // (and the per-word fill) only recomputed when something else happened
    // to re-render the pane — the white highlight froze on stale lines
    // ("active lyrics don't always update"). Only the pane subscribes: the
    // header, pills and lists above must NOT re-render 5x a second (that's
    // the whole point of PlaybackClock being its own ObservableObject).
    // (Not `private`: the memberwise init must stay callable with `clock:`
    // from QueueHeaderOverlay — and the struct itself is file-private.)
    @ObservedObject var clock: PlaybackClock
    let onSeek: (TimeInterval) -> Void
    /// Reports scroll edges so the parent's fade mask matches this pane's list.
    let onEdges: (Bool, Bool) -> Void
    /// Switch the overlay back to the queue pane.
    let onBack: () -> Void

    @State private var lyrics: Lyrics?
    @State private var loading = false
    /// Distinct provider versions for the refresh button to cycle through
    /// (grouped by LyricsService — near-identical sheets merged).
    @State private var candidates: [Lyrics] = []
    /// True while a refresh is resolving all providers.
    @State private var refreshing = false
    @State private var atTop = true
    @State private var atBottom = false
    /// True while the finger is on the lyrics (or for a beat after it
    /// lifts): the autoplay follow stands down so the finger's pan is never
    /// hijacked by a programmatic scrollTo. FIX(lyrics-tap).
    @State private var userScrolling = false
    /// The delayed scrollTo task (activeIndex follow). Cancelled whenever
    /// the user touches the pane.
    @State private var followTask: Task<Void, Never>?
    /// The currently open Genius annotation: which line it hangs under and the
    /// meaning text. A struct (not the obvious tuple) so it is `Equatable` and
    /// can drive `.animation(value:)` — only one is ever open, `nil` = closed.
    @State private var selectedMeaning: OpenMeaning?
    @State private var showAttachLyrics = false
    @State private var showOffsetPopover = false
    @State private var timingOffset: TimeInterval = 0
    /// 20 Hz mirror of the playback clock for lyric flips (see onReceive).
    @State private var lyricNow: TimeInterval = 0
    private let lyricTimer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    private struct OpenMeaning: Equatable {
        let lineIndex: Int
        let text: String
    }

    /// Index of the line that should read as "now" — the last line whose
    /// timestamp has passed. Multilingual and multi-artist tracks interleave
    /// lines that overlap or start slightly out of order, so this scans the
    /// whole list rather than stopping at the first line still in the future.
    private var activeIndex: Int? {
        guard let lyrics, lyrics.isSynced else { return nil }
        // Exact data timings (no lookahead): `lyricNow` ticks at 20 Hz, so
        // flips land within a frame or two of the providers' timestamps.
        let now = lyricNow
        var best: (index: Int, time: TimeInterval)?
        for (index, line) in lyrics.lines.enumerated() {
            guard let time = line.time, time <= now else { continue }
            if best == nil || time >= best!.time { best = (index, time) }
        }
        return best?.index
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // FIX(lyrics-badge): the "Synced"/"Word-synced" badge is gone —
            // nothing else in the overlay advertises its data source, and the
            // word-fill effect speaks for itself.
            subheadRow(title: lyricsTitle) {
                HStack(spacing: 12) {
                    offsetButton
                    attachButton
                    refreshButton
                    starButton
                }
            }
            .padding(.top, 20.3)

            content
        }
        .sheet(isPresented: $showAttachLyrics) {
            if let track {
                AttachLyricsSheet(track: track) { attached in
                    lyrics = attached
                }
            }
        }
        .popover(isPresented: $showOffsetPopover) {
            if let track {
                LyricOffsetPopoverView(trackID: track.id, offset: $timingOffset)
            }
        }
        // FIX(lyrics-tap): while the user is actually PANNING the lyrics, the
        // autoplay follow must stand down — otherwise the 60ms-delayed
        // scrollTo fired by an activeIndex tick DURING a drag instantly
        // cancels the finger's pan (the old "can't scroll once lyrics load"
        // — same touch stealing as the overlay bug). A zero-movement TAP
        // must NOT stand it down: the tap-to-seek path depends on the
        // follow scrolling to the tapped line.
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    guard abs(value.translation.width) > 3 || abs(value.translation.height) > 3 else { return }
                    userScrolling = true
                    followTask?.cancel()
                    followTask = nil
                }
                .onEnded { _ in
                    // Stand the follow back down a beat after the finger
                    // lifts so the settle isn't interrupted mid-flight.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        userScrolling = false
                    }
                }
        )
        .task(id: track?.id) { await load() }
        // 20 Hz lyric clock: the shared playback clock ticks at 5 Hz, which
        // quantizes every line/word flip to ±0.2 s (the "late" feel). This
        // mirrors it at 50 ms so flips match the data's exact timings; same
        // value when paused (no churn), gated to synced sheets only.
        .onReceive(lyricTimer) { _ in
            guard lyrics?.isSynced == true else { return }
            lyricNow = clock.time + timingOffset
        }
    }

    /// Refresh: re-resolve every provider and show the next genuinely
    /// DIFFERENT version (near-identical sheets were merged by the service,
    /// so each tap is a new text, not the same words from another source).
    /// The pick sticks for the session; star persists it across launches.
    private var refreshButton: some View {
        Button {
            guard let track else { return }
            refreshing = true
            Task {
                let fresh = await LyricsService.candidates(for: track)
                candidates = fresh
                if let current = lyrics,
                   let i = fresh.firstIndex(where: {
                       LyricsService.lyricSimilarity($0, current) >= 0.9
                   }) {
                    let next = fresh[(i + 1) % fresh.count]
                    lyrics = next
                    LyricsService.adoptCandidate(next, for: track)
                } else if let first = fresh.first {
                    lyrics = first
                    LyricsService.adoptCandidate(first, for: track)
                }
                refreshing = false
            }
        } label: {
            Image(systemName: "arrow.clockwise")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 21, alignment: .trailing)
                .contentShape(Rectangle())
                .opacity(refreshing ? 0.4 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(track == nil || refreshing)
        .accessibilityLabel("Try different lyrics")
    }

    /// Star: pin the on-screen sheet for this track forever (e.g. the
    /// unreleased version's words over the released version's). Tap again
    /// to unpin and let the provider chain decide.
    private var starButton: some View {
        Button {
            guard let track, let shown = lyrics else { return }
            if LyricsService.lyricOverride(for: track) != nil {
                LyricsService.setLyricOverride(nil, for: track)
                Task { lyrics = await LyricsService.lyrics(for: track) }
            } else {
                LyricsService.setLyricOverride(shown, for: track)
            }
        } label: {
            Image(systemName: isStarred ? "star.fill" : "star")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isStarred ? ModSettings.themePink : .white)
                .frame(width: 22, height: 21, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(track == nil || lyrics == nil)
        .accessibilityLabel(isStarred ? "Unpin these lyrics" : "Always use these lyrics")
    }

    private var isStarred: Bool {
        guard let track else { return false }
        return LyricsService.lyricOverride(for: track) != nil
    }

    /// Attach custom lyrics (.lrc / .ttml file, clipboard paste, or manual query).
    private var attachButton: some View {
        Button {
            showAttachLyrics = true
        } label: {
            Image(systemName: "paperclip")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 21, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(track == nil)
        .accessibilityLabel("Attach lyrics to this song")
    }

    /// Per-track lyric timing offset button (`±s`).
    private var offsetButton: some View {
        Button {
            showOffsetPopover = true
        } label: {
            HStack(spacing: 2) {
                Image(systemName: "timer")
                    .font(.system(size: 13, weight: .semibold))
                if abs(timingOffset) >= 0.05 {
                    Text(String(format: "%+.1fs", timingOffset))
                        .font(.system(size: 11, weight: .bold))
                        .monospacedDigit()
                }
            }
            .foregroundStyle(abs(timingOffset) >= 0.05 ? Palette.pillIcon : .white)
            .frame(height: 21, alignment: .trailing)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(track == nil || lyrics == nil)
        .accessibilityLabel("Adjust lyric timing offset")
    }

    private func meaningIndices(_ lyrics: Lyrics) -> [Int] {
        lyrics.lines.indices.filter { lyrics.lines[$0].meaning != nil }
    }

    private func openMeaning(at index: Int) {
        guard let lyrics, lyrics.lines.indices.contains(index),
              let meaning = lyrics.lines[index].meaning else { return }
        LyricMeaningTip().invalidate(reason: .actionPerformed)
        selectedMeaning = OpenMeaning(lineIndex: index, text: meaning)
    }

    /// Previous/next annotated line: the popover moves to that line.
    private func stepMeaning(from index: Int, by delta: Int) {
        guard let lyrics else { return }
        let all = meaningIndices(lyrics)
        guard let at = all.firstIndex(of: index), all.indices.contains(at + delta) else { return }
        selectedMeaning = nil
        let next = all[at + delta]
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { openMeaning(at: next) }
    }

    private var geniusSearchURL: URL? {
        guard let track else { return nil }
        var c = URLComponents(string: "https://genius.com/search")
        c?.queryItems = [URLQueryItem(name: "q", value: "\(track.title) \(track.artistName)")]
        return c?.url
    }

    @ViewBuilder
    private var content: some View {
        if let lyrics, !lyrics.lines.isEmpty {
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        let firstMeaning = lyrics.lines.firstIndex { $0.meaning != nil }
                        ForEach(Array(lyrics.lines.enumerated()), id: \.element.id) { index, line in
                            lyricLine(line, index: index, isActive: index == activeIndex)
                                .popoverTip(index == firstMeaning ? LyricMeaningTip() : nil, arrowEdge: .top)
                                .id(index)
                        }
                    }
                    .padding(.top, 18.7)
                    .padding(.bottom, 80)
                    .padding(.leading, 33)
                    .padding(.trailing, 33)
                }
                // FIX(lyrics-cutoff): the pane fills the overlay's remaining
                // height, so its scroll ran UNDER the playback bar (bar glass
                // over lyric text, no fade — a clipped line rendered as a
                // translucent ghost over the bar). Give the lyrics the queue
                // list's EXACT bottom cutoff: 530 (just above the bar at ~541)
                // with the same ListFadeMask fade the queue uses. The lyrics
                // slot has NO pills row (pane sits straight under the header),
                // so its own top is 79+72+41.3 ≈ 192 → 338pt reaches 530.
                .frame(height: 338, alignment: .top)
                .scrollEdgeTracker(onEdgeChange: { top, bottom in
                    atTop = top
                    atBottom = bottom
                    onEdges(top, bottom)
                })
                .mask(ListFadeMask(atTop: atTop, atBottom: atBottom))
                // "Tap anywhere" dismissal for the annotation bubble: taps on
                // line Buttons never reach here (buttons consume their own
                // taps), so this only fires on empty space and padding. One
                // bubble at a time is enforced by construction — opening
                // another line replaces the previous one.
                .onTapGesture {
                    guard selectedMeaning != nil else { return }
                    withAnimation(.easeInOut(duration: 0.18)) { selectedMeaning = nil }
                }
                // FIX(lyrics-follow): the follow must be armed by a TAP, not
                // blocked by one. The old guard disabled all follow once the
                // user had EVER tapped a line, so after a jump the highlight
                // stayed gray and the view never re-centred. Now every tap
                // (re)arms: the tapped line renders white immediately (its
                // time is now), and the next line tick scrolls from it.
                // Guarded by userScrolling (see the pane's simultaneousGesture)
                // so a tick landing mid-pan can't cancel the finger's drag.
                .onChange(of: activeIndex, initial: true) { _, index in
                    guard let index, !userScrolling else { return }
                    followTask?.cancel()
                    followTask = Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(60))
                        guard !Task.isCancelled else { return }
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo(index, anchor: .center)
                        }
                    }
                }
            }
        } else if loading {
            placeholder("Looking for lyrics…")
        } else {
            VStack(spacing: 14) {
                placeholder("No lyrics for this song.")
                if track != nil {
                    Button {
                        showAttachLyrics = true
                    } label: {
                        Label("Attach Lyrics…", systemImage: "paperclip")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(.white.opacity(0.16)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func lyricLine(_ line: LyricLine, index: Int, isActive: Bool) -> some View {
        // Synced lines are tap targets (seek there); a line carrying a Genius
        // meaning taps to open the annotation bubble INSTEAD of seeking — the
        // annotation is that line's whole affordance, and "what does this mean"
        // beats "play from here" for a line someone took the trouble to
        // annotate. (A long-press alternative was considered and dropped: it is
        // undiscoverable next to these .plain buttons and duplicates the tap.)
        // Tapping the open line again closes its bubble. Unsynced text stays
        // inert unless it carries a meaning.
        // Tap seeks (every synced line, annotated or not); HOLD an underlined
        // line for its Genius meaning in a glass popover (owner).
        Group {
            // Background/accent vocals (a line that is entirely parenthesized
            // like "(808 Mafia)" or bracketed like "[hook]") sit on their
            // own line, right-aligned — Apple's own backing-vocal treatment.
            // The line still participates in the normal active/inactive flow;
            // only the alignment changes.
            let isBackdrop = Self.isBackdropVocal(line.text)
            VStack(alignment: isBackdrop ? .trailing : .leading, spacing: 2) {
                lineText(line, isActive: isActive)
                    // Word-landing smooth: the sung count ticks per word, so
                    // the newly-sung word's color + lift interpolate instead
                    // of snapping (other lines' counts never change, so only
                    // the active line animates).
                    .animation(.easeInOut(duration: 0.28), value: sungWordCount(line))
                    // FIX(lyrics-size): matched to the real app screenshot
                    // ("Lyrics UI iOS 18.png", 1170x2532): cap ink 66px → ~31pt
                    // bold, line pitch ~110px → 36.7pt. Every line the same size —
                    // contrast comes from the accent fill + opacity only.
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                // Auto-translation (QQ `trans`, aligned 1:1): a quiet line
                // under the lyric, never tappable on its own.
                if let translation = line.translation, !translation.isEmpty {
                    Text(translation)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(isActive ? 0.75 : 0.4))
                        .multilineTextAlignment(isBackdrop ? .trailing : .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: isBackdrop ? .trailing : .leading)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .onTapGesture { if let time = line.time { onSeek(time) } }
        .onLongPressGesture(minimumDuration: 0.35) { openMeaning(at: index) }
        .popover(isPresented: Binding(
            get: { selectedMeaning?.lineIndex == index },
            set: { if !$0, selectedMeaning?.lineIndex == index { selectedMeaning = nil } }
        )) {
            if let lyrics, let meaning = line.meaning {
                MeaningPopover(meaning: meaning,
                               position: meaningIndices(lyrics).firstIndex(of: index).map { $0 + 1 } ?? 1,
                               count: meaningIndices(lyrics).count,
                               geniusURL: geniusSearchURL,
                               step: { stepMeaning(from: index, by: $0) })
                    .presentationCompactAdaptation(.popover)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: isActive)
        .accessibilityAddTraits(line.time != nil ? .isButton : [])
        .accessibilityAction(named: "Show meaning") { openMeaning(at: index) }
    }

    /// The line as styled text: word-synced fill-in plus the Genius dotted
    /// underline when the line carries a meaning.
    private func lineText(_ line: LyricLine, isActive: Bool) -> Text {
        let base = lineBody(line, isActive: isActive)
        guard line.meaning != nil else { return base }
        // Genius annotation: a dotted underline straight from Text.LineStyle
        // (iOS 16+) — no custom shape needed. It hugs the glyphs and wraps with
        // them, exactly like Apple Music's own annotation affordance, so it
        // cannot shift layout. It composes through the per-word spans below
        // untouched: those override color only. `underlineStyle` is a View
        // modifier, not a Text one — `underline(_:pattern:)` keeps the
        // function's `Text` return type intact.
        return base.underline(true, pattern: .dot)
    }

    /// The line as styled text. On a word-synced ACTIVE line, each token
    /// flips from bright white to the accent color and raises a touch as its
    /// time passes (verified against the real app's recording: sung words
    /// render in the album accent — pink on GIVĒON — upcoming words stay
    /// white, past lines sit gray). Non-word-synced active lines are plain
    /// white; inactive lines are the gray "already sung / not yet" tone.
    private func lineBody(_ line: LyricLine, isActive: Bool) -> Text {
        guard isActive, !line.words.isEmpty else {
            return Text(line.text).foregroundColor(.white.opacity(isActive ? 1 : 0.42))
        }
        let now = lyricNow
        var composed = Text("")
        for word in line.words {
            let sung = word.start <= now
            composed = composed + Text(word.text)
                // Sung tokens read full white; upcoming ones sit at the
                // unfocused line tone — the line fills left to right with
                // light, not color.
                .foregroundColor(.white.opacity(sung ? 1 : 0.42))
                // FIX(lyrics-raise): the subtle per-word lift Apple's lyrics
                // do as each word lands. baselineOffset is a Text-level
                // attribute, so it composes through the concatenation.
                .baselineOffset(sung ? 2.5 : 0)
        }
        return composed
    }

    /// The pane header reads the winning provider ("QQ Music • LRCLIB"
    /// style via altSources) once lyrics arrive — "Lyrics" until then.
    private var lyricsTitle: String {
        guard let lyrics, !lyrics.source.isEmpty else { return "Lyrics" }
        let others = lyrics.altSources.filter { !$0.isEmpty && $0 != lyrics.source }
        return ([lyrics.source] + others).joined(separator: " • ")
    }

    /// True when the whole line is a stage direction / backing vocal: fully
    /// wrapped in parens or brackets after trimming ("(808 Mafia)",
    /// "[chorus]"). Inline asides ("whoa (yeah)") stay left-aligned.
    private static func isBackdropVocal(_ text: String) -> Bool {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard t.count >= 2 else { return false }
        guard let first = t.first, let last = t.last else { return false }
        return (first == "(" && last == ")") || (first == "[" && last == "]")
    }

    /// Words already sung in this line (drives the fill animation above).
    /// Same clock math as `lineBody` so the count ticks exactly when the
    /// word flips.
    private func sungWordCount(_ line: LyricLine) -> Int {
        line.words.filter { $0.start <= lyricNow }.count
    }

    private func subheadRow(title: String, @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: 21, alignment: .top)
            Spacer(minLength: 8)
            trailing()
        }
        .padding(.horizontal, 33)
        .frame(height: 21, alignment: .top)
    }

    private func backButton() -> some View {
        Button(action: onBack) {
            HStack(spacing: 3) {
                Text("Up Next").font(.system(size: 12, weight: .semibold))
                Image(systemName: "chevron.left").font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(Palette.secondaryText)
            .frame(height: 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back to Continue Playing")
    }

    private func placeholder(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 17))
            .foregroundStyle(.white.opacity(0.65))
            .frame(maxWidth: .infinity)
            .padding(.top, 106) // same geometry as the other empty states
    }

    /// Resolve lyrics for the current track. `LyricsService` caches per track,
    /// so reopening the pane is instant.
    private func load() async {
        guard let track else {
            lyrics = nil
            return
        }
        lyrics = nil
        selectedMeaning = nil
        candidates = []
        refreshing = false
        timingOffset = LyricsService.timingOffset(for: track.id)
        loading = true
        defer { loading = false }
        lyrics = await LyricsService.lyrics(for: track)
        guard let resolved = lyrics else { return }
        // Meanings are a deliberate SECOND pass (Genius search + referents) and
        // never hold the lyrics hostage: they arrive when they arrive and
        // underline lines in place. The Task outlives the pane on purpose — if
        // the user closes it mid-fetch, the answer still warms GeniusMeanings'
        // per-track cache for next time. That also means a stale answer can
        // land after a track change, so it is checked against what's on screen
        // first: parsed lines get fresh UUIDs on every resolve, and a reset or
        // replaced `lyrics` means this answer arrived too late and is dropped.
        Task {
            guard let marked = await LyricsService.GeniusMeanings.annotated(resolved, for: track)
            else { return }
            guard self.lyrics?.lines.first?.id == resolved.lines.first?.id else { return }
            self.lyrics = marked
        }
    }
}

/// The glass card that shows a Genius annotation under its tapped line. Lives
/// inline in the pane's scroll content (see LyricsPane) so it scrolls with the
/// lyrics and can never be clipped by the fixed viewport or the fade mask. The
/// full annotation text is kept — a long one just makes the card taller inside
/// the pane's scroll, rather than needing a scroller inside the scroller.
/// A lyric's Genius meaning: glass popover, height fits the text, Open in Genius,
/// and previous/next when the song has more annotated lines (owner).
private struct MeaningPopover: View {
    let meaning: String
    let position: Int
    let count: Int
    let geniusURL: URL?
    let step: (Int) -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Genius")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                if count > 1 {
                    Button { step(-1) } label: { Image(systemName: "chevron.left") }
                        .disabled(position <= 1)
                    Text("\(position) of \(count)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    Button { step(1) } label: { Image(systemName: "chevron.right") }
                        .disabled(position >= count)
                }
            }
            .buttonStyle(.plain)
            .font(.system(size: 14, weight: .semibold))
            ScrollView {
                Text(meaning)
                    .font(.system(size: 15))
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxHeight: 320)
            .fixedSize(horizontal: false, vertical: true)
            if let geniusURL {
                Button { openURL(geniusURL) } label: {
                    Label("Open in Genius", systemImage: "arrow.up.right.square")
                        .font(.system(size: 15, weight: .semibold))
                }
                .buttonStyle(.plain)
                .foregroundStyle(ModSettings.storedAccent())
            }
        }
        .padding(16)
        .frame(width: 300)
        .fixedSize(horizontal: false, vertical: true)
        .presentationBackground { Rectangle().fill(.clear).glassEffect(.regular, in: .rect) }
    }
}

/// Compact popover for adjusting per-track lyric sync offset (`-5.0s ... +5.0s`).
private struct LyricOffsetPopoverView: View {
    let trackID: String
    @Binding var offset: TimeInterval

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Lyrics Timing Offset")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Text(String(format: "%+.2fs", offset))
                    .font(.system(size: 14, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.pillIcon)
            }
            Text("Positive values show lyrics earlier; negative values delay them.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach([-0.5, -0.1, 0.0, 0.1, 0.5], id: \.self) { step in
                    Button {
                        if step == 0 {
                            offset = 0
                        } else {
                            offset = min(max(offset + step, -5.0), 5.0)
                        }
                        LyricsService.setTimingOffset(offset, for: trackID)
                    } label: {
                        Text(step == 0 ? "Reset" : String(format: "%+.1fs", step))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(.white.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(width: 290)
        .background(Color(hex: 0x1C1C1E))
        .preferredColorScheme(.dark)
    }
}

/// Sheet allowing the user to attach lyrics to `track` via:
/// 1. Importing a `.lrc`, `.ttml`, or `.txt` file from Files
/// 2. Pasting LRC / TTML / Plain lyrics text
/// 3. Manually searching LRCLIB + QQ Music with custom Title / Artist fields
struct AttachLyricsSheet: View {
    let track: MediaItem
    let onAttached: (Lyrics) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var pastedText = ""
    @State private var searchTitle: String
    @State private var searchArtist: String
    @State private var searchResults: [Lyrics] = []
    @State private var isSearching = false
    @State private var showFileImporter = false
    @State private var errorMessage: String?

    init(track: MediaItem, onAttached: @escaping (Lyrics) -> Void) {
        self.track = track
        self.onAttached = onAttached
        _searchTitle = State(initialValue: track.title)
        _searchArtist = State(initialValue: track.artistName)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        showFileImporter = true
                    } label: {
                        Label("Import .lrc / .ttml / .txt File…", systemImage: "doc.badge.plus")
                            .foregroundStyle(Palette.pillIcon)
                    }
                } header: {
                    Text("From File")
                } footer: {
                    Text("Imports and pins the lyrics to “\(track.title)”, and saves an offline sidecar copy.")
                }

                Section {
                    TextField("Song Title", text: $searchTitle)
                    TextField("Artist", text: $searchArtist)
                    Button {
                        runManualSearch()
                    } label: {
                        HStack {
                            Text(isSearching ? "Searching…" : "Search LRCLIB & QQ Music")
                            if isSearching {
                                Spacer()
                            }
                        }
                    }
                    .disabled(isSearching || searchTitle.trimmingCharacters(in: .whitespaces).isEmpty)

                    ForEach(Array(searchResults.enumerated()), id: \.offset) { _, candidate in
                        Button {
                            attach(candidate)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(candidate.source.isEmpty ? "Match" : candidate.source)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(Palette.pillIcon)
                                    Text(candidate.isWordSynced ? "• Word-Synced" : (candidate.isSynced ? "• Time-Synced" : "• Plain"))
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Text("\(candidate.lines.count) lines")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                // Three preview lines, all visible: the first
                                // is usually a credits line, so clamping to
                                // fewer hides the actual lyrics behind it.
                                Text(candidate.lines.prefix(3).map(\.text).joined(separator: " / "))
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.8))
                                    .lineLimit(3)
                            }
                        }
                    }
                } header: {
                    Text("Manual Online Search")
                } footer: {
                    Text("Useful when an unreleased or renamed track needs lyrics from a different title/artist spelling.")
                }

                Section {
                    TextEditor(text: $pastedText)
                        .frame(minHeight: 130)
                        .font(.system(size: 13, design: .monospaced))
                    HStack {
                        Button("Paste from Clipboard") {
                            if let clip = UIPasteboard.general.string {
                                pastedText = clip
                            }
                        }
                        Spacer()
                        Button("Save Pasted Lyrics") {
                            if let parsed = LyricsService.parseUserAttachedText(pastedText, sourceLabel: "Attached") {
                                attach(parsed)
                            } else {
                                errorMessage = "Couldn't parse any lyric lines from the text."
                            }
                        }
                        .fontWeight(.semibold)
                        .disabled(pastedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                } header: {
                    Text("Paste LRC / TTML / Plain Text")
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("Attach Lyrics")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [
                    .plainText,
                    .xml,
                    UTType(filenameExtension: "lrc") ?? .plainText,
                    UTType(filenameExtension: "ttml") ?? .xml,
                ],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func runManualSearch() {
        isSearching = true
        errorMessage = nil
        Task {
            let hits = await LyricsService.manualSearch(
                title: searchTitle.trimmingCharacters(in: .whitespaces),
                artist: searchArtist.trimmingCharacters(in: .whitespaces),
                duration: track.duration
            )
            searchResults = hits
            if hits.isEmpty {
                errorMessage = "No lyrics found for “\(searchTitle)”."
            }
            isSearching = false
        }
    }

    private func handleFileImport(_ result: Result<[URL], any Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let text = try? String(contentsOf: url, encoding: .utf8),
              let parsed = LyricsService.parseUserAttachedText(text, sourceLabel: "File") else {
            errorMessage = "Could not read or parse the selected lyrics file."
            return
        }
        attach(parsed)
    }

    private func attach(_ sheet: Lyrics) {
        LyricsService.setLyricOverride(sheet, for: track)
        onAttached(sheet)
        dismiss()
    }
}
