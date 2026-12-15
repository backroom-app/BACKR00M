import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

extension AlbumDetailView {
    private var dockHasEdit: Bool { editCart.map { !$0.reordering } ?? false }

    private var dockHasThird: Bool { justAddedToLibrary || onDownloadAlbum != nil || onAddAlbumToLibrary != nil }

    private var dockOnEditSide: Bool { dockFace == 1 && dockHasEdit }

    var dockingPlaySide: Bool { flightLive && !dockOnEditSide }

    var dockingEditSide: Bool { flightLive && dockOnEditSide }

    private var dockHasRight: Bool { dockOnEditSide ? editCart?.onUpload == nil : hasThirdButton }

    private var flightSlots: [Int] {
        if dockOnEditSide { return dockHasRight ? [0, 1, 2] : [0, 1] }
        return [0] + (dockHasThird ? [2] : [])
    }

    @ToolbarContentBuilder
    var dockedWheelItems: some ToolbarContent {
        if let editCart, dockOnEditSide {
            ToolbarItem(placement: .topBarTrailing) {
                if let upload = editCart.onUpload {
                    docked(0, TopBarButton(systemName: "plus", label: "Upload", action: upload))
                } else {
                    docked(0, TopBarButton(systemName: "photo", label: "Artwork", action: editCart.onArtwork))
                }
            }
            .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            ToolbarItem(placement: .topBarTrailing) {
                docked(1, TopBarButton(systemName: "pencil", label: "Edit", action: editCart.onEdit))
            }
            .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            if editCart.onUpload == nil {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                ToolbarItem(placement: .topBarTrailing) {
                    docked(2, TopBarButton(systemName: "arrow.triangle.merge", label: "Merge", action: editCart.onMerge))
                }
                .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            }
        }
        if !dockOnEditSide {
            ToolbarItem(placement: .topBarTrailing) {
                docked(0, TopBarButton(systemName: "shuffle", label: "Shuffle") { onShuffle?() })
            }
            .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            if dockHasThird {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                ToolbarItem(placement: .topBarTrailing) {
                    dockedThirdButton
                }
                .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            }
        }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
    }

    private func docked<Content: View>(_ slot: Int, _ content: Content) -> some View {
        content
            .hiddenUntil(dockLanded)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { dockFrames[slot] = $0 }
    }

    @ViewBuilder
    private var dockedThirdButton: some View {
        if justAddedToLibrary {
            docked(2, TopBarButton(systemName: "checkmark", label: "Added to Library") {})
        } else if onDownloadAlbum != nil {
            docked(2, DockedDownloadButton(songs: songs, phase: downloadPhase, onSettled: endAlbumDownload) { phase in
                switch AlbumDownloadSummary.tap(phase) {
                case .confirmRemove: confirmRemoveDownload = true
                case .start: beginAlbumDownload()
                case .cancel: cancelAlbumDownload()
                }
            })
            .removeDownloadsDialog(isPresented: Binding(get: { confirmRemoveDownload && wheelDocked },
                                                        set: { confirmRemoveDownload = $0 }),
                                   onlyRemoveDownload: removeAlbumDownloads,
                                   deleteFromLibrary: onDeleteAlbumFromLibrary)
        } else if onAddAlbumToLibrary != nil {
            docked(2, TopBarButton(systemName: "plus", label: "Add to Library", action: addAlbumToLibrary))
        }
    }

    private func homePoint(_ slot: Int, in row: CGRect) -> CGPoint {
        let y = row.midY + 9.17
        let shift: CGFloat = dockHasRight ? 0 : 118.33 - 87.17
        switch slot {
        case 0: return CGPoint(x: row.midX - 118.33 + shift, y: y)
        case 1: return CGPoint(x: row.midX + shift, y: y)
        default: return CGPoint(x: row.midX + 118.33, y: y)
        }
    }

    @ViewBuilder
    private func flyerGlyph(_ slot: Int) -> some View {
        if dockOnEditSide {
            switch slot {
            case 0: Image(icon: editCart?.onUpload == nil ? "photo" : "plus")
            case 1: Image(icon: "pencil")
            default: Image(icon: "arrow.triangle.merge")
            }
        } else {
            playFlyerGlyph(slot)
        }
    }

    @ViewBuilder
    private func playFlyerGlyph(_ slot: Int) -> some View {
        switch slot {
        case 0: Image(icon: "shuffle")
        case 1: Image(icon: "pencil")
        default:
            if justAddedToLibrary {
                Image(icon: "checkmark")
            } else if onDownloadAlbum != nil {
                DockedDownloadGlyph(songs: songs, phase: downloadPhase)
            } else {
                Image(icon: "plus")
            }
        }
    }

    @ViewBuilder
    var flightLayer: some View {
        let slots = flightSlots
        if flightLive, !dockLanded, slots.allSatisfy({ dockFrames[$0] != nil }) {
            AlbumDockFlight(homeRow: homeRow, slots: slots, dockFrames: dockFrames, target: flight,
                            pillTitle: dockOnEditSide ? "Edit" : nil,
                            home: homePoint, onSettled: flightSettled) { flyerGlyph($0) }
        }
    }

    func updateWheelDock(midY: CGFloat) {
        guard shownInPager, landed, topBarBottom > 0, editCart?.reordering != true else { return }
        if !wheelDocked, midY < topBarBottom {
            dockFace = wheelFace
            flightLive = true
            var swap = Transaction()
            swap.disablesAnimations = true
            withTransaction(swap) {
                dockLanded = false
                wheelDocked = true
            }
            flight = 1
        } else if wheelDocked, midY > topBarBottom + 12 {
            var swap = Transaction()
            swap.disablesAnimations = true
            withTransaction(swap) {
                dockLanded = false
                wheelDocked = false
            }
            flight = 0
        }
    }

    private func flightSettled(_ end: CGFloat) {
        if end == 1, wheelDocked {
            var swap = Transaction()
            swap.disablesAnimations = true
            withTransaction(swap) { dockLanded = true }
        }
        if end == 0, !wheelDocked { flightLive = false }
    }
}
