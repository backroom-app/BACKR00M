import UIKit
import SwiftUI
import LNPopupController

/// Direction the user has dragged far enough to commit (the "armed" state).
enum SwipeArmDirection {
    case next
    case previous
}

/// Preview of the track a committed swipe will land on.
struct SwipePreview {
    let title: String
    let artists: String
}

/// Shared state between the SwiftUI player view and the UIKit drag recognizer.
/// The recognizer writes `dragX`/`dragging`/`dragDirection`/`commitToken`
/// live; NowPlayingView renders the title slide from them and animates the
/// settle on commit.
final class LNPopupSkipGate: ObservableObject {
    @Published var isEnabled = true
    /// The artist text in window coordinates: taps there open its menu, not a swipe.
    var artistTapRect: CGRect = .null
    /// Bottom of the swipe band (drag bar + artwork + both title lines).
    static let swipeBandBottom: CGFloat = 544
    /// Art band: full-width swipes over the drag bar + artwork (art bottom).
    static let artBandBottom: CGFloat = 465.66
    /// Title band: swipes over the text column only (x < this), so the
    /// favorite / 3-dot circles at the right stay tappable.
    static let titleBandRight: CGFloat = 273
    /// Live drag translation.x (rubber-banding is applied SwiftUI-side).
    @Published var dragX: CGFloat = 0
    @Published var dragging = false
    /// Set the moment the finger crosses the commit point (haptic fires);
    /// the swipe is CANCELABLE: reversing back below the threshold clears it.
    @Published var dragDirection: SwipeArmDirection? = nil
    /// The last direction the user armed — kept after a disarm so the
    /// incoming text can slide back out with the finger instead of vanishing
    /// mid-gesture. Cleared once the retreat animation finishes.
    @Published var lastArmedDirection: SwipeArmDirection? = nil
    /// Incremented once when a swipe commits on release.
    @Published var commitToken = 0
    /// On-screen status line while dialing this in.
    @Published var diag = "skip: idle"

    /// Finger travel needed to arm the swipe (the "halfway" point).
    static let armDistance: CGFloat = 60
    /// Total slide distance for the incoming title (fully out → center).
    static let slideDistance: CGFloat = 140
}

/// Landmark UIView inside the SwiftUI content. Two jobs:
/// 1. hitTest — receive touches ONLY inside the swipe band (art band
///    full-width; title band over the text column), pass everything else
///    through so the circles/sliders/buttons underneath work untouched.
/// 2. Host the custom drag recognizer. Being a real hit view means the
///    recognizer ALWAYS receives the touches — no ancestor-class guessing.
final class SkipAnchorView: UIView {
    weak var coordinator: SkipSwipeAnchor.Coordinator?

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let gate = coordinator?.gate, gate.isEnabled else { return nil }
        guard point.y >= 0, point.y <= LNPopupSkipGate.swipeBandBottom else { return nil }
        if gate.artistTapRect.contains(convert(point, to: nil)) { return nil }
        if point.y > LNPopupSkipGate.artBandBottom, point.x > LNPopupSkipGate.titleBandRight {
            return nil // over the circles column — let SwiftUI buttons take it
        }
        return self
    }
}

/// The deterministic drag itself. Deliberately a bare `UIGestureRecognizer`
/// subclass — NOT a `UIPanGestureRecognizer`:
/// - LNPopupController's `_fixupGestureRecognizer` only rewires
///   UIPanGestureRecognizers, so this can never be hijacked into driving the
///   popover's dismissal (that was the original pan-build regression).
/// - The popup's interaction-wrapper pan REQUIRES other recognizers to fail
///   first when the popover is Open (verified in
///   LNPopupInteractionPanGestureRecognizer.m: shouldRequireFailureOf
///   defaults YES). So we decide ownership ourselves with full information:
///   begin the moment movement is clearly horizontal (popup must then fail —
///   we drive the swap, never a dismissal), or FAIL the moment movement is
///   vertical (the popup pan takes the touch — the native whole-popover 1:1
///   dismiss is untouched).
final class SkipDragRecognizer: UIGestureRecognizer {
    weak var gate: LNPopupSkipGate?
    var canSkipNext = true
    var canSkipPrevious = true
    var onNext: (() -> Void)?
    var onPrevious: (() -> Void)?
    private let armImpact = UIImpactFeedbackGenerator(style: .rigid)
    private var startPoint: CGPoint = .zero

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        guard let touch = touches.first else { return }
        startPoint = touch.location(in: view)
        armImpact.prepare()
        gate?.dragging = true
        gate?.dragX = 0
        gate?.dragDirection = nil
        gate?.lastArmedDirection = nil
        gate?.diag = "drag…"
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        guard let touch = touches.first, let view, let gate else { return }
        let p = touch.location(in: view)
        let dx = p.x - startPoint.x
        let dy = p.y - startPoint.y

        if state == .possible {
            let magnitude = max(abs(dx), abs(dy))
            guard magnitude >= 5 else { return } // too small to judge yet
            if abs(dx) >= abs(dy) * 1.3 {
                state = .began // horizontal intent — popup must fail
                TouchLog.log("skip drag began dx=\(Int(dx)) dy=\(Int(dy))")
            } else if abs(dy) > abs(dx) {
                // Vertical: hand the touch back to the popup's dismiss pan.
                state = .failed
                TouchLog.log("skip drag failed vertical dx=\(Int(dx)) dy=\(Int(dy))")
                gate.dragging = false
                return
            } else if magnitude >= 8 {
                // Diagonal: popup owns it.
                state = .failed
                gate.dragging = false
                return
            } else {
                return // still ambiguous — keep judging
            }
        }

        // Tracking (began/changed): the text follows the finger, and the
        // swipe arms (haptic fires) once past the commit distance. Reversing
        // back below the haptic point DISARMS — the haptic only marks where
        // the user MAY commit; the swipe is never locked in. The last armed
        // direction is kept so the preview keeps sliding with the finger.
        gate.dragX = dx
        if gate.dragDirection != nil {
            if abs(dx) < LNPopupSkipGate.armDistance * 0.6 {
                gate.dragDirection = nil
                gate.diag = "disarm →next"
            }
            return
        }
        let dir: SwipeArmDirection = dx < 0 ? .next : .previous
        let canSkip = dir == .next ? canSkipNext : canSkipPrevious
        if abs(dx) >= LNPopupSkipGate.armDistance && canSkip {
            gate.dragDirection = dir
            gate.lastArmedDirection = dir
            armImpact.impactOccurred() // the "may commit" haptic at 50%
            gate.diag = dir == .next ? "ARMED →NEXT" : "ARMED →PREV"
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        guard let gate else { state = .ended; return }
        if state == .began || state == .changed {
            if let dir = gate.dragDirection {
                gate.commitToken += 1
                gate.diag = dir == .next ? "COMMIT →NEXT" : "COMMIT →PREV"
            } else {
                // Missed the commit point — the title springs back.
                gate.dragging = false
                gate.dragX = 0
                gate.diag = "spring back"
            }
            state = .ended
        } else {
            // Never began: a tap, or an already-failed vertical. FAIL, don't
            // end — ending consumes the tap (in landscape the band covers
            // the whole screen, so an ended tap ate every single button).
            gate.dragging = false
            gate.dragX = 0
            state = .failed
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        gate?.dragDirection = nil
        gate?.dragging = false
        gate?.dragX = 0
        gate?.diag = "cancelled"
        state = .cancelled
    }
}

/// SwiftUI hook that owns the landmark view and the drag recognizer.
struct SkipSwipeAnchor: UIViewRepresentable {
    let gate: LNPopupSkipGate
    var canSkipNext = true
    var canSkipPrevious = true
    let onNext: () -> Void
    let onPrevious: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIView {
        let view = SkipAnchorView()
        view.coordinator = context.coordinator
        let recognizer = SkipDragRecognizer()
        view.addGestureRecognizer(recognizer)
        context.coordinator.recognizer = recognizer
        gate.diag = "drag ready"
        update(context.coordinator)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        update(context.coordinator)
    }

    private func update(_ coordinator: Coordinator) {
        coordinator.gate = gate
        // The landmark's hitTest is the ONLY touch gate — canSkip is read by
        // the recognizer at arm time.
        if let recognizer = coordinator.recognizer {
            recognizer.gate = gate
            recognizer.canSkipNext = canSkipNext
            recognizer.canSkipPrevious = canSkipPrevious
            recognizer.onNext = onNext
            recognizer.onPrevious = onPrevious
        }
    }

    final class Coordinator {
        var gate: LNPopupSkipGate?
        weak var recognizer: SkipDragRecognizer?
    }
}
@MainActor
final class PopupCloseProbe: NSObject {
    static let shared = PopupCloseProbe()
    private weak var watched: UIGestureRecognizer?

    func watch(_ contentView: LNPopupContentView) {
        let pan = contentView.popupInteractionGestureRecognizer
        guard watched !== pan else { return }
        watched = pan
        pan.addTarget(self, action: #selector(changed(_:)))
        TouchLog.log("popup close pan attached enabled=\(pan.isEnabled)")
    }

    @objc private func changed(_ pan: UIPanGestureRecognizer) {
        guard pan.state != .changed else { return }
        let t = pan.translation(in: pan.view)
        let v = pan.velocity(in: pan.view)
        TouchLog.log("popup close pan state=\(pan.state.rawValue) enabled=\(pan.isEnabled) dy=\(Int(t.y)) vy=\(Int(v.y)) open=\(AppRouter.shared.isPopupOpen)")
    }
}
