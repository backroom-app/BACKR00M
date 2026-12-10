import SwiftUI
import TipKit

struct UpNextList: View {
    var onPlayUpNext: (Int) -> Void
    var onEdges: (Bool, Bool) -> Void = { _, _ in }
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var queueRows: [QueueRow] = []
    @State private var draggedRowID: UUID?
    @State private var dragStartIndex: Int?
    @State private var dragCurrentIndex: Int?
    @State private var openRowID: UUID?
    @State private var dragBaseY: CGFloat = 0

    static func artistsText(for item: MediaItem) -> String {
        if !item.artistName.isEmpty { return item.artistName }
        if let albumArtist = item.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return item.displayAlbum
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0) {
                ForEach(queueRows) { row in
                    UpNextInteractiveRow(
                        item: row.item,
                        artists: Self.artistsText(for: row.item),
                        isDragging: draggedRowID == row.uid,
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
            .padding(.top, Design.NowPlaying.upNextListTop)
        }
        .scrollDisabled(draggedRowID != nil)
        .onAppear { syncQueueRows() }
        .onChange(of: UpNextSource.current) { _, _ in syncQueueRows() }
        .scrollEdgeTracker(onEdgeChange: onEdges)
    }

    private func syncQueueRows() {
        guard draggedRowID == nil else { return }
        let upNext = LibraryState.shared.upNextSongs
        let carried = PlaybackRules.carriedRows(from: queueRows.map(\.item.id), to: upNext.map(\.id))
        var fresh: [QueueRow] = []
        fresh.reserveCapacity(upNext.count)
        for (item, index) in zip(upNext, carried) {
            if let index {
                var row = queueRows[index]
                row.item = item
                fresh.append(row)
            } else {
                fresh.append(QueueRow(item: item))
            }
        }
        if fresh != queueRows { queueRows = fresh }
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
        let step: CGFloat = Design.NowPlaying.upNextRowHeight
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
        let state = LibraryState.shared
        return max(0, state.queue.count - (state.queuePosition + 1))
    }
}

/// Reports when the user starts scrolling a queue list down (past a 6pt
/// threshold) so the chrome can collapse; expanding back at the top restores
/// the compact header. iOS 18 scroll geometry, used on every visible frame.
/// (Not private: LyricsPane.swift uses scrollEdgeTracker for the same fade.)
extension View {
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
struct UpNextRow: View {
    let item: MediaItem
    let artists: String
    var showSwipeTip: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            Group {
                if let url = item.artworkURL {
                    ArtworkView(url: url, size: 48)
                } else {
                    RoundedRectangle(cornerRadius: Design.NowPlaying.upNextArtCorner)
                        .fill(Palette.controlBackground)
                        .frame(width: Design.NowPlaying.upNextArtSide, height: Design.NowPlaying.upNextArtSide)
                        .overlay(Image(systemName: "music.note")
                            .font(.system(size: 48 * 0.3))
                            .foregroundStyle(.white.opacity(0.4)))
                        .artworkOutline(size: 48, cornerRadius: Design.NowPlaying.upNextArtCorner)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Design.NowPlaying.upNextArtCorner))

            // FIX(queue-cutoff): bound the text column so long titles
            // truncate with … instead of overflowing under the drag
            // handle and clipping mid-letter.
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(item.displayTitle)
                    .font(.system(size: Design.TextSize.body, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .background(alignment: .top) {
                        Color.clear
                            .frame(width: Design.NowPlaying.upNextRowWidth, height: Design.NowPlaying.upNextRowHeightUpNextRow)
                            .allowsHitTesting(false)
                            .popoverTip(showSwipeTip ? QueueSwipeTip() : nil, arrowEdge: .top)
                    }
                Text(artists)
                    .font(.system(size: Design.TextSize.footnote))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .padding(.leading, Design.NowPlaying.upNextTextLead)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)

            // drag handle (≡) — right edge 35pt from the screen edge
            Image(systemName: "line.3.horizontal")
                .font(.system(size: Design.NowPlaying.upNextHandleIcon))
                .foregroundStyle(.white.opacity(0.35))
                .frame(width: Design.NowPlaying.upNextHandleWidth, height: Design.NowPlaying.upNextHandleHeight)
        }
        .padding(.leading, Design.NowPlaying.upNextRowLead)  // art left edge x32
        .padding(.trailing, Design.NowPlaying.upNextRowTrail) // handle right edge 355 = 390 - 35
        .frame(height: Design.NowPlaying.upNextRowHeight)
        .contentShape(Rectangle())
        .foregroundStyle(.white)
    }
}

/// One Continue Playing row with a stable identity across reorders (the
/// player queue can hold the same song twice, so item id alone can't key
/// rows — see syncQueueRows).
private struct QueueRow: Identifiable, Equatable {
    let uid = UUID()
    var item: MediaItem
    var id: UUID { uid }
}

private struct UpNextSource: Equatable {
    let queue: [String]
    let position: Int
    let songs: [String: MediaItem]
    let kept: [String: MediaItem]

    @MainActor static var current: UpNextSource {
        let state = LibraryState.shared
        return UpNextSource(queue: state.queue, position: state.queuePosition, songs: state.songs, kept: state.kept)
    }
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
    @GestureState private var handleGrabbed = false
    /// The finger's live vertical travel, owned HERE — the parent used to
    /// hold it, which re-rendered the whole list on every frame of travel
    /// (the drag lag + grab stutter). Only this row re-renders now.
    @State private var localY: CGFloat = 0
    private let deleteRevealWidth: CGFloat = Design.NowPlaying.upNextDeleteReveal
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
                        .font(.system(size: Design.NowPlaying.upNextTrashIcon, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: Design.NowPlaying.upNextDeleteWidth, height: Design.NowPlaying.upNextDeleteHeight)
                        .background(Capsule().fill(Color(hex: 0xFF3B30)))
                }
                .buttonStyle(.plain)
                .padding(.trailing, Design.Space.xxxl)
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
                    .frame(width: Design.NowPlaying.upNextTouchWidth, height: Design.NowPlaying.upNextRowHeight)
                    .contentShape(Rectangle())
                    .padding(.trailing, Design.NowPlaying.upNextTouchTrail)
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 2)
                            .updating($handleGrabbed) { _, grabbed, _ in
                                grabbed = true
                            }
                            .onChanged { value in
                                // A reorder drag is never a tap — stamp it so
                                // the touch-up can't play the moved song.
                                if abs(value.translation.height) > tapSlop {
                                    lastNonTap = Date()
                                }
                                localY = value.translation.height
                                onDragChanged(value.translation.height)
                            }
                    )
            }
            .offset(x: swipeX, y: localY - dragBase)
            .scaleEffect(isDragging ? 1.02 : 1.0)
            .background(
                RoundedRectangle(cornerRadius: Design.Corner.large)
                    .fill(isDragging ? Color.white.opacity(0.12) : Color.clear)
                    .padding(.horizontal, Design.NowPlaying.upNextDragInset)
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
            .onChange(of: handleGrabbed) { _, grabbed in
                if !grabbed { onDragEnded() }
            }
        }
        .frame(height: Design.NowPlaying.upNextRowHeight)
    }
}
