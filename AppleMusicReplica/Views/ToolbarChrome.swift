import SwiftUI

// MARK: - Toolbar chrome (iOS 27)
//
// The toolbar ellipsis used to render as a plain glyph. In iOS 27 every
// toolbar item carries a "shared background" (liquid glass) and that
// background is measured from the item's CONTENT — its size follows the SF
// Symbol's own intrinsic metrics, and the ellipsis glyph is twice as wide as
// it is tall, so the glass comes out as a PILL instead of the circle the
// trace shows.
//
// The fix is to stop the symbol from dictating the shape: a fixed 44x44 frame
// plus an explicit circular container. `containerShape(_:)` is the knob the
// shared background reads, so the glass follows the circle no matter how
// wide the glyph inside it is.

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
            // Round hit-testing for the glass + the shared background.
            .contentShape(Circle())
            .containerShape(Circle())
    }

    /// Hides the iOS 27 shared (glass) background on a toolbar item.
    ///
    /// iOS 27 brought back a background for the top toolbar. `.hidden` keeps
    /// the item itself transparent; `.visible` opts it into the glass.
    /// Applied to `ToolbarItem`s, never to the toolbar itself.
    func sharedChromeVisibility(_ visibility: SharedBackgroundVisibility)
        -> some View
    {
        self.sharedBackgroundVisibility(visibility)
    }
}

/// Environment-driven visibility of the toolbar chrome, so the iOS 27
/// toolbar background can be switched off without touching every call site.
/// Reads the mod setting (see ModSettings.hideToolbarBackground); imports of
/// this value happen with `.toolbarBackgroundVisibility` in the tabs.
struct ToolbarChromeModifier: ViewModifier {
    @AppStorage("AMRHideToolbarBackground") private var hideToolbarBackground = false

    func body(content: Content) -> some View {
        content.toolbarBackgroundVisibility(
            hideToolbarBackground ? .hidden : .automatic,
            for: .navigationBar
        )
    }
}

extension View {
    /// Hides the iOS 27 top-toolbar background when the setting says so.
    ///
    /// iOS 27 added the toolbar background back; this is the single knob
    /// that removes it (the setting lives in Settings → Last.fm / chrome
    /// section; see BackendSettingsView).
    func hidesToolbarBackgroundWhenToggled() -> some View {
        modifier(ToolbarChromeModifier())
    }
}
