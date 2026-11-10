import SwiftUI
import UIKit

/// One action in a screen's pull-down toolbar.
struct PullAction: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let perform: () -> Void
}

extension View {
    /// Replaces toolbar buttons with a pull-down radial picker: pull down from
    /// the top third and a ••• glass circle grows in above the thumb; past
    /// the threshold (haptic) it splits into an ✕ (close) with the actions
    /// fanned in a semicircle over it. Push the thumb toward a circle to pick
    /// it (it grows, color unchanged; a tick per change); release runs it.
    /// Releasing with the thumb near where the picker opened picks ✕.
    func pullActions(_ actions: [PullAction]) -> some View {
        modifier(PullActionsModifier(actions: actions))
    }
}

private struct PullActionsModifier: ViewModifier {
    let actions: [PullAction]

    @State private var pull: CGFloat = 0
    @State private var armed = false
    /// Picked action index; nil = ✕.
    @State private var selected: Int?
    /// Thumb position now, and where the picker opened (picks are read from
    /// the thumb's direction relative to the latter).
    @State private var finger: CGPoint = .zero
    @State private var armPoint: CGPoint = .zero
    /// Reachability: how far the content sits lowered (follows the finger 1:1
    /// while dragging; settles with the view's quarter line under the finger).
    @State private var drop: CGFloat = 0
    @State private var reached = false
    /// Where the lowered content settled (the finger's release point).
    @State private var settledDrop: CGFloat = 0
    @State private var viewWidth: CGFloat = 0
    @Namespace private var glass

    /// Pull distance that splits the circle and arms the picker.
    private let threshold: CGFloat = 90
    private let small: CGFloat = 48
    private let large: CGFloat = 60
    /// Arc radius, the ✕'s height above the thumb, and the dead zone that keeps ✕ picked.
    private let radius: CGFloat = 100
    private let lift: CGFloat = 70
    private let deadZone: CGFloat = 28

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
            .gesture(TopPullGesture(isReached: reached, onChange: changed, onEnd: ended))
            .overlay { picker }
    }

    // MARK: Picker

    /// The ✕ sits above the thumb, kept far enough from the edges for the arc.
    private var center: CGPoint {
        let anchor = armed ? armPoint : finger
        let margin = radius + large / 2 + 6
        let x = viewWidth > 2 * margin ? min(max(anchor.x, margin), viewWidth - margin) : anchor.x
        return CGPoint(x: x, y: anchor.y - lift)
    }

    private func angle(_ index: Int) -> Double {
        let step = 180.0 / Double(max(actions.count, 1))
        return (180 - (Double(index) + 0.5) * step) * .pi / 180
    }

    private var picker: some View {
        let progress = min(pull / threshold, 1)
        let c = center
        return GlassEffectContainer(spacing: 30) {
            ZStack {
                if armed {
                    ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                        let picked = selected == index
                        circle(action.systemImage, size: picked ? large : small, picked: picked)
                            .glassEffectID(action.id, in: glass)
                            .position(x: c.x + radius * cos(angle(index)), y: c.y - radius * sin(angle(index)))
                    }
                    circle("xmark", size: selected == nil ? large : small, picked: selected == nil)
                        .glassEffectID("close", in: glass)
                        .position(c)
                    Text(selected.map { actions[$0].title } ?? "Close")
                        .font(.footnote.weight(.semibold))
                        .position(x: c.x, y: c.y - radius - large / 2 - 18)
                } else {
                    circle("ellipsis", size: small, picked: false)
                        .glassEffectID("close", in: glass)
                        .scaleEffect(0.6 + 0.4 * progress)
                        .position(c)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .foregroundStyle(.white)
        .opacity(pull > 4 ? Double(min(1, progress * 1.5)) : 0)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { viewWidth = $0 }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// A glass circle whose glass follows its frame (so it stays centered on
    /// the icon while growing); only the glyph scales.
    private func circle(_ symbol: String, size: CGFloat, picked: Bool) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 20, weight: .semibold))
            .scaleEffect(picked ? 1.15 : 1)
            .frame(width: size, height: size)
            .glassEffect(.regular, in: .circle)
    }

    // MARK: Gesture

    private func changed(_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        let width = size.width
        switch zone {
        case .toolbar: break
        case .reach:
            // 1:1 with the finger; the quarter-line alignment happens on release.
            drop = min(size.height * 0.6, max(0, translation.y))
            return
        case .raise:
            drop = max(0, settledDrop + min(0, translation.y))
            return
        case .inert:
            return
        }
        pull = max(0, translation.y)
        finger = location
        if !armed, pull >= threshold {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            armPoint = location
            selected = nil
            withAnimation(.spring(duration: 0.35, bounce: 0.3)) { armed = true }
        } else if armed {
            let new = pick(for: location)
            if new != selected {
                UISelectionFeedbackGenerator().selectionChanged()
                withAnimation(.spring(duration: 0.25, bounce: 0.3)) { selected = new }
            }
        }
    }

    /// The action the thumb points at from where the picker opened (nil = ✕).
    private func pick(for location: CGPoint) -> Int? {
        let dx = location.x - armPoint.x, dy = location.y - armPoint.y
        guard actions.count > 0, hypot(dx, dy) > deadZone else { return nil }
        let degrees = min(180, max(0, atan2(-dy, dx) * 180 / .pi))
        let step = 180 / Double(actions.count)
        return min(actions.count - 1, max(0, Int((180 - degrees) / step)))
    }

    /// Lowering that puts the view's quarter line under the finger.
    private func reachTarget(_ fingerY: CGFloat, _ size: CGSize) -> CGFloat {
        min(size.height * 0.6, max(0, fingerY - size.height / 4))
    }

    private func ended(_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) {
        switch zone {
        case .reach:
            // Settles with the quarter line under the release point (or back up on a tiny pull).
            if translation.y > 40 {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.5)
                settledDrop = reachTarget(location.y, size)
                withAnimation(.spring(duration: 0.35, bounce: 0.15)) { drop = settledDrop; reached = true }
            } else {
                raise()
            }
            return
        case .raise:
            if translation.y < -40 { raise() } else {
                withAnimation(.spring(duration: 0.3)) { drop = settledDrop }
            }
            return
        case .inert:
            return
        case .toolbar:
            break
        }
        if armed, let selected, actions.indices.contains(selected) { actions[selected].perform() }
        withAnimation(.spring(duration: 0.3)) {
            armed = false
            pull = 0
        }
    }

    private func raise() {
        withAnimation(.spring(duration: 0.35, bounce: 0.1)) { drop = 0; reached = false }
    }
}

/// Where a pull started, decided once when the pan begins.
private enum PullZone {
    /// Top third: the action picker (anywhere in the scroll).
    case toolbar
    /// Middle third, scrolled to the top: lower the content (Reachability).
    case reach
    /// Bottom third, scrolled to the top: swallowed, does nothing.
    case inert
    /// Content lowered: an upward swipe raises it again.
    case raise
}

/// A pan that claims downward pulls by zone (see `PullZone`) and wins over
/// the content's scroll for them (the scroll view's pan waits for this one
/// to fail); anything else fails at once and the scroll proceeds normally.
private struct TopPullGesture: UIGestureRecognizerRepresentable {
    let isReached: Bool
    let onChange: (_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) -> Void
    let onEnd: (_ zone: PullZone, _ translation: CGPoint, _ location: CGPoint, _ size: CGSize) -> Void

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
        switch pan.state {
        case .changed:
            // Local SwiftUI coordinates (not the UIKit host view's), so the
            // picker overlay and the finger share one origin.
            onChange(zone, pan.translation(in: view), context.converter.localLocation ?? pan.location(in: view),
                     view.bounds.size)
        case .ended, .cancelled, .failed:
            onEnd(zone, pan.translation(in: view), context.converter.localLocation ?? pan.location(in: view),
                  view.bounds.size)
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isReached = false
        var zone: PullZone = .toolbar

        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard let pan = g as? UIPanGestureRecognizer, let view = pan.view else { return false }
            let start = pan.location(in: view)
            let v = pan.velocity(in: view)
            let third = view.bounds.height / 3
            if isReached {
                guard v.y < 0, -v.y > abs(v.x) else { return false }
                zone = .raise
                return true
            }
            guard v.y > 0, v.y > abs(v.x) else { return false }
            if start.y < third { zone = .toolbar; return true }
            guard Self.scrolledToTop(at: start, in: view) else { return false }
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
