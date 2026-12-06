import SwiftUI

struct AlbumEditCart {
    let onEdit: () -> Void
    let onArtwork: () -> Void
    let onMerge: () -> Void
    var editingCover = false
    var onChoosePhoto: () -> Void = {}
    var onPasteCover: () -> Void = {}
    var reordering = false
    var onSave: () -> Void = {}
    var onCancel: () -> Void = {}
    var startsOnEditSide = false
    var onReorder: ([String]) -> Void = { _ in }
    var moveTargets: [AlbumMoveTarget] = []
    var onMoveSong: (Song, String) -> Void = { _, _ in }
}

struct AlbumMoveTarget: Identifiable, Hashable {
    let id: String
    let title: String
}

struct CoverEditButtons: View {
    let onChoosePhoto: () -> Void
    let onPaste: () -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(.ultraThinMaterial)
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)
            VStack(spacing: 10) {
                pill("Choose Photo", "photo.on.rectangle", onChoosePhoto)
                pill("Paste Image", "doc.on.clipboard", onPaste)
            }
        }
    }

    private func pill(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .labelStyle(.titleAndIcon)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .fixedSize()
                .glassEffect(.clear.interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}
