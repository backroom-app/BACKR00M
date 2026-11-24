import SwiftUI

/// From PartyUI's GlassyPlatter (old branch of jailbreakdotparty/PartyUI,
/// MIT, by lunginspector); a PrimitiveButtonStyle so the system press-dim
/// never runs.
struct SolidGlassButtonStyle<S: Shape>: PrimitiveButtonStyle {
    var fill: Color
    var text: Color
    var shape: S
    var useFullWidth = true
    var padding: CGFloat = 14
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

extension PrimitiveButtonStyle where Self == SolidGlassButtonStyle<Circle> {
    static var universalCircle: Self { SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Circle(), useFullWidth: false, padding: 8) }
}

extension PrimitiveButtonStyle where Self == SolidGlassButtonStyle<Capsule> {
    static var universal: Self { SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Capsule()) }
    static var universalCompact: Self { SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Capsule(), useFullWidth: false, padding: 6, horizontalPadding: 14) }
    static var appleSignIn: Self { SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule()) }
}

private let universalButtonRowInset: CGFloat = 8
private let floatingButtonInset: CGFloat = 16

extension View {
    func universalButtonRow() -> some View {
        listRowInsets(EdgeInsets(top: 6, leading: universalButtonRowInset, bottom: 6, trailing: universalButtonRowInset))
    }

    func floatingUniversalButton(_ title: String, action: @escaping () -> Void) -> some View {
        modifier(FloatingUniversalButton(title: title, action: action))
    }
}

private struct FloatingUniversalButton: ViewModifier {
    let title: String
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .contentMargins(.bottom, 72, for: .scrollContent)
            .overlay {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Button(action: action) {
                        Text(title)
                    }
                    .buttonStyle(.universal)
                    .padding(.horizontal, floatingButtonInset)
                    .padding(.bottom, floatingButtonInset)
                }
                .ignoresSafeArea(.container, edges: .bottom)
            }
    }
}
