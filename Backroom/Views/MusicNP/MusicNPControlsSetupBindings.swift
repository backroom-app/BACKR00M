import UIKit
import Combine
import MediaAccessibility

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x10019a094
    func setUpPresentationObserver() {
        let observer = NotificationCenter.default.addObserver(
            forName: UIPresentationController.presentationControllerDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.controlsSetupSource?.presentedViewControllersDidChange(controls: self)
            }
        }
        presentationObserver = observer
    }

    // 0x10019a094
    func setUpPlayerSubscriptions() {
        guard let nowPlaying else { return }
        nowPlaying.$currentTrack
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.controlsSetupSource?.playingItemDidChange(controls: self)
            }
            .store(in: &playerSubscriptions)
        nowPlaying.$isPlaying
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.controlsSetupSource?.playbackStateDidChange(controls: self)
            }
            .store(in: &playerSubscriptions)
        nowPlaying.$repeatMode.map { _ in () }
            .merge(with: nowPlaying.$isShuffled.map { _ in () })
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.controlsSetupSource?.tracklistDidChange(controls: self)
            }
            .store(in: &playerSubscriptions)
    }

    // 0x10019a094
    func setUpNotificationBindings() {
        if let hapticsNotification = controlsSetupSource?.hapticsNotification {
            bindings.append(MusicNPWhitetailBinding(triggers: [hapticsNotification], needsInitialConfiguration: true) { [weak self] in
                guard let self else { return }
                self.controlsSetupSource?.hapticsAvailabilityDidChange(controls: self)
            })
        }
        bindings.append(MusicNPWhitetailBinding(triggers: [.MPMediaLibraryDidChange], needsInitialConfiguration: true) { [weak self] in
            guard let self else { return }
            self.controlsSetupSource?.mediaLibraryDidChange(controls: self)
        })
        bindings.append(MusicNPWhitetailBinding(triggers: [Notification.Name("AXPrefersActionSliderAlternativeDidChangeNotification")], needsInitialConfiguration: true) { [weak self] in
            guard let self else { return }
            self.controlsSetupSource?.prefersActionSliderAlternativeDidChange(controls: self)
        })
    }

    // 0x10019a094
    func setUpMusicHapticsSubscription() {
        NotificationCenter.default.publisher(for: MAMusicHapticsManager.activeStatusDidChangeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateMusicHaptics()
            }
            .store(in: &playerSubscriptions)
    }

    // 0x1001a1cdc
    func updateMusicHaptics() {
        guard controlsSetupSource?.deviceSupportsHapticMusic == true else { return }
        let manager = musicHapticsManager
        if let token = musicHapticsToken {
            if !manager.isActive {
                manager.removeStatusObserver(token)
                musicHapticsToken = nil
                hapticsState = .dolbyAtmos
                controlsSetupSource?.playingItemDidChange(controls: self)
            }
            return
        }
        guard manager.isActive else { return }
        musicHapticsToken = manager.addStatusObserver { [weak self] _, _ in
            Task { @MainActor in
                guard let self else { return }
                self.controlsSetupSource?.playingItemDidChange(controls: self)
            }
        }
    }
}
