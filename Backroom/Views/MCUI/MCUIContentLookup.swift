import SwiftUI
import UIKit
import Combine
import os

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce23d108, 0x1ce1f7620
    struct ContentLookupItem<A: Hashable, B: View>: Identifiable {
        let id: A   // 0x1cdfd2ca8
        let content: B   // 0x1cdfd2cd4
    }

    // 0x1ce23d150
    struct ContentLookup<A: Hashable, B: View> {
        let firstItemID: A?                                                                    // 0x1ce23d150
        let lookup: @MainActor (A) -> B   // 0x1ce23d150

        // 0x1cdfd5bb4
        @MainActor func fn_1cdfd5bb4(_ id: A) -> B { lookup(id) }   // 0x1cdfd5bd4
    }

    // 0x1ce23d198, 0x1ce1f7658
    struct ContentLookup1<A: Hashable, B: View>: View {
        let id: A   // 0x1ce23d198
        let item1: MCUI.ContentLookupItem<A, B>   // 0x1ce23d198

        // 0x1cdfd5be4
        @ViewBuilder var body: some View {
            if id == item1.id {   // 0x1cdfd5c2c
                item1.content   // 0x1cdfd5c9c
            }
        }
    }

    // 0x1ce23d1e0, 0x1ce1f76a8
    struct ContentLookup2<A: Hashable, B: View, C: View>: View {
        let id: A   // 0x1ce23d1e0
        let item1: MCUI.ContentLookupItem<A, B>   // 0x1ce23d1e0
        let item2: MCUI.ContentLookupItem<A, C>   // 0x1ce23d1e0

        // 0x1cdfd5d2c
        @ViewBuilder var body: some View {
            if item1.id == id {   // 0x1cdfd5eb4
                item1.content   // 0x1cdfd5f50
            } else if item2.id == id {   // 0x1cdfd5ef8
                item2.content   // 0x1cdfd5f50
            } else {
                EmptyView()   // 0x1cdfd5fa4
            }
        }
    }

    // 0x1ce23d234, 0x1ce1f76f8
    struct ContentLookup3<A: Hashable, B: View, C: View, D: View>: View {
        let id: A   // 0x1ce23d234
        let item1: MCUI.ContentLookupItem<A, B>   // 0x1ce23d234
        let item2: MCUI.ContentLookupItem<A, C>   // 0x1ce23d234
        let item3: MCUI.ContentLookupItem<A, D>   // 0x1ce23d234

        // 0x1cdfd5ff4
        @ViewBuilder var body: some View {
            if item1.id == id {   // 0x1cdfd6264
                item1.content   // 0x1cdfd62c0
            } else if item2.id == id {   // 0x1cdfd6320
                item2.content   // 0x1cdfd637c
            } else if item3.id == id {   // 0x1cdfd63dc
                item3.content   // 0x1cdfd6440
            } else {
                EmptyView()   // 0x1cdfd6484
            }
        }
    }

    // 0x1ce23d294, 0x1ce1f7748
    struct ContentLookup4<A: Hashable, B: View, C: View, D: View, E: View>: View {
        let id: A   // 0x1ce23d294
        let item1: MCUI.ContentLookupItem<A, B>   // 0x1ce23d294
        let item2: MCUI.ContentLookupItem<A, C>   // 0x1ce23d294
        let item3: MCUI.ContentLookupItem<A, D>   // 0x1ce23d294
        let item4: MCUI.ContentLookupItem<A, E>   // 0x1ce23d294

        // 0x1cdfd6514
        @ViewBuilder var body: some View {
            if item1.id == id {   // 0x1cdfd686c
                item1.content   // 0x1cdfd68c8
            } else if item2.id == id {   // 0x1cdfd691c
                item2.content   // 0x1cdfd6980
            } else if item3.id == id {   // 0x1cdfd6a78
                item3.content   // 0x1cdfd6ae0
            } else if item4.id == id {   // 0x1cdfd6b18
                item4.content   // 0x1cdfd6b80
            } else {
                EmptyView()   // 0x1cdfd6a2c
            }
        }
    }
}

extension MCUI.ContentLookup {
    // 0x1cdfd2dc0
    init() where B == EmptyView {
        self.firstItemID = nil   // 0x1cdfd2e14
        self.lookup = { _ in EmptyView() }   // 0x1cdfd2ea0, 0x1cdfd2ebc, 0x1cdecfed8
    }

    // 0x1cdfd2ee4
    init<C: View>(_ item1: MCUI.ContentLookupItem<A, C>) where B == MCUI.ContentLookup1<A, C> {
        self.firstItemID = item1.id   // 0x1cdfd2fec, 0x1cdfd300c
        let captured = MCUI.Unchecked(value: item1)   // 0x1cdfd3048
        self.lookup = { id in MCUI.ContentLookup1(id: id, item1: captured.value) }   // 0x1cdfd30d8, 0x1cdfd33c0, 0x1cdfd30fc, 0x1cdfd3494
    }

    // 0x1cdfd3568
    init<C: View, D: View>(_ item1: MCUI.ContentLookupItem<A, C>, _ item2: MCUI.ContentLookupItem<A, D>) where B == MCUI.ContentLookup2<A, C, D> {
        self.firstItemID = item1.id   // 0x1cdfd3714, 0x1cdfd3734
        let captured = MCUI.Unchecked(value: (item1, item2))   // 0x1cdfd37ac
        self.lookup = { id in MCUI.ContentLookup2(id: id, item1: captured.value.0, item2: captured.value.1) }   // 0x1cdfd3890, 0x1cdfd3e10
    }

    // 0x1cdfd3f48
    init<C: View, D: View, E: View>(_ item1: MCUI.ContentLookupItem<A, C>, _ item2: MCUI.ContentLookupItem<A, D>, _ item3: MCUI.ContentLookupItem<A, E>) where B == MCUI.ContentLookup3<A, C, D, E> {
        self.firstItemID = item1.id   // 0x1cdfd41bc, 0x1cdfd41e4
        let captured = MCUI.Unchecked(value: (item1, item2, item3))   // 0x1cdfd42b8
        self.lookup = { id in MCUI.ContentLookup3(id: id, item1: captured.value.0, item2: captured.value.1, item3: captured.value.2) }   // 0x1cdfd4404, 0x1cdfd4bb4
    }

    // 0x1cdfd4d3c
    init<C: View, D: View, E: View, F: View>(_ item1: MCUI.ContentLookupItem<A, C>, _ item2: MCUI.ContentLookupItem<A, D>, _ item3: MCUI.ContentLookupItem<A, E>, _ item4: MCUI.ContentLookupItem<A, F>) where B == MCUI.ContentLookup4<A, C, D, E, F> {
        self.firstItemID = item1.id   // 0x1cdfd5074, 0x1cdfd509c
        let captured = MCUI.Unchecked(value: (item1, item2, item3, item4))   // 0x1cdfd51d0
        self.lookup = { id in MCUI.ContentLookup4(id: id, item1: captured.value.0, item2: captured.value.1, item3: captured.value.2, item4: captured.value.3) }   // 0x1cdfd5370, 0x1cdfd59d4
    }
}
#endif
