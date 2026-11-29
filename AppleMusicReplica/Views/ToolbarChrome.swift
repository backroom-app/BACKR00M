import SwiftUI

// MARK: - Toolbar chrome (iOS 27)
//
// The toolbar ellipsis rendered as a PILL on iOS 27. The system gives every
// toolbar item a shared Liquid Glass background measured from the item's
// CONTENT, and the ellipsis glyph is about 2:1, so the glass came out
// stadium-shaped.
//
// The first attempt used `containerShape(Circle())`. That did NOT reshape it —
// the shared background does not read that — and the owner confirmed on device
// it was "still a pill".
//
// So we stop using the shared background for this button: it is hidden at each
// call site (`.sharedBackgroundVisibility(.hidden)`) and the glass is drawn
// HERE, on an explicit Circle, where the glyph can no longer dictate the shape.

/// Circular toolbar chrome for the 3-dot button on every tab.
///
/// Usage goes on the toolbar item's content (the `Button`/`Menu`):
/// ```
/// ToolbarItem(placement: .topBarTrailing) {
///     Button { showSettings = true } label: {
///         Image(systemName: "ellipsis")
///     }
///     .circularEllipsisChrome()
/// }
/// ```
extension View {
    /// The traced button: 17pt semibold glyph inside a 44pt circle, white,
    /// with the glass forced round.
    func circularEllipsisChrome() -> some View {
        self
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .contentShape(Circle())
            // Our own circular glass. `.interactive()` keeps the press
            // response the old shared background provided. The call site MUST
            // hide the system shared background, or this sits on top of a
            // pill.
            .glassEffect(.regular.interactive(), in: .circle)
    }
}

/// Hiding the iOS 27 top-toolbar background is a mod setting, not code.
///
/// Provenance of the layers involved (owner's timeline, verified):
/// iOS 18 had a toolbar background, iOS 26 removed it, iOS 27 added it
/// back. On iOS 27 the artefact is NOT the classic toolbar material:
///
///   1. the bar's own background — killed by
///      `.toolbarBackgroundVisibility(.hidden, for: .navigationBar)`. The
///      tabs already hide this, so on its own the knob changes nothing.
///   2. the SCROLL-EDGE EFFECT — the real culprit, and why this setting
///      looked inert. iOS 26 resolved the platform default to a soft edge
///      (which reads as transparent); iOS 27 resolves it to a HARD edge, so
///      a persistent blur/tint sits behind the top bar and never clears on
///      scroll. None of the toolbar-background APIs touch it;
///      `scrollEdgeEffectHidden(_:for:)` does (iOS 26.0+, no guard needed).
///
/// Because that hard edge is also what stays put on scroll, hiding it fixes
/// both symptoms with one knob. The Library title/3-dot fade is driven
/// separately by `headerHidden` and is untouched (there is no `barHidden`
/// state: nothing ever rendered from it, and scheduling the old main-queue
/// hop on every fade flip cost a frame of chrome work).
///
/// "Disable colorful context menus" (default ON): menus render monochrome
/// white like Apple Music instead of inheriting the tab tint (red with
/// the redesign, basic blue without). Off = menus take the tab tint again.
/// Role colors win over tint, so destructive stays system red either way.
///
/// Attach to the view hosting the Menu/contextMenu — menu content inherits
/// the host's environment. Attach per-menu (or per row-builder), never at
/// a screen root that also hosts tint-sensitive controls (switches,
/// segmented pickers, toolbar text buttons).
struct PlainMenuTintModifier: ViewModifier {
    @ObservedObject private var mod = ModSettings.shared
    func body(content: Content) -> some View {
        content.tint(mod.plainContextMenus ? .white : nil)
    }
}

extension View {
    /// See PlainMenuTintModifier.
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
                    Label("Delete", systemImage: "trash")
                        .labelStyle(.iconOnly)
                }
                .tint(.red)
            }
        }
        .background { if enabled { TrailingSwipeMarker() } }
    }

    func iconSwipeAction(_ title: String, icon: String, edge: HorizontalEdge, tint: Color,
                         _ action: @escaping () -> Void) -> some View {
        swipeActions(edge: edge) {
            Button(action: action) {
                Label(title, systemImage: icon)
                    .labelStyle(.iconOnly)
            }
            .tint(tint)
        }
        .background { if edge == .trailing { TrailingSwipeMarker() } }
    }
}

struct TrailingSwipeMarker: UIViewRepresentable {
    final class View: UIView {
        static func isInside(_ root: UIView) -> Bool {
            root is View || root.subviews.contains { isInside($0) }
        }
    }

    func makeUIView(context: Context) -> View {
        let view = View()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: View, context: Context) {}
}

struct ToolbarBackgroundSettingModifier: ViewModifier {
    @ObservedObject private var mod = ModSettings.shared

    func body(content: Content) -> some View {
        // Off = no change at all: whoever calls this keeps whatever
        // toolbarBackgroundVisibility they already set.
        content
            .toolbarBackgroundVisibility(mod.hideToolbarBackground ? .hidden : .automatic, for: .navigationBar)
            .scrollEdgeEffectStyle(.soft, for: .top)
    }
}

extension View {
    /// Applies the "hide the iOS 27 toolbar background" setting to a tab's
    /// NavigationStack content (layer 1: the bar itself).
    ///
    func usesToolbarBackgroundSetting() -> some View {
        modifier(ToolbarBackgroundSettingModifier())
    }
}

extension ToolbarContent {
    /// Hides the iOS 27 shared (glass) background on a toolbar item.
    ///
    /// iOS 27 brought back a background for the top toolbar. `.visible` opts
    /// the item into the glass; `.hidden` keeps it transparent. Applied to
    /// `ToolbarItem`s, never to the toolbar itself — it is a `ToolbarContent`
    /// method, not a `View` one.
    func sharedChromeVisibility(_ visibility: Visibility) -> some ToolbarContent {
        self.sharedBackgroundVisibility(visibility)
    }

    /// Applies the same setting to a single toolbar item (layer 2: the glass
    /// shared by the item's group).
    ///
    /// Call it on each `ToolbarItem` so the setting covers every one of them:
    /// ```
    /// ToolbarItem(placement: .topBarTrailing) {
    ///     Button { showSettings.toggle() } label: { Image(systemName: "ellipsis") }
    ///         .circularEllipsisChrome()
    /// }
    /// .usesToolbarBackgroundSetting()
    /// ```
    func usesToolbarBackgroundSetting() -> some ToolbarContent {
        self.sharedBackgroundVisibility(
            ModSettings.shared.hideToolbarBackground ? .hidden : .visible
        )
    }
}

struct DoneCheckBadge: View {
    var body: some View {
        Color.clear
            .frame(width: 26, height: 26)
            .glassEffect(.regular.tint(Palette.success), in: CircleWithTickCutOut())
    }
}

private struct CircleWithTickCutOut: Shape {
    func path(in rect: CGRect) -> Path {
        let size = min(rect.width, rect.height)
        let font = UIFont.systemFont(ofSize: size * 0.62, weight: .bold) as CTFont
        let characters = Array("\u{100185}".utf16)
        var glyphs = [CGGlyph](repeating: 0, count: characters.count)
        guard CTFontGetGlyphsForCharacters(font, characters, &glyphs, characters.count),
              let glyphPath = CTFontCreatePathForGlyph(font, glyphs[0], nil)
        else { return Path(ellipseIn: rect) }
        let bounds = glyphPath.boundingBox
        let transform = CGAffineTransform(scaleX: 1, y: -1)
            .translatedBy(x: rect.midX - bounds.midX, y: -rect.midY - bounds.midY)
        return Path(ellipseIn: rect).subtracting(Path(glyphPath).applying(transform))
    }
}

struct TopBarButton: View {
    let systemName: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { Image(systemName: systemName).foregroundStyle(.white) }
            .accessibilityLabel(label)
    }
}

struct TopBarMenu<Content: View>: View {
    let systemName: String
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        Menu(content: content) { Image(systemName: systemName).foregroundStyle(.white) }
            .accessibilityLabel(label)
    }
}

enum HeaderIconGlass {
    case none, clear, blue
}

struct HeaderTrailingIcon: View {
    let systemName: String
    var tint: Color = .white
    var glass: HeaderIconGlass = .none
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HeaderTrailingGlyph(systemName: systemName, tint: tint, glass: glass)
        }
        .buttonStyle(.plain)
    }
}

struct HeaderTrailingGlyph: View {
    let systemName: String
    var tint: Color = .white
    var glass: HeaderIconGlass = .none

    var body: some View {
        shaped.tapZone(growBy: glass == .none ? 11 : 7)
    }

    @ViewBuilder private var shaped: some View {
        let icon = Image(systemName: systemName)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(tint)
        switch glass {
        case .none:
            icon.frame(width: 22, height: 21, alignment: .trailing)
        case .clear:
            icon.frame(width: 30, height: 30).contentShape(Circle())
                .glassEffect(.clear.interactive(), in: Circle())
        case .blue:
            icon.frame(width: 30, height: 30).contentShape(Circle())
                .glassEffect(.regular.tint(.blue).interactive(), in: Circle())
        }
    }
}

extension View {
    /// The one card surface: Liquid Glass in a 14 pt continuous rounded
    /// rectangle, optionally tinted.
    func glassCardSurface(tint: Color? = nil, cornerRadius: CGFloat = 14) -> some View {
        let glass: Glass = (tint.map { Glass.regular.tint($0) } ?? .regular).interactive()
        return glassEffect(glass, in: .rect(cornerRadius: cornerRadius, style: .continuous))
    }
}

enum GlassField {
    static let height: CGFloat = 44
    static let inset: CGFloat = 8
    static var barHeight: CGFloat { height + inset * 2 }
    static var textInset: CGFloat { inset + 16 }
    static let listFirstBoxTop: CGFloat = 3
}

struct GlassFieldBox<Field: View>: View {
    var filled = true
    @ViewBuilder let field: () -> Field

    var body: some View {
        field()
            .padding(.horizontal, 16)
            .frame(height: GlassField.height)
            .background(.fill.tertiary.opacity(filled ? 1 : 0), in: Capsule())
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
                        .frame(height: 36)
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
            .padding(4)
        }
        .overlay {
            HStack(spacing: 0) {
                ForEach(options) { option in
                    Text(title(option))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
            }
            .padding(4)
            .allowsHitTesting(false)
        }
        .glassCardSurface(cornerRadius: 22)
        .animation(.spring(duration: 0.35, bounce: 0.15), value: selection)
    }
}
