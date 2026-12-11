import SwiftUI

enum Palette {
    static let accent = Color(hex: 0x285FF4)
    static let success = Color.green
    static let removed = Color.red
    static let destructive = Color.red
    /// The user's accent (Settings > Accent Color; blue by default).
    static var pillIcon: Color { ModSettings.accent }
    static let controlBackground = Color(hex: 0x1C1C1E)
    static let secondaryText = Color(hex: 0x8D8D94)
    /// Track numbers in the album song list (#808080 per trace eyedropper).
    static let trackNumber = Color(hex: 0x808080)
    static let explicitBadge = Color(hex: 0x8E8E8E)
    static let rowDots = Color(hex: 0x8C8C92)
    /// "Album artists" line under grid tiles — real pixel (130,130,135).
    static let gridSubtitle = Color(hex: 0x828287)
    // Divider: measured straight off the real screenshots the trace was drawn
    // over (IMG_2442/44/45, 1170x2532) — every row separator samples
    // (42,42,43) = #2A2A2B. 3px tall on @3x → 1pt, 100% opacity, used in every
    // view ("ALL DIVIDERS ARE 3PX TALL ... REGARDLESS OF VIEW" — trace note).
    // The previously coded #2A2A2C was a trace overlay guess; #2A2A2B is the
    // actual rendered pixel.
    static let separator = Color(hex: 0x2A2A2B)
    static let albumArtworkMultiplier = Color(hex: 0x616161)
    static let artShade = Color.black.opacity(0.45)
    static let commentBubble = Color(hex: 0x3A3A3C)
    static let commentMine = Color(hex: 0x5E5CE6)
    static let commentAvatars: [Color] = [
        Color(hex: 0x8E5CF6), Color(hex: 0xD9653B), Color(hex: 0x2F9E8F), Color(hex: 0xC2457A),
        Color(hex: 0x4F7BE0), Color(hex: 0xB8892D), Color(hex: 0x6B8F3A), Color(hex: 0x9A5BB5)
    ]
    static let genreCards: [[Color]] = [
        [Color(hex: 0x3D6B9E), Color(hex: 0x5BA3E0)], [Color(hex: 0x9E3D8B), Color(hex: 0xE05BC2)],
        [Color(hex: 0x3D9E8B), Color(hex: 0x5BE0B8)], [Color(hex: 0x9E5A3D), Color(hex: 0xE0955B)],
        [Color(hex: 0x6B3D9E), Color(hex: 0x955BE0)], [Color(hex: 0x3D9E4E), Color(hex: 0x6AE05B)],
        [Color(hex: 0x9E3D4E), Color(hex: 0xE05B6A)], [Color(hex: 0x9E8B3D), Color(hex: 0xE0C25B)]
    ]
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

extension View {
    func seeThrough(_ color: Color) -> some View {
        foregroundStyle(color).blendMode(.plusLighter)
    }

    /// 1 px hairline drawn entirely INSIDE the art edge, matching the genre
    /// grid tiles on the Search landing (white 10%, 1/3 pt, inset so no ink
    /// lands outside the image). Same treatment for every search result row.
    func artworkOutline(size: CGFloat, cornerRadius: CGFloat) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: max(0, cornerRadius - 1.0 / 6.0))
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / Design.Shared.viewPadding)
        )
    }

    /// Circular version of the same inside hairline, for artist rows.
    func circleArtworkOutline() -> some View {
        overlay(
            Circle()
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / Design.Shared.viewPadding)
        )
    }
}
