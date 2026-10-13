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
/// back. That brings TWO layers with it, and they need different knobs:
///
///   1. the bar's own background, killed by
///      `.toolbarBackgroundVisibility(.hidden, for: .navigationBar)`
///   2. the *shared* Liquid Glass behind each item group (Apple docs:
///      "toolbar items will be given a glass background effect that is
///      shared with other items in the same logical grouping"), killed by
///      `.sharedBackgroundVisibility(.hidden)` on the ToolbarItem.
///
/// The tabs hide layer 1 already, so what leaks through is layer 2 — and
/// that is what the setting below switches off per item.
struct ToolbarBackgroundSettingModifier: ViewModifier {
    @ObservedObject private var mod = ModSettings.shared

    func body(content: Content) -> some View {
        // Off = no change at all: whoever calls this keeps whatever
        // toolbarBackgroundVisibility they already set.
        Group {
            if mod.hideToolbarBackground {
                content.toolbarBackgroundVisibility(
                    .hidden, for: .navigationBar
                )
            } else {
                content
            }
        }
    }
}

extension View {
    /// Applies the "hide the iOS 27 toolbar background" setting to a tab's
    /// NavigationStack content (layer 1: the bar itself).
    func usesToolbarBackgroundSetting() -> some View {
        modifier(ToolbarBackgroundSettingModifier())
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
