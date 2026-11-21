#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce2489dc
    struct ViewProvider<A, B: ViewLookup> {
        let ids: [A]
        let lookup: B
        // 0x1cdeea158
        func view(for id: A) -> B.Lookup? where A: Equatable {
            guard let index = ids.firstIndex(of: id) else { return nil }
            return lookup.view(atIndex: index)
        }
    }
    // UNREAD 0x1cdeb03b8
    // UNREAD 0x1ce1c7b54
}
#endif
