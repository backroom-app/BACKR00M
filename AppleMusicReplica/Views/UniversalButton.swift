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

struct GlassPillButtonStyle: ButtonStyle {
    var useFullWidth = true
    var padding: CGFloat = 14
    var horizontalPadding: CGFloat?
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(configuration.role == .destructive ? Color.red : Color.white)
            .opacity(isEnabled ? 1 : 0.4)
            .frame(maxWidth: useFullWidth ? .infinity : nil)
            .padding(.vertical, padding)
            .padding(.horizontal, horizontalPadding ?? padding)
            .contentShape(Capsule())
            .modifier(PillGlass(full: useFullWidth, pressed: configuration.isPressed))
    }
}

private struct PillGlass: ViewModifier {
    let full: Bool
    let pressed: Bool

    func body(content: Content) -> some View {
        if full {
            content
                .glassEffect(.clear, in: Capsule())
                .scaleEffect(pressed ? 0.97 : 1)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: pressed)
        } else {
            content.actionGlass(in: Capsule())
        }
    }
}

extension ButtonStyle where Self == GlassPillButtonStyle {
    static var glassPill: Self { GlassPillButtonStyle() }
    static var glassPillCompact: Self { GlassPillButtonStyle(useFullWidth: false, padding: 6, horizontalPadding: 14) }
}

struct DestructiveButton: View {
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(role: .destructive, action: action) {
            Text(title).frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(.red)
    }
}

struct ArtistPlayButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "play.fill")
                .font(.footnote)
        }
        .buttonStyle(.universalCircle)
        .accessibilityLabel("Play")
    }
}

struct PairAction {
    let title: String
    let icon: String
    var disabled = false
    let action: () -> Void
}

struct UniversalButtonPair: View {
    let first: PairAction
    let second: PairAction

    var body: some View {
        HStack(spacing: 8) {
            pairButton(first)
            pairButton(second)
        }
        .universalButtonRow()
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private func pairButton(_ item: PairAction) -> some View {
        Button(action: item.action) {
            Label(item.title, systemImage: item.icon)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .buttonStyle(.universal)
        .disabled(item.disabled)
    }
}

private let universalButtonRowInset: CGFloat = 8
private let floatingButtonInset: CGFloat = 16

extension View {
    func universalButtonRow() -> some View {
        listRowInsets(EdgeInsets(top: 6, leading: universalButtonRowInset, bottom: 6, trailing: universalButtonRowInset))
    }

    func floatingUniversalButton(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        modifier(FloatingUniversalButton(title: title, role: role, action: action))
    }
}

private struct FloatingUniversalButton: ViewModifier {
    let title: String
    let role: ButtonRole?
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .contentMargins(.bottom, 72, for: .scrollContent)
            .overlay {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Group {
                        if role == .destructive {
                            DestructiveButton(title, action: action)
                        } else {
                            Button(action: action) { Text(title) }
                                .buttonStyle(.universal)
                        }
                    }
                    .padding(.horizontal, floatingButtonInset)
                    .padding(.bottom, floatingButtonInset)
                }
                .ignoresSafeArea(.container, edges: .bottom)
            }
    }
}
