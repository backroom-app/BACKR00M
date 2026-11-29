import SwiftUI

extension AlbumOrder {
    @MainActor
    static func arrange(_ recent: [LocalAlbum], sort: AlbumSort, saved: [String]) -> [LocalAlbum] {
        arrange(recent, choice: AlbumSortChoice(sort: sort), saved: saved)
    }

    @MainActor
    static func arrange(_ recent: [LocalAlbum], choice: AlbumSortChoice, saved: [String]) -> [LocalAlbum] {
        let plays = choice.sort == .mostListened ? PlayHistoryStore.shared.albumPlayCounts() : [:]
        let colors = CoverColors.shared
        return arrange(recent, sort: choice.sort, flipped: choice.flipped, saved: saved) { album in
            AlbumSortKeys(id: album.id, title: album.title, artist: album.artistName,
                          year: album.tracks.compactMap(\.year).max(),
                          collaborators: ArtistCredits.names(album.artistName),
                          plays: plays.isEmpty ? 0 : Set(album.tracks.compactMap(ArtworkStore.albumKey(for:)))
                              .reduce(0) { $0 + (plays[$1] ?? 0) },
                          shade: choice.sort == .color ? colors.shade(for: album.artworkURL) : nil)
        }
    }
}

struct LibraryAlbumsHeader: View {
    @Binding var choice: AlbumSortChoice
    @Binding var editing: Bool
    let onBeginEditing: () -> Void
    let onReload: () -> Void
    @State private var toolsHidden = false

    var body: some View {
        HStack(spacing: 18) {
            Text(choice.sort == .recentlyAdded ? AlbumSort.recentlyAdded.label : "Albums")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .contentShape(Rectangle())
                .onTapGesture {
                    guard !editing else { return }
                    withAnimation(.smooth(duration: 0.25)) { toolsHidden.toggle() }
                }
            Spacer()
            if !toolsHidden || editing {
                tools
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
    }

    @ViewBuilder
    private var tools: some View {
        HStack(spacing: 18) {
            Menu {
                ForEach(AlbumSort.allCases) { option in
                    Button {
                        withAnimation(.smooth(duration: 0.45)) { choice = choice.tapped(option) }
                    } label: {
                        if option == choice.sort {
                            Label(option.label, systemImage: choice.arrowSymbol)
                        } else {
                            Text(option.label)
                        }
                    }
                }
            } label: {
                HeaderTrailingGlyph(systemName: "arrow.up.arrow.down")
            }
            .menuActionDismissBehavior(.disabled)
            .sensoryFeedback(.selection, trigger: choice)
            .plainMenuTint()
            .opacity(editing ? 0.3 : 1)
            .disabled(editing)
            HeaderTrailingIcon(systemName: editing ? "checkmark" : "pencil") {
                if editing {
                    editing = false
                } else {
                    onBeginEditing()
                    editing = true
                }
                TouchLog.log("library album edit \(editing ? "began" : "ended")")
            }
            HeaderTrailingIcon(systemName: "arrow.clockwise", action: onReload)
                .opacity(editing ? 0.3 : 1)
                .disabled(editing)
        }
    }
}

@MainActor
enum ReorderLock {
    static var held = false
}

@MainActor @Observable
final class ReorderDrag {
    var lifted: String?
    var mergeTarget: String?
    var raised = false
    var finger: CGPoint = .zero
    @ObservationIgnored var grab: CGPoint = .zero
    @ObservationIgnored var size: CGSize = .zero
    @ObservationIgnored var slots = AlbumOrder.Slots(ids: [])
    @ObservationIgnored var hovering: String?
}

private struct LiftedTile<Content: View>: View {
    let drag: ReorderDrag
    let content: Content

    var body: some View {
        content
            .frame(width: drag.size.width, height: drag.size.height)
            .scaleEffect(drag.mergeTarget == nil && drag.raised ? 1.06 : 1)
            .shadow(color: .black.opacity(drag.raised ? 0.45 : 0), radius: 16, y: 8)
            .offset(x: drag.finger.x - drag.grab.x, y: drag.finger.y - drag.grab.y)
            .allowsHitTesting(false)
    }
}

struct ReorderGrid<Item: Identifiable, Cell: View>: View where Item.ID == String {
    let items: [Item]
    let columns: [GridItem]
    let spacing: CGFloat
    let onReorder: ([String]) -> Void
    var onMerge: ((_ dragged: String, _ into: String) -> Void)?
    @ViewBuilder let cell: (Item) -> Cell

    @State private var order: [Item] = []
    @State private var drag = ReorderDrag()
    @State private var dwell = FrameDriver()
    @State private var edge = DragEdgeScroller()
    @GestureState private var touching = false

    private static var space: String { "libraryReorderGrid" }

    private var shown: [Item] { order.isEmpty ? items : order }

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(shown) { album in
                slot(album)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { drag.slots.frames[album.id] = $0 }
                    .scaleEffect(drag.mergeTarget == album.id ? 1.12 : 1)
                    .animation(.snappy(duration: 0.22), value: drag.mergeTarget)
            }
        }
        .coordinateSpace(.named(Self.space))
        .overlay(alignment: .topLeading) {
            if let id = drag.lifted, let item = shown.first(where: { $0.id == id }) {
                LiftedTile(drag: drag, content: cell(item))
            }
        }
        .contentShape(Rectangle())
        .gesture(lift)
        .onChange(of: touching) { _, now in
            if !now, drag.lifted != nil { drop() }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { edge.frames[""] = $0 }
        .background(DragEdgeScroller.Probe(scroller: edge))
        .onAppear { order = items }
        .onChange(of: items.map(\.id)) { _, ids in
            guard drag.lifted == nil else { return }
            let kept = AlbumOrder.reconciled(order.map(\.id), ids)
            let byID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            order = kept.compactMap { byID[$0] }
        }
        .onDisappear { release() }
    }

    @ViewBuilder
    private func slot(_ album: Item) -> some View {
        if drag.lifted == album.id {
            Color.clear.frame(width: drag.size.width, height: drag.size.height)
        } else {
            cell(album)
        }
    }

    private var lift: some Gesture {
        LongPressGesture(minimumDuration: 0.25)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space)))
            .updating($touching) { value, state, _ in
                if case .second(true, _) = value { state = true }
            }
            .onChanged { value in
                guard case .second(true, let touch?) = value else { return }
                if drag.lifted == nil { begin(at: touch.startLocation) }
                guard drag.lifted != nil else { return }
                drag.finger = touch.location
                edge.finger(at: touch.location, in: "")
                track()
            }
    }

    private func begin(at point: CGPoint) {
        drag.slots = AlbumOrder.Slots(ids: shown.map(\.id), frames: drag.slots.frames)
        guard let id = drag.slots.hit(point, excluding: ""), let frame = drag.slots.frames[id] else { return }
        drag.grab = CGPoint(x: point.x - frame.minX, y: point.y - frame.minY)
        drag.size = frame.size
        drag.finger = point
        order = shown
        ReorderLock.held = true
        edge.begin { dy in
            drag.finger.y += dy
            track()
        }
        PageSwipeHaptic.prepare()
        PageSwipeHaptic.tick()
        drag.lifted = id
        withAnimation(.snappy(duration: 0.2)) { drag.raised = true }
        TouchLog.log("library reorder lifted \(id)")
    }

    private func track() {
        guard let id = drag.lifted else { return }
        let point = drag.finger
        guard let hit = drag.slots.hit(point, excluding: id), let frame = drag.slots.frames[hit] else {
            endHover()
            return
        }
        let zone: AlbumOrder.DropZone = onMerge == nil ? .move : AlbumOrder.dropZone(x: (point.x - frame.minX) / max(frame.width, 1),
                                                                y: (point.y - frame.minY) / max(frame.height, 1))
        switch zone {
        case .merge:
            guard drag.hovering != hit else { return }
            endHover()
            drag.hovering = hit
            dwell.run(from: 0, to: 1, duration: 0.5) { progress in
                guard progress >= 1, drag.hovering == hit else { return }
                drag.mergeTarget = hit
                PageSwipeHaptic.tick()
            }
        case .move:
            endHover()
            guard drag.slots.move(id, over: hit) else { return }
            let byID = Dictionary(order.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            withAnimation(.snappy(duration: 0.25)) { order = drag.slots.ids.compactMap { byID[$0] } }
        }
    }

    private func endHover() {
        dwell.stop()
        drag.hovering = nil
        drag.mergeTarget = nil
    }

    private func release() {
        edge.end()
        dwell.stop()
        ReorderLock.held = false
    }

    private func drop() {
        guard let id = drag.lifted else { return }
        release()
        let into = drag.mergeTarget
        dwell.stop()
        drag.hovering = nil
        let home = drag.slots.frames[id].map { CGPoint(x: $0.minX + drag.grab.x, y: $0.minY + drag.grab.y) } ?? drag.finger
        if let into, into != id, let onMerge {
            onMerge(id, into)
        } else {
            TouchLog.log("library order saved")
            onReorder(order.map(\.id))
        }
        withAnimation(.snappy(duration: 0.22), completionCriteria: .logicallyComplete) {
            drag.finger = home
            drag.raised = false
            drag.mergeTarget = nil
        } completion: {
            drag.lifted = nil
        }
    }
}

@MainActor
final class DragEdgeScroller {
    var frames: [String: CGRect] = [:]
    fileprivate weak var scroll: UIScrollView?
    private var link: CADisplayLink?
    private var speed: CGFloat = 0
    private var lastFrame: CFTimeInterval = 0
    private var onScroll: ((CGFloat) -> Void)?

    func begin(onScroll: @escaping (CGFloat) -> Void) {
        self.onScroll = onScroll
        scroll?.panGestureRecognizer.isEnabled = false
    }

    func end() {
        stop()
        onScroll = nil
        scroll?.panGestureRecognizer.isEnabled = true
    }

    func finger(at local: CGPoint, in key: String) {
        guard let frame = frames[key], let scroll, let window = scroll.window else { return }
        let visible = scroll.convert(scroll.bounds, to: window)
        let y = frame.minY + local.y
        speed = AlbumOrder.edgeScrollSpeed(y: y, top: visible.minY + scroll.adjustedContentInset.top,
                                           bottom: visible.maxY - scroll.adjustedContentInset.bottom)
        if speed == 0 { stop() } else { start() }
    }

    func stop() {
        link?.invalidate()
        link = nil
        speed = 0
    }

    private func start() {
        guard link == nil else { return }
        lastFrame = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func tick() {
        let now = CACurrentMediaTime()
        defer { lastFrame = now }
        guard let scroll else { return stop() }
        let top = -scroll.adjustedContentInset.top
        let bottom = max(top, scroll.contentSize.height + scroll.adjustedContentInset.bottom - scroll.bounds.height)
        let y = min(bottom, max(top, scroll.contentOffset.y + speed * CGFloat(now - lastFrame)))
        let moved = y - scroll.contentOffset.y
        guard moved != 0 else { return }
        scroll.contentOffset.y = y
        onScroll?(moved)
    }

    struct Probe: UIViewRepresentable {
        let scroller: DragEdgeScroller

        func makeUIView(context: Context) -> ProbeView {
            let view = ProbeView()
            view.scroller = scroller
            view.isUserInteractionEnabled = false
            return view
        }

        func updateUIView(_ view: ProbeView, context: Context) { view.scroller = scroller }
    }

    final class ProbeView: UIView {
        weak var scroller: DragEdgeScroller?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            scroller?.scroll = enclosingScrollView
        }
    }
}

struct PendingAlbumMerge: Identifiable, Equatable {
    let dragged: String
    let into: String
    var id: String { dragged + ">" + into }
}

extension View {
    func albumMergeAlert(_ pending: Binding<PendingAlbumMerge?>) -> some View {
        let state = LibraryState.shared
        let merge = pending.wrappedValue
        let dragged = merge.flatMap { state.album($0.dragged) }
        let target = merge.flatMap { state.album($0.into) }
        return self.alert("Merge into \(target?.title ?? "this album")?",
                     isPresented: Binding(get: { pending.wrappedValue != nil },
                                          set: { if !$0 { pending.wrappedValue = nil } })) {
            Button("Merge") {
                if let dragged, let target {
                    state.apply(.merge(albumIDs: [target.id, dragged.id], title: target.title, artist: target.artistName))
                    AlbumEdits.refresh()
                }
                pending.wrappedValue = nil
            }
            Button("Cancel", role: .cancel) { pending.wrappedValue = nil }
        } message: {
            Text("\(dragged?.title ?? "This album")'s songs move into \(target?.title ?? "the other album"). You can unmerge it later from the Merge tab.")
        }
    }
}
