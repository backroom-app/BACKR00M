import SwiftUI

struct ExplicitBadge: View {
    // 11.33 x 11.00: the reference badge's own ink. A 12pt frame
    // rasterised to 11.67 on both axes, so the chip read 0.67 tall.
    var width: CGFloat = 11.33
    var height: CGFloat = 11
    var cornerRadius: CGFloat = 2
    // 8.4, not 9.4: the reference's E inks 3.66 x 5.67, ours
    // 4.33 x 6.33 (0.67 over on both axes → 9.4 x 5.67/6.33).
    var fontSize: CGFloat = 8.4
    var fill = Palette.trackNumber
    var blend: BlendMode = .plusLighter
    var letter = "E"

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(fill)
            .frame(width: width, height: height)
            .overlay {
                Text(letter)
                    .font(.system(size: fontSize, weight: .heavy))
                    .foregroundStyle(.black)
                    .blendMode(.destinationOut)
            }
            // Keeps the punch inside the badge: without its own group the
            // erase would reach the row behind it.
            .compositingGroup()
            .blendMode(blend)
    }
}

extension ExplicitBadge {
    @MainActor
    static func song(_ id: String?) -> ExplicitBadge {
        ExplicitBadge(letter: CleanBadge.letter(for: id))
    }

    static func song(shown: SongShown?) -> ExplicitBadge {
        ExplicitBadge(letter: shown?.rating == .cleaned ? "C" : "E")
    }

    @MainActor
    static func list(_ id: String? = nil) -> ExplicitBadge {
        list(letter: CleanBadge.letter(for: id))
    }

    static func list(shown: SongShown) -> ExplicitBadge {
        list(letter: shown.rating == .cleaned ? "C" : "E")
    }

    private static func list(letter: String) -> ExplicitBadge {
        ExplicitBadge(width: 12, height: 12, cornerRadius: Design.Shared.explicitBadgeListCorner, fontSize: 9.4,
                      fill: Palette.explicitBadge, blend: .normal, letter: letter)
    }

    @MainActor
    static func nowPlaying(_ id: String?) -> ExplicitBadge {
        nowPlaying(letter: CleanBadge.letter(for: id))
    }

    static func nowPlaying(letter: String) -> ExplicitBadge {
        ExplicitBadge(width: 15, height: 14.67, cornerRadius: Design.Shared.explicitBadgeNowPlayingCorner, fontSize: 11.1,
                      fill: .white.opacity(0.85), blend: .normal, letter: letter)
    }
}
