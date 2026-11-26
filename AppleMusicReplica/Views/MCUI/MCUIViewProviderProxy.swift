#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce24ccd0
    struct NowPlayingViewProviderProxy<A, B: ViewLookup> {
        let source: A
        let provider: ViewProvider<NowPlayingLookupID, B>
    }
}
#endif
