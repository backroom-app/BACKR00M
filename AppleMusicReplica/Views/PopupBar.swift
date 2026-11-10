import LNPopupUI
import SwiftUI
import UIKit

/// The mini player's transport buttons (play/pause, and skip-forward when the
/// bar is floating).
///
/// Extracted for one reason: `minimized` used to be read inside
/// `ContentView.body` (via `popupItem(at:)`), so every flip of the docking
/// state re-evaluated the ENTIRE app body — including the Library album grid.
/// That flip is driven by a 0.15s poll and happens exactly at the scroll
/// threshold where the bar docks, which is why the FPS drop showed up as a
/// "scroll threshold" hitch and not as a general scroll cost. Observing the
/// watch here keeps the invalidation in the bar, where the state is used.
struct PopupBarTransport: ToolbarContent {
    let minimized: PopupBarMinimizationWatch
    @ObservedObject var player: PlaybackCoordinator

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .popupBar) {
            PopupBarButtons(watch: minimized, player: player)
        }
    }
}

/// Play + forward. Minimized (inline, docked in the tab bar) collapses the
/// forward button. It reads the bar's placement from the ENVIRONMENT, which
/// updates in the same layout pass as the system's minimize animation. The
/// old 0.15s poll changed the layout after that animation finished, so the
/// title faded out (no room) and then back in once the button collapsed —
/// the blink. Floating: adjacent 44pt buttons, glyph centers 43.67 apart
/// (trace ink: play 276->289.67, FF 314->339), trailing pad 2.
private struct PopupBarButtons: View {
    /// Trait-driven (see PopupBarMinimizationWatch.watch): flips in the same
    /// pass as the system's minimize. The environment value is also read in
    /// case it does reach this view.
    @ObservedObject var watch: PopupBarMinimizationWatch
    @ObservedObject var player: PlaybackCoordinator
    @Environment(\.popupBarPlacement) private var placement

    var body: some View {
        let minimized = watch.minimized || placement == .inline
        HStack(spacing: 0) {
            Button { player.togglePlayPause() } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            // Mini-bar skip: enabled exactly when an up-next song exists.
            Button { player.skipToNext() } label: {
                Image(systemName: "forward.fill")
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .disabled(!player.canSkipNext() || minimized)
            .opacity(minimized ? 0 : (player.canSkipNext() ? 1 : 0.35))
            .frame(width: minimized ? 0 : 44)
            .clipped()
        }
        .padding(.trailing, 2)
    }
}

/// Watches the popup bar's minimization state for the toolbar (tight
/// layout + no fast-forward while docked into the tab bar). Reads the
/// framework's own signal: the `popupBarEnvironment` trait override the
/// controller sets on the bar itself (regular = floating above the tab
/// bar, inline = docked into the collapsed tab bar).
///
/// Why polling, not KVO: UIView exposes no trait-change callback (that's
/// a UIViewController API) and UIView.frame is not KVO-compliant — both
/// earlier detectors sat silent forever. A 0.15s main-runloop poll in
/// .common modes fires even mid-scroll, which is when docking happens.
///
/// Concurrency: UIKit layout always runs on main; every touch of state
/// goes through MainActor.assumeIsolated (traps loudly if that ever stops
/// being true). @unchecked Sendable is sound for the same reason — main-only.
final class PopupBarMinimizationWatch: ObservableObject, @unchecked Sendable {
    @Published var minimized = false
    private weak var bar: LNPopupBar?
    private var timer: Timer?

    /// Live bar reference for the transition choreography (art-thumb capture).
    var currentBar: LNPopupBar? { bar }

    /// Called on the main thread (UIKit apply path).
    func watch(_ bar: LNPopupBar) {
        MainActor.assumeIsolated {
            if let current = self.bar, current === bar { return }
            self.timer?.invalidate()
            self.bar = bar
            self.check(bar)
            // Immediate: the bar calls back the moment its minimized trait
            // flips, inside the system's own layout pass. The poll below
            // stays only as a fallback — on its own it collapsed the skip
            // button ~0.15s late, so the title faded out (no room) and back
            // in (the blink).
            bar.registerForTraitChanges([LNPopupBar.EnvironmentTrait.self]) { [weak self] (bar: LNPopupBar, _: UITraitCollection) in
                self?.check(bar)
            }
            let timer = Timer(timeInterval: 0.15, repeats: true) { [weak self, weak bar] _ in
                MainActor.assumeIsolated {
                    guard let self, let bar else { return }
                    self.check(bar)
                }
            }
            // .common modes: the default mode stalls during scrolling, and
            // scroll-down is precisely the gesture that minimizes the bar.
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        }
    }

    private func check(_ bar: LNPopupBar) {
        MainActor.assumeIsolated {
            let isMin = bar.traitCollection.popupBarEnvironment == .inline
            if isMin != self.minimized { self.minimized = isMin }
            if MiniBarFrame.shared.minimized != isMin { MiniBarFrame.shared.minimized = isMin }
        }
    }
}

///
/// It sits inside the popup content (so it descends from the bar's hosting
/// controller) and emits LNPopupUI's progress preference each tick, which the
/// hosting controller applies to the bar's current item in place. That keeps
/// the mini-player's progress moving without ContentView rebuilding the popup
/// content — and its one-item-per-queue-entry array — 5×/second.
struct PopupBarProgressSink: View {
    @ObservedObject var clock: PlaybackClock
    let duration: TimeInterval

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .popupProgress(duration > 0
                ? Float(min(max(clock.time / duration, 0), 1))
                : 0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
