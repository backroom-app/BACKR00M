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
                .opacity(editing ? 0.3 : 1)
                .disabled(editing)
            Button {
                if editing {
                    editing = false
                } else {
                    onBeginEditing()
                    editing = true
                }
                TouchLog.log("library album edit \(editing ? "began" : "ended")")
            } label: {
                Image(systemName: editing ? "checkmark" : "pencil")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 21, alignment: .trailing)
                    .padding(11)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(-11)
            HeaderTrailingIcon(systemName: "arrow.clockwise", action: onReload)
                .opacity(editing ? 0.3 : 1)
                .disabled(editing)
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
    @State private var dragging: String?

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(order.isEmpty ? albums : order) { album in
                cell(album)
                    .opacity(dragging == album.id ? 0.4 : 1)
                    .contentShape(.dragPreview, Rectangle())
                    .onDrag {
                        dragging = album.id
                        TouchLog.log("library album lifted \(album.title)")
                        return NSItemProvider(object: album.id as NSString)
                    }
                    .onDrop(of: [.text], delegate: AlbumReorderDrop(target: album.id, order: $order, dragging: $dragging, onDrop: finish))
            }
        }
        .onDrop(of: [.text], delegate: AlbumReorderDrop(target: nil, order: $order, dragging: $dragging, onDrop: finish))
        .onAppear { order = albums }
    }

    private func finish() {
        TouchLog.log("library album order saved")
        onReorder(order.map(\.id))
    }
}

private struct AlbumReorderDrop: DropDelegate {
    let target: String?
    @Binding var order: [LocalAlbum]
    @Binding var dragging: String?
    let onDrop: () -> Void

    func dropEntered(info: DropInfo) {
        guard let id = dragging, let target else { return }
        let ids = AlbumOrder.moving(order.map(\.id), id, to: target)
        guard ids != order.map(\.id) else { return }
        let byID = Dictionary(order.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        withAnimation(.snappy(duration: 0.25)) { order = ids.compactMap { byID[$0] } }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? { DropProposal(operation: .move) }

    func performDrop(info: DropInfo) -> Bool {
        dragging = nil
        onDrop()
        return true
    }
}
