#if MCUI_NEEDS_NPVM
extension MCUI.CollapsedTabAccessoryViewController {
    // 0x1cdeb92a8
    func fn_1cdeb92a8(_ animated: Bool) {
        if !fn_1cdeea098() {                                    // 0x1cdeb9344
            MCUI.nowPlayingLogger.log(level: .default, "Not uninstalling mini player as it is not currently installed")   // 0x1cdeb9414..0x1cdeb94d8
            return
        }
        if let presentation = presentationViewModel, presentation.isMiniPlayerInstalled { // 0x1cdeb9358..0x1cdeb9368
            presentation.isMiniPlayerInstalled = false          // 0x1cdeb9384..0x1cdeb9410
        }
        miniPlayerContainer.fn_1ce1bdccc(animated)              // 0x1cdeb9508..0x1cdeb9518
    }

    // 0x1cdeea098
    func fn_1cdeea098() -> Bool {
        guard let presentation = presentationViewModel else { return false }   // 0x1cdeea0bc..0x1cdeea0c0
        return presentation.isMiniPlayerInstalled                              // 0x1cdeea130
    }
}

extension MCUI.NowPlayingViewController {
    // 0x1cdee1050
    func install_1cdee1050(animated: Bool) {
        let phase = nowPlayingController.viewModel.lifecycle.transitionPhase
        if phase == .expanded || phase == .collapsed {
            deferredMiniPlayerChange = nil
            collapsedVC!.fn_1cdebd9dc(animated)
        } else {
            // 0x1cdee1218
            deferredMiniPlayerChange = MCUI.DeferredMiniPlayerChange<Controller>(kind: .installation, animated: animated)
        }
    }

    // 0x1cdee0d48
    func fn_1cdee0d48(animated: Bool) {
        if isMiniPlayerInstalled {
            let phase = nowPlayingController.viewModel.lifecycle.transitionPhase
            if phase != .expanded && phase != .collapsed {
                MCUI.nowPlayingLogger.log(level: .default, "Deferring mini player uninstall until full window player transition completes")
                deferredMiniPlayerChange = MCUI.DeferredMiniPlayerChange<Controller>(kind: .uninstallation, animated: animated)
                return
            }
        }
        deferredMiniPlayerChange = nil
        collapsedVC!.fn_1cdeb92a8(animated)
    }
}
#endif
