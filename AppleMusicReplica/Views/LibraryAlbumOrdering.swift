import SwiftUI

extension AlbumOrder {
    static func arrange(_ recent: [LocalAlbum], sort: AlbumSort, saved: [String]) -> [LocalAlbum] {
        arrange(recent, sort: sort, saved: saved) {
            AlbumSortKeys(id: $0.id, title: $0.title, artist: $0.artistName,
                          year: $0.tracks.compactMap(\.year).max())
        }
    }
}

struct LibraryAlbumsHeader: View {
    @Binding var sort: AlbumSort
    @Binding var editing: Bool
    let onBeginEditing: () -> Void
    let onReload: () -> Void

    var body: some View {
        HStack(spacing: 18) {
            Text(sort == .recentlyAdded ? AlbumSort.recentlyAdded.label : "Albums")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
            Spacer()
            if !editing {
                Menu {
                    Picker("Sort", selection: $sort) {
                        ForEach(AlbumSort.allCases) { Text($0.label).tag($0) }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 22, height: 21, alignment: .trailing)
                        .contentShape(Rectangle())
                }
                .plainMenuTint()
            }
            HeaderTrailingIcon(systemName: editing ? "checkmark" : "pencil") {
                if editing {
                    editing = false
                } else {
                    onBeginEditing()
                    editing = true
                }
                TouchLog.log("library album edit \(editing ? "began" : "saved")")
            }
            if !editing {
                HeaderTrailingIcon(systemName: "arrow.clockwise", action: onReload)
            }
        }
    }
}

struct AlbumReorderGrid<Cell: View>: View {
    let albums: [LocalAlbum]
    let columns: [GridItem]
    let spacing: CGFloat
    let onReorder: ([String]) -> Void
    @ViewBuilder let cell: (LocalAlbum) -> Cell

    @State private var order: [LocalAlbum] = []
    @State private var frames: [String: CGRect] = [:]
    @State private var dragging: String?
    @State private var grab: CGSize = .zero
    @State private var finger: CGPoint = .zero

    private let space = "albumReorder"

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(order.isEmpty ? albums : order) { album in
                tile(album)
            }
        }
        .coordinateSpace(name: space)
        .onAppear { order = albums }
    }

    private func tile(_ album: LocalAlbum) -> some View {
        let lifted = dragging == album.id
        return cell(album)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(space)) } action: { frames[album.id] = $0 }
            .scaleEffect(lifted ? 1.06 : 1)
            .shadow(color: .black.opacity(lifted ? 0.5 : 0), radius: 12, y: 6)
            .offset(lifted ? offset(for: album.id) : .zero)
            .zIndex(lifted ? 1 : 0)
            .gesture(
                LongPressGesture(minimumDuration: 0.15)
                    .sequenced(before: DragGesture(coordinateSpace: .named(space)))
                    .onChanged { value in
                        guard case .second(true, let drag?) = value else { return }
                        drag_(album, drag)
                    }
                    .onEnded { _ in drop() }
            )
    }

    private func offset(for id: String) -> CGSize {
        guard let frame = frames[id] else { return .zero }
        return CGSize(width: finger.x - grab.width - frame.midX, height: finger.y - grab.height - frame.midY)
    }

    private func drag_(_ album: LocalAlbum, _ drag: DragGesture.Value) {
        if dragging != album.id, let frame = frames[album.id] {
            dragging = album.id
            grab = CGSize(width: drag.startLocation.x - frame.midX, height: drag.startLocation.y - frame.midY)
        }
        finger = drag.location
        guard let target = frames.first(where: { $0.key != album.id && $0.value.contains(drag.location) })?.key else { return }
        let ids = AlbumOrder.moving(order.map(\.id), album.id, to: target)
        guard ids != order.map(\.id) else { return }
        let byID = Dictionary(order.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        withAnimation(.snappy(duration: 0.25)) { order = ids.compactMap { byID[$0] } }
    }

    private func drop() {
        guard let id = dragging else { return }
        withAnimation(.snappy(duration: 0.25)) { dragging = nil }
        TouchLog.log("library album moved \(id) to \(order.firstIndex { $0.id == id } ?? -1)")
        onReorder(order.map(\.id))
    }
}
