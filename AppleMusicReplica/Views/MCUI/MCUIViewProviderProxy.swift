#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce24ccd0 (2 generic params: A, B; B is the ViewLookup type ViewProvider needs)
    struct NowPlayingViewProviderProxy<A, B: ViewLookup> {
        let source: A
        let provider: ViewProvider<NowPlayingLookupID, B>
    }
}
#endif
