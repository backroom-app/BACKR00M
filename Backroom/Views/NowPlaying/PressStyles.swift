import SwiftUI

/// The play button's pressed state from `NowPlayingButton.svg` (official-app
/// trace): a 10%-white circle blooming behind the glyph at 57.33pt while the
/// glyph shrinks to 0.80x, synced to one spring. Rest state: circle 71.5pt
/// (same circle:glyph ratio as the SVG's pressed pose, scaled to the unpressed
/// glyph) at 0% opacity. Background-only + scale-only, so layout never moves.
struct PlayCirclePressStyle: ButtonStyle {
    /// SVG: circle 172px/3 = 57.33pt pressed; 71.5pt rest keeps the
    /// 57.33 : (25.67x28.33) ratio consistent with the unpressed glyph frame.
    static let pressedCircle: CGFloat = Design.NowPlaying.playPressedCircle
    static let restCircle: CGFloat = Design.NowPlaying.playRestCircle
    /// SVG pressed glyph 77x85px vs our 95.1x107.1px frame -> ~0.80.
    static let pressedGlyphScale: CGFloat = 0.80
    /// #D9D9D9 @ 0.1 in the trace ~= white 10%.
    static let pressedOpacity: Double = 0.1

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Self.pressedGlyphScale : 1.0)
            .background(
                Circle()
                    .fill(.white.opacity(configuration.isPressed ? Self.pressedOpacity : 0))
                    .frame(width: configuration.isPressed ? Self.pressedCircle : Self.restCircle,
                           height: configuration.isPressed ? Self.pressedCircle : Self.restCircle)
            )
            // ONE curve for glyph scale + circle size + circle opacity: the
            // circle's shrink is always in sync with the SF symbol's.
            .animation(.spring(response: 0.28, dampingFraction: 0.75),
                       value: configuration.isPressed)
    }
}

/// Lyrics / AirPlay / queue: the reference app's dim on press, never a size change (0.5 is the owner's estimate).
struct DimPressStyle: ButtonStyle {
    static let pressedOpacity = 0.5
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? Self.pressedOpacity : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

struct PlayerGlass<S: Shape>: ViewModifier {
    let shape: S
    let on: Bool

    func body(content: Content) -> some View {
        content
            .foregroundStyle(on ? Color.black : Color.white)
            .background(on ? Color.white : Color.clear, in: shape)
            .contentShape(shape)
            .glassEffect(on ? Glass.clear.tint(.white).interactive() : Glass.clear.interactive(), in: shape)
    }
}

extension View {
    func playerGlass<S: Shape>(in shape: S, on: Bool = false) -> some View {
        modifier(PlayerGlass(shape: shape, on: on))
    }

    func playerGlyph<S: Shape>(in shape: S) -> some View {
        foregroundStyle(Color.white).contentShape(shape)
    }
}
