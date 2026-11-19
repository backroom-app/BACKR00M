import SwiftUI

/// Solid glass button: an opaque `fill` clipped to the shape with
/// interactive glass on top. From PartyUI's GlassyPlatter (old branch of
/// jailbreakdotparty/PartyUI, MIT, by lunginspector); a PrimitiveButtonStyle
/// so the system press-dim never runs.
struct SolidGlassButtonStyle<S: Shape>: PrimitiveButtonStyle {
    var fill: Color
    var text: Color
    var shape: S
    var useFullWidth = true
    var padding: CGFloat = 14 // 22pt body line + 28 = the 50pt pill
    var horizontalPadding: CGFloat?
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(text)
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding(.vertical, padding)
            .padding(.horizontal, horizontalPadding ?? padding)
            .background(isEnabled ? fill : Color(.systemGray3))
            .clipShape(shape)
            .glassEffect(isEnabled ? .regular.interactive() : .regular, in: shape)
            .contentShape(shape)
            .onTapGesture(perform: configuration.trigger)
    }
}

extension PrimitiveButtonStyle where Self == SolidGlassButtonStyle<Capsule> {
    static var universal: Self { SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule()) }
    static var universalCompact: Self { SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule(), useFullWidth: false, padding: 6, horizontalPadding: 14) }
}

extension View {
    func universalButtonRow() -> some View {
        listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
    }
}
