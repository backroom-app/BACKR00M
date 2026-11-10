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
    @Namespace private var glass

    /// Pull distance that splits the circle and arms the picker.
    private let threshold: CGFloat = 90
    /// Circle sizes and the distance between circle centers.
    private let small: CGFloat = 48
    private let large: CGFloat = 60
    private var pitch: CGFloat { large + 14 }

    func body(content: Content) -> some View {
        content
            .gesture(TopPullGesture(onChange: changed, onEnd: ended))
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
                            let size = index == selected ? large : small
                            Image(systemName: action.systemImage)
                                .font(.system(size: index == selected ? 22 : 18, weight: .semibold))
                                .frame(width: size, height: size)
                                .glassEffect(.regular, in: .circle)
                                .glassEffectID(action.id, in: glass)
                                .frame(width: large, height: large) // fixed pitch: growing never shifts neighbours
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
        .padding(.top, 8 + min(pull, threshold) * 0.4)
        .opacity(pull > 4 ? Double(min(1, progress * 1.5)) : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: Gesture

    private func changed(_ translation: CGPoint, _ location: CGPoint, _ width: CGFloat) {
        pull = max(0, translation.y)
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

    private func ended() {
        if armed, actions.indices.contains(selected) { actions[selected].perform() }
        withAnimation(.spring(duration: 0.3)) {
            armed = false
            pull = 0
        }
    }

    /// The circle under the finger: circles sit centered on screen at `pitch`.
    private func index(at x: CGFloat, width: CGFloat) -> Int {
        let n = actions.count
        guard n > 0 else { return 0 }
        let raw = (x - width / 2) / pitch + CGFloat(n - 1) / 2
        return min(n - 1, max(0, Int(raw.rounded())))
    }
}

/// A pan that only begins for a mostly-downward drag starting in the top
/// third of the view, and wins over the content's scroll there (the
/// scroll view's pan waits for this one to fail).
private struct TopPullGesture: UIGestureRecognizerRepresentable {
    let onChange: (_ translation: CGPoint, _ location: CGPoint, _ width: CGFloat) -> Void
    let onEnd: () -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard let view = pan.view else { return }
        switch pan.state {
        case .changed:
            onChange(pan.translation(in: view), pan.location(in: view), view.bounds.width)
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
            return start.y < view.bounds.height / 3 && v.y > 0 && v.y > abs(v.x)
        }

        func gestureRecognizer(_ g: UIGestureRecognizer,
                               shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other.view is UIScrollView
        }
    }
}
