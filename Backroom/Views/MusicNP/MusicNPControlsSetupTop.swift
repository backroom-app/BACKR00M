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
            coordinator.install(on: titlesStackView)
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
