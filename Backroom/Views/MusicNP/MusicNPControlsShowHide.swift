import UIKit

@MainActor
protocol MusicNPControlsShowHideSource: AnyObject {
    func controlsHiddenFadeViews(controls: MusicNPMusicNowPlayingControlsViewController) -> [UIView]
    func controlsHiddenFade(hidden: Bool, views: [UIView], controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsHiddenMove(hidden: Bool, distance: CGFloat, views: [UIView], controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsHiddenLayout(controls: MusicNPMusicNowPlayingControlsViewController, spring: UISpringTimingParameters)
    func controlsHiddenSnap(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsHiddenStarted(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsViewWillDisappear(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsTraitValue(_ traits: UITraitCollection) -> Int
    func controlsTraitFlag(controls: MusicNPMusicNowPlayingControlsViewController) -> Bool
    func controlsTraitValueChanged(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsUpdateQueueModeBadge(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsRefreshAppearance(controls: MusicNPMusicNowPlayingControlsViewController)
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001b7c70
    func setControlsHidden(_ hidden: Bool, animated: Bool) {
        setControlsHidden(hidden, animated: animated, force: false)
    }

    // 0x1001b7cd0
    func setControlsHidden(_ hidden: Bool, animated: Bool, force: Bool) {
        if hidden == areControlsHidden && !force { return }
        areControlsHidden = hidden
        if hidden {
            controlsShowHideSource.controlsHiddenStarted(controls: self)
            if currentLayoutType == .regularExtended { return }
        }
        let views = controlsShowHideSource.controlsHiddenFadeViews(controls: self)
        let source: any MusicNPControlsShowHideSource = controlsShowHideSource
        var distance: CGFloat = 0
        if currentLayoutType != .compactExtended {
            distance = mainContainerView.bounds.maxY - timeControl.frame.maxY
        }
        if !animated {
            UIView.performWithoutAnimation {
                source.controlsHiddenFade(hidden: hidden, views: views, controls: self)
                source.controlsHiddenMove(hidden: hidden, distance: distance, views: views, controls: self)
                source.controlsHiddenSnap(controls: self)
            }
            return
        }
        let showSpring = UISpringTimingParameters(mass: 1, stiffness: 300, damping: 40, initialVelocity: .zero)
        let spring = hidden
            ? UISpringTimingParameters(mass: 1, stiffness: 986, damping: 62, initialVelocity: .zero)
            : showSpring
        let fade = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        fade.addAnimations { source.controlsHiddenFade(hidden: hidden, views: views, controls: self) }
        let move = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        move.addAnimations { source.controlsHiddenMove(hidden: hidden, distance: distance, views: views, controls: self) }
        let layout = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        layout.addAnimations { source.controlsHiddenLayout(controls: self, spring: showSpring) }
        fade.startAnimation()
        move.startAnimation()
        layout.startAnimation()
    }

    // 0x1001a1f68
    func controlsViewWillAppear(_ animated: Bool) {
        if presentedViewController == nil {
            grabberView.isHidden = presentingViewController == nil
        }
    }

    // 0x1001a238c
    func controlsViewWillDisappear(_ animated: Bool) {
        controlsShowHideSource.controlsViewWillDisappear(controls: self)
    }

    // 0x1001a82d8
    func controlsTraitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        let source: any MusicNPControlsShowHideSource = controlsShowHideSource
        var flag: Int
        if let previous = previousTraitCollection {
            if previous == traitCollection { return }
            if source.controlsTraitValue(previous) != source.controlsTraitValue(traitCollection) {
                source.controlsTraitValueChanged(controls: self)
            }
            flag = source.controlsTraitFlag(controls: self) ? 1 : 0
        } else {
            source.controlsTraitValueChanged(controls: self)
            flag = 2
        }
        let current = source.controlsTraitFlag(controls: self) ? 1 : 0
        if flag == 2 || ((current ^ flag) & 1) != 0 {
            source.controlsUpdateQueueModeBadge(controls: self)
            source.controlsRefreshAppearance(controls: self)
        }
    }

    // 0x1001ba8b4
    func controlsGestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let isTap = artworkTapGestureRecognizer != nil && artworkTapGestureRecognizer === gestureRecognizer
        let isPinch = videoPinchGestureRecognizer != nil && videoPinchGestureRecognizer === gestureRecognizer
        if !isTap && !isPinch { return true }
        guard let content = artworkView else { return false }
        let inner = content.artworkView
        let point = gestureRecognizer.location(in: inner)
        return inner.bounds.contains(point)
    }
}

extension MusicNPMusicNowPlayingControlsViewController: UIGestureRecognizerDelegate {
    // 0x1001ba9e4
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        controlsGestureRecognizerShouldBegin(gestureRecognizer)
    }
}
