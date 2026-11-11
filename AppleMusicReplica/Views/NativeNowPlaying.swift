import SwiftUI

/// Native Now Playing (the rebuild of the open/close the way Apple's MediaCoreUI does it:
/// docs/NOW-PLAYING-FLIGHT-SPEC.md). Off by default; LNPopup stays the live path until the
/// owner signs off. Turn on with `AMR_NATIVE_NP=1` at launch (also persisted, so a home-screen
/// launch keeps it) and off with `AMR_NATIVE_NP=0`.
enum NativeNowPlaying {
    private static let key = "AMRNativeNowPlaying"

    static let enabled: Bool = {
        if let v = ProcessInfo.processInfo.environment["AMR_NATIVE_NP"] {
            UserDefaults.standard.set(v == "1", forKey: key)
        }
        return UserDefaults.standard.bool(forKey: key)
    }()
}

/// Step 1: the mini player as the tab bar's real bottom accessory (Apple: MediaCoreUI
/// `CollapsedTabAccessoryViewController` via `setBottomAccessory:animated:`). Layout follows
/// Apple's `MiniPlayerContentView`: HStack { artwork, titles, trailing buttons }.
struct NativeMiniPlayer: View {
    @ObservedObject var player: PlaybackCoordinator
    let artwork: UIImage?
    var onExpand: () -> Void = {}

    var body: some View {
        HStack(spacing: 10) {
            Image(uiImage: artwork ?? ArtworkLoader.barPlaceholder)
                .resizable()
                .aspectRatio(1, contentMode: .fill)
                .frame(width: 32, height: 32)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            VStack(alignment: .leading, spacing: 0) {
                Text(player.currentTrack?.title ?? "Not Playing")
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                if let artist = player.currentTrack?.artistName, !artist.isEmpty {
                    Text(artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { player.togglePlayPause() } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
            }
            Button { player.skipToNext() } label: {
                Image(systemName: "forward.fill")
            }
        }
        .buttonStyle(.plain)
        .font(.title3)
        .padding(.horizontal, 12)
        .contentShape(Rectangle())
        .onTapGesture { onExpand() }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Mini Player")
    }
}

/// Installs `NativeMiniPlayer` as the tab bar's bottom accessory while `enabled`.
/// (`tabViewBottomAccessory(isEnabled:)` is iOS 26.1+; the app targets 26.0.)
struct NativeMiniPlayerAccessory: ViewModifier {
    let enabled: Bool
    @ObservedObject var player: PlaybackCoordinator
    let artwork: UIImage?
    var onExpand: () -> Void = {}

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: enabled) {
                NativeMiniPlayer(player: player, artwork: artwork, onExpand: onExpand)
            }
        } else {
            content
        }
    }
}
