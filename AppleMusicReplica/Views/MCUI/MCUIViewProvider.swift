import SwiftUI

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce2489dc
    struct ViewProvider<A, B: ViewLookup> {
        let ids: [A]
        let lookup: B
        // 0x1cdeea158
        @MainActor func view(for id: A) -> B.Lookup? where A: Equatable {
            guard let index = ids.firstIndex(of: id) else {
                #if DEBUG
                TouchLog.log("mcui lookup id=\(id) found=false ids=\(ids.count)")
                #endif
                return nil
            }
            #if DEBUG
            TouchLog.log("mcui lookup id=\(id) found=true index=\(index)")
            #endif
            return lookup.view(atIndex: index)
        }
    }
    // 0x1cdeb03b8
    @MainActor static func fn_1cdeb03b8<A: AnyObject, B: ViewLookup>(_ source: A, _ build: (NowPlayingViewProviderProxy<A, _ViewLookupTail>) -> NowPlayingViewProviderProxy<A, B>) -> ViewProvider<NowPlayingLookupID, B> {
        // 0x1cdeb0474, 0x1ee6b5180, 0x1cdecfc80
        let empty = ViewProvider<NowPlayingLookupID, _ViewLookupTail>(ids: [], lookup: _ViewLookupTail())
        // 0x1cdeb04ac
        let proxy = fn_1cdebfbdc(source, empty)
        // 0x1cdeb04c0
        let built = build(proxy)
        // 0x1cdeb0500, 0x1cdeb0c24
        return built.provider
    }
    // 0x1cdebfbdc, 0x1cdecf370, 0x1cdecf620
    static func fn_1cdebfbdc<A: AnyObject, B: ViewLookup>(_ source: A, _ provider: ViewProvider<NowPlayingLookupID, B>) -> NowPlayingViewProviderProxy<A, B> {
        NowPlayingViewProviderProxy(source: source, provider: provider)
    }
    // 0x1ce248a24, 0x1ce20ffe8
    struct _ViewLookupTail: ViewLookup {
        // 0x1ce13f3d4, 0x1ce248a88
        var storage: some View { EmptyView() }
        // 0x1ce13f3d8, 0x1ce248ab0
        func view(atIndex: Int) -> some View { EmptyView() }
    }
}

extension MCUI.ViewProvider where B == MCUI._ViewLookupTail {
    // 0x1ce1c7b54, 0x1ce13f3a8
    @MainActor static var empty: MCUI.ViewProvider<A, MCUI._ViewLookupTail> {
        MCUI.ViewProvider(ids: [], lookup: MCUI._ViewLookupTail())   // 0x1d013d990
    }
}
#endif
