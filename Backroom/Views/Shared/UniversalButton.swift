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
            Image(icon: "play.fill")
                .font(.footnote)
        }
        .buttonStyle(.universalCircle)
        .accessibilityLabel("Play")
    }
}

private let universalButtonRowInset: CGFloat = Design.List.rowInset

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

struct ListBoxProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: ProbeView, context: Context) {}

    final class ProbeView: UIView {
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
            DispatchQueue.main.async { ListBoxFrame.shared.set(box: box, list: page) }
        }
    }
}

extension View {
    func universalButtonRow() -> some View {
        listRowInsets(EdgeInsets(top: Design.Space.s, leading: universalButtonRowInset, bottom: Design.Space.s, trailing: universalButtonRowInset))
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

    func floatingSheetButton(_ title: String, action: @escaping () -> Void) -> some View {
        modifier(FloatingBottomRow(inTab: false, contentEndsAbove: false, reportsRowFrame: false, inSheet: true) {
            Button(action: action) { Text(title) }
                .buttonStyle(.universal)
        })
    }

    func floatingNoticeRow<Row: View>(@ViewBuilder _ row: () -> Row) -> some View {
        modifier(FloatingBottomRow(inTab: false, contentEndsAbove: false, reportsRowFrame: false, row: row))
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
    @State private var copy = UUID()

    private var lifted: AnyView {
        AnyView(FloatingMorphFace(morph: morph, icon: icon, label: label, title: title,
                                  onCircle: onCircle, onPill: onPill, reports: false))
    }

    var body: some View {
        FloatingMorphFace(morph: morph, icon: icon, label: label, title: title,
                          onCircle: onCircle, onPill: onPill, reports: true)
            .hidden()
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { FloatingLift.shared.place($0, by: copy) }
            .background(FloatingLiftShownProbe(copy: copy))
            .onAppear { FloatingLift.shared.show(lifted, by: copy) }
            .onChange(of: label) { FloatingLift.shared.show(lifted, by: copy) }
            .onChange(of: title) { FloatingLift.shared.show(lifted, by: copy) }
            .onDisappear { FloatingLift.shared.leave(copy) }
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
    private let pillPadding: CGFloat = Design.Shared.floatingPillPadding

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
    private var copies = BottomStack.LiftCopies()
    private var faces: [UUID: AnyView] = [:]
    private var faceCopy: UUID?

    func show(_ newFace: AnyView, by copy: UUID) {
        faces[copy] = newFace
        copies.arrive(copy)
        publish(faceChanged: copies.current == copy)
    }

    func leave(_ copy: UUID) {
        faces[copy] = nil
        copies.leave(copy)
        publish()
    }

    func place(_ newFrame: CGRect, by copy: UUID) {
        copies.place(newFrame, for: copy)
        publish()
    }

    func setPageShown(_ shown: Bool, by copy: UUID) {
        copies.setShown(shown, for: copy)
        publish()
    }

    private func publish(faceChanged: Bool = false) {
        let current = copies.current
        if faceChanged || current != faceCopy {
            faceCopy = current
            face = current.flatMap { faces[$0] }
        }
        if frame != copies.frame { frame = copies.frame }
        if pageShown != copies.pageShown { pageShown = copies.pageShown }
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
    let copy: UUID

    func makeUIViewController(context: Context) -> Probe { Probe(copy: copy) }
    func updateUIViewController(_ controller: Probe, context: Context) {}

    final class Probe: UIViewController {
        private let copy: UUID

        init(copy: UUID) {
            self.copy = copy
            super.init(nibName: nil, bundle: nil)
        }

        required init?(coder: NSCoder) { nil }

        override func loadView() {
            view = UIView()
            view.isUserInteractionEnabled = false
        }

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            FloatingLift.shared.setPageShown(true, by: copy)
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            FloatingLift.shared.setPageShown(false, by: copy)
        }
    }
}

private struct FloatingBottomRow<Row: View>: ViewModifier {
    let inTab: Bool
    let contentEndsAbove: Bool
    var reportsRowFrame = true
    var inSheet = false
    @ViewBuilder let row: Row
    @ObservedObject private var bar = MiniBarFrame.shared
    @ObservedObject private var floating = FloatingButtonFrame.shared
    @ObservedObject private var listBox = ListBoxFrame.shared
    @State private var page: CGRect = .null
    @State private var rowHeight: CGFloat = 0
    @State private var steady = SteadyRoom()

    private var insets: BottomStack.Insets? {
        if inSheet { return BottomStack.sheetInsets(box: listBox.box, page: listBox.list) }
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
        let placed = insets ?? BottomStack.unplaced
        let aboveHome: CGFloat? = insets == nil ? nil : .zero
        content
            .padding(.leading, placed.leading)
            .padding(.trailing, placed.trailing)
            .padding(.bottom, placed.bottom)
            .safeAreaPadding(.bottom, aboveHome)
    }
}
