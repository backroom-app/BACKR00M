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
            .actionGlass(in: Capsule())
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

@MainActor
final class FloatingButtonFrame: ObservableObject {
    static let shared = FloatingButtonFrame()
    @Published private(set) var frame: CGRect = .null
    @Published private(set) var dotsCount: Int?
    @Published private(set) var morph: CGFloat?

    func set(_ newValue: CGRect, morph newMorph: CGFloat? = nil) {
        if frame != newValue { frame = newValue }
        setMorph(newMorph)
    }

    func setMorph(_ value: CGFloat?) {
        if morph != value { morph = value }
    }

    func setDotsCount(_ count: Int?) {
        if dotsCount != count { dotsCount = count }
    }
}

extension View {
    func universalButtonRow() -> some View {
        listRowInsets(EdgeInsets(top: 6, leading: universalButtonRowInset, bottom: 6, trailing: universalButtonRowInset))
    }

    func floatingUniversalButton(_ title: String, role: ButtonRole? = nil, inTab: Bool = false,
                                 action: @escaping () -> Void) -> some View {
        modifier(FloatingBottomRow(inTab: inTab, contentEndsAbove: false) {
            if role == .destructive {
                DestructiveButton(title, action: action)
            } else {
                Button(action: action) { Text(title) }
                    .buttonStyle(.universal)
            }
        })
    }

    func floatingMorphButton<Icon: View>(_ morph: FloatingMorph, label: String, title: String,
                                         onCircle: @escaping () -> Void, onPill: @escaping () -> Void,
                                         @ViewBuilder icon: () -> Icon) -> some View {
        let face = icon()
        return modifier(FloatingBottomRow(inTab: true, contentEndsAbove: false, reportsRowFrame: false) {
            FloatingMorphButton(morph: morph, icon: face, label: label, title: title,
                                onCircle: onCircle, onPill: onPill)
        })
    }

    func floatingRowBelowContent<Row: View>(@ViewBuilder _ row: () -> Row) -> some View {
        modifier(FloatingBottomRow(inTab: false, contentEndsAbove: true, row: row))
    }
}

@MainActor
final class FloatingMorph: ObservableObject {
    @Published private(set) var pill: CGFloat

    init(_ start: CGFloat = 0) { pill = start }

    func set(_ value: CGFloat) {
        let clamped = min(1, max(0, value))
        if pill != clamped { pill = clamped }
    }
}

private struct FloatingMorphButton<Icon: View>: View {
    @ObservedObject var morph: FloatingMorph
    let icon: Icon
    let label: String
    let title: String
    let onCircle: () -> Void
    let onPill: () -> Void

    var body: some View {
        FloatingMorphFace(morph: morph, icon: icon, label: label, title: title,
                          onCircle: onCircle, onPill: onPill, reports: true)
            .hidden()
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { FloatingLift.shared.place($0) }
            .background(FloatingLiftShownProbe())
            .onAppear {
                FloatingLift.shared.show(AnyView(FloatingMorphFace(morph: morph, icon: icon, label: label, title: title,
                                                                   onCircle: onCircle, onPill: onPill, reports: false)))
            }
            .onDisappear { FloatingLift.shared.show(nil) }
    }
}

private struct FloatingMorphFace<Icon: View>: View {
    @ObservedObject var morph: FloatingMorph
    let icon: Icon
    let label: String
    let title: String
    let onCircle: () -> Void
    let onPill: () -> Void
    let reports: Bool
    @State private var rowWidth: CGFloat = 0
    static var circle: CGFloat { 40 }
    static var circlePadding: CGFloat { 8 }
    private let pillPadding: CGFloat = 14

    var body: some View {
        let circle = Self.circle
        let circlePadding = Self.circlePadding
        let t = morph.pill
        let pillLabel = max(circle, rowWidth - 2 * pillPadding)
        let isPill = t >= 0.5
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            Button(action: isPill ? onPill : onCircle) {
                Text(title)
                    .lineLimit(1)
                    .fixedSize()
                    .opacity(t)
                    .frame(width: circle + (pillLabel - circle) * t)
                    .frame(minHeight: circle * (1 - t))
                    .overlay {
                        icon
                            .font(.title3.weight(.semibold))
                            .opacity(1 - t)
                    }
            }
            .buttonStyle(SolidGlassButtonStyle(fill: ModSettings.accent, text: .white, shape: Capsule(),
                                               useFullWidth: false,
                                               padding: circlePadding + (pillPadding - circlePadding) * t))
            .accessibilityLabel(isPill ? title : label)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                if reports { FloatingButtonFrame.shared.set($0, morph: morph.pill) }
            }
            .onChange(of: t, initial: true) { _, value in if reports { FloatingButtonFrame.shared.setMorph(value) } }
            .onDisappear { if reports { FloatingButtonFrame.shared.set(.null) } }
        }
        .frame(height: circle + 2 * circlePadding, alignment: .bottom)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { rowWidth = $0 }
    }
}

@MainActor
final class FloatingLift: ObservableObject {
    static let shared = FloatingLift()
    @Published private(set) var face: AnyView?
    @Published private(set) var frame: CGRect = .null
    @Published private(set) var pageShown = false

    func show(_ newFace: AnyView?) { face = newFace }

    func place(_ newFrame: CGRect) {
        if frame != newFrame { frame = newFrame }
    }

    func setPageShown(_ shown: Bool) {
        if pageShown != shown { pageShown = shown }
    }
}

struct FloatingLiftLayer: ViewModifier {
    let blocked: Bool
    @ObservedObject private var lift = FloatingLift.shared

    func body(content: Content) -> some View {
        content.overlay {
            GeometryReader { geo in
                let origin = geo.frame(in: .global).origin
                if !blocked, lift.pageShown, let face = lift.face, !lift.frame.isNull {
                    face
                        .frame(width: lift.frame.width, height: lift.frame.height)
                        .position(x: lift.frame.midX - origin.x, y: lift.frame.midY - origin.y)
                }
            }
            .ignoresSafeArea()
        }
    }
}

private struct FloatingLiftShownProbe: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Probe { Probe() }
    func updateUIViewController(_ controller: Probe, context: Context) {}

    final class Probe: UIViewController {
        override func loadView() {
            view = UIView()
            view.isUserInteractionEnabled = false
        }

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            FloatingLift.shared.setPageShown(true)
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            FloatingLift.shared.setPageShown(false)
        }
    }
}

private struct FloatingBottomRow<Row: View>: ViewModifier {
    let inTab: Bool
    let contentEndsAbove: Bool
    var reportsRowFrame = true
    @ViewBuilder let row: Row
    @ObservedObject private var bar = MiniBarFrame.shared
    @ObservedObject private var floating = FloatingButtonFrame.shared
    @State private var page: CGRect = .null
    @State private var rowHeight: CGFloat = 0
    @State private var steady = SteadyRoom()

    private var insets: BottomStack.Insets? {
        guard let lane = bar.lane, !page.isNull else { return nil }
        let pillRight = floating.dotsCount.flatMap {
            PageDotsPlacement.pillRight(container: page, lane: lane, morph: floating.morph ?? 0, count: $0)
        }
        let push = inTab ? PageDotsPlacement.push(pillMaxX: pillRight, laneMinX: page.minX + lane.minX) : 0
        return BottomStack.insets(lane: lane, page: page, push: push)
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
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    if reportsRowFrame { FloatingButtonFrame.shared.set($0) }
                    rowHeight = $0.height
                }
                .onDisappear { if reportsRowFrame { FloatingButtonFrame.shared.set(.null) } }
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
        if let insets {
            content
                .padding(.leading, insets.leading)
                .padding(.trailing, insets.trailing)
                .padding(.bottom, insets.bottom)
        } else {
            content
                .padding([.horizontal, .bottom])
                .safeAreaPadding(.bottom)
        }
    }
}
