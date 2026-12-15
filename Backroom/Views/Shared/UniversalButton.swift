import SwiftUI
import UIKit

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
    static var solidRed: Self { SolidGlassButtonStyle(fill: Palette.destructive, text: .white, shape: Capsule()) }
    static var appleSignIn: Self { SolidGlassButtonStyle(fill: .white, text: .black, shape: Capsule()) }
}

struct GlassPillButtonStyle: PrimitiveButtonStyle {
    var useFullWidth = true

    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role, action: configuration.trigger) {
            configuration.label
                .foregroundStyle(.white)
                .frame(maxWidth: useFullWidth ? .infinity : nil)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.capsule)
        .controlSize(useFullWidth ? .large : .regular)
    }
}

extension PrimitiveButtonStyle where Self == GlassPillButtonStyle {
    static var glassPill: Self { GlassPillButtonStyle() }
    static var glassPillCompact: Self { GlassPillButtonStyle(useFullWidth: false) }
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
            Label(title, icon: "exclamationmark.triangle")
                .font(.body.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.solidRed)
    }
}

struct ArtistPlayButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(icon: "play.fill")
                .font(.footnote)
        }
        .buttonStyle(.universalCircle)
        .accessibilityLabel("Play")
    }
}

private let universalButtonRowInset: CGFloat = Design.List.rowInset

@MainActor
final class ListBoxFrame: ObservableObject {
    static let shared = ListBoxFrame()
    @Published private(set) var box: CGRect = .null
    @Published private(set) var list: CGRect = .null

    func set(box newBox: CGRect, list newList: CGRect) {
        if box != newBox { box = newBox }
        if list != newList { list = newList }
    }
}

struct ListBoxProbe: TouchlessRepresentable {
    func makeUIView(context: Context) -> ProbeView { ProbeView() }

    func updateUIView(_ uiView: ProbeView, context: Context) {}

    final class ProbeView: TouchlessView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            report()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            report()
        }

        private func report() {
            var next = superview
            while let view = next, !(view is UICollectionViewCell || view is UITableViewCell) { next = view.superview }
            guard window != nil, let cell = next, let list = cell.superview else { return }
            let box = CGRect(x: cell.frame.minX, y: 0, width: cell.frame.width, height: cell.frame.height)
            let page = CGRect(x: 0, y: 0, width: list.bounds.width, height: list.bounds.height)
            Work.onMain { ListBoxFrame.shared.set(box: box, list: page) }
        }
    }
}

extension View {
    func universalButtonRow() -> some View {
        listRowInsets(EdgeInsets(top: Design.Space.s, leading: universalButtonRowInset, bottom: Design.Space.s, trailing: universalButtonRowInset))
    }

    func floatingUniversalButton(_ title: String, role: ButtonRole? = nil, action: @escaping () -> Void) -> some View {
        modifier(FloatingBottomRow(contentEndsAbove: false) {
            if role == .destructive {
                DestructiveButton(title, action: action)
            } else {
                Button(action: action) { Text(title) }
                    .buttonStyle(.universal)
            }
        })
    }

    func floatingUniversalButton(_ title: String, and second: String, action: @escaping () -> Void,
                                 secondAction: @escaping () -> Void) -> some View {
        modifier(FloatingBottomRow(contentEndsAbove: false) {
            HStack(spacing: Design.Space.m) {
                Button(action: action) { Text(title) }
                    .buttonStyle(.universal)
                Button(action: secondAction) { Text(second) }
                    .buttonStyle(.universal)
            }
        })
    }

    func floatingHalfUniversalButton(_ title: String, action: @escaping () -> Void) -> some View {
        modifier(FloatingBottomRow(contentEndsAbove: false) {
            HalfWidthButtonRow(title: title, action: action)
        })
    }

    func floatingSheetButton(_ title: String, action: @escaping () -> Void) -> some View {
        modifier(FloatingBottomRow(contentEndsAbove: false, inSheet: true) {
            Button(action: action) { Text(title) }
                .buttonStyle(.universal)
        })
    }

    func floatingRowBelowContent<Row: View>(@ViewBuilder _ row: () -> Row) -> some View {
        modifier(FloatingBottomRow(contentEndsAbove: true, row: row))
    }
}

private struct FloatingBottomRow<Row: View>: ViewModifier {
    let contentEndsAbove: Bool
    var inSheet = false
    @ViewBuilder let row: Row
    @ObservedObject private var bar = MiniBarFrame.shared
    @ObservedObject private var listBox = ListBoxFrame.shared
    @State private var page: CGRect = .null
    @State private var rowHeight: CGFloat = 0
    @State private var steady = SteadyRoom()

    private var insets: BottomStack.Insets? {
        if inSheet { return BottomStack.sheetInsets(box: listBox.box, page: listBox.list) }
        guard let lane = bar.lane, !page.isNull else { return nil }
        return BottomStack.insets(lane: lane, page: page)
    }

    func body(content: Content) -> some View {
        let insets = insets
        let wanted = insets.map { $0.bottom + rowHeight + PageDotsPlacement.gap } ?? 72
        let reserved = steady.room.room(wanted: wanted, pageHeight: page.isNull ? 0 : page.height)
        return Group {
            if contentEndsAbove {
                content
                    .padding(.bottom, reserved)
                    .ignoresSafeArea(.container, edges: .bottom)
            } else {
                content
                    .contentMargins(.bottom, reserved, for: .scrollContent)
            }
        }
        .overlay {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                Group {
                    row
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { rowHeight = $0 }
                .modifier(FloatingRowPlacement(insets: insets))
            }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { page = $0 }
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }
}

private final class SteadyRoom {
    var room = BottomStack.ScrollRoom()
}

private struct FloatingRowPlacement: ViewModifier {
    let insets: BottomStack.Insets?

    func body(content: Content) -> some View {
        let placed = insets ?? BottomStack.unplaced
        let aboveHome: CGFloat? = insets == nil ? nil : .zero
        content
            .padding(.leading, placed.leading)
            .padding(.trailing, placed.trailing)
            .padding(.bottom, placed.bottom)
            .safeAreaPadding(.bottom, aboveHome)
    }
}

private struct HalfWidthButtonRow: View {
    let title: String
    let action: () -> Void
    @State private var rowWidth: CGFloat = 0

    var body: some View {
        Button(action: action) { Text(title) }
            .buttonStyle(.universal)
            .frame(width: rowWidth > 0 ? max(0, (rowWidth - Design.Space.m) / 2) : nil)
            .frame(maxWidth: .infinity)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { rowWidth = $0 }
    }
}
