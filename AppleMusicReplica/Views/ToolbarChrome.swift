import SwiftUI

// MARK: - Toolbar chrome (iOS 27)
//
// The toolbar ellipsis rendered as a PILL on iOS 27. The system gives every
// toolbar item a shared Liquid Glass background measured from the item's
// CONTENT, and the ellipsis glyph is about 2:1, so the glass came out
// stadium-shaped.
//
// The first attempt used `containerShape(Circle())`. That did NOT reshape it —
// the shared background does not read that — and the owner confirmed on device
// it was "still a pill".
//
// So we stop using the shared background for this button: it is hidden at each
// call site (`.sharedBackgroundVisibility(.hidden)`) and the glass is drawn
// HERE, on an explicit Circle, where the glyph can no longer dictate the shape.

/// Circular toolbar chrome for the 3-dot button on every tab.
///
/// Usage goes on the toolbar item's content (the `Button`/`Menu`):
/// ```
/// ToolbarItem(placement: .topBarTrailing) {
///     Button { showSettings = true } label: {
///         Image(systemName: "ellipsis")
///     }
///     .circularEllipsisChrome()
/// }
/// ```
extension View {
    /// The traced button: 17pt semibold glyph inside a 44pt circle, white,
    /// with the glass forced round.
    func circularEllipsisChrome() -> some View {
        self
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .contentShape(Circle())
            // Our own circular glass. `.interactive()` keeps the press
            // response the old shared background provided. The call site MUST
            // hide the system shared background, or this sits on top of a
            // pill.
            .glassEffect(.regular.interactive(), in: .circle)
    }
}

/// Hiding the iOS 27 top-toolbar background is a mod setting, not code.
///
/// Provenance of the layers involved (owner's timeline, verified):
/// iOS 18 had a toolbar background, iOS 26 removed it, iOS 27 added it
/// back. On iOS 27 the artefact is NOT the classic toolbar material:
///
///   1. the bar's own background — killed by
///      `.toolbarBackgroundVisibility(.hidden, for: .navigationBar)`. The
///      tabs already hide this, so on its own the knob changes nothing.
///   2. the SCROLL-EDGE EFFECT — the real culprit, and why this setting
///      looked inert. iOS 26 resolved the platform default to a soft edge
///      (which reads as transparent); iOS 27 resolves it to a HARD edge, so
///      a persistent blur/tint sits behind the top bar and never clears on
///      scroll. None of the toolbar-background APIs touch it;
///      `scrollEdgeEffectHidden(_:for:)` does (iOS 26.0+, no guard needed).
///
/// Because that hard edge is also what stays put on scroll, hiding it fixes
/// both symptoms with one knob. The Library title/3-dot fade is driven
/// separately by `barHidden`/`headerHidden` and is untouched.
///
/// SCROLL FADE (liquid-glass behavior): when the setting leaves the
/// background visible, screens that opt in pass `scrolledDown` from their
/// own ScrollView geometry (offset past top). While scrolled down the edge
/// effect hides and the bar goes clean; back at top it returns. The caller
/// sets the state inside `withAnimation` so the system cross-fades the edge
/// effect instead of popping it (if the OS does not animate it, it simply
/// hides — same end state). Never pass `true` while the setting hides the
/// background: there is nothing to fade and the branch below already covers
/// it.
struct ToolbarBackgroundSettingModifier: ViewModifier {
    @ObservedObject private var mod = ModSettings.shared
    var scrolledDown = false

    func body(content: Content) -> some View {
        // Off = no change at all: whoever calls this keeps whatever
        // toolbarBackgroundVisibility they already set.
        Group {
            if mod.hideToolbarBackground {
                content
                    // Layer 1: the bar's own background. The tabs already
                    // hide this, so on its own it changes nothing on screen.
                    .toolbarBackgroundVisibility(
                        .hidden, for: .navigationBar
                    )
                    // Layer 2 — what actually paints on iOS 27: the
                    // scroll-edge effect, hard by default there. See the
                    // note above.
                    .scrollEdgeEffectHidden(true, for: .top)
            } else if scrolledDown {
                // Setting leaves the background up, but the user scrolled:
                // fade the rectangle out until they return to the top.
                content
                    .scrollEdgeEffectHidden(true, for: .top)
            } else {
                content
            }
        }
    }
}

extension View {
    /// Applies the "hide the iOS 27 toolbar background" setting to a tab's
    /// NavigationStack content (layer 1: the bar itself).
    ///
    /// Pass the screen's scrolled-down state to fade the background out on
    /// scroll (liquid glass) instead of leaving the rectangle up. Defaults
    /// to `false` = today's behavior.
    func usesToolbarBackgroundSetting(scrolledDown: Bool = false) -> some View {
        modifier(ToolbarBackgroundSettingModifier(scrolledDown: scrolledDown))
    }
}

extension ToolbarContent {
    /// Hides the iOS 27 shared (glass) background on a toolbar item.
    ///
    /// iOS 27 brought back a background for the top toolbar. `.visible` opts
    /// the item into the glass; `.hidden` keeps it transparent. Applied to
    /// `ToolbarItem`s, never to the toolbar itself — it is a `ToolbarContent`
    /// method, not a `View` one.
    func sharedChromeVisibility(_ visibility: Visibility) -> some ToolbarContent {
        self.sharedBackgroundVisibility(visibility)
    }

    /// Applies the same setting to a single toolbar item (layer 2: the glass
    /// shared by the item's group).
    ///
    /// Call it on each `ToolbarItem` so the setting covers every one of them:
    /// ```
    /// ToolbarItem(placement: .topBarTrailing) {
    ///     Button { showSettings.toggle() } label: { Image(systemName: "ellipsis") }
    ///         .circularEllipsisChrome()
    /// }
    /// .usesToolbarBackgroundSetting()
    /// ```
    func usesToolbarBackgroundSetting() -> some ToolbarContent {
        self.sharedBackgroundVisibility(
            ModSettings.shared.hideToolbarBackground ? .hidden : .visible
        )
    }
}
