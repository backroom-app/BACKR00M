import SwiftUI

struct AlbumEditCart {
    let onEdit: () -> Void
    let onArtwork: () -> Void
    var editingCover = false
    var onChoosePhoto: () -> Void = {}
    var onPasteCover: () -> Void = {}
    var onOtherCovers: (() -> Void)? = nil
    var reordering = false
    var onSave: () -> Void = {}
    var onCancel: () -> Void = {}
    var startsOnEditSide = false
    var onReorder: ([String]) -> Void = { _ in }
    var moveTargets: [AlbumMoveTarget] = []
    var onMoveSong: (Song, String) -> Void = { _, _ in }
    var onUpload: (() -> Void)? = nil

    static func drop(onEdit: @escaping () -> Void, onUpload: @escaping () -> Void) -> AlbumEditCart {
        AlbumEditCart(onEdit: onEdit, onArtwork: {}, startsOnEditSide: true, onUpload: onUpload)
    }
}

struct AlbumMoveTarget: Identifiable, Hashable {
    let id: String
    let title: String
}

struct CoverEditButtons: View {
    let onChoosePhoto: () -> Void
    let onPaste: () -> Void
    var onOtherCovers: (() -> Void)? = nil
    let onClose: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Design.Album.coverEditPillCorner, style: .continuous)
                .fill(.ultraThinMaterial)
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)
            VStack(spacing: Design.Space.ml) {
                pill("Choose Photo", "photo.on.rectangle", onChoosePhoto)
                pill("Paste Image", "doc.on.clipboard", onPaste)
                if let onOtherCovers {
                    pill("Other Covers", "photo.on.rectangle.angled", onOtherCovers)
                }
            }
        }
    }

    private func pill(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, icon: icon)
                .labelStyle(.titleAndIcon)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, Design.Album.coverEditPillPadX)
                .padding(.vertical, Design.Album.coverEditPillPadY)
                .fixedSize()
                .glassEffect(.clear.interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}
