#if MCUI_NEEDS_NPVM
extension MCUI.CollapsedTabAccessoryViewController {
    // 0x1cdeb92a8
    func unread_1cdeb92a8(_ animated: Bool) {
        if !unread_1cdeea098() {
            // UNREAD 0x1cdeb9414
            return
        }
        if let presentation = presentationViewModel, presentation.isMiniPlayerInstalled { // 0x1cdeb9358..0x1cdeb9368
            presentation.isMiniPlayerInstalled = false          // 0x1cdeb9384..0x1cdeb9410
        }
        miniPlayerContainer.unread_1ce1bdccc(animated)          // 0x1cdeb9508..0x1cdeb9518
    }

    // UNREAD 0x1cdeea098
    func unread_1cdeea098() -> Bool {
        preconditionFailure("UNREAD 0x1cdeea098")
    }
}

extension MCUI.NowPlayingViewController {
    // 0x1cdee1050
    func install_1cdee1050(animated: Bool) {
        let phase = nowPlayingController.viewModel.lifecycle.transitionPhase
        if phase == .expanded || phase == .collapsed {
            deferredMiniPlayerChange = nil
            collapsedVC!.unread_1cdebd9dc(animated)
        } else {
            // 0x1cdee1218
            deferredMiniPlayerChange = MCUI.DeferredMiniPlayerChange<Controller>(kind: .installation, animated: animated)
        }
    }

    // 0x1cdee0d48
    func uninstall_1cdee0d48(animated: Bool) {
        if isMiniPlayerInstalled {
            let phase = nowPlayingController.viewModel.lifecycle.transitionPhase
            if phase != .expanded && phase != .collapsed {
                // 0x1cdee0f38
                deferredMiniPlayerChange = MCUI.DeferredMiniPlayerChange<Controller>(kind: .uninstallation, animated: animated)
                return
            }
        }
        deferredMiniPlayerChange = nil
        collapsedVC!.unread_1cdeb92a8(animated)
    }
}
#endif
