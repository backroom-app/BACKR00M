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
    /// Replaces toolbar buttons with a pull-down picker: pull down from the
    /// top third of the screen and a ••• glass circle grows in; past the
    /// threshold (haptic) it splits into one glass circle per action. Slide
    /// left/right to pick (the picked circle grows, color unchanged; a tick
    /// per change), let go to run it. Releasing before the split cancels.
    func pullActions(_ actions: [PullAction]) -> some View {
        modifier(PullActionsModifier(actions: actions))
    }
}

private struct PullActionsModifier: ViewModifier {
    let actions: [PullAction]

    @State private var pull: CGFloat = 0
    @State private var armed = false
    @State private var selected = 0
    /// Finger x and picked index when the picker armed; later picks move
    /// relative to these at half the circle pitch (less finger travel).
    @State private var armX: CGFloat = 0
    @State private var armIndex = 0
    /// Reachability: how far the content sits lowered (follows the finger 1:1
    /// while dragging; settles with the view's quarter line under the finger).
    @State private var drop: CGFloat = 0
    /// Finger height during a toolbar pull: the picker rides just above it.
    @State private var fingerY: CGFloat = 0
    @State private var reached = false
    /// Where the lowered content settled (the finger's release point).
    @State private var settledDrop: CGFloat = 0
    @Namespace private var glass

    /// Pull distance that splits the circle and arms the picker.
    private let threshold: CGFloat = 90
    /// Circle sizes and the distance between circle centers.
    private let small: CGFloat = 48
    private let large: CGFloat = 60
    private var pitch: CGFloat { large + 14 }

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
            .overlay(alignment: .top) { picker }
    }

    // MARK: Picker

    private var picker: some View {
        let progress = min(pull / threshold, 1)
        return VStack(spacing: 8) {
            GlassEffectContainer(spacing: 24) {
                HStack(spacing: pitch - large) {
                    if armed {
                        ForEach(Array(actions.enumerated()), id: \.element.id) { index, action in
                            // One rendering at the large size, scaled down when not
                            // picked: icon and glass shrink/grow together and animate
                            // smoothly (a font-size change would jump).
                            Image(systemName: action.systemImage)
                                .font(.system(size: 22, weight: .semibold))
                                .frame(width: large, height: large)
                                .glassEffect(.regular, in: .circle)
                                .glassEffectID(action.id, in: glass)
                                .scaleEffect(index == selected ? 1 : small / large)
                        }
                    } else {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 20, weight: .semibold))
                            .frame(width: small, height: small)
                            .glassEffect(.regular, in: .circle)
                            .glassEffectID(actions.indices.contains(actions.count / 2) ? actions[actions.count / 2].id : "more", in: glass)
                            .scaleEffect(0.6 + 0.4 * progress)
                    }
                }
            }
            if armed, actions.indices.contains(selected) {
                Text(actions[selected].title)
                    .font(.footnote.weight(.semibold))
                    .transition(.opacity)
            }
        }
        .foregroundStyle(.white)
        // Circles' bottom (plus label) sits ~30pt above the thumb.
        .padding(.top, max(8, fingerY - large - 60))
        .opacity(pull > 4 ? Double(min(1, progress * 1.5)) : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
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
        fingerY = location.y
        if !armed, pull >= threshold {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            selected = index(at: location.x, width: width)
            armX = location.x
            armIndex = selected
            withAnimation(.spring(duration: 0.35, bounce: 0.3)) { armed = true }
        } else if armed {
            let step = pitch / 2
            let new = min(actions.count - 1, max(0, armIndex + Int(((location.x - armX) / step).rounded())))
            if new != selected {
                UISelectionFeedbackGenerator().selectionChanged()
                withAnimation(.spring(duration: 0.25, bounce: 0.3)) { selected = new }
            }
        }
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
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
        if armed, actions.indices.contains(selected) { actions[selected].perform() }
        withAnimation(.spring(duration: 0.3)) {
            armed = false
            pull = 0
        }
    }

    private func raise() {
        withAnimation(.spring(duration: 0.35, bounce: 0.1)) { drop = 0; reached = false }
    }

    /// The circle under the finger: circles sit centered on screen at `pitch`.
    private func index(at x: CGFloat, width: CGFloat) -> Int {
        let n = actions.count
        guard n > 0 else { return 0 }
        let raw = (x - width / 2) / pitch + CGFloat(n - 1) / 2
        return min(n - 1, max(0, Int(raw.rounded())))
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
