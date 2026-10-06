import SwiftUI

/// The docked mini-player capsule. Pure SwiftUI, no LNPopupBar.
///
/// Replicates the measured dock geometry: 372x48 capsule, 30pt art,
/// title/artist stack, 44pt play + skip buttons. Glass comes in slice (b):
/// this capsule and the fullscreen sheet share one glass container.
struct MiniBarView: View {
    let title: String
    let artist: String
    let artwork: UIImage?
    let progress: CGFloat
    let isPlaying: Bool
    @Environment(\.morphNamespace) private var morphNS
    let onTap: () -> Void
    let onPlayPause: () -> Void
    let onNext: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Group {
                    if let artwork {
                        Image(uiImage: artwork)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 30, height: 30)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    } else {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(.white.opacity(0.15))
                            .frame(width: 30, height: 30)
                    }
                }
                .modifier(MiniArtMorph(progress: progress, ns: morphNS))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(artist)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                Button(action: onPlayPause) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                Button(action: onNext) {
                    Image(systemName: "forward.fill")
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, 9)
            .padding(.trailing, 2)
            .frame(width: 372, height: 48)
            // No own background: the morphing glass capsule behind this view
            // IS the mini background (double material looked muddy).
        }
        .buttonStyle(.plain)
    }
}

/// Tags the mini art into the shared morph. No pair yet (fullscreen end
/// lands next) — unpaired, this renders in place, so it's safe staged.
private struct MiniArtMorph: ViewModifier {
    var progress: CGFloat
    var ns: Namespace.ID?

    func body(content: Content) -> some View {
        if let ns {
            content.matchedGeometryEffect(id: "npArtwork", in: ns,
                                          isSource: progress < 0.5)
        } else {
            content
        }
    }
}
