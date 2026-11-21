#if MCUI_NEEDS_NPVM
extension MCUI.NowPlayingViewController {
    // 0x1ce1b4f9c
    func fn_1ce1b4f9c(_ value: UInt8) {
        let playerStyle = nowPlayingController.viewModel.presentation.playerStyle
        if value > 0xfd { return }
        if value & 0x80 == 0 {
            if playerStyle == .fullScreen { return }
            unread_1ce1b61e8(value & 1 == 1)
        } else {
            if playerStyle == .mini { return }
            unread_1ce1b8270(value & 1 == 1)
        }
    }

    // 0x1ce1b61e8
    func unread_1ce1b61e8(_ flag: Bool) {
        fatalError("UNREAD 0x1ce1b61e8")
    }

    // 0x1ce1b6a6c
    func fn_1ce1b6a6c(_ style: UIUserInterfaceStyle, _ mode: UInt8) {
        // 0x1ce1b6bb0
        if mode == 0 {
            // 0x1ce1b6c2c
            if let sheet = sheetPresentationController { sheet._setNonLargeBackground(UIColor.clear) }
            // 0x1ce1b6c7c
            if let sheet = sheetPresentationController { sheet._setLargeBackground(UIColor.clear) }
            // UNREAD 0x1ce1b6cc0
            fatalError("UNREAD 0x1ce1b6cc0")
        }
        // 0x1ce1b6bc0
        if mode == 1 {
            // UNREAD 0x1ce1b6bc4
            fatalError("UNREAD 0x1ce1b6bc4")
        }
        // UNREAD 0x1ce1b6de8
        fatalError("UNREAD 0x1ce1b6de8")
    }

    // 0x1ce1b8270
    func unread_1ce1b8270(_ flag: Bool) {
        fatalError("UNREAD 0x1ce1b8270")
    }
}
#endif
