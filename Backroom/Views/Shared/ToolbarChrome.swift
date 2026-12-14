import SwiftUI

struct PlainMenuTintModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.tint(.white)
    }
}

extension View {
    func plainMenuTint() -> some View {
        modifier(PlainMenuTintModifier())
    }

    func controlAccent() -> some View {
        tint(ModSettings.accent)
    }

    func deleteSwipeAction(enabled: Bool = true, _ action: @escaping () -> Void) -> some View {
        swipeActions(edge: .trailing) {
            if enabled {
                Button(role: .destructive, action: action) {
                    Label("Delete", icon: "trash")
                        .labelStyle(.iconOnly)
                }
                .tint(.red)
            }
        }
        .background { if enabled { TrailingSwipeMarker() } }
    }

    func songSwipeActions(add: SongSwipeAdd?, delete: (() -> Void)?) -> some View {
        swipeActions(edge: .trailing) {
            if let add {
                Button(action: add.perform) {
                    Label(add.title, icon: add.icon)
                        .labelStyle(.iconOnly)
                }
                .tint(add.tint)
            }
        }
        .swipeActions(edge: .leading) {
            if let delete {
                Button(role: .destructive, action: delete) {
                    Label("Delete", icon: "trash")
                        .labelStyle(.iconOnly)
                }
                .tint(.red)
            }
        }
        .background { if add != nil { TrailingSwipeMarker() } }
    }
}

struct SongSwipeAdd {
    let title: String
    let icon: String
    let tint: Color
    let perform: () -> Void

    static func playAfter(_ perform: @escaping () -> Void) -> SongSwipeAdd {
        SongSwipeAdd(title: "Play After", icon: "text.line.last.and.arrowtriangle.forward",
                     tint: Palette.queueSwipe, perform: perform)
    }
}

struct TrailingSwipeMarker: TouchlessRepresentable {
    final class View: TouchlessView {
        static func isInside(_ root: UIView) -> Bool {
            root is View || root.subviews.contains { isInside($0) }
        }
    }

    func makeUIView(context: Context) -> View { View() }

    func updateUIView(_ view: View, context: Context) {}
}

extension View {
    func hidesToolbarBackground() -> some View {
        toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .scrollEdgeEffectStyle(.soft, for: .top)
    }
}

enum TopBarSize {
    static let glass: CGFloat = Design.Control.tap
    static let gap: CGFloat = Design.Space.m

    static func cluster(_ slots: Int) -> CGFloat {
        CGFloat(slots) * glass + CGFloat(max(0, slots - 1)) * gap
    }
}

enum TopBarLook {
    case system, plain, clearGlass, blueGlass, sliding
}

struct SettingsTopBarButton: View {
    var look: TopBarLook = .system
    let action: () -> Void

    var body: some View {
        TopBarButton(systemName: HomePage.TopButton.settings.symbol(favorites: 0) ?? "", label: HomePage.TopButton.settings.label, look: look, action: action)
    }
}

struct TopBarButton: View {
    let systemName: String
    let label: String
    var look: TopBarLook = .system
    var tint: Color = .white
    let action: () -> Void

    var body: some View {
        if look == .system {
            Button(action: action) { Image(barIcon: systemName).foregroundStyle(.white) }
                .accessibilityLabel(label)
        } else if look == .sliding {
            Button(action: action) {
                Image(barIcon: systemName)
                    .foregroundStyle(.white)
                    .frame(width: TopBarSize.glass, height: TopBarSize.glass)
                    .contentShape(Circle())
                    .glassEffect(.regular.interactive(), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
        } else {
            Button(action: action) {
                TopBarGlyph(systemName: systemName, tint: tint, look: look)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
        }
    }
}

struct TopBarMenu<Content: View>: View {
    let systemName: String
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        Menu(content: content) { Image(barIcon: systemName).foregroundStyle(.white) }
            .accessibilityLabel(label)
    }
}

struct TopBarCheckmark: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(role: .confirm, action: action)
            .accessibilityLabel(label)
    }
}

extension Label where Title == Text, Icon == Image {
    init(_ titleKey: LocalizedStringKey, menuIcon name: String) {
        self.init { Text(titleKey) } icon: { Image(menuIcon: name) }
    }

    @_disfavoredOverload
    init<S: StringProtocol>(_ title: S, menuIcon name: String) {
        self.init { Text(title) } icon: { Image(menuIcon: name) }
    }
}

extension Button where Label == SwiftUI.Label<Text, Image> {
    init(_ titleKey: LocalizedStringKey, menuIcon name: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(titleKey, menuIcon: name) }
    }

    @_disfavoredOverload
    init<S: StringProtocol>(_ title: S, menuIcon name: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(title, menuIcon: name) }
    }
}

private struct TopBarGlyph: View {
    let systemName: String
    let tint: Color
    let look: TopBarLook

    var body: some View {
        shaped.tapZone(growBy: look == .plain ? 11 : 7)
    }

    @ViewBuilder private var shaped: some View {
        let icon = Image(icon: systemName)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(tint)
        switch look {
        case .system, .plain, .sliding:
            icon.frame(width: Design.Shared.topBarGlyphWidth, height: Design.Shared.topBarGlyphHeight, alignment: .trailing)
        case .clearGlass:
            icon.frame(width: Design.Shared.topBarGlassSize, height: Design.Shared.topBarGlassSize).contentShape(Circle())
                .glassEffect(.clear.interactive(), in: Circle())
        case .blueGlass:
            icon.frame(width: Design.Shared.topBarGlassSize, height: Design.Shared.topBarGlassSize).contentShape(Circle())
                .glassEffect(.regular.tint(.blue).interactive(), in: Circle())
        }
    }
}

extension View {
    /// A picture in a top-bar slot: presses with the same clear-glass give
    /// as the glass icon buttons beside it.
    @MainActor func topBarPictureGlass() -> some View {
        let shape = RoundedRectangle(cornerRadius: Picture.corner(TopBarSize.glass, .topBar), style: .continuous)
        return contentShape(shape).glassEffect(.clear.interactive(), in: shape)
    }

    /// The one card surface: Liquid Glass in a 14 pt continuous rounded
    /// rectangle, optionally tinted.
    func glassCardSurface(tint: Color? = nil, cornerRadius: CGFloat = 14) -> some View {
        let glass: Glass = (tint.map { Glass.regular.tint($0) } ?? .regular).interactive()
        return glassEffect(glass, in: .rect(cornerRadius: cornerRadius, style: .continuous))
    }
}

enum GlassField {
    static let height: CGFloat = Design.Shared.glassFieldHeight
    static let inset: CGFloat = Design.Space.m
    static var barHeight: CGFloat { height + inset * 2 }
    static var textInset: CGFloat { inset + 16 }
    static let listFirstBoxTop: CGFloat = Design.Shared.listFirstBoxTop
}

struct GlassFieldBox<Field: View>: View {
    var filled = true
    @ViewBuilder let field: () -> Field

    var body: some View {
        field()
            .padding(.horizontal, Design.Space.xl)
            .frame(height: GlassField.height)
            .background(.fill.tertiary.opacity(filled ? 1 : 0), in: Capsule())
    }
}

struct GlassSearchField: View {
    let prompt: String
    @Binding var text: String

    var body: some View {
        GlassFieldBox {
            TextField(prompt, text: $text)
                .submitLabel(.search)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(GlassField.inset)
        .frame(height: GlassField.barHeight)
        .glassCardSurface(cornerRadius: GlassField.barHeight / 2)
    }
}

struct GlassSwitcher<Option: Hashable & Identifiable>: View {
    let options: [Option]
    let selection: Option
    let title: (Option) -> String
    let onSelect: (Option) -> Void

    @Namespace private var bubble

    var body: some View {
        GlassEffectContainer(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(options) { option in
                    Color.clear
                        .frame(maxWidth: .infinity)
                        .frame(height: Design.Shared.glassSwitcherOptionHeight)
                        .background {
                            if option == selection {
                                Color.clear
                                    .glassEffect(.regular.interactive(), in: .capsule)
                                    .glassEffectID("bubble", in: bubble)
                            }
                        }
                        .contentShape(Capsule())
                        .onTapGesture { onSelect(option) }
                }
            }
            .padding(Design.Space.xs)
        }
        .overlay {
            HStack(spacing: 0) {
                ForEach(options) { option in
                    Text(title(option))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: Design.Shared.glassSwitcherOptionHeight)
                }
            }
            .padding(Design.Space.xs)
            .allowsHitTesting(false)
        }
        .glassCardSurface(cornerRadius: Design.Shared.glassSwitcherCorner)
        .animation(.spring(duration: 0.35, bounce: 0.15), value: selection)
    }
}
