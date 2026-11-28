import SwiftUI

extension AlbumOrder {
    static func arrange(_ recent: [LocalAlbum], sort: AlbumSort, saved: [String]) -> [LocalAlbum] {
        arrange(recent, sort: sort, saved: saved) {
            AlbumSortKeys(id: $0.id, title: $0.title, artist: $0.artistName,
                          year: $0.tracks.compactMap(\.year).max(),
                          collaborators: ArtistCredits.names($0.artistName))
        }
    }
}

struct LibraryAlbumsHeader: View {
    @Binding var sort: AlbumSort
    @Binding var editing: Bool
    let onBeginEditing: () -> Void
    let onReload: () -> Void
    @State private var toolsHidden = false

    var body: some View {
        HStack(spacing: 18) {
            Text(sort == .recentlyAdded ? AlbumSort.recentlyAdded.label : "Albums")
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
                Picker("Sort", selection: $sort) {
                    ForEach(AlbumSort.allCases) { Text($0.label).tag($0) }
                }
            } label: {
                HeaderTrailingGlyph(systemName: "arrow.up.arrow.down")
            }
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

struct ReorderGrid<Item: Identifiable, Cell: View>: View where Item.ID == String {
    let items: [Item]
    let columns: [GridItem]
    let spacing: CGFloat
    let onReorder: ([String]) -> Void
    var onMerge: ((_ dragged: String, _ into: String) -> Void)?
    @ViewBuilder let cell: (Item) -> Cell

    @State private var order: [Item] = []
    @State private var frames: [String: CGRect] = [:]
    @State private var dragging: String?
    @State private var grab: CGPoint = .zero
    @State private var finger: CGPoint = .zero
    @State private var hovering: String?
    @State private var mergeTarget: String?
    @State private var dwell = FrameDriver()
    @State private var edge = DragEdgeScroller()

    private static var space: String { "libraryReorderGrid" }

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(order.isEmpty ? items : order) { album in
                let lifted = dragging == album.id
                cell(album)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { frames[album.id] = $0 }
                    .scaleEffect(mergeTarget == album.id ? 1.12 : (lifted ? 1.06 : 1))
                    .shadow(color: .black.opacity(lifted ? 0.45 : 0), radius: 16, y: 8)
                    .offset(lifted ? liftOffset(album.id) : .zero)
                    .zIndex(lifted ? 1 : 0)
                    .animation(.snappy(duration: 0.22), value: mergeTarget)
                    .gesture(lift(album.id))
            }
        }
        .coordinateSpace(.named(Self.space))
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { edge.frames[""] = $0 }
        .background(DragEdgeScroller.Probe(scroller: edge))
        .onAppear { order = items }
        .onDisappear { edge.stop(); dwell.stop() }
    }

    private func liftOffset(_ id: String) -> CGSize {
        guard let frame = frames[id] else { return .zero }
        return CGSize(width: finger.x - grab.x - frame.minX, height: finger.y - grab.y - frame.minY)
    }

    private func lift(_ id: String) -> some Gesture {
        LongPressGesture(minimumDuration: 0.25)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.space)))
            .onChanged { value in
                guard case .second(true, let drag?) = value else { return }
                if dragging == nil {
                    let frame = frames[id] ?? .zero
                    grab = CGPoint(x: drag.startLocation.x - frame.minX, y: drag.startLocation.y - frame.minY)
                    PageSwipeHaptic.prepare()
                    PageSwipeHaptic.tick()
                    withAnimation(.snappy(duration: 0.2)) { dragging = id }
                    TouchLog.log("library reorder lifted \(id)")
                }
                var instant = Transaction()
                instant.disablesAnimations = true
                withTransaction(instant) { finger = drag.location }
                edge.finger(at: drag.location, in: "")
                track(id, at: drag.location)
            }
            .onEnded { _ in drop(id) }
    }

    private func track(_ id: String, at point: CGPoint) {
        let ids = order.map(\.id)
        guard let hit = ids.first(where: { $0 != id && (frames[$0]?.contains(point) ?? false) }),
              let frame = frames[hit] else {
            endHover()
            return
        }
        let zone: AlbumOrder.DropZone = onMerge == nil ? .move : AlbumOrder.dropZone(x: (point.x - frame.minX) / max(frame.width, 1),
                                                                y: (point.y - frame.minY) / max(frame.height, 1))
        switch zone {
        case .merge:
            guard hovering != hit else { return }
            endHover()
            hovering = hit
            dwell.run(from: 0, to: 1, duration: 0.5) { progress in
                guard progress >= 1, hovering == hit else { return }
                mergeTarget = hit
                PageSwipeHaptic.tick()
            }
        case .move:
            endHover()
            let moved = AlbumOrder.moving(ids, id, to: hit)
            guard moved != ids else { return }
            let byID = Dictionary(order.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            withAnimation(.snappy(duration: 0.25)) { order = moved.compactMap { byID[$0] } }
        }
    }

    private func endHover() {
        dwell.stop()
        hovering = nil
        mergeTarget = nil
    }

    private func drop(_ id: String) {
        edge.stop()
        let into = mergeTarget
        endHover()
        withAnimation(.snappy(duration: 0.25)) { dragging = nil }
        guard order.contains(where: { $0.id == id }) else { return }
        if let into, into != id, let onMerge {
            onMerge(id, into)
        } else {
            TouchLog.log("library order saved")
            onReorder(order.map(\.id))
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
    private var lastSeen: CFTimeInterval = 0

    func finger(at local: CGPoint, in key: String) {
        guard let frame = frames[key], let scroll, let window = scroll.window else { return }
        let visible = scroll.convert(scroll.bounds, to: window)
        let y = frame.minY + local.y
        speed = AlbumOrder.edgeScrollSpeed(y: y, top: visible.minY + scroll.adjustedContentInset.top,
                                           bottom: visible.maxY - scroll.adjustedContentInset.bottom)
        lastSeen = CACurrentMediaTime()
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
        guard let scroll, now - lastSeen < 0.6 else { return stop() }
        let top = -scroll.adjustedContentInset.top
        let bottom = max(top, scroll.contentSize.height + scroll.adjustedContentInset.bottom - scroll.bounds.height)
        let y = min(bottom, max(top, scroll.contentOffset.y + speed * CGFloat(now - lastFrame)))
        guard y != scroll.contentOffset.y else { return }
        scroll.contentOffset.y = y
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
