import UIKit

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x10019a094
    func setUpOrientationBinding() {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        let binding = MusicNPWhitetailBinding(
            triggers: [UIDevice.orientationDidChangeNotification],
            needsInitialConfiguration: true
        ) { [weak self] in
            guard let self else { return }
            self.controlsSetupSource?.deviceOrientationDidChange(controls: self)
        }
        bindings.append(binding)
    }

    // 0x10019a094
    func setUpTransportControlsController() {
        transportControlsController.transportControlsDidChangeHandler = { [weak self] in
            guard let self else { return }
            self.controlsSetupSource?.transportControlsDidChange(controls: self)
        }
    }

    // 0x10019a094
    func setUpGestureRecognizers() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(musicNP_artworkTapped(_:)))
        artworkTapGestureRecognizer = tap
        tap.delegate = self as? UIGestureRecognizerDelegate
        view.addGestureRecognizer(tap)

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(musicNP_videoPinched(_:)))
        videoPinchGestureRecognizer = pinch
        pinch.delegate = self as? UIGestureRecognizerDelegate
        view.addGestureRecognizer(pinch)
    }

    @objc func musicNP_artworkTapped(_ tap: UITapGestureRecognizer) {
        controlsSetupSource?.artworkTapped(tap, controls: self)
    }

    @objc func musicNP_videoPinched(_ pinch: UIPinchGestureRecognizer) {
        controlsSetupSource?.videoPinched(pinch, controls: self)
    }

    // 0x10019a094
    func addControlSubviews() {
        mainContainerView.addSubview(repeatButton)
        mainContainerView.addSubview(shuffleButton)
        if let timeControl { mainContainerView.addSubview(timeControl) }
        if let playingItemAudioTraitButton { mainContainerView.addSubview(playingItemAudioTraitButton) }
        if let volumeSlider { mainContainerView.addSubview(volumeSlider) }
        if let dismissButton { mainContainerView.addSubview(dismissButton) }
        mainContainerView.addSubview(routeSharePlayTogetherControl)
        if let lyricsButton { mainContainerView.addSubview(lyricsButton) }
        if let queueButton { mainContainerView.addSubview(queueButton) }
        if let queueModeBadgeView { mainContainerView.addSubview(queueModeBadgeView) }
        if let grabberView { mainContainerView.addSubview(grabberView) }
        view.addSubview(mainContainerView)
    }

    // 0x10019a094
    func setUpLayoutGuides() {
        artworkLayoutGuide.identifier = "artworkLayoutGuide"
        view.insertSubview(artworkLayoutGuidePlaceholderView, at: 0)
        view.addLayoutGuide(artworkLayoutGuide)
        contentLayoutGuide.identifier = "contentLayoutGuide"
        view.insertSubview(contentLayoutGuidePlaceholderView, at: 0)
        view.addLayoutGuide(contentLayoutGuide)
        NSLayoutConstraint.activate([
            contentLayoutGuide.topAnchor.constraint(equalTo: contentLayoutGuidePlaceholderView.topAnchor),
            contentLayoutGuide.bottomAnchor.constraint(equalTo: contentLayoutGuidePlaceholderView.bottomAnchor),
            contentLayoutGuide.leadingAnchor.constraint(equalTo: contentLayoutGuidePlaceholderView.leadingAnchor),
            contentLayoutGuide.trailingAnchor.constraint(equalTo: contentLayoutGuidePlaceholderView.trailingAnchor),
            artworkLayoutGuide.topAnchor.constraint(equalTo: artworkLayoutGuidePlaceholderView.topAnchor),
            artworkLayoutGuide.bottomAnchor.constraint(equalTo: artworkLayoutGuidePlaceholderView.bottomAnchor),
            artworkLayoutGuide.leadingAnchor.constraint(equalTo: artworkLayoutGuidePlaceholderView.leadingAnchor),
            artworkLayoutGuide.trailingAnchor.constraint(equalTo: artworkLayoutGuidePlaceholderView.trailingAnchor),
        ])
    }

    // 0x10019a094
    func setUpArtwork() {
        artworkContainer.isUserInteractionEnabled = false
        view.insertSubview(artworkContainer, at: 0)
        constrainToSuperviewEdges(artworkContainer)
        artworkContainer.addSubview(splaweArtworkView)
        artworkView = MusicNPNowPlayingContentView(frame: .zero)
    }

    // 0x10019a094
    func setUpBackdrop() {
        (backdropView.layer as? CABackdropLayer)?.captureOnly = true
        backdropView.isHidden = true
        view.insertSubview(backdropView, belowSubview: mainContainerView)
        constrainToSuperviewEdges(backdropView)
    }

    // 0x100e32750
    func constrainToSuperviewEdges(_ subview: UIView) {
        guard let superview = subview.superview else { return }
        NSLayoutConstraint.activate([
            subview.topAnchor.constraint(equalTo: superview.topAnchor),
            subview.bottomAnchor.constraint(equalTo: superview.bottomAnchor),
            subview.leadingAnchor.constraint(equalTo: superview.leadingAnchor),
            subview.trailingAnchor.constraint(equalTo: superview.trailingAnchor),
        ])
    }
}
