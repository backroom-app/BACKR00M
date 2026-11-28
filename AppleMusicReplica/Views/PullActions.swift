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
    /// - Menu: drag in from the right edge, between a quarter of the way
    ///   down and the middle of the screen. One glass panel drops down left of and just below the
    ///   thumb, a row per action (icon + title). Sliding down steps through
    ///   the rows (tick per change); release runs the lit one. At or above
    ///   the start nothing is lit and release just closes; a swipe well to
    ///   the left closes it at once.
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
    /// Where the edge drag started; the panel drops down from just below it.
    @State private var origin: CGPoint = .zero
    @State private var viewHeight: CGFloat = 0

    /// Inward drag that opens the panel.
    private let threshold: CGFloat = 24
    /// The music bar's height (LNPopup floating-compact bar, LNPopupBar.mm).
    private let rowHeight: CGFloat = 48
    /// Space between the panel's edge and its rows = the 9pt the music bar
    /// leaves around its artwork (48pt bar, 30pt art). Concentric corners.
    private let inset: CGFloat = 9
    /// Last picked row, so the lens fades out in place instead of jumping.
    @State private var lastSelected = 0
    /// Free column between the panel and the screen edge for the thumb.
    private let thumbColumn: CGFloat = 64

    /// Set once a swipe to the left closes the menu; the rest of that drag is ignored.
    @State private var dismissed = false
    /// The box's width, so closing starts past its left edge.
    @State private var panelWidth: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .gesture(EdgePickerGesture(onChange: changed, onEnd: ended))
            .overlay(alignment: .topTrailing) { panel }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewHeight = $0 }
    }

    // MARK: Panel

    /// Top of the rows: just below the drag's start, kept on screen.
    private var panelTop: CGFloat {
        let height = rowHeight * CGFloat(actions.count)
        return min(max(origin.y + EdgePickerHit.startGap, 12 + inset), max(12 + inset, viewHeight - height - 12 - inset))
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
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { panelWidth = $0 }
        }
        .foregroundStyle(.white)
        .padding(.top, panelTop - inset)
        .padding(.trailing, thumbColumn)
        .scaleEffect(armed ? 1 : 0.85, anchor: .trailing)
        .opacity(armed ? 1 : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Gesture

    private func changed(_ translation: CGPoint, _ location: CGPoint) {
        guard !dismissed else { return }
        origin = CGPoint(x: location.x - translation.x, y: location.y - translation.y)
        pull = max(0, -translation.x)
        if !armed, pull >= threshold {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation(.spring(duration: 0.3, bounce: 0.25)) { armed = true }
        }
        guard armed else { return }
        if EdgePickerHit.dismisses(at: location, origin: origin, panelReach: thumbColumn + panelWidth) {
            dismissed = true
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(duration: 0.25)) {
                armed = false
                selected = nil
            }
            return
        }
        let new = pick(for: location)
        if new != selected {
            UISelectionFeedbackGenerator().selectionChanged()
            if let new { lastSelected = new }
            withAnimation(.spring(duration: 0.3, bounce: 0.2)) { selected = new }
        }
    }

    /// The row the thumb has slid down to; nil at or above the start.
    private func pick(for location: CGPoint) -> Int? {
        EdgePickerHit.row(at: location, origin: origin, count: actions.count, rowHeight: rowHeight)
    }

    private func ended() {
        TouchLog.log("edge menu END armed=\(armed) selected=\(selected.map(String.init) ?? "none")")
        if armed, let selected, actions.indices.contains(selected) { actions[selected].perform() }
        dismissed = false
        withAnimation(.spring(duration: 0.25)) {
            armed = false
            pull = 0
            selected = nil
        }
    }
}

/// Which row of the edge picker the thumb is on.
enum EdgePickerHit {
    /// Slide past this below the start before the first row lights.
    static let startGap: CGFloat = 44

    /// How far past the box's left edge a swipe must go to close the menu.
    static let dismissMargin: CGFloat = 60

    /// Only how far the thumb has slid down counts; past the bottom stays on the last row.
    static func row(at location: CGPoint, origin: CGPoint, count: Int, rowHeight: CGFloat) -> Int? {
        let down = location.y - origin.y - startGap
        guard count > 0, down >= 0 else { return nil }
        return min(Int(floor(down / rowHeight)), count - 1)
    }

    /// `panelReach`: how far left of the start the box's left edge is.
    static func dismisses(at location: CGPoint, origin: CGPoint, panelReach: CGFloat) -> Bool {
        origin.x - location.x >= panelReach + dismissMargin
    }

    /// Where a pull may start: the right edge, from a quarter of the way
    /// down to the middle of the screen; never the bottom half.
    static func inStartBand(_ p: CGPoint, bounds: CGRect) -> Bool {
        p.x > bounds.width - EdgePickerGesture.edgeWidth
            && p.y > bounds.height / 4 && p.y < bounds.height / 2
    }
}

/// Fails at finger-down unless the touch starts inside the edge band, so it
/// never sits in .possible (holding the scroll view's pan and the tiles' taps)
/// for touches that can't be edge drags.
private final class EdgeBandPan: UIPanGestureRecognizer {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let view, let t = touches.first else { state = .failed; return }
        let p = t.location(in: view)
        if EdgePickerHit.inStartBand(p, bounds: view.bounds) { super.touchesBegan(touches, with: event) } else { state = .failed }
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
            if EdgePickerHit.inStartBand(start, bounds: bounds),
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
