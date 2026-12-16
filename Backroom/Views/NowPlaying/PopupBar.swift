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
                Image(barIcon: player.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundStyle(.white)
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
            }
            // Mini-bar skip: enabled exactly when an up-next song exists.
            Button { player.skipToNext() } label: {
                Image(barIcon: "forward.fill")
                    .foregroundStyle(.white)
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
            }
            .disabled(!player.canSkipNext() || minimized)
            .opacity(minimized ? 0 : (player.canSkipNext() ? 1 : 0.35))
            .frame(width: minimized ? 0 : 44)
            .clipped()
        }
        .padding(.trailing, Design.Space.xxs)
    }
}

@MainActor
enum MiniBarLoading {
    private static weak var art: UIView?

    static func install(on bar: LNPopupBar) {
        let art = bar.imageView
        guard Self.art !== art else { return }
        Self.art = art
        let host = UIHostingController(rootView: Color.clear.songLoadingOfTappedSong())
        host.safeAreaRegions = []
        host.view.backgroundColor = .clear
        host.view.isUserInteractionEnabled = false
        host.view.frame = art.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        art.addSubview(host.view)
    }
}

@MainActor
enum MiniBarSlide {
    private static weak var bar: LNPopupBar?

    static func install(on bar: LNPopupBar) {
        Self.bar = bar
    }

    static func arm(for item: MediaItem, in list: [MediaItem], player: PlaybackCoordinator) {
        guard let bar, let slide = PlaybackRules.barSlide(playingFrom: player.listOrder.map(\.id),
                                                          queue: player.queue.map(\.id), at: player.queuePosition,
                                                          tappedIn: list.map(\.id), tapped: item.id) else { return }
        bar.ln_amrSlide(whenTitleBecomes: item.title, forward: slide == .forward)
    }
}

/// Watches the popup bar's minimization state for the toolbar (tight
/// layout + no fast-forward while docked into the tab bar). Reads the
/// framework's own signal: the `popupBarEnvironment` trait override the
/// controller sets on the bar itself (regular = floating above the tab
/// bar, inline = docked into the collapsed tab bar).
///
/// Concurrency: UIKit layout always runs on main; every touch of state
/// goes through MainActor.assumeIsolated (traps loudly if that ever stops
/// being true). @unchecked Sendable is sound for the same reason — main-only.
final class PopupBarMinimizationWatch: ObservableObject, @unchecked Sendable {
    @Published var minimized = false
    private weak var bar: LNPopupBar?

    /// Live bar reference for the transition choreography (art-thumb capture).
    var currentBar: LNPopupBar? { bar }

    /// Called on the main thread (UIKit apply path).
    func watch(_ bar: LNPopupBar) {
        MainActor.assumeIsolated {
            if let current = self.bar, current === bar { return }
            self.bar = bar
            self.check(bar)
            bar.registerForTraitChanges([LNPopupBar.EnvironmentTrait.self]) { [weak self] (bar: LNPopupBar, _: UITraitCollection) in
                self?.check(bar)
            }
        }
    }

    private func check(_ bar: LNPopupBar) {
        MainActor.assumeIsolated {
            let isMin = bar.traitCollection.popupBarEnvironment == .inline
            if isMin != self.minimized {
                TouchLog.log("music bar \(isMin ? "shrinks" : "grows")")
                self.minimized = isMin
            }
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
