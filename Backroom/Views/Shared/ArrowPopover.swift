import SwiftUI

extension View {
    /// The one look for every arrow popover (album description, audio quality,
    /// lyric meaning, lyric timing offset): same padding, Liquid Glass fill,
    /// dark scheme, and it stays a popover on iPhone instead of a sheet.
    /// Pass `padding: 0` when the content already pads itself (scrolling bodies).
    func arrowPopoverStyle(width: CGFloat? = nil, padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(width: width)
            .fixedSize(horizontal: false, vertical: width != nil)
            .glassPresentationBackground()
            .presentationCompactAdaptation(.popover)
            .preferredColorScheme(.dark)
    }

    func glassPresentationBackground() -> some View {
        presentationBackground { Rectangle().fill(.clear).glassEffect(.regular, in: .rect) }
    }

    func glassCard() -> some View {
        glassEffect(.regular, in: .rect(cornerRadius: Design.Shared.popoverGlassCorner, style: .continuous))
    }
}

struct PopoverStepButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Design.Shared.popoverStepPadY)
            .background(Capsule().fill(.white.opacity(configuration.isPressed ? 0.22 : 0.14)))
    }
}
