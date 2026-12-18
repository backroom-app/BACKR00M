import UIKit

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x10019a094
    func setUpGrabberAndDismissButton() {
        let grabber = (NSClassFromString("_UIGrabber") as? UIControl.Type)?.init() ?? UIControl()
        grabberView = grabber
        grabber.setContentCompressionResistancePriority(UILayoutPriority(1000.0), for: .horizontal)
        grabber.setContentHuggingPriority(UILayoutPriority(1000.0), for: .horizontal)
        grabber.accessibilityIdentifier = "grabberView"
        grabber.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.dismissRequested(controls: self)
        }, for: .touchUpInside)

        let dismiss = UIButton(type: .custom)
        dismissButton = dismiss
        dismiss.isExclusiveTouch = true
        dismiss.accessibilityIdentifier = "dismissButton"
        dismiss.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.dismissRequested(controls: self)
        }, for: .touchUpInside)

        mainContainerView.layer.allowsGroupBlending = false
        mainContainerView.accessibilityIdentifier = "mainContainerView"
    }

    // 0x10019a094
    func setUpContextAndTitles() {
        let click = UIAction(title: "ClickEvent") { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.contextButtonClicked(controls: self)
        }
        contextSystemButton.addAction(click, for: .menuActionTriggered)
        contextSystemButton.isContextMenuInteractionEnabled = true
        (contextSystemButton as? UIButton)?.showsMenuAsPrimaryAction = true
        mainContainerView.addSubview(favoriteSystemButton)
        mainContainerView.addSubview(contextSystemButton)
        mainContainerView.addSubview(titlesStackView)
        mainContainerView.addSubview(attributionView)
        if let dataSource = glissandoDataSource as? MusicNPGlissandoDataSource {
            let coordinator = MusicNPGlissCoordinator(dataSource: dataSource)
            coordinator.coordinate(titlesStackView)
            let hitTest: (UIView, CGPoint) -> Bool = { [weak self] _, point in
                guard let self else { return false }
                return self.glissHitTestAllows(point)
            }
            let allowance: (UIGestureRecognizer) -> Bool = { [weak self] gesture in
                guard let self else { return false }
                return self.glissSimultaneousAllows(gesture)
            }
            coordinator.install(hostingView: view, isEnabled: true, hitTest: hitTest, simultaneousGestureRecognizerAllowance: allowance) // guess: isEnabled is not prefersActionSliderAlternative
            _lazyGlissCoordinator = coordinator
        }
    }

    // 0x10019a094
    func setUpTimeControl() {
        let control = MusicNPPlayerTimeControl()
        timeControl = control
        control.tintColor = MusicNPControlsColors.DAT_1014d2dc0
        control.isExclusiveTouch = true
        control.accessibilityIdentifier = "timeControl"
    }

    // 0x10019a094
    func setUpPlayingItemAudioTraitButton() {
        let button = MusicNPAudioTraitButton()
        playingItemAudioTraitButton = button
        button.tintColor = MusicNPControlsColors.DAT_1014d2dc0
        button.maximumContentSizeCategory = .extraExtraExtraLarge
        (controlsSetupSource as? MusicNPPlayingItemChangeSource)?.updatePlayingItemAudioTraitButton(_playingItemAudioTrait, controls: self)
        button.layer.masksToBounds = false
        button.layer.shadowColor = UIColor.white.cgColor
        button.layer.shadowOpacity = 0
        button.layer.shadowRadius = 0
        button.layer.shadowOffset = CGSize(width: 0, height: 0)
        button.accessibilityIdentifier = "playingItemAudioTraitButton"
        button.hitRectMinimumSize = CGSize(width: 0, height: 36.0)
        button.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.controlsSetupSource?.audioTraitButtonTapped(controls: self)
        }, for: .touchUpInside)
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001c655c
    func glissHitTestAllows(_ point: CGPoint) -> Bool {
        let titles = titlesStackView
        var allowed = view.convert(titles.frame, from: titles.superview)
        if (1...2).contains(mode), artworkView != nil {
            let whole = view.convert(view.frame, from: view.superview)
            allowed = CGRect(x: 0, y: whole.minY, width: view.frame.width, height: whole.height)
        }
        if allowed.contains(point) { return true }
        let time = timeControl.frame
        let excluded = CGRect(x: time.minX, y: time.minY, width: view.frame.width - time.minX, height: view.frame.height - time.minY)
            .inset(by: UIEdgeInsets(top: -10.0, left: 0, bottom: 0, right: 0))
        if excluded.contains(point) { return false }
        guard let delegate else { return true }
        let converted = view.convert(point, from: delegate.view)
        switch delegate.mode {
        case .queue(let data):
            return !data.containerView.frame.contains(converted)
        case .lyrics(let data):
            return !data.containerView.frame.contains(converted)
        case .regular:
            return true
        }
    }

    // 0x1001c6ad0
    func glissSimultaneousAllows(_ gesture: UIGestureRecognizer) -> Bool {
        if presentationController is UISheetPresentationController, let pan = gesture as? UIPanGestureRecognizer, let panView = pan.view, view.isDescendant(of: panView) {
            return false
        }
        return true
    }
}
