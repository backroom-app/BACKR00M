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
            HeaderTrailingIcon(systemName: "arrow.clockwise", action: onReload)
                .opacity(editing ? 0.3 : 1)
                .disabled(editing)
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
        }
    }
}

struct AlbumReorderGrid<Cell: View>: View {
    let albums: [LocalAlbum]
    let columns: [GridItem]
    let spacing: CGFloat
    let onReorder: ([String]) -> Void
    var onMerge: (_ dragged: String, _ into: String) -> Void = { _, _ in }
    @ViewBuilder let cell: (LocalAlbum) -> Cell

    @State private var order: [LocalAlbum] = []
    @State private var dragging: String?
    @State private var mergeTarget: String?
    @State private var edge = DragEdgeScroller()

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(order.isEmpty ? albums : order) { album in
                cell(album)
                    .scaleEffect(mergeTarget == album.id ? 1.08 : 1)
                    .overlay {
                        if mergeTarget == album.id {
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(.white, lineWidth: 3)
                                .scaleEffect(1.08)
                        }
                    }
                    .animation(.snappy(duration: 0.2), value: mergeTarget)
                    .onDrag {
                        dragging = album.id
                        TouchLog.log("library album lifted \(album.title)")
                        return NSItemProvider(object: album.id as NSString)
                    } preview: {
                        Color.clear.frame(width: 1, height: 1)
                    }
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { edge.frames[album.id] = $0 }
                    .onDrop(of: [.text], delegate: AlbumReorderDrop(target: album.id, order: $order, dragging: $dragging,
                                                                    mergeTarget: $mergeTarget, edge: edge,
                                                                    onDrop: finish, onMerge: onMerge))
            }
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { edge.frames[""] = $0 }
        .onDrop(of: [.text], delegate: AlbumReorderDrop(target: nil, order: $order, dragging: $dragging,
                                                        mergeTarget: $mergeTarget, edge: edge,
                                                        onDrop: finish, onMerge: onMerge))
        .background(DragEdgeScroller.Probe(scroller: edge))
        .onAppear { order = albums }
        .onChange(of: dragging) { _, now in if now == nil { edge.stop(); mergeTarget = nil } }
        .onDisappear { edge.stop() }
    }

    private func finish() {
        TouchLog.log("library album order saved")
        onReorder(order.map(\.id))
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

private struct AlbumReorderDrop: DropDelegate {
    let target: String?
    @Binding var order: [LocalAlbum]
    @Binding var dragging: String?
    @Binding var mergeTarget: String?
    let edge: DragEdgeScroller
    let onDrop: () -> Void
    let onMerge: (String, String) -> Void

    func dropUpdated(info: DropInfo) -> DropProposal? {
        edge.finger(at: info.location, in: target ?? "")
        guard let id = dragging, let target, target != id else { return DropProposal(operation: .move) }
        let width = edge.frames[target]?.width ?? 1
        let x = info.location.x / max(width, 1)
        if x > 0.25 && x < 0.75 {
            if mergeTarget != target { mergeTarget = target }
        } else {
            if mergeTarget == target { mergeTarget = nil }
            let ids = AlbumOrder.moving(order.map(\.id), id, to: target)
            if ids != order.map(\.id) {
                let byID = Dictionary(order.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
                withAnimation(.snappy(duration: 0.25)) { order = ids.compactMap { byID[$0] } }
            }
        }
        return DropProposal(operation: .move)
    }

    func dropExited(info: DropInfo) {
        if let target, mergeTarget == target { mergeTarget = nil }
    }

    func performDrop(info: DropInfo) -> Bool {
        edge.stop()
        let merging = mergeTarget
        let dragged = dragging
        mergeTarget = nil
        dragging = nil
        if let merging, let dragged, merging != dragged {
            onMerge(dragged, merging)
        } else {
            onDrop()
        }
        return true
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
