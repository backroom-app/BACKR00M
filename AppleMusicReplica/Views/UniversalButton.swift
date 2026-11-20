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

extension PrimitiveButtonStyle where Self == SolidGlassButtonStyle<Capsule> {
    static var universal: Self { SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Capsule()) }
    static var universalCompact: Self { SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Capsule(), useFullWidth: false, padding: 6, horizontalPadding: 14) }
    static var appleSignIn: Self { SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule()) }
}

private let universalButtonRowInset: CGFloat = 8

extension View {
    func universalButtonRow() -> some View {
        listRowInsets(EdgeInsets(top: 6, leading: universalButtonRowInset, bottom: 6, trailing: universalButtonRowInset))
    }

    func universalButtonFloating() -> some View {
        modifier(UniversalButtonFloating())
    }
}

private struct UniversalButtonFloating: ViewModifier {
    @State private var listMargin: CGFloat = 16

    func body(content: Content) -> some View {
        let edge = listMargin + universalButtonRowInset
        content
            .padding(.horizontal, edge)
            .padding(.bottom, edge)
            .background(ListMarginReader(margin: $listMargin).frame(width: 0, height: 0))
            .ignoresSafeArea(.container, edges: .bottom)
    }
}

private struct ListMarginReader: UIViewRepresentable {
    @Binding var margin: CGFloat

    func makeUIView(context: Context) -> ListMarginProbe {
        let probe = ListMarginProbe()
        probe.onMargin = { value in
            if value != margin { margin = value }
        }
        return probe
    }

    func updateUIView(_ uiView: ListMarginProbe, context: Context) {}
}

final class ListMarginProbe: UIView {
    var onMargin: ((CGFloat) -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        var responder: UIResponder? = self
        while let next = responder?.next, !(next is UIViewController) { responder = next }
        guard let controller = responder?.next as? UIViewController else { return }
        let value = controller.systemMinimumLayoutMargins.leading
        DispatchQueue.main.async { [weak self] in self?.onMargin?(value) }
    }
}
