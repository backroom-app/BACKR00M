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
    /// Replaces toolbar buttons with an edge menu, plus Reachability.
    ///
    /// - Menu: drag in from the right edge within a band 1/8 of the screen
    ///   tall centered vertically. One glass panel opens left of the thumb, a
    ///   row per action (icon + title), leaving a free column for the thumb.
    ///   The row level with the thumb is picked (tick per change); release
    ///   runs it. Back toward the edge, or above/below the panel: nothing is
    ///   picked and release just closes.
    /// - Reachability: at the top of the scroll, a downward swipe starting in
    ///   the middle third lowers the content so the view's quarter line sits
    ///   at the release point; tap the freed area or swipe up to raise it. A
    ///   downward swipe from the bottom third does nothing there.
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
    /// Reachability: how far the content sits lowered. Swipe only: nothing
    /// moves while dragging; on release it settles with the view's quarter
    /// line under the finger.
    @State private var drop: CGFloat = 0
    @State private var reached = false
    @State private var settledDrop: CGFloat = 0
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
            .offset(y: drop)
            .overlay(alignment: .top) {
                // Lowered: tapping the freed top area raises the content again.
                if reached {
                    Color.clear
                        .frame(height: drop)
                        .contentShape(Rectangle())
                        .onTapGesture { raise() }
                }
            }
            .gesture(EdgePickerGesture(isReached: reached, onChange: changed, onEnd: ended))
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

    private func changed(_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        // Reachability is swipe only: nothing moves until release.
        guard zone == .edge else { return }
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
        guard origin.x - location.x >= threshold else { return nil }
        let row = Int(floor((location.y - panelTop) / rowHeight))
        return actions.indices.contains(row) ? row : nil
    }

    /// Lowering that puts the view's quarter line under the finger.
    private func reachTarget(_ fingerY: CGFloat, _ size: CGSize) -> CGFloat {
        min(size.height * 0.6, max(0, fingerY - size.height / 4))
    }

    private func ended(_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        switch zone {
        case .edge:
            TouchLog.log("edge menu END armed=\(armed) selected=\(selected.map(String.init) ?? "none")")
            if armed, let selected, actions.indices.contains(selected) { actions[selected].perform() }
            withAnimation(.spring(duration: 0.25)) {
                armed = false
                pull = 0
                selected = nil
            }
        case .reach:
            // A swipe settles the quarter line under the release point.
            if translation.y > 30 {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.5)
                settledDrop = reachTarget(location.y, size)
                withAnimation(.spring(duration: 0.35, bounce: 0.15)) { drop = settledDrop; reached = true }
            } else {
                raise()
            }
        case .raise:
            if translation.y < -30 { raise() }
        case .inert:
            break
        }
    }

    private func raise() {
        withAnimation(.spring(duration: 0.35, bounce: 0.1)) { drop = 0; reached = false }
    }
}

/// Where a drag started, decided once when the pan begins.
private enum PullZone {
    /// Right edge, in the band 1/8 tall centered on the screen, moving inward: the menu.
    case edge
    /// Middle third, scrolled to the top, moving down: Reachability.
    case reach
    /// Bottom third, scrolled to the top, moving down: swallowed.
    case inert
    /// Content lowered, moving up: raise it.
    case raise
}

/// A pan that claims drags by zone (see `PullZone`) and wins over the
/// content's scroll for them (the scroll view's pan waits for this one to
/// fail); anything else fails at once and the scroll proceeds normally.
private struct EdgePickerGesture: UIGestureRecognizerRepresentable {
    let isReached: Bool
    let onChange: (_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) -> Void
    let onEnd: (_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) -> Void

    /// How close to the right edge a picker drag must start.
    static let edgeWidth: CGFloat = 28

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.isReached = isReached
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard let view = pan.view else { return }
        let zone = context.coordinator.zone
        // Local SwiftUI coordinates (not the UIKit host view's), so the
        // picker overlay and the finger share one origin.
        let location = context.converter.localLocation ?? pan.location(in: view)
        switch pan.state {
        case .changed:
            onChange(zone, pan.translation(in: view), location, view.bounds.size)
        case .ended, .cancelled, .failed:
            onEnd(zone, pan.translation(in: view), location, view.bounds.size)
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isReached = false
        var zone: PullZone = .edge

        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let pan = g as? UIPanGestureRecognizer, let view = pan.view else { return false }
            let start = pan.location(in: view)
            let v = pan.velocity(in: view)
            let bounds = view.bounds
            let third = bounds.height / 3
            // Edge band: 1/8 of the height, centered on the screen.
            if start.x > bounds.width - EdgePickerGesture.edgeWidth,
               abs(start.y - bounds.height / 2) < bounds.height / 16,
               v.x < 0, -v.x > abs(v.y) {
                zone = .edge
                TouchLog.log("edge menu BEGIN start=(\(Int(start.x)),\(Int(start.y))) v=(\(Int(v.x)),\(Int(v.y)))")
                return true
            }
            if start.x > bounds.width - 60 {
                TouchLog.log("edge menu REJECT start=(\(Int(start.x)),\(Int(start.y))) v=(\(Int(v.x)),\(Int(v.y))) bounds=\(Int(bounds.width))x\(Int(bounds.height))")
            }
            if isReached {
                guard v.y < 0, -v.y > abs(v.x) else { return false }
                zone = .raise
                return true
            }
            guard v.y > 0, v.y > abs(v.x), start.y >= third,
                  Self.scrolledToTop(at: start, in: view) else { return false }
            zone = start.y < third * 2 ? .reach : .inert
            return true
        }

        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other.view is UIScrollView
        }

        /// The scroll view under the finger is at its top (or there is none).
        private static func scrolledToTop(at point: CGPoint, in view: UIView) -> Bool {
            var v = view.hitTest(point, with: nil)
            while let current = v {
                if let scroll = current as? UIScrollView, scroll.isScrollEnabled,
                   scroll.contentSize.height > scroll.bounds.height - scroll.adjustedContentInset.top {
                    return scroll.contentOffset.y <= -scroll.adjustedContentInset.top + 1
                }
                v = current.superview
            }
            return true
        }
    }
}
