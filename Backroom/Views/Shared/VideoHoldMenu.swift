import SwiftUI

extension View {
    func videoHoldMenu(id: String?, title: String, artist: String) -> some View {
        contextMenu {
            if let id {
                Button { Task { await MusicVideoPlayer.play(id: id) } } label: {
                    Label("Play Video", icon: "play.fill")
                }
            }
            Button("Share…", icon: "square.and.arrow.up") {
                ShareKit.present([ShareText.card(title, artist)])
            }
        }
        .plainMenuTint()
    }
}
