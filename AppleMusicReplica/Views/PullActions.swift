import SwiftUI
import UIKit

/// One action in a screen's edge picker (replaces its toolbar buttons).
struct PullAction: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let perform: () -> Void
}

extension View {
    /// Replaces toolbar buttons with an edge menu.
    ///
    /// - Menu: drag in from the right edge within a band 1/8 of the screen
    ///   tall centered vertically. One glass panel opens left of the thumb, a
    ///   row per action (icon + title), leaving a free column for the thumb.
    ///   The row level with the thumb is picked (tick per change); release
    ///   runs it. Back toward the edge, or above/below the panel: nothing is
    ///   picked and release just closes.
    func pullActions(_ actions: [PullAction]) -> some View {
        modifier(PullActionsModifier(actions: actions))
    }
}

private struct PullActionsModifier: ViewModifier {
    let actions: [PullAction]

    @State private var pull: CGFloat = 0
    @State private var armed = false
    /// Picked row; nil = nothing (release closes).
    @State private var selected: Int?
    /// Where the edge drag started; the panel is centered on its height.
    @State private var origin: CGPoint = .zero
    @State private var viewHeight: CGFloat = 0

    /// Inward drag that opens the panel; also how far from the edge the thumb
    /// must stay for a row to count.
    private let threshold: CGFloat = 24
    /// The music bar's height (LNPopup floating-compact bar, LNPopupBar.mm).
    private let rowHeight: CGFloat = 48
    /// Space between the panel's edge and its rows = the 9pt the music bar
    /// leaves around its artwork (48pt bar, 30pt art). Concentric corners.
    private let inset: CGFloat = 9
    /// The panel draws this far above the rows' hit bands, so it sits above
    /// the thumb instead of under it.
    private let lift: CGFloat = 40
    /// Last picked row, so the lens fades out in place instead of jumping.
    @State private var lastSelected = 0
    /// Free column between the panel and the screen edge for the thumb.
    private let thumbColumn: CGFloat = 64

    func body(content: Content) -> some View {
        content
            .gesture(EdgePickerGesture(onChange: changed, onEnd: ended))
            .overlay(alignment: .topTrailing) { panel }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewHeight = $0 }
    }

    // MARK: Panel

    /// Top of the rows: centered on the drag's start, kept on screen.
    private var panelTop: CGFloat {
        let height = rowHeight * CGFloat(actions.count)
        return min(max(origin.y - height / 2, 12 + inset), max(12 + inset, viewHeight - height - 12 - inset))
    }

    /// Built like the tab bar: rows in one glass capsule-cornered panel, the
    /// picked row marked by a glass capsule that slides between rows.
    private var panel: some View {
        GlassEffectContainer {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                    HStack(spacing: 12) {
                        IconBox(systemName: action.systemImage)
                        Text(action.title).fixedSize()
                    }
                    .font(.body.weight(.medium))
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                }
            }
            // One glass capsule that slides to the picked row (tab-bar lens).
            .background(alignment: .top) {
                Capsule()
                    .fill(.clear)
                    .frame(height: rowHeight)
                    .glassEffect(.regular.interactive(), in: .capsule)
                    .offset(y: CGFloat(selected ?? lastSelected) * rowHeight)
                    .opacity(selected == nil ? 0 : 1)
            }
            .padding(inset)
            .fixedSize()
            .glassEffect(.regular, in: .rect(cornerRadius: rowHeight / 2 + inset, style: .continuous))
        }
        .foregroundStyle(.white)
        .padding(.top, panelTop - inset - lift)
        .padding(.trailing, thumbColumn)
        .scaleEffect(armed ? 1 : 0.85, anchor: .trailing)
        .opacity(armed ? 1 : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Gesture

    private func changed(_ translation: CGPoint, _ location: CGPoint) {
        origin = CGPoint(x: location.x - translation.x, y: location.y - translation.y)
        pull = max(0, -translation.x)
        if !armed, pull >= threshold {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(duration: 0.3, bounce: 0.25)) { armed = true }
        }
        guard armed else { return }
        let new = pick(for: location)
        if new != selected {
            UISelectionFeedbackGenerator().selectionChanged()
            if let new { lastSelected = new }
            withAnimation(.spring(duration: 0.3, bounce: 0.2)) { selected = new }
        }
    }

    /// The row level with the thumb, unless it's back at the edge or outside the panel.
    private func pick(for location: CGPoint) -> Int? {
        EdgePickerHit.row(at: location, origin: origin, panelTop: panelTop, rowHeight: rowHeight,
                          count: actions.count, current: selected, threshold: threshold)
    }

    private func ended() {
        TouchLog.log("edge menu END armed=\(armed) selected=\(selected.map(String.init) ?? "none")")
        if armed, let selected, actions.indices.contains(selected) { actions[selected].perform() }
        withAnimation(.spring(duration: 0.25)) {
            armed = false
            pull = 0
            selected = nil
        }
    }
}

/// Which row of the edge picker the thumb is on.
enum EdgePickerHit {
    static func row(at location: CGPoint, origin: CGPoint, panelTop: CGFloat, rowHeight: CGFloat,
                    count: Int, current: Int?, threshold: CGFloat) -> Int? {
        // Once a row is picked, the thumb can drift back toward the edge by
        // two thirds of the open distance before the pick drops.
        let inward = current == nil ? threshold : threshold / 3
        guard count > 0, origin.x - location.x >= inward else { return nil }
        // The first and last rows reach two rows past the panel, so a quick
        // flick up or down still lands on them.
        let reach = rowHeight * 2
        let y = location.y - panelTop
        guard y >= -reach, y < rowHeight * CGFloat(count) + reach else { return nil }
        return min(max(Int(floor(y / rowHeight)), 0), count - 1)
    }
}

/// Fails at finger-down unless the touch starts inside the edge band, so it
/// never sits in .possible (holding the scroll view's pan and the tiles' taps)
/// for touches that can't be edge drags.
private final class EdgeBandPan: UIPanGestureRecognizer {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let view, let t = touches.first else { state = .failed; return }
        let p = t.location(in: view)
        let inBand = p.x > view.bounds.width - EdgePickerGesture.edgeWidth
            && abs(p.y - view.bounds.height / 2) < view.bounds.height / 16
        if inBand { super.touchesBegan(touches, with: event) } else { state = .failed }
    }
}

/// A pan that claims right-edge drags and wins over the content's scroll for
/// them (the scroll view's pan waits for this one to fail); anything else
/// fails at once and the scroll proceeds normally.
private struct EdgePickerGesture: UIGestureRecognizerRepresentable {
    let onChange: (_ translation: CGPoint, _ location: CGPoint) -> Void
    let onEnd: () -> Void

    /// How close to the right edge a picker drag must start.
    static let edgeWidth: CGFloat = 28

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = EdgeBandPan()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard let view = pan.view else { return }
        // Local SwiftUI coordinates (not the UIKit host view's), so the
        // picker overlay and the finger share one origin.
        let location = context.converter.localLocation ?? pan.location(in: view)
        switch pan.state {
        case .changed:
            onChange(pan.translation(in: view), location)
        case .ended, .cancelled, .failed:
            onEnd()
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let pan = g as? UIPanGestureRecognizer, let view = pan.view else { return false }
            let start = pan.location(in: view)
            let v = pan.velocity(in: view)
            let bounds = view.bounds
            // Edge band: 1/8 of the height, centered on the screen.
            if start.x > bounds.width - EdgePickerGesture.edgeWidth,
               abs(start.y - bounds.height / 2) < bounds.height / 16,
               v.x < 0, -v.x > abs(v.y) {
                TouchLog.log("edge menu BEGIN start=(\(Int(start.x)),\(Int(start.y))) v=(\(Int(v.x)),\(Int(v.y)))")
                return true
            }
            if start.x > bounds.width - 60 {
                TouchLog.log("edge menu REJECT start=(\(Int(start.x)),\(Int(start.y))) v=(\(Int(v.x)),\(Int(v.y))) bounds=\(Int(bounds.width))x\(Int(bounds.height))")
            }
            return false
        }

        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other.view is UIScrollView
        }
    }
}
