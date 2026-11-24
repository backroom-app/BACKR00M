import SwiftUI

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce2489dc
    struct ViewProvider<A, B: ViewLookup> {
        let ids: [A]
        let lookup: B
        // 0x1cdeea158
        @MainActor func view(for id: A) -> B.Lookup? where A: Equatable {
            guard let index = ids.firstIndex(of: id) else { return nil }
            return lookup.view(atIndex: index)
        }
    }
    // 0x1cdeb03b8
    static func fn_1cdeb03b8<A, B: ViewLookup>(_ owner: AnyObject, _ a1: Any, _ a2: Any, _ a3: A, _ a4: B, _ a5: Any) -> Any {
        // 0x1cdeb0488
        let runtimeClass = unread_1cdecfc80()
        // UNREAD 0x1cdebfbdc
        unread_1cdebfbdc(owner, a3, runtimeClass)
        // 0x1cdeb04d4
        // 0x1cdeb0c24
        let witness = ViewProvider<A, B>.self
        // UNREAD 0x1cdeb03b8
        return unread_1cdeb03b8_tail(witness, a5)
    }
    // UNREAD 0x1cdecfc80
    static func unread_1cdecfc80() -> Any { fatalError("UNREAD 0x1cdecfc80") }
    // UNREAD 0x1cdebfbdc
    static func unread_1cdebfbdc(_ a: AnyObject, _ b: Any, _ c: Any) { fatalError("UNREAD 0x1cdebfbdc") }
    // UNREAD 0x1cdeb03b8
    static func unread_1cdeb03b8_tail(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdeb03b8") }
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
