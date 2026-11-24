#if MCUI_NEEDS_NPVM
extension MCUI {
    // 0x1ce23cf1c
    enum NowPlayingVideoEnablementChangeReason: Hashable {
        case unknown, userAction, playerExpanded, playerCollapsed, sceneForegrounded, sceneBackgrounded
    }

    // 0x1ce23cf38
    struct NowPlayingVideoMediaItem: @unchecked Sendable {
        var mediaID: String
        var isExternalPlaybackActive: Bool
        var updateEnabledStateHandler: (Bool, NowPlayingVideoEnablementChangeReason) -> Void
    }
}
#endif
