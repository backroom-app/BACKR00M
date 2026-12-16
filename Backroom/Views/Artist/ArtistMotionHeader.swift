import SwiftUI
import AVKit

/// Muted looping motion header: the page's own square HLS stream, poster
/// behind until frames land. Silent by design — ambient, like the site.
struct ArtistMotionHeader: View {
    let url: URL
    let posterURL: URL?
    let size: CGFloat

    @State private var player: AVPlayer?
    @State private var endObserver: NSObjectProtocol?

    var body: some View {
        ZStack {
            ArtworkView(url: posterURL, size: size)
            if let player {
                VideoPlayer(player: player)
                    .disabled(true)
                    .onAppear { player.play() }
                    .onDisappear { player.pause() }
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .onAppear {
            if player == nil {
                let item = AVPlayerItem(url: url)
                let p = AVPlayer(playerItem: item)
                p.isMuted = true
                p.actionAtItemEnd = .none
                // FIX(airplay): an active video player makes the system route
                // picker offer Macs as an AirPlay VIDEO destination, so picking
                // one opened QuickTime fullscreen instead of streaming audio.
                // The loop is decoration — it must never leave the device.
                p.allowsExternalPlayback = false
                p.usesExternalPlaybackWhileExternalScreenIsActive = false
                endObserver = loopObserver(item: item, player: p)
                player = p
                p.play()
            } else if let p = player {
                if endObserver == nil, let item = p.currentItem {
                    endObserver = loopObserver(item: item, player: p)
                }
                p.play()
            }
        }
        .onDisappear {
            player?.pause()
            // The loop token must go with the view: every artist page visit
            // used to leave one behind forever.
            if let endObserver {
                NotificationCenter.default.removeObserver(endObserver)
            }
            endObserver = nil
        }
    }

    private func loopObserver(item: AVPlayerItem, player p: AVPlayer) -> NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: item,
            queue: .main) { _ in
                p.seek(to: .zero)
                p.play()
            }
    }
}
