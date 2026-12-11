import SwiftUI

struct SongMenu: View {
    enum Source {
        case item(MediaItem)
        case lookup(@MainActor () async -> MediaItem?)
    }

    let source: Source

    var body: some View {
        Button("Add to Playlist…", icon: "text.badge.plus") { run { AddToPlaylist.present([$0]) } }
        Button("Share…", icon: "square.and.arrow.up") { run { ShareKit.song($0) } }
    }

    private func run(_ action: @escaping @MainActor (MediaItem) -> Void) {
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
        contextMenu { SongMenu(source: .item(song)) }
            .plainMenuTint()
    }

    func songMenu(finding find: @escaping @MainActor () async -> MediaItem?) -> some View {
        contextMenu { SongMenu(source: .lookup(find)) }
            .plainMenuTint()
    }
}
