import SwiftUI

/// Native 3-dot context menu: a real UIButton showing a real UIMenu on tap
/// (`showsMenuAsPrimaryAction`). The platform context menu, anchored at the
/// dots — no SwiftUI Menu, no sheet, no custom bubble, no title. Shared by
/// search rows and artist Popular rows.
struct NativeDotsMenu: UIViewRepresentable {
    let hasAlbum: Bool
    let onPlay: () -> Void
    let onGoToAlbum: () -> Void
    let onAddToPlaylist: () -> Void
    /// Search-catalog rows: when set, the menu follows the catalog spec —
    /// [Add to Library | Share] inline strip at top, then Go to Album —
    /// replacing the legacy Play-first menu (the row body already plays).
    var addToLibrary: (() -> Void)? = nil
    var downloadOffline: (() -> Void)? = nil
    var shareItems: (() -> [any Sendable])? = nil
    var shareSong: MediaItem? = nil
    @ObservedObject private var mod = ModSettings.shared

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .custom)
        button.setImage(UIImage.icon(systemName: "ellipsis"), for: .normal)
        button.tintColor = amrPlainMenusOn() ? .white : nil
        button.showsMenuAsPrimaryAction = true
        let coordinator = context.coordinator
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { [weak coordinator] completion in
                guard let coordinator else { return completion([]) }
                completion(coordinator.parent.makeMenu(coordinator).children)
            }
        ])
        return button
    }

    func updateUIView(_ button: UIButton, context: Context) {
        context.coordinator.parent = self
        button.tintColor = mod.plainContextMenus ? .white : nil
    }

    private func makeMenu(_ coordinator: Coordinator) -> UIMenu {
        // Catalog spec (search rows): [Add to Library | Share] side by side —
        // a .displayInline section is how UIKit renders the horizontal strip
        // the system's own menus use — then Go to Album.
        if let addToLibrary, let shareItems {
            var inlineChildren: [UIMenuElement] = [
                UIAction(title: "Add to Library",
                         image: UIImage.icon(systemName: "plus.square")) { _ in
                    addToLibrary()
                }
            ]
            if let downloadOffline {
                inlineChildren.append(
                    UIAction(title: "Download Offline",
                             image: UIImage.icon(systemName: DownloadMenuSymbol.name)) { _ in
                        downloadOffline()
                    }
                )
            }
            inlineChildren.append(
                UIAction(title: "Share", image: UIImage.icon(systemName: "square.and.arrow.up")) { _ in
                    if let shareSong { ShareKit.song(shareSong) } else { ShareKit.present(shareItems()) }
                }
            )
            var children: [UIMenuElement] = [
                UIMenu(options: .displayInline, children: inlineChildren)
            ]
            if hasAlbum {
                children.append(
                    UIAction(title: "Go to Album", image: UIImage.icon(systemName: "square.stack")) { _ in
                        coordinator.parent.onGoToAlbum()
                    }
                )
            }
            return UIMenu(children: children)
        }
        // Legacy (artist Popular rows): play first — the row body seeks.
        var children = [
            UIAction(title: "Play", image: UIImage.icon(systemName: "play.fill")) { _ in
                coordinator.parent.onPlay()
            }
        ]
        if hasAlbum {
            children.append(
                UIAction(title: "Go to Album", image: UIImage.icon(systemName: "square.stack")) { _ in
                    coordinator.parent.onGoToAlbum()
                }
            )
        }
        children.append(
            UIAction(title: "Add to Playlist…", image: UIImage.icon(systemName: "text.badge.plus")) { _ in
                coordinator.parent.onAddToPlaylist()
            }
        )
        return UIMenu(children: children)
    }

    final class Coordinator: NSObject {
        var parent: NativeDotsMenu
        init(_ parent: NativeDotsMenu) { self.parent = parent }
    }
}
