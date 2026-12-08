import SwiftUI

/// Hides its content while the popup is mid-transition — used for the NP art
/// (the morph overlay owns the artwork visually during that window) and for
/// the bar's text/buttons (they vanish "almost immediately", spec Q5/Q32).
struct HiddenDuringTransition: ViewModifier {
    @ObservedObject private var transition = PopupTransitionProgress.shared

    func body(content: Content) -> some View {
        // artInFlight (not transitioning): covers the framework's layout-gap
        // frames before the first driver tick of a drag — the NP art slot
        // must never flash at fullscreen size while the bar is still docked
        // (device round-5). Cheap: flips only at band crossings.
        content.opacity(transition.artInFlight ? 0 : 1)
    }
}

extension View {
    /// See `HiddenDuringTransition`.
    func hiddenDuringTransition() -> some View {
        modifier(HiddenDuringTransition())
    }

    /// Like `hiddenDuringTransition`, but the hide survives the landing:
    /// for the NP art slot, which would otherwise flicker back in at the
    /// top of the nearly-docked sheet. Cleared when the next open begins.
    func hiddenPastDismissLanding() -> some View {
        modifier(HiddenPastDismissLanding())
    }
}

/// See `hiddenPastDismissLanding`.
struct HiddenPastDismissLanding: ViewModifier {
    @ObservedObject private var transition = PopupTransitionProgress.shared

    func body(content: Content) -> some View {
        // A cancelled dismissal keeps the real in-view artwork: it is pinned
        // at fullscreen and must ride the spring back with the rest of the UI.
        // Hiding it there left a hole that read as a jump when the flight
        // ended.
        content.opacity((transition.artInFlight || transition.dismissHoldingArt)
                        && !transition.cancelOpenFlight ? 0 : 1)
    }
}
