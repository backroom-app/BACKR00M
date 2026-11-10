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
    /// Replaces toolbar buttons with an edge picker, plus Reachability.
    ///
    /// - Picker: drag in from the right edge (upper two thirds). A ••• glass
    ///   circle follows the thumb in; past `threshold` (haptic) it splits into
    ///   an ✕ plus one circle per action, fanned over a 150° arc left of
    ///   where the drag started. Point the thumb at a circle to pick it (it
    ///   grows, color unchanged; a tick per change) and release to run it.
    ///   Bringing the thumb back to where it started picks ✕: release closes.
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
    /// Picked action index; nil = nothing (release closes).
    @State private var selected: Int?
    /// Thumb position now, and where the edge drag started (the arc's center).
    @State private var finger: CGPoint = .zero
    @State private var origin: CGPoint = .zero
    /// Reachability: how far the content sits lowered. Swipe only: nothing
    /// moves while dragging; on release it settles with the view's quarter
    /// line under the finger.
    @State private var drop: CGFloat = 0
    @State private var reached = false
    @State private var settledDrop: CGFloat = 0
    @State private var viewHeight: CGFloat = 0
    @Namespace private var glass

    /// Inward drag that splits the circle and arms the picker.
    private let threshold: CGFloat = 40
    private let small: CGFloat = 52
    private let large: CGFloat = 62
    private let radius: CGFloat = 120
    /// The actions span this arc, centered on pointing straight left.
    private let span: Double = 150
    /// Within this distance of the start, nothing is picked.
    private let deadZone: CGFloat = 30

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
            .overlay { picker }
    }

    // MARK: Picker

    /// The arc's center: the drag's start on the edge, kept far enough from
    /// the top and bottom for the whole semicircle.
    private var center: CGPoint {
        let margin = radius + large / 2 + 6
        let y = viewHeight > 2 * margin ? min(max(origin.y, margin), viewHeight - margin) : origin.y
        return CGPoint(x: origin.x, y: y)
    }

    /// Where the arc starts (top) — 180° is straight left.
    private var startDegrees: Double { 180 - span / 2 }

    /// Action angles, top to bottom across `span`.
    private func angle(_ index: Int) -> Double {
        let step = span / Double(max(actions.count, 1))
        return (startDegrees + (Double(index) + 0.5) * step) * .pi / 180
    }

    private var picker: some View {
        let progress = min(pull / threshold, 1)
        let c = center
        // The ✕, nudged in off the edge, is the arc's true center.
        let hub = CGPoint(x: c.x - large / 2 - 6, y: c.y)
        return GlassEffectContainer(spacing: 24) {
            ZStack {
                if armed {
                    ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                        let picked = selected == index
                        let size = picked ? large : small
                        // Outer edges trace one circle around the ✕: a picked
                        // circle grows inward, never past the rim.
                        let r = radius + small / 2 - size / 2
                        circle(action.systemImage, size: size, picked: picked)
                            .glassEffectID(action.id, in: glass)
                            .position(x: hub.x + r * cos(angle(index)), y: hub.y - r * sin(angle(index)))
                    }
                    // ✕ at the arc's center (nudged in off the edge): picked
                        // while the thumb stays near where the drag started.
                    circle("xmark", size: selected == nil ? large : small, picked: selected == nil)
                        .glassEffectID("more", in: glass)
                        .position(hub)
                    if let selected {
                        Text(actions[selected].title)
                            .font(.footnote.weight(.semibold))
                            .fixedSize()
                            .position(x: hub.x - radius - large * 1.1, y: hub.y)
                    }
                } else {
                    circle("ellipsis", size: small, picked: false)
                        .glassEffectID("more", in: glass) // morphs into the ✕
                        .scaleEffect(0.6 + 0.4 * progress)
                        .position(finger)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(.white)
        .opacity(pull > 4 ? Double(min(1, progress * 1.5)) : 0)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewHeight = $0 }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// A glass circle whose glass follows its frame (so it stays centered on
    /// the icon while growing); only the glyph scales.
    private func circle(_ symbol: String, size: CGFloat, picked: Bool) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .scaleEffect(picked ? 1.15 : 1)
            .frame(width: size, height: size)
            .glassEffect(.regular, in: .circle)
    }

    // MARK: Gesture

    private func changed(_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        // Reachability is swipe only: nothing moves until release.
        guard zone == .edge else { return }
        finger = location
        origin = CGPoint(x: location.x - translation.x, y: location.y - translation.y)
        pull = max(0, -translation.x)
        if !armed, pull >= threshold {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            selected = pick(for: location)
            withAnimation(.spring(duration: 0.35, bounce: 0.3)) { armed = true }
        } else if armed {
            let new = pick(for: location)
            if new != selected {
                UISelectionFeedbackGenerator().selectionChanged()
                withAnimation(.spring(duration: 0.25, bounce: 0.3)) { selected = new }
            }
        }
    }

    /// The action the thumb points at from the drag's start (nil near it).
    private func pick(for location: CGPoint) -> Int? {
        let dx = location.x - origin.x, dy = location.y - origin.y
        guard !actions.isEmpty, hypot(dx, dy) > deadZone else { return nil }
        var degrees = atan2(-dy, dx) * 180 / .pi
        if degrees < 0 { degrees += 360 }
        degrees = min(startDegrees + span, max(startDegrees, degrees))
        let step = span / Double(actions.count)
        return min(actions.count - 1, max(0, Int((degrees - startDegrees) / step)))
    }

    /// Lowering that puts the view's quarter line under the finger.
    private func reachTarget(_ fingerY: CGFloat, _ size: CGSize) -> CGFloat {
        min(size.height * 0.6, max(0, fingerY - size.height / 4))
    }

    private func ended(_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        switch zone {
        case .edge:
            if armed, let selected, actions.indices.contains(selected) { actions[selected].perform() }
            withAnimation(.spring(duration: 0.3)) {
                armed = false
                pull = 0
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
    /// Right edge, upper two thirds, moving inward: the action picker.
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
            if start.x > bounds.width - EdgePickerGesture.edgeWidth, start.y < third * 2,
               v.x < 0, -v.x > abs(v.y) {
                zone = .edge
                return true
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
