import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    func addAlbumToLibrary() {
        withAnimation(.snappy) { justAddedToLibrary = true }
        onAddAlbumToLibrary?()
        Toast.show("Added \(name: album.title) to your Library", icon: "checkmark")
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.snappy) { justAddedToLibrary = false }
        }
    }

    var hasThirdButton: Bool {
        justAddedToLibrary || onDownloadAlbum != nil || onAddAlbumToLibrary != nil
    }

    var pillsRow: some View {
        // Traced gaps (IMG_0231 + the 2026-10-27 reference): the two side
        // circles sit 14.33pt off the pill, not 25 — with 25 the row ran
        // 306pt wide and the side buttons drifted 20pt outward, and the
        // row's own 53pt side margins come out of that gap.
        Group {
            if let editCart, editCart.reordering {
                HStack(spacing: Design.Album.actionRowSpacing) {
                    ActionPill(icon: "xmark", title: "Cancel", transparent: true, action: editCart.onCancel)
                    ActionPill(icon: "checkmark", title: "Save", transparent: true, action: editCart.onSave)
                }
                .transition(.blurReplace)
            } else if let editCart, hasThirdButton || editCart.onUpload != nil {
                ActionWheel(carts: [
                    WheelCart(left: AnyView(CircleActionButton(icon: "shuffle") { onShuffle?() }.hiddenWhile(dockingPlaySide)),
                              center: AnyView(ActionPill(icon: "play.fill", title: "Play") { onPlay?() }),
                              right: hasThirdButton ? AnyView(thirdButton.hiddenWhile(dockingPlaySide)) : nil,
                              hidesSides: dockingPlaySide),
                    editSide(editCart)
                ], startsOnSecond: editCart.startsOnEditSide, onFace: { wheelFace = $0 })
                .transition(.blurReplace)
            } else {
                AlbumActionRow(hasThird: hasThirdButton, hidesSide: dockingPlaySide, onPlay: { onPlay?() }, onShuffle: { onShuffle?() }) {
                    thirdButton.hiddenWhile(dockingPlaySide)
                }
            }
        }
        .padding(.top, Design.Album.actionsTop)
        .padding(.horizontal, Design.Page.side)
        .allowsHitTesting(arrived)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
            homeRow.rect = $0
            updateWheelDock(midY: $0.midY + 9.17)
        }
    }

    private func editSide(_ editCart: AlbumEditCart) -> WheelCart {
        let hide = dockingEditSide
        let edit = AnyView(ActionPill(icon: "pencil", title: "Edit", action: editCart.onEdit).hiddenWhile(hide))
        if let upload = editCart.onUpload {
            return WheelCart(left: AnyView(CircleActionButton(icon: "plus", action: upload).hiddenWhile(hide)),
                             center: edit, hidesSides: hide, hidesCenter: dockingEditSide)
        }
        return WheelCart(left: AnyView(CircleActionButton(icon: "photo", action: editCart.onArtwork).hiddenWhile(hide)),
                         center: edit,
                         right: AnyView(CircleActionButton(icon: "arrow.triangle.merge", action: editCart.onMerge).hiddenWhile(hide)),
                         hidesSides: hide, hidesCenter: dockingEditSide)
    }

    @ViewBuilder
    private var thirdButton: some View {
            if justAddedToLibrary {
                // + -> checkmark ("it's in your Library") -> download arrow (owner).
                CircleActionButton(icon: "checkmark") {}
                    .transition(.blurReplace)
            } else if onDownloadAlbum != nil {
                // The reference app's third circle is stateful: arrow -> spinning ring ->
                // ring + square (live progress) -> checkmark. Same 48pt
                // circle in every state, so the row never shifts.
                AlbumDownloadHost(songs: songs, phase: downloadPhase, onSettled: endAlbumDownload) { phase in
                    switch AlbumDownloadSummary.tap(phase) {
                    case .confirmRemove: confirmRemoveDownload = true
                    case .start: beginAlbumDownload()
                    case .cancel: cancelAlbumDownload()
                    }
                }
                // Attached to the control itself so the popover's arrow points at it.
                // Always white (not the red/blue accent, not the menu setting): Cancel is
                // the plain default action; only the destructive roles stay red.
                .tint(.white)
                .transition(.blurReplace)
                // The reference app's own wording, options in its order: remove just the offline
                // copies, or take the album out of the Library (destructive), with
                // the system Cancel at the bottom of the sheet.
                .removeDownloadsDialog(isPresented: Binding(get: { confirmRemoveDownload && !wheelDocked },
                                                            set: { confirmRemoveDownload = $0 }),
                                       onlyRemoveDownload: removeAlbumDownloads,
                                       deleteFromLibrary: onDeleteAlbumFromLibrary)
            } else if onAddAlbumToLibrary != nil {
                CircleActionButton(icon: "plus", action: addAlbumToLibrary)
                .transition(.blurReplace)
            }
    }
}
