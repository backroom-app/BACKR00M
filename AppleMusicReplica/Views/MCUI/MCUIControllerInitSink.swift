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
        preconditionFailure("UNREAD 0x1ce1b61e8")
    }

    // 0x1ce1b8270
    func unread_1ce1b8270(_ flag: Bool) {
        preconditionFailure("UNREAD 0x1ce1b8270")
    }
}
#endif
