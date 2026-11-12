import Combine
import SwiftUI
import TipKit
import UIKit

// MARK: - Router

/// The app-level navigation state ContentView used to keep privately, lifted out
/// so the guided tour can switch tabs, open Now Playing and type a search.
@MainActor
final class AppRouter: ObservableObject {
    static let shared = AppRouter()
    @Published var tab: AppTab = LaunchHooks.tab ?? .library
    @Published var isPopupOpen = false
    /// Search text, owned here so it survives tab switches; SearchView binds it.
    @Published var searchQuery = ""
}

// MARK: - Steps

/// One stop on the tour. `action` is what the tour "presses" before the callout
/// shows; `spotlight` is the area it points at (nil centres the card).
struct TourStep: Identifiable {
    let id = UUID()
    var symbol: String
    var title: String
    var message: String
    /// Where to draw the press ripple and the spotlight, read after `action` ran.
    var spotlight: @MainActor () -> CGRect? = { nil }
    /// Show a press ripple on the spotlight before running `action`.
    var pressesSpotlight = false
    var action: @MainActor () async -> Void = {}
}

extension TourStep {
    /// Placeholder order until the owner's list arrives: replace this array.
    @MainActor static var all: [TourStep] {
        let router = AppRouter.shared
        let player = MusicBackend.shared.player
        let barFrame: @MainActor () -> CGRect? = {
            let frame = MiniBarFrame.shared.frame
            return player.currentTrack == nil || frame.isNull ? nil : frame
        }
        return [
            TourStep(symbol: "square.stack", title: "Your Library",
                     message: "Everything you add from Files lives here, sorted into albums, artists and playlists.",
                     action: { router.isPopupOpen = false; router.tab = .library }),
            TourStep(symbol: "play.circle", title: "Now Playing",
                     message: "The bar above the tabs is your player. Swipe it to skip; tap it to open.",
                     spotlight: barFrame,
                     action: { router.tab = .library }),
            TourStep(symbol: "rectangle.portrait.on.rectangle.portrait", title: "The full player",
                     message: "Lyrics, the queue and playback options all live here.",
                     spotlight: barFrame,
                     pressesSpotlight: true,
                     action: { if player.currentTrack != nil { router.isPopupOpen = true } }),
            TourStep(symbol: "chart.bar.xaxis", title: "Stats",
                     message: "What you play most, by song, album and artist. Swipe between pages.",
                     action: { router.isPopupOpen = false; router.tab = .radio }),
            TourStep(symbol: "magnifyingglass", title: "Search and repos",
                     message: "Search your library, and add repos for the sources you choose.",
                     action: { router.tab = .search }),
            TourStep(symbol: "square.and.arrow.up.on.square", title: "Create",
                     message: "Upload your own tracks, keep every version, and share them privately.",
                     action: { router.tab = .create }),
            TourStep(symbol: "checkmark.circle", title: "You're all set",
                     message: "Swipe once more to start listening.",
                     action: { router.tab = .library }),
        ]
    }
}

// MARK: - Controller

@MainActor
final class TourController: ObservableObject {
    static let shared = TourController()

    @Published private(set) var steps: [TourStep] = []
    @Published private(set) var index = 0
    @Published private(set) var isRunning = false
    /// True while a step's action runs: the card hides and swipes are ignored.
    @Published private(set) var isMoving = false
    @Published private(set) var spotlight: CGRect?
    /// Where the press ripple is showing, if anywhere.
    @Published private(set) var pressPoint: CGPoint?

    private var window: UIWindow?
    private var spotlightWatch: AnyCancellable?

    var current: TourStep? { steps.indices.contains(index) ? steps[index] : nil }

    /// `AMR_TOUR=1` (Debug) starts the tour shortly after launch.
    static var forcedAtLaunch: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.environment["AMR_TOUR"] != nil
        #else
        return false
        #endif
    }

    func start(_ steps: [TourStep] = TourStep.all) {
        guard !isRunning, !steps.isEmpty else { return }
        self.steps = steps
        index = 0
        isRunning = true
        MiniBarTip.tourRunning = true   // real tips stay hidden while the tour drives
        showWindow()
        Task { await enter(0) }
    }

    func next() {
        guard isRunning, !isMoving else { return }
        if index + 1 < steps.count { Task { await enter(index + 1) } } else { finish() }
    }

    func back() {
        guard isRunning, !isMoving, index > 0 else { return }
        Task { await enter(index - 1) }
    }

    func finish() {
        guard isRunning else { return }
        isRunning = false
        spotlightWatch = nil
        spotlight = nil
        MiniBarTip.tourRunning = false
        AppRouter.shared.isPopupOpen = false
        AppRouter.shared.tab = .library
        window?.isHidden = true
        window = nil
    }

    private func enter(_ target: Int) async {
        isMoving = true
        index = target
        let step = steps[target]
        if step.pressesSpotlight, let rect = step.spotlight() {
            spotlight = rect
            withAnimation(.easeOut(duration: 0.15)) { pressPoint = CGPoint(x: rect.midX, y: rect.midY) }
            try? await Task.sleep(for: .milliseconds(420))
            pressPoint = nil
        }
        await step.action()
        // Let the tab switch or the popup flight land before measuring.
        try? await Task.sleep(for: .milliseconds(550))
        guard isRunning, index == target else { return }
        withAnimation(.smooth) {
            spotlight = step.spotlight()
            isMoving = false
        }
        // Frames move (bar minimizing, layout settling): follow them while the step shows.
        spotlightWatch = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in
                guard let self, self.isRunning, !self.isMoving, self.index == target else { return }
                let rect = step.spotlight()
                if rect != self.spotlight { withAnimation(.smooth) { self.spotlight = rect } }
            }
    }

    private func showWindow() {
        guard window == nil,
              let scene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })
                ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        let host = UIHostingController(rootView: TourOverlay())
        host.view.backgroundColor = .clear
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1   // above sheets, popovers and the Now Playing popup
        window.rootViewController = host
        window.backgroundColor = .clear
        window.isHidden = false
        self.window = window
    }
}

// MARK: - Overlay

/// The tour's own layer: a dim with a spotlight cut out, a glass callout, and a
/// full-screen swipe surface (right = next, left = back). It takes every touch,
/// so the app underneath is only ever driven by the tour.
struct TourOverlay: View {
    @ObservedObject private var tour = TourController.shared

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                dim(size: size)
                if let point = tour.pressPoint {
                    PressRipple().position(point)
                }
                if let step = tour.current, !tour.isMoving {
                    card(step, in: size)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        .id(step.id)
                }
                closeButton
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 24)
                    .onEnded { value in
                        let dx = value.translation.width
                        guard abs(dx) > abs(value.translation.height), abs(dx) > 60 else { return }
                        dx > 0 ? tour.next() : tour.back()
                    }
            )
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .animation(.smooth, value: tour.index)
        .animation(.smooth, value: tour.isMoving)
    }

    private func dim(size: CGSize) -> some View {
        Rectangle()
            .fill(.black.opacity(0.55))
            .mask {
                ZStack {
                    Rectangle()
                    if let rect = tour.spotlight {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .frame(width: rect.width + 16, height: rect.height + 16)
                            .position(x: rect.midX, y: rect.midY)
                            .blendMode(.destinationOut)
                    }
                }
                .compositingGroup()
            }
            .allowsHitTesting(false)
    }

    private func card(_ step: TourStep, in size: CGSize) -> some View {
        let rect = tour.spotlight
        // Card goes on the side of the screen away from the spotlight.
        let below = rect.map { $0.midY < size.height * 0.5 } ?? false
        return VStack(spacing: 14) {
            Image(systemName: step.symbol)
                .font(.system(size: 26, weight: .semibold))
                .frame(width: 56, height: 56)
                .glassEffect(.regular, in: .circle)
            VStack(spacing: 6) {
                Text(step.title).font(.title3.weight(.semibold))
                Text(step.message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 6) {
                Text("\(tour.index + 1) of \(tour.steps.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                Text("·").foregroundStyle(.tertiary)
                Label("Swipe right", systemImage: "hand.draw")
                    .font(.caption.weight(.semibold))
            }
        }
        .padding(24)
        .frame(maxWidth: 340)
        .glassEffect(.regular, in: .rect(cornerRadius: 30, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: "Next") { tour.next() }
        .accessibilityAction(named: "Back") { tour.back() }
        .frame(maxWidth: .infinity, maxHeight: .infinity,
               alignment: rect == nil ? .center : (below ? .bottom : .top))
        .padding(.vertical, rect == nil ? 0 : 120)
        .padding(.horizontal, 20)
    }

    private var closeButton: some View {
        VStack {
            HStack {
                Spacer()
                Button("End Tour", systemImage: "xmark") { tour.finish() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .accessibilityLabel("End tour")
            }
            Spacer()
        }
        .padding(.top, 62)
        .padding(.horizontal, 20)
    }
}

/// The "finger" the tour presses with.
private struct PressRipple: View {
    @State private var expanded = false

    var body: some View {
        Circle()
            .fill(.white.opacity(expanded ? 0.0 : 0.45))
            .frame(width: 44, height: 44)
            .scaleEffect(expanded ? 1.8 : 0.7)
            .overlay(Circle().fill(.white.opacity(0.7)).frame(width: 18, height: 18))
            .onAppear { withAnimation(.easeOut(duration: 0.4)) { expanded = true } }
            .allowsHitTesting(false)
    }
}
