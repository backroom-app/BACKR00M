import SwiftUI

enum SongMenu {
    enum Source {
        case item(MediaItem)
        case lookup(@MainActor () async -> MediaItem?)
    }

    @MainActor
    static func run(_ source: Source, _ action: @escaping @MainActor (MediaItem) -> Void) {
        switch source {
        case .item(let item):
            action(item)
        case .lookup(let find):
            Task { @MainActor in
                if let item = await find() { action(item) }
            }
        }
    }
}

extension View {
    func songMenu(_ song: MediaItem) -> some View {
        songMenu(source: .item(song))
    }

    func songMenu(finding find: @escaping @MainActor () async -> MediaItem?) -> some View {
        songMenu(source: .lookup(find))
    }

    private func songMenu(source: SongMenu.Source) -> some View {
        self.contextMenu {
            Button("Add to Playlist…", icon: "text.badge.plus") { SongMenu.run(source) { AddToPlaylist.present([$0]) } }
            Button("Share…", icon: "square.and.arrow.up") { SongMenu.run(source) { ShareKit.song($0) } }
        }
        .plainMenuTint()
    }
}
