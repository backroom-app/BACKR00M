// 0x1ce23a550, 0x1ce23a5e4, 0x1ce23a620
// 0x1ce23a58c
// 0x1ce23e3a4, 0x1ce23e3e0, 0x1ce23e464
// 0x1ce2405d4, 0x1ce240618, 0x1ce240610
// 0x1ce24074c
// 0x1ce24863c
// 0x1ce24cc0c, 0x1ce24cc28, 0x1ce24cc44, 0x1ce24cc60
// 0x1ce24c138
import SwiftUI
import Combine
import Observation
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI {
    // 0x1ce23e3a4
    // 0x1ce23c554
    // 0x1ce238ba0
    // 0x1ce23e0cc
    // 0x1ce23854c
    // 0x1cdedd84c, 0x1cdebdff0, 0x1cdebf460, 0x1cdedd86c
    // 0x1cdebec60, 0x1cdebf460
    // 0x1cdebecc4
    // 0x1cdff6d20
    static func fn_1cdff6d20(_ context: Any) -> Any {
        let firstPair = unread_1cdff6d20_offset10(context)
        let secondPair = unread_1cdff6d20_offset20(context)
        return fn_1cdff321c(secondPair.0, secondPair.1, firstPair.0, firstPair.1)
    }
    // UNREAD 0x1cdff6d20
    static func unread_1cdff6d20_offset10(_ context: Any) -> (Any, Any) { fatalError("UNREAD 0x1cdff6d20") }
    // UNREAD 0x1cdff6d20
    static func unread_1cdff6d20_offset20(_ context: Any) -> (Any, Any) { fatalError("UNREAD 0x1cdff6d20") }
    // 0x1cdff321c
    static func fn_1cdff321c(_ a: Any, _ b: Any, _ c: Any, _ d: Any) -> Any {
        // 0x1cdedd630
        let controlA = unread_1cdedd630(c, d)
        // 0x1cdec63ac
        let controlB = unread_1cdec63ac(c, d)
        // 0x1cdee0590
        // 0x1cdec6038
        // 0x1d0148ba0
        // 0x1cdedff2c
        // 0x1d013e280
        // 0x1cdeb0ba8
        // 0x1d014a620
        // 0x1d013fe00
        // 0x1cdeb2e54
        let layoutValue = unread_1cdff321c_field10(a)
        let layoutInstalled = unread_1cdff321c_field18(a)
        let layoutTag = fn_1cdeb2e54(layoutValue, layoutInstalled)
        if unread_1cdff321c_selectsLeading(layoutTag) {
            // 0x1cdff382c
            return fn_1cdff382c(layoutTag, controlA, controlB)
        }
        // 0x1cdff3998
        return fn_1cdff3998(unread_1cdff321c_centerBuffer(), 1)
    }
    // UNREAD 0x1cdff321c
    static func unread_1cdff321c_field10(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff321c") }
    // UNREAD 0x1cdff321c
    static func unread_1cdff321c_field18(_ context: Any) -> Bool { fatalError("UNREAD 0x1cdff321c") }
    // UNREAD 0x1cdff321c
    static func unread_1cdff321c_selectsLeading(_ layout: Any) -> Bool { fatalError("UNREAD 0x1cdff321c") }
    // UNREAD 0x1cdff321c
    static func unread_1cdff321c_centerBuffer() -> Any { fatalError("UNREAD 0x1cdff321c") }
    // UNREAD 0x1cdeb3038
    static func fn_1cdeb3038<Value>(_ value: Value, _ isInstalled: Bool, _ typeName: String) -> Value {
        if isInstalled {
            return value
        }
        unread_1cdeb3038_warning(typeName)
        return unread_1cdeb3038_default(value)
    }
    // UNREAD 0x1cdeb3038
    static func unread_1cdeb3038_warning(_ typeName: String) { fatalError("UNREAD 0x1cdeb3038") }
    // UNREAD 0x1cdeb3038
    static func unread_1cdeb3038_default<Value>(_ value: Value) -> Value { fatalError("UNREAD 0x1cdeb3038") }
    // 0x1cdeb2e54
    static func fn_1cdeb2e54<Value>(_ value: Value, _ isInstalled: Bool) -> Value {
        fn_1cdeb3038(value, isInstalled, "Optional<Layout>")
    }
    // UNREAD 0x1cdedd630
    static func unread_1cdedd630(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdedd630") }
    // 0x1cdec63ac
    static func unread_1cdec63ac(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdec63ac") }
    // 0x1cdff382c
    static func fn_1cdff382c(_ layoutTag: Any, _ a: Any, _ b: Any) -> Any {
        let context = unread_1cdff382c_context()
        let metadataX26 = unread_1cdff382c_metadataX26()
        let stateX20 = unread_1cdff382c_field0x130(context)
        // 0x1cdebdf88
        let (slot1f8, slot200) = unread_1cdebdf88(stateX20, metadataX26)
        // 0x1ce1f9a40
        let keyPath208 = unread_1ce1f9a40()
        let flag210 = false
        // 0x1ce1f9d18
        let keyPathD18 = unread_1ce1f9d18()
        // 0x1cdee8cd0
        let value21 = unread_1cdee8cd0(keyPathD18, stateX20, metadataX26)
        // 0x1cdff3874
        // 0x1cdff3888
        let metadataX8 = unread_1cdff382c_field0x8(context)
        // 0x1cdff3890
        // 0x1cdff3898
        // 0x1cdff38a0
        let metadataX25 = unread_1cdff382c_metadataX25()
        // 0x1d014ba30
        let value28 = unread_1d014ba30(value21, metadataX8, metadataX25)
        // 0x1cdff38cc
        _ = unread_1cdff38cc(value21, metadataX25)
        // 0x1cdff38d0
        // 0x1cdff38dc
        // 0x1cdeb48f4
        unread_1cdeb48f4(keyPath208, flag210)
        // 0x1ce1f9d58
        let keyPathD58 = unread_1ce1f9d58()
        // 0x1cdff3934
        let metadataX10 = unread_1cdff382c_field0x10(context)
        // 0x1cdec6058
        let contentX22 = unread_1cdec6058(keyPathD58, metadataX10)
        // 0x1cdff3958
        // 0x1cdff3970
        _ = unread_1cdff3970(value28, metadataX10)
        // 0x1cdff3974
        // 0x1cdff3994
        return fn_1cdff3998(contentX22, 0)
    }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c_context() -> Any { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c_metadataX26() -> Any { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c_metadataX25() -> Any { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c_field0x130(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c_field0x8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdff382c
    static func unread_1cdff382c_field0x10(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff382c") }
    // UNREAD 0x1cdebdf88
    static func unread_1cdebdf88(_ a: Any, _ b: Any) -> (Any, Bool) { fatalError("UNREAD 0x1cdebdf88") }
    // UNREAD 0x1ce1f9a40
    static func unread_1ce1f9a40() -> Any { fatalError("UNREAD 0x1ce1f9a40") }
    // UNREAD 0x1ce1f9d18
    static func unread_1ce1f9d18() -> Any { fatalError("UNREAD 0x1ce1f9d18") }
    // UNREAD 0x1ce1f9d58
    static func unread_1ce1f9d58() -> Any { fatalError("UNREAD 0x1ce1f9d58") }
    // UNREAD 0x1cdee8cd0
    static func unread_1cdee8cd0(_ keyPath: Any, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdee8cd0") }
    // UNREAD 0x1d014ba30
    static func unread_1d014ba30(_ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1d014ba30") }
    // UNREAD 0x1cdff38cc
    static func unread_1cdff38cc(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff38cc") }
    // UNREAD 0x1cdeb48f4
    static func unread_1cdeb48f4(_ a: Any, _ b: Any) { fatalError("UNREAD 0x1cdeb48f4") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdff3970
    static func unread_1cdff3970(_ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3970") }
    // 0x1cdff3998
    static func fn_1cdff3998(_ a: Any, _ b: Any) -> Any {
        let context = unread_1cdff3998_context()
        // UNREAD 0x1cdff3998
        _ = unread_1cdff3998_indirect(a, b, 1)
        let stateBox = unread_1cdff3998_field0xe0(context)
        let objectB = unread_1cdff3998_field0x130(context)
        let metadataC = unread_1cdff3998_metadataC()
        // 0x1cded78c8
        let stateSnapshot = unread_1cded78c8(stateBox.0, stateBox.1, objectB, metadataC)
        // 0x1cdff39c4
        let value21 = unread_1cdff3998_witness0x28(metadataC, objectB)
        // 0x1d0140210
        let value20 = unread_1cdff3998_field0x58(value21)
        // 0x1cdebfe34
        let centerView = fn_1cdebfe34(value20)
        // 0x1d014a7a0
        let leadingEdges = Edge.Set.leading
        let objectD = unread_1cdff3998_field0x70(context)
        let valueE = unread_1cdff3998_field0x20(objectD)
        let metadata25 = unread_1cdff3998_field0x40(context)
        // 0x1d014ba00
        let leadingPadded = unread_1cdff3998_padding(centerView, leadingEdges, valueE, metadata25)
        let field218 = unread_1cdff3998_field0x218(context)
        let field220 = unread_1cdff3998_field0x220(context)
        let field228 = unread_1cdff3998_field0x228(context)
        let field230 = unread_1cdff3998_field0x230(context)
        // 0x1cdeb48f4
        _ = unread_1cdeb48f4(field218, field220)
        _ = unread_1cdeb48f4(field228, field230)
        // 0x1d014a7c0
        let trailingEdges = Edge.Set.trailing
        let field28 = unread_1cdff3998_field0x28(objectD)
        let field68 = unread_1cdff3998_field0x68(context)
        let trailingPadded = unread_1cdff3998_padding(leadingPadded, trailingEdges, field28, field68)
        // 0x1cdff3afc
        unread_1cdff3998_store0x18(context, metadataC)
        let field190 = unread_1cdff3998_field0x190(context)
        let metadataD = unread_1cdff3998_field0x198(context)
        let field1a8 = unread_1cdff3998_field0x1a8(context)
        let field1b8 = unread_1cdff3998_field0x1b8(context)
        let field1b0 = unread_1cdff3998_field0x1b0(context)
        let field1c0 = unread_1cdff3998_field0x1c0(context)
        // 0x1cdeb48f4
        _ = unread_1cdeb48f4(field1a8, field1b0)
        _ = unread_1cdeb48f4(field1b8, field1c0)
        // 0x1ce1f9d18
        let hoverKey = unread_1ce1f9d18()
        let field30 = unread_1cdff3998_field0x30(context)
        // 0x1cdee8cd0
        let lazyState = unread_1cdee8cd0(field30, field68, metadataC)
        unread_1cdff3998_store0x168(context)
        let field78 = unread_1cdff3998_field0x78(context)
        let field48 = unread_1cdff3998_field0x48(context)
        let field20Ctx = unread_1cdff3998_field0x20(context)
        // 0x1d014ba30
        let modified = unread_1cdff3998_modifier(field48, field30, field78, field20Ctx)
        let field28Ctx = unread_1cdff3998_field0x28(context)
        let closureCtx = unread_1cdff3998_closure0x8(field28Ctx)
        unread_1cdff3998_store0xe0(context, closureCtx)
        // 0x1cdff3ba8
        unread_1cdff3998_closureCall(closureCtx, field30, field20Ctx)
        // 0x1cdff3bc4
        // 0x1cdff3bc8
        // 0x1cdff3bd4
        // 0x1cdff3bd8
        // 0x1ce217668
        // 0x1d013fe10
        // 0x1d013fe10
        let ctx80 = unread_1cdff3998_field0x80(context)
        let ctx58 = unread_1cdff3998_field0x58Ctx(context)
        // 0x1d016ce70
        let priorityA = unread_1cdff3998_layoutPriority(ctx80, 1.0, ctx58)
        let ctx50 = unread_1cdff3998_field0x50(context)
        // 0x1cdff3c48
        _ = unread_1cdff3998_witnessCall0x50(ctx50, objectB, ctx80)
        let fallbackPair = unread_1cdebcc50(unread_1e790c830(), unread_1e790c828(), unread_1ce1f1230(), unread_1e0108e00())
        // 0x1d013fe10
        let ctx88 = unread_1cdff3998_field0x88(context)
        let ctx100 = unread_1cdff3998_field0x100(context)
        let ctx60 = unread_1cdff3998_field0x60(context)
        // 0x1d0178180
        let sortA = unread_1cdff3998_accessibilitySortPriority(ctx88, 2.0, ctx100)
        // 0x1cdff3ccc
        _ = unread_1cdff3998_witnessCall0x60(ctx58, ctx88, ctx60)
        let ctx130 = unread_1cdff3998_field0x130(context)
        let metadataCtx18 = unread_1cdff3998_field0x18(context)
        // 0x1cdebdf88
        let (ctx1f8, ctx200) = unread_1cdebdf88(ctx130, metadataCtx18)
        // 0x1ce1f9a40
        let ctx208 = unread_1ce1f9a40()
        let ctx210 = false
        // 0x1ce1f9d18
        let hoverKey2 = unread_1ce1f9d18()
        // 0x1cdee8cd0
        _ = unread_1cdee8cd0(field30, ctx130, metadataCtx18)
        // 0x1ce1fa088
        // 0x1d013fe10
        let ctx98 = unread_1cdff3998_field0x98(context)
        let ctx90 = unread_1cdff3998_field0x90(context)
        // 0x1d014ba30
        let modified2 = unread_1cdff3998_modifier2(ctx90, field30, ctx98, valueE)
        let ctx0xe0 = unread_1cdff3998_field0xe0Closure(context)
        // 0x1cdff3d7c
        unread_1cdff3998_closureCall(ctx0xe0, field30, valueE)
        _ = unread_1cdeb48f4(ctx208, ctx210)
        // 0x1ce1f9d78
        let excludeKey = unread_1ce1f9d78()
        // 0x1d013fe10
        let ctx78 = unread_1cdff3998_field0x78(context)
        let ctxA8 = unread_1cdff3998_field0xa8(context)
        let ctx118 = unread_1cdff3998_field0x118(context)
        // 0x1cdec6058
        let geometryResult = fn_1cdec6058(excludeKey, ctxA8, ctx90, ctx118)
        // 0x1d013ff50
        let ctxA0 = unread_1cdff3998_field0xa0(context)
        _ = unread_1cdff3998_witnessCall0xa0(ctx90, ctxA8, ctxA0)
        let ctxE8 = unread_1cdff3998_field0xe8(context)
        let ctxF0 = unread_1cdff3998_field0xf0(context)
        _ = unread_1cdff3998_witnessCallE8(ctxE8, unread_1cdff3998_field0xd8(context), unread_1cdff3998_field0x128(context), ctxF0)
        let ctx108 = unread_1cdff3998_field0x108(context)
        let ctxE0new = unread_1cdff3998_field0x108Closure(ctx108)
        unread_1cdff3998_store0xe0(context, ctxE0new)
        let ctxF8 = unread_1cdff3998_field0xf8(context)
        let ctx120 = unread_1cdff3998_field0x120(context)
        let ctx100b = unread_1cdff3998_field0x100(context)
        // 0x1cdff3e54
        _ = unread_1cdff3998_closureCallE0a(ctxE0new, ctxF8, ctx100b, ctx120)
        let ctxC0 = unread_1cdff3998_field0xc0(context)
        let ctxC0plus10 = unread_1cdff3998_closure0x10(ctxC0)
        // 0x1cdff3e5c
        unread_1cdff3998_store0x130(context, ctxC0plus10)
        let ctx110 = unread_1cdff3998_field0x110(context)
        let ctxC8 = unread_1cdff3998_field0xc8(context)
        // 0x1cdff3e80
        _ = unread_1cdff3998_closureCall130(ctxC0plus10, ctx110, unread_1cdff3998_field0x118(context), ctxC8)
        let ctxB0 = unread_1cdff3998_field0xb0(context)
        let ctx128 = unread_1cdff3998_field0x128(context)
        // 0x1cdff3e9c
        _ = unread_1cdff3998_witnessCallB0(ctxB0, ctxE8, ctx128)
        unread_1cdff3998_store0x1f8(context, ctxB0)
        let ctxB8 = unread_1cdff3998_field0xb8(context)
        // 0x1cdff3eac
        let fieldAddr30 = unread_1cdff3998_fieldAddress(ctxB0, unread_1cdff3998_fieldOffset(ctxB8, 0x30))
        // 0x1cdff3ed0
        _ = unread_1cdff3998_closureCallE0b(ctxE0new, fieldAddr30, ctxF8, ctx120)
        unread_1cdff3998_store0x200(context, fieldAddr30)
        // 0x1cdff3edc
        let fieldAddr40 = unread_1cdff3998_fieldAddress(ctxB0, unread_1cdff3998_fieldOffset(ctxB8, 0x40))
        // 0x1cdff3efc
        _ = unread_1cdff3998_closureCall130(ctxC0plus10, fieldAddr40, ctx110, ctxC8)
        unread_1cdff3998_store0x208(context, fieldAddr40)
        unread_1cdff3998_store0x188(context, ctx128, ctx120)
        unread_1cdff3998_store0x198(context, ctxC8)
        // 0x1cdec023c
        _ = unread_1cdec023c(ctxB0, 3, (ctx128, ctx120), unread_1cdff3998_field0xd0(context))
        // 0x1cdff3f24
        let ctxC0plus8 = unread_1cdff3998_closure0x8(ctxC0)
        _ = unread_1cdff3998_closureCallC0(ctxC0plus8, ctx110, ctxC8)
        let ctx108plus8 = unread_1cdff3998_closure0x8(unread_1cdff3998_field0x108(context))
        _ = unread_1cdff3998_closureCall108(ctx108plus8, ctxF8, ctx120)
        let ctxF0plus8 = unread_1cdff3998_closure0x8(ctxF0)
        _ = unread_1cdff3998_closureCallF0(ctxF0plus8, ctxE8, ctx128)
        _ = unread_1cdff3998_closureCallC0(ctxC0plus8, unread_1cdff3998_field0x118(context), ctxC8)
        _ = unread_1cdff3998_closureCall108(ctx108plus8, ctx100b, ctx120)
        return unread_1cdff3998_closureCallD8(ctxF0plus8, unread_1cdff3998_field0xd8(context), ctx128)
    }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_context() -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_indirect(_ a: Any, _ b: Any, _ flag: Int) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0xe0(_ context: Any) -> (Any, UInt8) { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x130(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_metadataC() -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_witness0x28(_ metadata: Any, _ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x58(_ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x70(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x20(_ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x40(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_padding(_ view: Any, _ edges: Edge.Set, _ length: Any, _ metadata: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x218(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x220(_ context: Any) -> UInt8 { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x228(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x230(_ context: Any) -> UInt8 { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_field0x28(_ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cdff3998
    static func unread_1cdff3998_store0x18(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x190(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x198(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x1a8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x1b8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x1b0(_ context: Any) -> UInt8 { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x1c0(_ context: Any) -> UInt8 { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x30(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x168(_ context: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x78(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x48(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_modifier(_ resultStorage: Any, _ view: Any, _ metadata: Any, _ modifier: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xe0Closure(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCall(_ closure: Any, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x68(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x80(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x58Ctx(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_layoutPriority(_ view: Any, _ value: Double, _ resultStorage: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x50(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_witnessCall0x50(_ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x88(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x100(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x60(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_accessibilitySortPriority(_ view: Any, _ value: Double, _ resultStorage: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_witnessCall0x60(_ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x18(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x98(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x90(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_modifier2(_ resultStorage: Any, _ view: Any, _ metadata: Any, _ modifier: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xa8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x118(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xa0(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_witnessCall0xa0(_ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xe8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xf0(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xd8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x128(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_witnessCallE8(_ a: Any, _ b: Any, _ c: Any, _ d: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x108(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x108Closure(_ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xf8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x120(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xc0(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closure0x10(_ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x130(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0x110(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xc8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCall130(_ closure: Any, _ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xb0(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_witnessCallB0(_ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x1f8(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xb8(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_fieldAddress(_ base: Any, _ offset: Int) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_fieldOffset(_ metadata: Any, _ offset: Int) -> Int { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCallE0a(_ closure: Any, _ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCallE0b(_ closure: Any, _ a: Any, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x200(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x208(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x188(_ context: Any, _ a: Any, _ b: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0x198(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_field0xd0(_ context: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closure0x8(_ value: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCallC0(_ closure: Any, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCall108(_ closure: Any, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCallF0(_ closure: Any, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_closureCallD8(_ closure: Any, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdff3998") }
    static func unread_1cdff3998_store0xe0(_ context: Any, _ value: Any) { fatalError("UNREAD 0x1cdff3998") }
    // UNREAD 0x1cded78c8
    static func unread_1cded78c8(_ a: Any, _ b: UInt8, _ c: Any, _ d: Any) -> Any { fatalError("UNREAD 0x1cded78c8") }
    // 0x1cdebfe34
    static func fn_1cdebfe34(_ value20: Any) -> Any {
        // 0x1cded00f8
        let metadata21 = fn_1cded00f8().0
        // 0x1cdeb0cdc
        let witness2 = unread_1cdebfe34_observedObjectWitness(metadata21)
        // 0x1d0148850
        let observedObject = unread_1d0148850(value20, metadata21, witness2)
        // 0x1cdeee720
        let metadata20 = unread_1cdeee720()
        // 0x1cdeb0cdc
        let witness20 = unread_1cdebfe34_environmentWitness(metadata20)
        // 0x1d0148150
        let environment = unread_1d0148150(metadata20, metadata20, witness20)
        // 0x1ce1f9a40
        let keyPath20 = \EnvironmentValues.layout   // 0x1ce1f9a40
        // 0x1ce1f9d98
        let keyPath30 = unread_1cdebfe34_keyPath0xd98()
        return (observedObject.0, observedObject.1, environment, (keyPath20, false), (keyPath30, false))
    }
    // 0x1cded00f8
    static func fn_1cded00f8() -> (Any, Int) {
        // 0x1cded00f8
        let selfClass = unread_1cded00f8_classSelf()
        return (selfClass, 0)
    }
    // UNREAD 0x1cded00f8
    static func unread_1cded00f8_classSelf() -> Any { fatalError("UNREAD 0x1cded00f8") }
    static func unread_1cdebfe34_observedObjectWitness(_ metadata: Any) -> Any { fatalError("UNREAD 0x1cdeb0cdc") }
    static func unread_1cdebfe34_environmentWitness(_ metadata: Any) -> Any { fatalError("UNREAD 0x1cdeb0cdc") }
    static func unread_1cdeee720() -> Any { fatalError("UNREAD 0x1cdeee720") }
    static func unread_1d0148850(_ value: Any, _ metadata: Any, _ witness: Any) -> (Any, Any) { fatalError("UNREAD 0x1d0148850") }
    static func unread_1d0148150(_ metadata: Any, _ metadata2: Any, _ witness: Any) -> (Any, Bool) { fatalError("UNREAD 0x1d0148150") }
    static func unread_1cdebfe34_keyPath0xd98() -> Any { fatalError("UNREAD 0x1ce1f9d98") }
    // UNREAD 0x1cdec6058
    // 0x1cdec6058
    static func fn_1cdec6058(_ a: Any, _ b: Any, _ c: Any, _ d: Any) -> Any {
        // 0x1cdeb0b54
        let metadataM1 = unread_1cdec6058_metadataM1()
        let bufferM1 = unread_1cdec6058_buffer(metadataM1)
        // 0x1cdeb0b54
        let metadataM2 = unread_1cdec6058_metadataM2()
        let bufferM2 = unread_1cdec6058_buffer(metadataM2)
        // 0x1cdec6038
        let metadataX27 = unread_1cdec6058_metadataX27()
        let viewStorage = unread_1cdec6058_buffer(metadataX27)
        unread_1cdec6058_storeValue(viewStorage, a)
        // 0x1cdee1afc
        let witnessSetup = unread_1cdec6058_witnessSetup()
        // 0x1cdeefb1c
        let witnessTable = unread_1cdec6058_witnessTable()
        // 0x1d0148150
        let environment = unread_1d0148150(witnessSetup, witnessSetup, witnessTable)
        unread_1cdec6058_storeEnvironment(viewStorage, environment)
        let fieldOffsetX27 = unread_1cdec6058_field0x18(metadataX27)
        unread_1cdec6058_clearWithFlag(bufferM2)
        let wordX21 = unread_1cdec6058_globalWord()
        unread_1cdec6058_vwtCall0x68(bufferM2, wordX21, metadataM2)
        let fieldOffsetM1 = unread_1cdec6058_field0x30(metadataM1)
        let fieldX20 = unread_1cdec6058_address(bufferM1, fieldOffsetM1)
        unread_1cdec6058_vwtCall0x20(bufferM1, bufferM2, metadataM2)
        unread_1cdec6058_zeroWord(fieldX20)
        // 0x1cdeb0b54
        let metadataM3 = unread_1cdec6058_metadataM3()
        unread_1cdec6058_sizeMustMatch(metadataM1, metadataM3)
        let fieldX27 = unread_1cdec6058_address(viewStorage, fieldOffsetX27)
        fn_1ce185eac(bufferM1, fieldX27)
        _ = fn_1cdebd834(bufferM1, unread_1cdec6058_cell0x1e790c318(), unread_1cdec6058_descriptor0x1ce215050())
        unread_1cdec6058_clearWithFlag(bufferM2)
        unread_1cdec6058_vwtCall0x68(bufferM2, wordX21, metadataM2)
        let fieldX21 = unread_1cdec6058_address(bufferM1, unread_1cdec6058_field0x30(metadataM1))
        unread_1cdec6058_vwtCall0x20(bufferM1, bufferM2, metadataM2)
        unread_1cdec6058_zeroWord(fieldX21)
        fn_1ce185eac(bufferM1, fieldX27)
        _ = fn_1cdebd834(bufferM1, unread_1cdec6058_cell0x1e790c318(), unread_1cdec6058_descriptor0x1ce215050())
        // 0x1d014ba30
        let result = unread_1cdec6058_modifier(viewStorage, b, metadataX27, c, d)
        // 0x1cdee766c
        return result
    }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_metadataM1() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_metadataM2() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_metadataM3() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_metadataX27() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_buffer(_ metadata: Any) -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_witnessSetup() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_witnessTable() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_storeValue(_ storage: Any, _ value: Any) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_storeEnvironment(_ storage: Any, _ environment: (Any, Bool)) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_clearWithFlag(_ buffer: Any) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_globalWord() -> UInt32 { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_vwtCall0x68(_ dst: Any, _ word: UInt32, _ metadata: Any) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_vwtCall0x20(_ dst: Any, _ src: Any, _ metadata: Any) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_field0x30(_ metadata: Any) -> Int { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_field0x18(_ metadata: Any) -> Int { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_address(_ base: Any, _ offset: Int) -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_zeroWord(_ address: Any) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_sizeMustMatch(_ a: Any, _ b: Any) { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_cell0x1e790c318() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_descriptor0x1ce215050() -> Any { fatalError("UNREAD 0x1cdec6058") }
    // UNREAD 0x1cdec6058
    static func unread_1cdec6058_modifier(_ view: Any, _ modifier: Any, _ metadata: Any, _ c: Any, _ d: Any) -> Any { fatalError("UNREAD 0x1cdec6058") }
    // 0x1ce185eac
    static func fn_1ce185eac(_ dst: Any, _ src: Any) {
        // 0x1cdeb0b54
        let metadata = unread_1ce185eac_metadata()
        unread_1ce185eac_initializeWithCopy(dst, src, metadata)
    }
    // UNREAD 0x1ce185eac
    static func unread_1ce185eac_metadata() -> Any { fatalError("UNREAD 0x1ce185eac") }
    // UNREAD 0x1ce185eac
    static func unread_1ce185eac_initializeWithCopy(_ dst: Any, _ src: Any, _ metadata: Any) { fatalError("UNREAD 0x1ce185eac") }
    // UNREAD 0x1cdebcc50
    static func unread_1cdebcc50(_ a: Any, _ b: Any, _ c: Any, _ d: Any) -> Any { fatalError("UNREAD 0x1cdebcc50") }
    // UNREAD 0x1cdec023c
    static func unread_1cdec023c(_ view: Any, _ tag: Int, _ pair: (Any, Any), _ resultStorage: Any) -> Any { fatalError("UNREAD 0x1cdec023c") }
    // UNREAD 0x1ce1f9d78
    static func unread_1ce1f9d78() -> Any { fatalError("UNREAD 0x1ce1f9d78") }
    // UNREAD 0x1ce1f1230
    static func unread_1ce1f1230() -> Any { fatalError("UNREAD 0x1ce1f1230") }
    // UNREAD 0x1e790c828
    static func unread_1e790c828() -> Any { fatalError("UNREAD 0x1e790c828") }
    // UNREAD 0x1e790c830
    static func unread_1e790c830() -> Any { fatalError("UNREAD 0x1e790c830") }
    // UNREAD 0x1e0108e00
    static func unread_1e0108e00() -> Any { fatalError("UNREAD 0x1e0108e00") }
    // 0x1cdff3b40
    static func fn_1cdff321c_p3(
        _ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any, _ f: Any, _ g: Any, _ h: Any,
        _ i: Any, _ j: Any, _ k: Any, _ l: Any, _ m: Any, _ n: Any, _ o: Any, _ p: Any,
        _ q: Any, _ r: Any, _ s: Any, _ t: Any, _ u: Any, _ v: Any, _ w: Any, _ x: Any,
        _ y: Any, _ z: Any, _ aa: Any, _ ab: Any, _ ac: Any, _ ad: Any, _ ae: Any, _ af: Any,
        _ ag: Any
    ) -> AnyView {
        unread_1cdff3b40(a, b, c, d, e, f, g, h, i, j, k, l, m, n, o, p, q, r, s, t, u, v, w, x, y, z, aa, ab, ac, ad, ae, af, ag)
        // 0x1cdff3ea4
        let child1 = unread_1cdff3ea4(p, q, 0x30)
        // 0x1cdff3edc
        let child2 = unread_1cdff3ea4(p, q, 0x40)
        return unread_1cdec023c([p, child1, child2], [ab, aa, r])
    }
    // UNREAD 0x1cdff3b40
    static func unread_1cdff3b40(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any, _ f: Any, _ g: Any, _ h: Any, _ i: Any, _ j: Any, _ k: Any, _ l: Any, _ m: Any, _ n: Any, _ o: Any, _ p: Any, _ q: Any, _ r: Any, _ s: Any, _ t: Any, _ u: Any, _ v: Any, _ w: Any, _ x: Any, _ y: Any, _ z: Any, _ aa: Any, _ ab: Any, _ ac: Any, _ ad: Any, _ ae: Any, _ af: Any, _ ag: Any) { fatalError("UNREAD 0x1cdff3b40") }
    // UNREAD 0x1cdff3ea4
    static func unread_1cdff3ea4(_ base: Any, _ metadata: Any, _ offset: Int) -> Any { fatalError("UNREAD 0x1cdff3ea4") }
    // 0x1cdff321c
    static func fn_1cdff321c_p1<A, B>(_ a: A.Type, _ b: B.Type) {
        // 0x1cdedd630, 0x1cdec63ac, 0x1d0148ba0, 0x1cdec6038, 0x1d013e280
        // 0x1cdee0590, 0x1cdeb0ba8, 0x1d014a620, 0x1cdedff2c, 0x1d013fe00
    }
    // 0x1cdff321c
    static func fn_1cdff321c_p2<Center: View>(_ center: Center, _ specs: NowPlayingMiniPlayerSpecs) -> some View {
        // 0x1cdff3a04, 0x1cdff3a54
        let leadingPadded = center.padding(.leading, specs.centerViewLeadingPadding)
        // 0x1cdff3a90, 0x1cdff3af0
        return leadingPadded.padding(.trailing, specs.centerViewTrailingPadding)
    }
    // 0x1cdebed10, 0x1cdebed2c
    // 0x1cdebed4c, 0x1cdebed6c
    //     .frame(width: wp[CGSize keypath 0x1ce1f9c98].width (+0x50), height: .height (+0x58), alignment: .center)   // 0x1cdebee68..0x1cdebee9c
    // 0x1ce1f9c98, 0x1cdebf4d4
    // UNREAD 0x1cdebeecc, 0x1cdebeef4
    // 0x1cdedce74
    func fn_1cdedce74(_ controller: Any, _ value: Any) -> Any {
        // 0x1cdedf15c
        let viewMetadata = unread_1cdee01b4(0, controller, value) // 0x1cdee01b4
        let rootController = unread_1cdebdf88(controller, value) // UNREAD 0x1cdebdf88
        let objectMetadata = unread_1cded8670(0, controller, value) // 0x1cded8670
        // 0x1d013fe10
        let environmentObject = unread_1d0148f80(objectMetadata) // 0x1d0148f80
        return unread_1cdedce74_fields(viewMetadata, rootController, environmentObject) // UNREAD 0x1cdedce74
    }
    // 0x1cdee01b4
    func unread_1cdee01b4(_ tag: Int, _ controller: Any, _ value: Any) -> Any { fatalError("UNREAD 0x1cdee01b4") }
#if MCUI_NEEDS_MCUI
    // 0x1cdebdf88
    func fn_1cdebdf88<A: NowPlayingController>(_: A.Type) -> Environment<NowPlayingControllerContainer<A>> {
        Environment(NowPlayingControllerContainer<A>.self)
    }
#endif
    // UNREAD 0x1cdebdf88
    func unread_1cdebdf88(_ controller: Any, _ value: Any) -> (Any, Bool) { fatalError("UNREAD 0x1cdebdf88") }
    // 0x1cded8670
    func unread_1cded8670(_ tag: Int, _ controller: Any, _ value: Any) -> Any { fatalError("UNREAD 0x1cded8670") }
    // 0x1d0148f80
    func unread_1d0148f80(_ metadata: Any) -> Any { fatalError("UNREAD 0x1d0148f80") }
    // UNREAD 0x1cdedce74
    func unread_1cdedce74_fields(_ metadata: Any, _ controller: (Any, Bool), _ environmentObject: Any) -> Any { fatalError("UNREAD 0x1cdedce74") }
    //     .modifier(ApplyingWidthConstraints(key: keypath 0x1ce1f9a40, environment: Environment(<Observable type from 0x1cdeb0e54>), lazyState via LazyState.init(wrappedValue: closure 0x1cdeef348))) // 0x1cdebef30..0x1cdebefe0
    // 0x1cdebefe0
    //     .accessibilityElement(children: .contain)                                       // 0x1cdebf024
    // 0x1cdebf07c, 0x1cdebf094
    //          bundle: <MediaCoreUI bundle global 0x1e7926bc8>, locale: .current, comment: "Accessibility label for Mini Player"))   // 0x1cdebf0a0..0x1cdebf150
    // 0x1ce1f9cc8, 0x1cdebf248
    //                                         "isPlaying=\(<byte at +0xc1 of the object returned by witness [+0x28] on 0x1cded78c8(...)>) ? "true" : "false")" ])   // 0x1cdebf178..0x1cdebf398
    // 0x1cdee9428, 0x1cdebf1b0, 0x1cdebf2f8, 0x1cdebf304
    //     .environment(\.UNREAD_nowPlayingPlacement_0x1ce1f9cf0 /* keypath 0x1ce1f9cf0, getter key '__Key_nowPlayingPlacement' */, PlayerStyle case 0 = .mini)   // 0x1cdebf3bc..0x1cdebf404
    // 0x1cdebf3cc
    // 0x1ce249810, 0x1ce1f9a40
    // 0x1cdeef348
    // 0x1ce24ab7c
    // 0x1ce24abc0, 0x1ce1f9d58
    // 0x1ce24c138, 0x1ce1f9d18, 0x1cdf027f0
    // 0x1ce23e4c0, 0x1ce23e428
    // 0x1cdff6d20, 0x1cdff321c, 0x1cdff37cc, 0x1cdff3a88
    // 0x1cdff37f8, 0x1cdff37fc
    //       LeadingView(_controller: <controller, built by 0x1cdebdf88>, _layout: Environment(keypath 0x1ce1f9a40 = layout key, flag 0))   // 0x1cdff3838..0x1cdff3854
    //         .modifier(TrackingHoverState(key: keypath 0x1ce1f9d18))   // 0x1cdff384c..0x1cdff38b0
    // 0x1ce1f9d58, 0x1cdff38f4, 0x1cdff3954, 0x1cdec6058
    // 0x1cdff39bc, 0x1cdff3a00, 0x1cded78c8, 0x1cdebfe34
    // 0x1cdff3a04, 0x1cdff3a54
    // 0x1cdff3a90, 0x1cdff3af0
    // 0x1cdff3c28, 0x1cdff3cb0
    //   child 3: TrailingView(_controller: <0x1cdebdf88 result>, _layout: Environment(keypath 0x1ce1f9a40))     // 0x1cdff3cf4..0x1cdff3d08
    //         .modifier(TrackingHoverState(key: keypath 0x1ce1f9d18))                                      // 0x1cdff3d1c..0x1cdff3d70
    //         .modifier(RegisterExcludedGeometryModifier(geometry: keypath 0x1ce1f9d78 /* trailing */))    // 0x1cdff3db0..0x1cdff3dec
    // 0x1ce1f9d18, 0x1cdff3b38
    #if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
    struct MiniPlayerContentView<A: NowPlayingController>: View {                                        // 0x1ce23e3a4
        @RootController<A> var controller   // 0x1ce23c554
        @Environment(\.layout) var layout: DeviceMetricsLayout?   // 0x1ce1f9a40
        @Environment(NPVM.WindowProperties.self) var windowProperties                   // 0x1ce23e0cc
        @Environment(Presentation.self) var presentation                           // 0x1ce23854c

        // 0x1cdeb9554
        init() {
            _controller = RootController<A>()
            _layout = Environment(\.layout)
            _windowProperties = Environment(NPVM.WindowProperties.self)
            _presentation = Environment(Presentation.self)
        }

        // 0x1cdebdff0, 0x1cdedd84c
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdebec40, 0x1cdebeca4
                ? NowPlayingMiniPlayerSpecs.compactSpecs : NowPlayingMiniPlayerSpecs.regularSpecs
            HStack(alignment: .center, spacing: nil) {   // 0x1cdebecc4, 0x1cdff6d20, 0x1cdff321c
                if layout == nil || layout == .regular || layout == .regularExtended {   // 0x1cdff37f8, 0x1cdff37fc
                    LeadingView(controller: RootController<A>())                   // 0x1cdff3838
                        .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))   // 0x1cdff384c
                        .modifier(RegisterExcludedGeometryModifier(geometry: \TapExcludedGeometries.leadingAccessories, __frame: LazyState(wrappedValue: nil)))   // 0x1cdff38f4
                }
                CenterView<A>(viewModel: controller.viewModel.miniPlayerMetadata)   // 0x1cdff39bc
                    .padding(.leading, specs.centerViewLeadingPadding)             // 0x1cdff3a04
                    .padding(.trailing, specs.centerViewTrailingPadding)           // 0x1cdff3a90
                    .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))    // 0x1cdff3b38
                    .layoutPriority(1.0)                                           // 0x1cdff3c28
                    .accessibilitySortPriority(2.0)                                // 0x1cdff3cb0
                TrailingView(controller: RootController<A>())                     // 0x1cdff3cf4
                    .modifier(TrackingHoverState(key: \.UNREAD_0x1ce1f9d18))    // 0x1cdff3d1c
                    .modifier(RegisterExcludedGeometryModifier(geometry: \TapExcludedGeometries.trailingAccessories, __frame: LazyState(wrappedValue: nil)))   // 0x1cdff3db0
            }
            .padding(.leading, specs.padding.leading)                              // 0x1cdebed10
            .padding(.trailing, specs.padding.trailing)                            // 0x1cdebed4c
            .frame(width: windowProperties.miniPlayerContainerSize.width,   // 0x1ce1f9c98
                   height: windowProperties.miniPlayerContainerSize.height, alignment: .center)   // 0x1cdebee68..0x1cdebee9c
            .modifier(ExpandsNowPlayingModifier<A>(_tapExcludedGeometries: LazyState2<TapExcludedGeometries>(wrappedValue: TapExcludedGeometries())))   // 0x1cdebeecc
            .modifier(ApplyingWidthConstraints())                                  // 0x1cdebef30..0x1cdebefe0
            .accessibilityElement(children: .contain)                              // 0x1cdebf024
            .accessibilityLabel(String(localized: "Mini Player", bundle: .mediaCoreUI, locale: .current,   // 0x1e7926bc8
                                       comment: "Accessibility label for Mini Player"))   // 0x1cdebf0a0..0x1cdebf150
            .modifier(AutomationModifier(identifier: "contentView", attributes: [
                "viewState=\(presentation.playerStyle)",   // 0x1cdebf248
                "isPlaying=\(unread_0x1cdebf304() ? "true" : "false")"             // 0x1cdebf304
            ]))                                                                    // 0x1cdebf178..0x1cdebf398
            .environment(\.nowPlayingPlacement, .mini)                             // 0x1cdebf3cc
        }
    }
    #endif
}

// 0x1ce034130
func fn_1ce034130(_ byte5a: UInt8, _ kind: UInt8, _ byte5c: UInt8, _ byte5d: UInt8) -> UInt32 {
    var bit0: UInt32
    var bit8: UInt32
    var bit16: UInt32
    if kind == 2 {
        bit8 = 0x100
        bit0 = UInt32(byte5a & 1)
        bit16 = byte5a != 0 ? 0x10000 : 0
    } else {
        bit8 = UInt32(byte5c & 1) << 8
        bit0 = UInt32(kind & 1)
        bit16 = byte5d & 1 != 0 ? 0x10000 : 0
    }
    return bit0 | bit8 | bit16
}

extension MCUI {
    // 0x1ce23e3e0
    // 0x1e790e698, 0x1e6362280
    // 0x1cdebec40, 0x1cdebeca4
    struct NowPlayingMiniPlayerSpecs {
        var padding: EdgeInsets
        var centerViewLeadingPadding: CGFloat
        var centerViewTrailingPadding: CGFloat
        var artworkMaxHeight: CGFloat
        var artworkMetadataSpacing: CGFloat
        var leadingAccessorySize: CGFloat
        var leadingAccessoryFont: Font?
        var trailingAccessorySize: CGFloat
        var trailingAccessoryScale: Image.Scale
        var trailingAccessorySpacing: CGFloat
        var trailingAccessoryFont: Font

        // 0x1cdff6b94, 0x1e7926830
        static let compactSpecs = NowPlayingMiniPlayerSpecs(
            padding: EdgeInsets(top: 9, leading: 16, bottom: 8, trailing: 20),   // 0x1ce1f99f0, 0x1ce1f9a00
            centerViewLeadingPadding: 0,   // 0x1cdff6cac
            centerViewTrailingPadding: 0,
            artworkMaxHeight: 30,   // 0x1ce1f9a10
            artworkMetadataSpacing: 8,
            leadingAccessorySize: 0,   // 0x1cdff6cbc
            leadingAccessoryFont: nil,
            trailingAccessorySize: 32,   // 0x4040000000000000, 0x1cdff6cc0
            trailingAccessoryScale: .medium,   // 0x1e010ac20
            trailingAccessorySpacing: 12,                                         // 0x4028000000000000
            trailingAccessoryFont: Font.body.weight(.semibold))                   // 0x1cdff6c7c..0x1cdff6c8c

        // 0x1cdff6d2c, 0x1e6378328
        static let regularSpecs = NowPlayingMiniPlayerSpecs(
            padding: EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8),   // 0x1cdff6e48
            centerViewLeadingPadding: 10,   // 0x1ce1f9a20
            centerViewTrailingPadding: 0,
            artworkMaxHeight: 40,   // 0x1ce1f9a30
            artworkMetadataSpacing: 10,
            leadingAccessorySize: 48,   // 0x4048000000000000
            leadingAccessoryFont: Font.subheadline.bold(),   // 0x1cdff6dec, 0x1cdff6df4
            trailingAccessorySize: 48,   // 0x1cdff6e68
            trailingAccessoryScale: .large,   // 0x1e010ac08
            trailingAccessorySpacing: 6,                                          // 0x4018000000000000
            trailingAccessoryFont: Font.body.weight(.semibold))                   // 0x1cdff6e28..0x1cdff6e38
    }
}

extension MCUI {
    // 0x1ce23e464
    // 0x1ce23a260, 0x1ce247ef0
    // 0x1ce2497b4
    // 0x1cdff59ac, 0x1cdff40ec, 0x1cdff4ac8
    // 0x1cdff46f0, 0x1cdff490c
    // 0x1cdff4770, 0x1cdff47d4
    //   width = self._width.wrappedValue (0x1ce0006f4 on the Environment at self+0x30)               // 0x1cdff47d8..0x1cdff47e4
    // 0x1cdff47f4, 0x1cdff4820
    // 0x1cdff734c, 0x1cdff483c, 0x1cdff486c
    // 0x1cdff4870, 0x1cdff4888
    // 0x1cdff48a8, 0x1cdff48c8
    //     .accessibilityElement(children: .contain)  // 0x1cdff48f0..0x1cdff490c
    // 0x1cdff734c, 0x1cdff4b0c
    // 0x1cdff5220, 0x1cdff4fe4, 0x1cdff500c
    // UNREAD 0x1cdff50c4
    // 0x1cdff505c
    //     first branch: HStack(alignment: .center, spacing: nil) { <closure 0x1cdff7364 capturing w2 flag> }   // 0x1cdff5060..0x1cdff5090
    // 0x1cdff5344, 0x1cdff7364
    //         MiniPlayerMetadataView<A>(<viewModel = self+8, builder 0x1cdee1dfc>)     // 0x1cdff5634
    //           .accessibilitySortPriority(2.0)                                         // 0x1cdff5658..0x1cdff566c
    // 0x1cdff5734, 0x1cdf7210c
    // 0x1cdff57bc, 0x1cdff57e0
    // 0x1cdff58b8, 0x1cdff58c0
    // 0x1cdebdf88, 0x1ce1f9a40, 0x1cdff5818, 0x1cdff5830, 0x1cdff5844
    // 0x1cdff4b0c
    @ViewBuilder
    func fn_1cdff4b0c() -> some View {
        HStack(alignment: .center, spacing: nil) { // 0x1cdff5060..0x1cdff5090
            unread_1cdff4b0c_content() // UNREAD 0x1cdff4b0c
        }
    }

    // UNREAD 0x1cdff4b0c
    func unread_1cdff4b0c_content() -> some View { fatalError("UNREAD 0x1cdff4b0c") }

    // 0x1cdff5020
    func unread_1cdff4b0c_first<V: View>(_ first: V) -> some View {
        first.accessibilitySortPriority(3.0)
    }
    // 0x1cdff4954, 0x1cdff4a6c, 0x1cdee9428
    // 0x1ce23a3d8
    //        0 -> "empty", 1 -> "loading", otherwise -> "populated"      // 0x1cdff49a0..0x1cdff49f0
}

#if MCUI_NEEDS_MCUI && MCUI_APPLE_INTERNAL
extension MCUI.MiniPlayerContentView {
    // 0x1ce23e464
    struct CenterView<A: MCUI.NowPlayingController>: View {
        @ObservedObject var viewModel: MCUI.NPVM.MiniPlayerMetadata                // 0x1ce23a260
        @Environment(MCUI.NPVM.TimeControl.self) var timeControl                    // 0x1ce247ef0
        @Environment(\.layout) var layout: MCUI.DeviceMetricsLayout?                // 0x1ce1f9a40
        @Environment(\.nowPlayingMiniPlayerWidthConstraint) var width: MCUI.NowPlayingMiniPlayerAccessoryLayoutWidthConstraint   // 0x1ce2497b4

        // 0x1cdff40ec, 0x1cdff59ac
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdff4770..0x1cdff47d4
                ? MCUI.NowPlayingMiniPlayerSpecs.compactSpecs : MCUI.NowPlayingMiniPlayerSpecs.regularSpecs
            let showsAccessories = layout == nil || layout == .regular || layout == .regularExtended   // 0x1cdff47f4..0x1cdff4820
            HStack(alignment: .center, spacing: specs.artworkMetadataSpacing) {     // 0x1cdff483c
                MCUI.Artwork<A>(metadataModel: viewModel)   // 0x1cdff5220
                    .accessibilitySortPriority(3.0)         // 0x1cdff500c
                if unread_1cdff50c4_condition() {   // UNREAD 0x1cdff50c4
                    HStack(alignment: .center, spacing: nil) {                      // 0x1cdff5060
                        MCUI.MiniPlayerMetadataView<A>(viewModel: viewModel)        // 0x1cdff5634
                            .accessibilitySortPriority(2.0)                         // 0x1cdff5658
                            .modifier(_GeometryGroupEffect())                       // 0x1cdff5734
                            .frame(minWidth: nil, idealWidth: nil, maxWidth: nil, minHeight: nil, idealHeight: nil,
                                   maxHeight: specs.artworkMaxHeight, alignment: .center)   // 0x1cdff57bc..0x1cdff57e0
                        Spacer(minLength: nil)                                      // 0x1cdff58b8
                        if showsAccessories {                                       // 0x1cdff5818
                            MCUI.CenterAccessories<A>()                             // 0x1cdff5830
                        }
                    }
                } else {
                    Spacer(minLength: nil)
                }
            }
            .padding(.top, specs.padding.top)                                       // 0x1cdff4870
            .padding(.bottom, specs.padding.bottom)                                 // 0x1cdff48a8
            .accessibilityElement(children: .contain)                               // 0x1cdff48f0
            .modifier(MCUI.AutomationModifier(identifier: "metadataRegion", attributes: ["state=\(viewModel.contentState)"]))   // 0x1cdff4954..0x1cdff4a6c
        }

        // UNREAD 0x1cdff50c4
        private func unread_1cdff50c4_condition() -> Bool { fatalError("UNREAD 0x1cdff50c4") }
    }

    // 0x1ce24c138
    struct TrackingHoverState: ViewModifier {
        var key: WritableKeyPath<EnvironmentValues, Bool>
        @LazyState var isHovered = false   // 0x1cdee8cd0, 0x1ce1b1dbc
        // 0x1cdebff44, 0x1cdee337c
        func body(content: Content) -> some View {
            content
                .environment(key, isHovered)   // 0x1cdec00c8, 0x1cdec010c
                .onHover { isHovered = $0 }   // 0x1ce1b220c, 0x1cdec01f8
        }
    }
}
#endif

extension MCUI {
    // 0x1ce240618, 0x1ce240610
    // 0x1cdecc884, 0x1cdecc8e4, 0x1ce036364, 0x1e790eb48, 0x1ce036598, 0x1e79080d8
    fileprivate struct MiniPlayerTransportSpecs {
        var centerButtonFont: (CGFloat) -> Font
        var centerButtonImageScale: Image.Scale
        var edgeButtonFont: (TransportButtonImage, CGFloat) -> Font

        // 0x1ce036364, 0x1ce03a7ac
        nonisolated(unsafe) static let compactSpecs = MiniPlayerTransportSpecs(
            centerButtonFont: { [font = Font.body.weight(.bold)] _ in font },   // 0x1ce03647c, 0x1ce036490, 0x1ce036538
            centerButtonImageScale: .medium,   // 0x1e010ac20
            edgeButtonFont: { [font = Font.system(size: 18, weight: .bold, design: nil)] _, _ in font })   // 0x1ce0364c0, 0x1ce036510, 0x1ce036574

        // 0x1ce036598
        nonisolated(unsafe) static let regularSpecs = MiniPlayerTransportSpecs(
            centerButtonFont: { size in Font.system(size: size < 56 ? 19 : 26, weight: .bold, design: nil) },   // 0x1ce03665c
            centerButtonImageScale: .large,   // 0x1e010ac08
            edgeButtonFont: { image, size in   // 0x1ce036768
                var isPackage = false
                if case .package = image { isPackage = true }
                return Font.system(size: (size < 56 && isPackage) ? 14 : 19, weight: .bold, design: nil)
            })
    }

    // 0x1ce249d54
    enum TransportButtonImage {
        case symbol(String)
        case package(String, axLabel: String)
        case lookup(NowPlayingLookupID)
    }
    // 0x1ce24ccb4, 0x1ce24cd18
    struct NowPlayingLookupID: Hashable {   // 0x1cdeedc80
        enum ID: Hashable {
            case `internal`(String), external(String)
        }
        var id: ID
    }
    // 0x1ce2497b4, 0x1ce2497d0
    struct NowPlayingMiniPlayerAccessoryLayoutWidthConstraint {
        enum Value { case small, medium, unconstrained }
        var value: Value
    }
}


#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce23a550
    struct MiniPlayerMetadataView<A: NowPlayingController>: View {
        @ObservedObject var viewModel: NPVM.MiniPlayerMetadata
        @RootController<A> var controller
        @EnvironmentObject var routeObserver: NowPlayingRouteObserver   // 0x1ce246b58
        @Environment(NPVM.Presentation.self) var presentation
        @EnvironmentObject var lifecycle: NPVM.Lifecycle   // 0x1cdee8110
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // 0x1cdf778f4, 0x1cdee79b0, 0x1cdee7f94, 0x1cdee7fe8
        // 0x1cdf7e4b8, 0x1cdf76e80
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            // 0x1cdee8194, 0x1cdee8088
            // 0x1ce1f0a40, 0x1cdee8110, 0x1cdee811c, 0x1cdee8168
            let marqueeFlag = viewModel.canMarquee && (lifecycle.transitionPhase == .collapsed || lifecycle.transitionPhase == .expanding)
            VStack(alignment: .leading, spacing: specs.titleSubtitleSpacing) {   // 0x1cdee81c4
                // 0x1cdf76e80
                if let route = routeObserver.route, !route.isDeviceRoute {          // 0x1ce1f0ab0, 0x1ce1f0ad8, 0x1cdf76f14
                    Text(route.routeName)   // 0x1cdf76f3c, 0x1cdf76f7c
                        .font(specs.eyebrow.font)   // 0x1cdf76fa8
                        .foregroundStyle(specs.eyebrow.style)   // 0x1cdf77010
                        .environment(\.lineLimit, 1)   // 0x1ce1f0b28, 0x1cdf770c4, 0x1cdf770cc
                        .modifier(AutomationModifier(identifier: "route", attributes: []))   // 0x1cdf770d0
                }
                MiniPlayerMetadataViewTitle(text: viewModel.title,   // 0x1cdf7710c
                                            canMarquee: marqueeFlag,   // 0x1cdf7711c
                                            interaction: NPVM.MetadataInteraction(value: .none),   // 0x1cdf77128
                                            controller: RootController<A>())   // 0x1cdf77134, 0x1cdebdf88
                if (routeObserver.route == nil || routeObserver.route!.isDeviceRoute),   // 0x1cdf771a8
                   let subtitle = viewModel.subtitle {   // 0x1cdf771d8
                    MiniPlayerMetadataViewSubtitle(subtitle: subtitle,              // 0x1cdf771fc
                                                   canMarquee: marqueeFlag,   // 0x1cdf77210
                                                   isInteractive: false,   // 0x1cdf773b0
                                                   controller: RootController<A>())          // 0x1cdf77228
                }
            }
            .mcui.coordinatedMarquees()                                             // 0x1cdee82d4
            .mcui.marqueeFeathering(.trailing, specs.marqueeTrailingFeathering)   // 0x1cdee835c
            .environment(\.marqueeBoundsRestrictedEdges, [.trailing])               // 0x1ce1f0550
            .onChange(of: presentation.playerStyle, initial: true) { _, _ in   // 0x1ce1f0598, 0x1cdee877c, 0x1cdee8514, 0x1cdf7e4c8, 0x1cdf775e0
                let isMini = presentation.playerStyle == .mini   // 0x1cdf77700
                viewModel.canMarquee = isMini   // 0x1ce12b064, 0x1ce1f0a68, 0x1ce1f0a90
                MCUI.nowPlayingLogger.log("Mini player marquee \(isMini ? "enabled" : "disabled", privacy: .public)")   // 0x1cdf77838, 0x1e79267a0, 0x1e790d268
            }
            .dynamicTypeSize(...DynamicTypeSize.large)   // 0x1e01074b8, 0x1cdee8678
        }
    }

    // 0x1ce23a620
    struct MiniPlayerMetadataViewTitle<A: NowPlayingController>: View {
        let text: String
        let canMarquee: Bool
        let interaction: NPVM.MetadataInteraction   // 0x1ce2391fc
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(\.nowPlayingMiniPlayerWidthConstraint) var width: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint
        // 0x1cdf78cb4, 0x1cdf778f8, 0x1e79267f0
        // 0x1e790e538, 0x1e6378180, 0x1e635ff68, 0x1cdf77954, 0x1cdf779a8
        // 0x1cdf7eb70, 0x1cdf77e30, 0x1cdf7eb7c, 0x1cdf7864c
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdf77954..0x1cdf7996c
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            HStack(alignment: .center, spacing: nil) {                              // 0x1cdf77dc0
                Marquee(content: Text(text)                                         // 0x1cdf7885c
                        .font(specs.title.font)   // 0x1cdf78884
                        .foregroundStyle(specs.title.style)   // 0x1cdf788e8
                        .environment(\.lineLimit, 1)   // 0x1ce1f0af8, 0x1cdf7894c
                        .modifier(AutomationModifier(identifier: "title", attributes: []))   // 0x1cdf78954, 0x1cdf78974, 0x1ce1f06b8
                        .dynamicTypeSize(...DynamicTypeSize.large)   // 0x1e01074b8, 0x1cdf78ad8
                        .modifier(MetadataInteractionModifier<A>(transform: {   // 0x1cdf55590, 0x1cdf78b38, 0x1cdf78b54
                            switch interaction.value {
                            case .button(let button): return button.value == .splitAction ? .button(source: .title) : .button(source: nil)
                            case .none: return .none
                            }
                        }()))
                        .contentShape(Rectangle()),                                 // 0x1cdf78c6c
                        isActive: true,                                             // 0x1cdf7837c
                        configuration: MarqueeConfiguration(spacing: 20, rate: 30, delay: 3,   // 0x1cdf78354
                                                            isAnimating: canMarquee,            // 0x1cdf78308
                                                            preferredFrameRateRange: nil,
                                                            loggingContext: "MiniPlayer-Title"),   // 0x1cdf782f8
                        legacyFeathering: nil)                                      // 0x1ce140ff0
                .font(specs.title.font)   // 0x1cdf783bc
                .accessibilityLabel(text)   // 0x1cdf78468
                .accessibilityRespondsToUserInteraction(true)                       // 0x1cdf784ac
                .mcui.marqueeAnimationDirection(text.isNaturallyRTL ? .right : .left)   // 0x1cdf78560, 0x1cdf78574, 0x1cdf78598
                .layoutPriority(1.0)                                                // 0x1cdf78608
            }
        }
    }

    // 0x1ce23a5e4
    struct MiniPlayerMetadataViewSubtitle<A: NowPlayingController>: View {
        let subtitle: NPVM.MiniPlayerSubtitleValueResolved   // 0x1ce23a34c
        let canMarquee: Bool
        let isInteractive: Bool
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        // 0x1cdf7a3c8, 0x1cdf78cb8, 0x1cdf79200, 0x1cdf7928c, 0x1e790e538, 0x1e635ff68
        // 0x1cdf7ebdc, 0x1cdf796f8, 0x1cdf7ec20, 0x1cdf79f44
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)   // 0x1cdf79200..0x1cdf79264
                ? NowPlayingMetadataViewSpecsMiniPlayer.compactSpecs : NowPlayingMetadataViewSpecsMiniPlayer.regularSpecs
            Group {   // 0x1cdf7932c
                switch subtitle {   // 0x1cdf79c5c
                case .text(let text):
                    Marquee(content: Text(text)                                     // 0x1cdf7a118
                                .dynamicTypeSize(...DynamicTypeSize.large)          // 0x1cdf7a240
                                .modifier(MetadataInteractionModifier<A>(transform: isInteractive ? .button(source: .subtitle) : .none))   // 0x1cdf7a274
                                .contentShape(Rectangle()),                         // 0x1cdf7a384
                            isActive: true,                                         // 0x1cdf79d10
                            configuration: MarqueeConfiguration(spacing: 20, rate: 30, delay: 3,   // 0x1cdf79ce0
                                                                isAnimating: canMarquee,           // 0x1cdf79c68
                                                                preferredFrameRateRange: nil,      // 0x1cdf79d00
                                                                loggingContext: "MiniPlayer-Subtitle"),   // 0x1cdf79c70
                            legacyFeathering: nil)
                    .mcui.marqueeAnimationDirection(text.isNaturallyRTL ? .right : .left)   // 0x1cdf79d6c
                case .customView(let id):
                    fn_1cdf79e04(id, controller: controller)                        // 0x1cdf79e04
                }
            }
            .font(specs.subtitle.font)   // 0x1cdf79480
            .foregroundStyle(specs.subtitle.style)   // 0x1cdf7951c
            .lineLimit(1)   // 0x1cdf795c0
            .modifier(AutomationModifier(identifier: "subtitle", attributes: []))   // 0x1cdf7965c, 0x1cdee9428
        }
    }

    // 0x1ce23a698
    struct TextSpec {
        var font: Font
        var style: AnyShapeStyle
    }

    // 0x1ce23a58c
    struct NowPlayingMetadataViewSpecsMiniPlayer {
        var titleSubtitleSpacing: CGFloat
        var eyebrow: TextSpec
        var title: TextSpec
        var subtitle: TextSpec
        var marqueeTrailingFeathering: CGFloat

        // 0x1cdf7a84c, 0x1e790e538, 0x1e79267f0
        static let compactSpecs = NowPlayingMetadataViewSpecsMiniPlayer(
            titleSubtitleSpacing: 1,                                                // 0x3ff0000000000000, 0x1cdf7aa84
            eyebrow: TextSpec(font: Font.caption.leading(.tight),   // 0x1cdf7a8e8, 0x1cdf7a924, 0x1e010a350
                              style: AnyShapeStyle(Color.primary)),                 // 0x1cdf7a948..0x1cdf7a970
            title: TextSpec(font: Font.footnote.weight(.semibold).leading(.tight),  // 0x1cdf7a97c..0x1cdf7a9b8
                            style: AnyShapeStyle(Color.primary)),                   // 0x1cdf7a9d8..0x1cdf7a9fc
            subtitle: TextSpec(font: Font.caption.leading(.tight),                  // 0x1cdf7aa08..0x1cdf7aa30
                               style: AnyShapeStyle(Color.primary)),                // 0x1cdf7aa50..0x1cdf7aa70
            marqueeTrailingFeathering: 20)                                          // 0x4034000000000000, 0x1cdf7aaa0

        // 0x1cdf7aac8, 0x1e635ff68, 0x1e6378180
        static let regularSpecs = NowPlayingMetadataViewSpecsMiniPlayer(
            titleSubtitleSpacing: 0,   // 0x1cdf7aba4
            eyebrow: TextSpec(font: Font.subheadline,                               // 0x1cdf7aae8
                              style: AnyShapeStyle(Color.primary)),                 // 0x1cdf7aaf0..0x1cdf7ab1c
            title: TextSpec(font: Font.subheadline.weight(.semibold),               // 0x1cdf7ab28..0x1cdf7ab38
                            style: AnyShapeStyle(Color.primary)),                   // 0x1cdf7ab44..0x1cdf7ab60
            subtitle: TextSpec(font: Font.subheadline,                              // 0x1cdf7ab6c
                               style: AnyShapeStyle(Color.primary)),                // 0x1cdf7ab74..0x1cdf7ab90
            marqueeTrailingFeathering: 20)                                          // 0x4034000000000000, 0x1cdf7abb0
    }

    // 0x1ce249ce0, 0x1cdec5048, 0x1cdec5078
    protocol TransportButtonConfiguration {
        var image: TransportButtonImage { get }
        // 0x1cdee1c4c
        // 0x181e88e18
    }

    // 0x1ce240724, 0x1ce240700, 0x1ce240810
    struct NowPlayingTransportButtonStyle: ButtonStyle {
        @Environment(\.colorScheme) var colorScheme
        @Environment(\.isEnabled) var isEnabled
        @Environment(\.nowPlayingPlacement) var placement: NPVM.PlayerStyle
        var scale: CGFloat
        @Binding var isPressed: Bool
        // 0x1cdec58d0, 0x1cdec5d98, 0x1cdedb3b8
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .foregroundStyle(.primary) // 0x1cdec5a54..0x1cdec5a80
                .opacity(isEnabled ? 1 : 0.5) // 0x1cdec5a84..0x1cdec5ab4
                .onChange(of: configuration.isPressed, initial: false) {   // 0x1cdec5ab8, 0x1cdec5bd0, 0x1ce039adc
                    isPressed = configuration.isPressed
                }
                .scaleEffect(configuration.isPressed ? scale * 0.8 : scale, anchor: .center) // 0x1cdec5bf4..0x1cdec5c4c
                .animation(.easeInOut(duration: configuration.isPressed ? 0.2 : 0.47), value: configuration.isPressed) // 0x1cdec5c50..0x1cdec5ca4
                .background(alignment: .center) { // 0x1cded7ee8..0x1cded8288
                    Circle().fill((colorScheme == .dark ? Color.white : Color.black).opacity(0.1)) // 0x1cded7fd8..0x1cded8084
                        .frame(width: (placement == .fullScreen ? 44 : 32) * (configuration.isPressed ? 1.2 : 1.4),
                               height: (placement == .fullScreen ? 44 : 32) * (configuration.isPressed ? 1.2 : 1.4), alignment: .center) // 0x1cded8054..0x1cded8114
                        .opacity(configuration.isPressed ? 1 : 0) // 0x1cded8134..0x1cded8208
                        .animation(.easeInOut(duration: 0.2), value: configuration.isPressed) // 0x1cded81dc..0x1cded8220
                }
        }
    }

    struct TransportButtonColor: ShapeStyle {
        // 0x1cdecd618, 0x1cdecd78c, 0x1e0106860
        func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
            AnyShapeStyle(environment.colorScheme == .dark ? Color.white : Color.black)
        }
        // 0x1cded2b24
    }

    #if MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
    // 0x1ce240448
    @Observable final class LongPressManager {
        let actionSubject = PassthroughSubject<NPVM.TransportButtonAction, Never>()     // 0x1ce0379e4
        var isAnimating = false                                                          // 0x1ce0379e4
        var isTouchingDown = false                                                       // 0x1ce0379e4
        var isLongPressing = false                                                       // 0x1ce0379e4
        var longPressTask: Task<Void, Never>? = nil                                      // 0x1ce0379e4

        // 0x1ce038d20
        func fn_1ce038d20() {
            MCUI.nowPlayingLogger.log("TransportControls.LongPressManager registered primary button action.")   // 0x1ce038f2c
            if isLongPressing { return }                                                 // 0x1ce038f70
            actionSubject.send(.tap)                                                     // 0x1ce038fac
            if !isAnimating { isAnimating = true }                                       // 0x1ce038fb0
            DispatchQueue.main.async { self.fn_1ce03a000() }                             // 0x1ce039060..0x1ce0391a4
        }

        // 0x1ce03a000
        func fn_1ce03a000() { fn_1ce039230() }

        // 0x1ce039230
        func fn_1ce039230() {
            if unread_1ce039230_flagIsOne() {
                unread_1ce039230_withMutation()
            } else {
                unread_1ce039230_clearFlag()
            }
        }

        // UNREAD 0x1ce039230
        func unread_1ce039230_flagIsOne() -> Bool { fatalError("UNREAD 0x1ce039230") }

        // UNREAD 0x1ce039230
        func unread_1ce039230_withMutation() { fatalError("UNREAD 0x1ce039230") }

        // UNREAD 0x1ce039230
        func unread_1ce039230_clearFlag() { fatalError("UNREAD 0x1ce039230") }

        func touchDown() {                                                  // 0x1ce037de8
            MCUI.nowPlayingLogger.log("TransportControls.LongPressManager registered press began.")   // 0x1ce037f18
            fn_1ce03930c()                                                    // 0x1ce037fe4
            isTouchingDown = true                                            // 0x1ce037fe8
            let newTask = Task { @MainActor in                                // 0x1ce038154
                try? await Task.sleep(for: .seconds(0.5), clock: .continuous)   // 0x1ce03820c, 0x1ce03835c, 0x1ce038438
                if Task.isCancelled { return }                                   // 0x1ce038560, 0x1ce0387d4
                MCUI.nowPlayingLogger.log("TransportControls.LongPressManager long-press threshold reached.")   // 0x1ce038560
                self.isLongPressing = true                                       // 0x1ce038698
                if !self.isAnimating { self.isAnimating = true }                 // 0x1ce0386a0, 0x1ce0386b4
                self.actionSubject.send(.holdBegin)                              // 0x1ce03874c
            }                                                                    // 0x1ce1ff9b0
            let previousTask = longPressTask                                  // 0x1ce038198
            longPressTask = newTask                                           // 0x1ce038198
            previousTask?.cancel()                                            // 0x1ce0381a4
        }

        func touchUp() {                                                      // 0x1ce038a64
            MCUI.nowPlayingLogger.log("TransportControls.LongPressManager registered press ended.")   // 0x1cdeb13fc, 0x1ce038b28, 0x1ce038b5c
            let task = longPressTask                                          // 0x1ce038be4
            longPressTask = nil                                               // 0x1ce038be4
            task?.cancel()                                                    // 0x1ce038bec
            if isLongPressing {                                               // 0x1ce038c18
                actionSubject.send(.holdEnd)                                  // 0x1ce038c24
            }
            isAnimating = false                                               // 0x1ce038c38
        }

        func fn_1ce03930c() {                                                 // 0x1ce03930c
            let task = longPressTask                                          // 0x1ce039324
            longPressTask = nil                                               // 0x1ce039328
            task?.cancel()                                                    // 0x1ce039350
            isTouchingDown = false                                            // 0x1ce039358
            isLongPressing = false                                            // 0x1ce039358
            isAnimating = false                                               // 0x1ce03935c
        }
    }

    struct TransportButton<A: NowPlayingController>: View {
        let configuration: any TransportButtonConfiguration
        var isPressed: Bool
        let action: (NPVM.TransportButtonAction) -> Void
        @LazyState2 var pressManager: LongPressManager = LongPressManager()           // 0x1cdedd3dc, 0x1ce0379e4
        // 0x1cdec2db0
        var body: some View {
            VStack(alignment: .center, spacing: nil) {                              // 0x1d014c2d0
                fn_1cdec4104(self)                                                  // 0x1cdee7014
            }
            .onChange(of: isPressed, initial: false) { _, isPressed in              // 0x1cdedd43c
                if isPressed {
                    pressManager.touchDown()                                        // 0x1ce037b1c, 0x1ce037de8
                } else {
                    pressManager.touchUp()                                          // 0x1ce037b38, 0x1ce038a64
                }
            }
            .onReceive(pressManager.actionSubject) { actionValue in                 // 0x1d014bb60, 0x1ce03c3d8
                action(actionValue)                                                 // 0x1ce03c438
            }
        }
    }

    // 0x1cdec4104
    @ViewBuilder
    static func fn_1cdec4104<A: NowPlayingController>(_ button: TransportButton<A>) -> some View {
        let image = button.configuration.image
        let isLookup: Bool = { switch image { case .lookup: return true; default: return false } }()
        if !isLookup {
            if case .symbol(let symbol) = image {
                SymbolTransportButton(symbol: symbol, action: { button.pressManager.fn_1ce038d20() })   // 0x1ce03c448
            } else {
                let package: (String, String) = { switch image { case .package(let name, let axLabel): return (name, axLabel); default: fatalError() } }()
                AnimatedTransportButton(
                    packageName: package.0,
                    isAnimating: button.pressManager.isAnimating,
                    action: { button.pressManager.fn_1ce038d20() })   // 0x1ce03c448
                    .scaleEffect(x: button.configuration is NPVM.LeadingTransportButtonConfiguration ? -1 : 1, y: 1, anchor: .center)
                    .accessibilityLabel(package.1)
            }
        } else {
            let id: NowPlayingLookupID = { switch image { case .lookup(let id): return id; default: fatalError() } }()
            LookupView<A>(id: id)
        }
    }
    #endif

    // 0x1ce2405d4
    struct MiniPlayerCenterButton<A: NowPlayingController>: View {
        @Environment(NPVM.TransportControls.self) var viewModel
        @RootController<A> var controller
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // 0x1cdecc56c, 0x1cdecc884, 0x1cdecc8e4, 0x1cdecca50, 0x1cdeccc10
        // 0x1cdeccd28, 0x1cdeccde4, 0x1cdeccfa0, 0x1cdeccfd0
        // 0x1ce03a528, 0x1ce035770, 0x1cded78c8, 0x1ce12a8ec
        // 0x1e79267a0
        // 0x1cdee1c00, 0x1cdee1b1c, 0x1cdedf9ec, 0x1cdee1b4c
        // 0x1ce270030
        // 0x1ce200770, 0x1ce200788
        // 0x1ce1ffa68, 0x1cdeef7b8
        // 0x1ce1ff690
        // 0x1ce03a7a4
        // 0x1cdecc990, 0x1cdecc9f4
        // 0x1cdee1c00, 0x1ce03a528, 0x1cdecca50
        // UNREAD 0x1ce1f9, 0x1cdecc980
        // UNREAD 0x1ce1ff, 0x1cdecca70, 0x1cdeccaa0
        // 0x1ce200020
        // 0x1ce200050
        // 0x1cdeccc10
        // 0x1cdeccb18, 0x1cdeccbb0
        // 0x1cdfff154
        // 0x1ce034130
        // 0x1ce200088, 0x1cdee48f8, 0x1ce034130, 0x1cdeccc94
        // 0x1cdeccd28, 0x1e0107
        //   .accessibilityLabel(Text(<from 0x1cdec7818>))                                                                    // 0x1cdeccde4
        // 0x1cdecce24
        // 0x1cdecce60
        // UNREAD 0x1cdee8fe4
        // 0x1cdeef728, 0x1cdeef848
        // 0x1ce03a7a4, 0x1ce0eb5ec
        // 0x1cdee48f8, 0x1cdee490c
        // 0x1cdecc56c, 0x1cdedd85c
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? MiniPlayerTransportSpecs.compactSpecs : MiniPlayerTransportSpecs.regularSpecs // 0x1cdecc884..0x1cdecc8e4
            let selectedState = switch viewModel.center { // 0x1cdeef7c0..0x1cdeef7dc
            case .play: "play"
            case .pause: "pause"
            case .stop: "stop"
            }
            let accessibilityText = switch viewModel.center { // 0x1cdec7928..0x1cdec7a54
            case .play: Text(String(localized: "Play", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for play button"))
            case .pause: Text(String(localized: "Pause", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for pause button"))
            case .stop: Text(String(localized: "Stop", bundle: .mediaCoreUI, locale: .current, comment: "Accessibility label for stop button"))
            }
            let centerIsEnabled = viewModel.availabilityOverride?.center ?? true   // 0x1ce034130, 0x1ce034268
            Button(action: { controller.togglePlayback() }) {   // 0x1ce03a528, 0x1ce035770
                Rectangle().mask(alignment: .center) { // 0x1cdee1b1c
                    Image(systemName: "play.fill").hidden() // 0x1cdedf9ec
                        .overlay(alignment: .center) {
                            // 0x1cdeef728
                            MCUI.CAPackageView(packageName: "NowPlaying.PlayPauseStop", selectedState: selectedState, loggingContext: "MiniPlayer")
                        }
                }
            }
            .environment(\.font, specs.centerButtonFont(windowProperties.miniPlayerContainerSize.height))   // 0x1cdecc980, 0x1cdecca54, 0x1cdeccaa0
            .environment(\.imageScale, specs.centerButtonImageScale) // 0x1cdeccaa4..0x1cdeccb10
            // 0x1ce240724, 0x1ce240700
            .buttonStyle(NowPlayingTransportButtonStyle(scale: 1, isPressed: .constant(false))) // 0x1cdeccb18..0x1cdeccc10
            .foregroundStyle(TransportButtonColor())   // 0x1ce240700
            .transformEnvironment(\.isEnabled) {   // 0x1cdeccc48, 0x1cdecccc0, 0x1cdee48f8
                $0 = $0 && centerIsEnabled   // 0x1ce034130
            }
            .dynamicTypeSize(.large) // 0x1cdeccd28
            .accessibilityLabel(accessibilityText) // 0x1cdeccde4
            .modifier(AutomationModifier(identifier: "playbackTransportControl", attributes: []))   // 0x1cdecce20, 0x1cdecce98, 0x1e0169448, 0x1e822c0a0
        }
        // 0x1cdec7818, 0x1cdec7a6c
        // 0x1e7926bc8
    }

    // 0x1ce24074c
    #if MCUI_APPLE_INTERNAL
    struct MiniPlayerEdgeButton<A: NowPlayingController>: View {
        let configuration: any TransportButtonConfiguration   // 0x1ce249ce0
        let action: (NPVM.TransportButtonAction) -> Void
        @LazyState var isPressed: Bool
        @Environment(\.layout) var layout: DeviceMetricsLayout?
        @Environment(NPVM.WindowProperties.self) var windowProperties
        // 0x1cdec48ec, 0x1cdedd860
        var body: some View {
            let specs = (layout == nil || layout == .compact || layout == .compactLandscape)
                ? MiniPlayerTransportSpecs.compactSpecs : MiniPlayerTransportSpecs.regularSpecs // 0x1cdec4e60..0x1cdec4ed4
            TransportButton<A>(configuration: configuration, isPressed: isPressed, action: action) // 0x1cdec4f88..0x1cdec4fec
                .aspectRatio(1, contentMode: .fit) // 0x1cdec4ff8..0x1cdec5018
                .font(specs.edgeButtonFont(configuration.image, windowProperties.miniPlayerContainerSize.height))   // 0x1cdec4f80, 0x1cdec503c, 0x1cdec50c0
                .buttonStyle(NowPlayingTransportButtonStyle(scale: 1, isPressed: $isPressed)) // 0x1cdec50e4..0x1cdec51c8
                .dynamicTypeSize(.large) // 0x1cdec5204..0x1cdec5260
                .foregroundStyle(TransportButtonColor()) // 0x1cdec52c4..0x1cdec52ec
        }
    }
    #endif

    // 0x1ce24cc0c
    struct NowPlayingMiniPlayerAccessoryLayout {
        var standard: Standard
        var large: Large

        struct Standard { // 0x1ce24cc28
            var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
        }
        struct Large { // 0x1ce24cc44
            var leading: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
            var metadata: Metadata
            var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>

            struct Metadata { // 0x1ce24cc60
                var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
                var titleSuffix: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
            }
        }
    }

    // 0x1ce24863c
    struct MiniPlayerAccessoryView<A: NowPlayingController, AccessoryModifier: ViewModifier>: View {
        var layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMiniPlayerAccessoryID>
        var accessoryModifier: AccessoryModifier
        var itemAlignment: VerticalAlignment
        var spacing: CGFloat
        var defaultItemSize: CGFloat?
        var frameAlignment: Alignment
        @RootController<A> var controller
        @Environment(\.self) var environment: EnvironmentValues
        @Environment(\.layout) var deviceLayout: DeviceMetricsLayout?
        @Environment(\.layoutDirection) var layoutDirection: LayoutDirection
        var body: some View {
            let values = layout(environment).values.flatMap { value in // 0x1cdee09d8
                switch value {
                case .single(let id):
                    return [id]
                case .group(let ids):
                    return layoutDirection == .rightToLeft ? Array(ids.reversed()) : ids // 0x1cdedfe28..0x1cdedff00
                }
            }
            HStack(alignment: itemAlignment, spacing: spacing) { // 0x1cdec3fec
                ForEach(values, id: \.self) { id in // 0x1ce13a7b8, 0x1cdee8944, 0x1ce13d200
                    fn_1ce13d210(id)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: frameAlignment) // 0x1cdec4070
            .layoutPriority(-1) // 0x1cdec40c4
        }

        // 0x1ce13d210
        @ViewBuilder
        func fn_1ce13d210(_ id: NowPlayingMiniPlayerAccessoryID) -> some View {
            MiniPlayerAccessoryItem(id: id, accessory: self) // 0x1ce13b0d4
        }
    }
}
#endif

#if MCUI_UNREAD
// 0x1ce176ca8, 0x1ce176b00, 0x1cded78c8, 0x1cded78b0

// 0x1ce176ca8
// 0x1ce176b00
// 0x1ce176b50
// 0x1cded78b0

// 0x1ce176b00
func fn_1ce176b00(_ x0: Any, _ x1: Any, _ x2: Any, _ x3: Any, _ x8: Any) {
    // 0x1ce176b58
    _ = fn_1cded78c8(x0, x1, x2, x3)                        // 0x1cded78c8
    _ = fn_1ce176c38(x2, x3)                                // 0x1ce176c38
    // 0x1cded7c40
}
// 0x1ce176c38, 0x1ce176c3c, 0x1ce176c40
// 0x1ce176c44, 0x1ce176c48, 0x1ce176c4c, 0x1ce176c50
func fn_1ce176c38<B: ViewLookup>(_ provider: MCUI.ViewProvider<NowPlayingLookupID, B>) -> B.Lookup? {
    let lookupID = unread_1ce213860()                       // 0x1ce213860
    // 0x1ce176c54, 0x1ce176c58, 0x1ce176c5c, 0x1ce176c60
    let view = provider.view(for: lookupID)                 // 0x1cdeebf70
    // 0x1ce176c64, 0x1ce176c68, 0x1ce176c6c, 0x1ce176c70, 0x1ce176c74, 0x1ce176c78
    unread_1ce176c7c(unread_1ce176c38_x26(), provider)      // UNREAD 0x1ce176c7c
    // 0x1ce176c80, 0x1ce176c84, 0x1ce176c88
    // 0x1cded7c40
    return view
}
// UNREAD 0x1ce176c38
func unread_1ce176c38_x26() -> Any { fatalError("UNREAD 0x1ce176c38") }
// UNREAD 0x1ce176c38
func unread_1ce176c38_x24() -> Any { fatalError("UNREAD 0x1ce176c38") }
// 0x1ce213860
func unread_1ce213860() -> NowPlayingLookupID { fatalError("UNREAD 0x1ce213860") }
// UNREAD 0x1ce176c7c
func unread_1ce176c7c(_ x0: Any, _ x1: Any) { fatalError("UNREAD 0x1ce176c7c") }
// 0x1cded78c8
func fn_1cded78c8(_ environment: Any, _ flag: Any, _ keyPathArgument: Any, _ typeArgument: Any) -> AnyObject {
    // 0x1cded78b0
    let valueMetadata = unread_1cded78b0(0xff, keyPathArgument, typeArgument)
    // 0x1d0177980
    let wrappedValue = unread_1d0177980(environment, flag, valueMetadata)
    return unread_1cded78c8_offset10(wrappedValue)
}
// UNREAD 0x1cded78b0
func unread_1cded78b0(_ a: UInt8, _ b: Any, _ c: Any) -> Any { fatalError("UNREAD 0x1cded78b0") }
// 0x1d0177980
func unread_1d0177980(_ environment: Any, _ flag: Any, _ metadata: Any) -> Any { fatalError("UNREAD 0x1d0177980") }
// UNREAD 0x1cded78c8
func unread_1cded78c8_offset10(_ wrappedValue: Any) -> AnyObject { fatalError("UNREAD 0x1cded78c8") }
// 0x1cdeebf70
func fn_1cdeebf70(_ lookupID: NowPlayingLookupID) -> some View {
    fn_1cdeea158(lookupID) // 0x1cdeea158
}
// 0x1cded7c40

#endif

#if MCUI_UNREAD
// 0x1cdeebf70, 0x1ce213860
// 0x1ce176b00

typealias Word = UInt64

// 0x1ce176b00, 0x1ce176b2c
// 0x1ce176b1c

// 0x1ce176b34, 0x1ce176b50, 0x1ce247df0, 0x1ce247000

// 0x1ce176b54, 0x1ce176b58
// 0x1cdecf620

// 0x1ce176b5c, 0x1ce176b78, 0x1ce247e00, 0x1ce247000
// 0x1ce247e00
// 0x1d013fcc0

// 0x1ce176b7c, 0x1ce176b94
// 0x1ee6ba000

// 0x1ce176b98, 0x1ce176bcc

// 0x1ce176bcc, 0x1ce176be4

// 0x1ce176be8, 0x1ce176bf4

// 0x1ce176bf8, 0x1ce176c00

// 0x1ce176c04-0x1ce176c18
// 0x1ce176c40

// 0x1ce176c1c, 0x1ce176c30
// 0x1ce176c34, 0x1ce176c38

// 0x1ce176c3c, 0x1ce176c40

// 0x1ce176c44, 0x1ce176c50
// 0x1ce213000
// 0x1ce213860

// 0x1ce176c54, 0x1ce176c64
// 0x1cdeebf70

// 0x1ce176c68, 0x1ce176c7c

// 0x1ce176c80, 0x1ce176c88
// 0x1cded7c40

// 0x1ce176c8c, 0x1ce176ca4
// 0x1cdeebf70

// 0x1d013fcd0
// 0x1cdecf620
// 0x1d013fcc0
// 0x1cdeb0c24
// 0x1e8d38a30
// 0x1cded78c8
// 0x1d0140210
// 0x1cdeebf70
// 0x1cded7c40
// 0x1ce213860
// 0x1ce176ca8
#endif

#if MCUI_UNREAD
// 0x1cdeea158

// 0x1cdeebf70
// 0x1cdeea158

// 0x1d013da80
// 0x1d013fe10
// 0x1d013dff0
// 0x1d013fcd0
#endif


#if MCUI_UNREAD
// 0x1cdff5220
// 0x1cdff50c4

// 0x1cdff5220, 0x1cdff5244

// 0x1cdff5248
func unread_1cdff5248(_ objectArgument: Any, _ objectFlag: Any) -> Never { fatalError("UNREAD 0x1cdff5248") }

// 0x1cdff5330, 0x1cdff5340
// 0x1cdee8944
// 0x1ce13a7b8

// 0x1ce13a7b8, 0x1ce13a7d8
func fn_1ce13a7b8(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any, _ f: Any) -> Any {
    // 0x1ce13a7bc, 0x1ce13a7f0, 0x1ce13a7f4, 0x1ce13a7f8, 0x1ce13a7fc, 0x1ce13a800, 0x1ce13a804, 0x1ce13a808, 0x1ce13a80c, 0x1ce13a810
    let t_1ce13a814 = unread_0x1cdeee930(0, (c, d, e, f))
    // 0x1ce13a818, 0x1ce13a81c, 0x1ce13a820, 0x1ce13a824, 0x1ce13a828, 0x1ce13a82c, 0x1ce13a830, 0x1ce13a834, 0x1ce13a838, 0x1ce13a83c, 0x1ce13a840, 0x1ce13a844, 0x1ce13a848, 0x1ce13a84c, 0x1ce13a850, 0x1ce13a854, 0x1ce13a858, 0x1ce13a85c, 0x1ce13a860, 0x1ce13a864, 0x1ce13a868, 0x1ce13a86c, 0x1ce13a870, 0x1ce13a874, 0x1ce13a878, 0x1ce13a87c, 0x1ce13a880, 0x1ce13a884, 0x1ce13a888, 0x1ce13a88c, 0x1ce13a890
    let t_1ce13a894 = unread_0x1ce20f0a08()
    // 0x1ce13a898, 0x1ce13a89c, 0x1ce13a8a0, 0x1ce13a8a4, 0x1ce13a8a8, 0x1ce13a8ac, 0x1ce13a8b0, 0x1ce13a8b4, 0x1ce13a8b8, 0x1ce13a8bc, 0x1ce13a8c0, 0x1ce13a8c4, 0x1ce13a8c8, 0x1ce13a8cc, 0x1ce13a8d0, 0x1ce13a8d4, 0x1ce13a8d8, 0x1ce13a8dc, 0x1ce13a8e0, 0x1ce13a8e4, 0x1ce13a8e8, 0x1ce13a8ec, 0x1ce13a8f0, 0x1ce13a8f4
    let ctx_1ce13a8c0 = (b, c, d, e, f)
    // 0x1ce13a8f8, 0x1ce13a8fc, 0x1ce13a900, 0x1ce13a904, 0x1ce13a908, 0x1ce13a90c, 0x1ce13a910, 0x1ce13a914, 0x1ce13a918, 0x1ce13a91c, 0x1ce13a920, 0x1ce13a924
    let t_1ce13a928 = unread_0x1cdeb0b54(0x1e790c240, 0x1ce20f0a00)
    // 0x1ce13a92c, 0x1ce13a930, 0x1ce13a934, 0x1ce13a938, 0x1ce13a93c, 0x1ce13a940, 0x1ce13a944, 0x1ce13a948, 0x1ce13a94c, 0x1ce13a950, 0x1ce13a954, 0x1ce13a958, 0x1ce13a95c, 0x1ce13a960, 0x1ce13a964, 0x1ce13a968, 0x1ce13a96c, 0x1ce13a970, 0x1ce13a974, 0x1ce13a978, 0x1ce13a97c, 0x1ce13a980, 0x1ce13a984, 0x1ce13a988, 0x1ce13a98c, 0x1ce13a990, 0x1ce13a994, 0x1ce13a998, 0x1ce13a99c, 0x1ce13a9a0, 0x1ce13a9a4, 0x1ce13a9a8, 0x1ce13a9ac, 0x1ce13a9b0, 0x1ce13a9b4, 0x1ce13a9b8, 0x1ce13a9bc, 0x1ce13a9c0, 0x1ce13a9c4, 0x1ce13a9c8, 0x1ce13a9cc, 0x1ce13a9d0, 0x1ce13a9d4, 0x1ce13a9d8, 0x1ce13a9dc, 0x1ce13a9e0, 0x1ce13a9e4, 0x1ce13a9e8, 0x1ce13a9ec, 0x1ce13a9f0, 0x1ce13a9f4, 0x1ce13a9f8, 0x1ce13a9fc, 0x1ce13aa00, 0x1ce13aa04, 0x1ce13aa08, 0x1ce13aa0c, 0x1ce13aa10, 0x1ce13aa14, 0x1ce13aa18, 0x1ce13aa1c, 0x1ce13aa20, 0x1ce13aa24, 0x1ce13aa28, 0x1ce13aa2c, 0x1ce13aa30, 0x1ce13aa34, 0x1ce13aa38, 0x1ce13aa3c, 0x1ce13aa40, 0x1ce13aa44, 0x1ce13aa48, 0x1ce13aa4c, 0x1ce13aa50, 0x1ce13aa54, 0x1ce13aa58, 0x1ce13aa5c, 0x1ce13aa60, 0x1ce13aa64, 0x1ce13aa68, 0x1ce13aa6c, 0x1ce13aa70, 0x1ce13aa74, 0x1ce13aa78, 0x1ce13aa7c, 0x1ce13aa80, 0x1ce13aa84, 0x1ce13aa88, 0x1ce13aa8c, 0x1ce13aa90, 0x1ce13aa94, 0x1ce13aa98, 0x1ce13aa9c, 0x1ce13aaa0, 0x1ce13aaa4, 0x1ce13aaa8, 0x1ce13aaac, 0x1ce13aab0, 0x1ce13aab4, 0x1ce13aab8, 0x1ce13aabc, 0x1ce13aac0, 0x1ce13aac4, 0x1ce13aac8, 0x1ce13aacc, 0x1ce13aad0, 0x1ce13aad4, 0x1ce13aad8, 0x1ce13aadc, 0x1ce13aae0, 0x1ce13aae4, 0x1ce13aae8, 0x1ce13aaec, 0x1ce13aaf0, 0x1ce13aaf4, 0x1ce13aaf8, 0x1ce13aafc, 0x1ce13ab00, 0x1ce13ab04, 0x1ce13ab08, 0x1ce13ab0c, 0x1ce13ab10, 0x1ce13ab14, 0x1ce13ab18, 0x1ce13ab1c, 0x1ce13ab20, 0x1ce13ab24, 0x1ce13ab28, 0x1ce13ab2c, 0x1ce13ab30, 0x1ce13ab34, 0x1ce13ab38, 0x1ce13ab3c, 0x1ce13ab40, 0x1ce13ab44, 0x1ce13ab48, 0x1ce13ab4c, 0x1ce13ab50, 0x1ce13ab54, 0x1ce13ab58, 0x1ce13ab5c, 0x1ce13ab60, 0x1ce13ab64, 0x1ce13ab68, 0x1ce13ab6c, 0x1ce13ab70, 0x1ce13ab74, 0x1ce13ab78, 0x1ce13ab7c, 0x1ce13ab80, 0x1ce13ab84, 0x1ce13ab88, 0x1ce13ab8c, 0x1ce13ab90, 0x1ce13ab94, 0x1ce13ab98, 0x1ce13ab9c, 0x1ce13aba0, 0x1ce13aba4, 0x1ce13aba8, 0x1ce13abac, 0x1ce13abb0, 0x1ce13abb4, 0x1ce13abb8, 0x1ce13abbc, 0x1ce13abc0, 0x1ce13abc4, 0x1ce13abc8, 0x1ce13abcc, 0x1ce13abd0, 0x1ce13abd4, 0x1ce13abd8, 0x1ce13abdc, 0x1ce13abe0, 0x1ce13abe4, 0x1ce13abe8, 0x1ce13abec, 0x1ce13abf0, 0x1ce13abf4, 0x1ce13abf8, 0x1ce13abfc, 0x1ce13ac00, 0x1ce13ac04, 0x1ce13ac08, 0x1ce13ac0c, 0x1ce13ac10, 0x1ce13ac14, 0x1ce13ac18, 0x1ce13ac1c, 0x1ce13ac20, 0x1ce13ac24, 0x1ce13ac28, 0x1ce13ac2c, 0x1ce13ac30, 0x1ce13ac34, 0x1ce13ac38, 0x1ce13ac3c, 0x1ce13ac40, 0x1ce13ac44, 0x1ce13ac48, 0x1ce13ac4c, 0x1ce13ac50, 0x1ce13ac54, 0x1ce13ac58, 0x1ce13ac5c, 0x1ce13ac60, 0x1ce13ac64, 0x1ce13ac68, 0x1ce13ac6c, 0x1ce13ac70, 0x1ce13ac74, 0x1ce13ac78, 0x1ce13ac7c, 0x1ce13ac80, 0x1ce13ac84, 0x1ce13ac88, 0x1ce13ac8c, 0x1ce13ac90, 0x1ce13ac94, 0x1ce13ac98, 0x1ce13ac9c, 0x1ce13aca0, 0x1ce13aca4, 0x1ce13aca8, 0x1ce13acac, 0x1ce13acb0, 0x1ce13acb4, 0x1ce13acb8, 0x1ce13acbc, 0x1ce13acc0, 0x1ce13acc4, 0x1ce13acc8, 0x1ce13accc, 0x1ce13acd0, 0x1ce13acd4, 0x1ce13acd8, 0x1ce13acdc, 0x1ce13ace0, 0x1ce13ace4, 0x1ce13ace8, 0x1ce13acec, 0x1ce13acf0, 0x1ce13acf4, 0x1ce13acf8, 0x1ce13acfc, 0x1ce13ad00, 0x1ce13ad04, 0x1ce13ad08, 0x1ce13ad0c, 0x1ce13ad10, 0x1ce13ad14, 0x1ce13ad18, 0x1ce13ad1c, 0x1ce13ad20, 0x1ce13ad24, 0x1ce13ad28, 0x1ce13ad2c, 0x1ce13ad30, 0x1ce13ad34, 0x1ce13ad38, 0x1ce13ad3c, 0x1ce13ad40, 0x1ce13ad44, 0x1ce13ad48, 0x1ce13ad4c, 0x1ce13ad50, 0x1ce13ad54, 0x1ce13ad58, 0x1ce13ad5c, 0x1ce13ad60, 0x1ce13ad64, 0x1ce13ad68, 0x1ce13ad6c, 0x1ce13ad70, 0x1ce13ad74, 0x1ce13ad78, 0x1ce13ad7c, 0x1ce13ad80, 0x1ce13ad84, 0x1ce13ad88, 0x1ce13ad8c, 0x1ce13ad90, 0x1ce13ad94, 0x1ce13ad98, 0x1ce13ad9c, 0x1ce13ada0, 0x1ce13ada4, 0x1ce13ada8, 0x1ce13adac, 0x1ce13adb0, 0x1ce13adb4, 0x1ce13adb8, 0x1ce13adbc, 0x1ce13adc0, 0x1ce13adc4, 0x1ce13adc8, 0x1ce13adcc, 0x1ce13add0, 0x1ce13add4, 0x1ce13add8, 0x1ce13addc, 0x1ce13ade0, 0x1ce13ade4, 0x1ce13ade8, 0x1ce13adec, 0x1ce13adf0, 0x1ce13adf4, 0x1ce13adf8, 0x1ce13adfc, 0x1ce13ae00, 0x1ce13ae04, 0x1ce13ae08, 0x1ce13ae0c, 0x1ce13ae10, 0x1ce13ae14, 0x1ce13ae18, 0x1ce13ae1c, 0x1ce13ae20, 0x1ce13ae24, 0x1ce13ae28, 0x1ce13ae2c, 0x1ce13ae30, 0x1ce13ae34, 0x1ce13ae38, 0x1ce13ae3c, 0x1ce13ae40, 0x1ce13ae44, 0x1ce13ae48, 0x1ce13ae4c, 0x1ce13ae50, 0x1ce13ae54, 0x1ce13ae58, 0x1ce13ae5c, 0x1ce13ae60, 0x1ce13ae64, 0x1ce13ae68, 0x1ce13ae6c, 0x1ce13ae70, 0x1ce13ae74, 0x1ce13ae78, 0x1ce13ae7c, 0x1ce13ae80, 0x1ce13ae84, 0x1ce13ae88, 0x1ce13ae8c, 0x1ce13ae90, 0x1ce13ae94, 0x1ce13ae98, 0x1ce13ae9c, 0x1ce13aea0, 0x1ce13aea4, 0x1ce13aea8, 0x1ce13aeac
    let t_1ce13aecc = unread_0x1cdeb0ba8(0x1e790c850, 0x1ce1f2290)
    // 0x1ce13aed0, 0x1ce13aed4, 0x1ce13aed8, 0x1ce13aedc, 0x1ce13aee0, 0x1ce13aee4, 0x1ce13aee8, 0x1ce13aeec, 0x1ce13aef0, 0x1ce13aef4
    let t_1ce13aef8 = unread_0x1cdeb0ba8(0x1e790c678, 0x1ce1eba60)
    // 0x1ce13aefc, 0x1ce13af00, 0x1ce13af04, 0x1ce13af08, 0x1ce13af0c, 0x1ce13af10, 0x1ce13af14, 0x1ce13af18, 0x1ce13af1c, 0x1ce13af20, 0x1ce13af24, 0x1ce13af28, 0x1ce13af2c, 0x1ce13af30, 0x1ce13af34, 0x1ce13af38, 0x1ce13af3c, 0x1ce13af40, 0x1ce13af44, 0x1ce13af48, 0x1ce13af4c, 0x1ce13af50, 0x1ce13af54
    let t_1ce13af58 = unread_0x1cdebcc50(0x1e790c860, 0x1e790c850, 0x1ce1f2290, unread_0x1e0108da0())
    // 0x1ce13af5c, 0x1ce13af60, 0x1ce13af64, 0x1ce13af68, 0x1ce13af6c, 0x1ce13af70, 0x1ce13af74, 0x1ce13af78, 0x1ce13af7c, 0x1ce13af80, 0x1ce13af84, 0x1ce13af88, 0x1ce13af8c, 0x1ce13af90, 0x1ce13af94, 0x1ce13af98, 0x1ce13af9c, 0x1ce13afa0, 0x1ce13afa4
    let t_1ce13afa8 = unread_0x1cdebcc50(0x1e790c680, 0x1e790c678, 0x1ce1eba60, unread_0x1e01098a0())
    // 0x1ce13afac, 0x1ce13afb0, 0x1ce13afb4, 0x1ce13afb8, 0x1ce13afbc, 0x1ce13afc0, 0x1ce13afc4, 0x1ce13afc8, 0x1ce13afcc, 0x1ce13afd0, 0x1ce13afd4, 0x1ce13afd8, 0x1ce13afdc, 0x1ce13afe0, 0x1ce13afe4, 0x1ce13afe8, 0x1ce13afec, 0x1ce13aff0, 0x1ce13aff4, 0x1ce13aff8, 0x1ce13affc, 0x1ce13b000, 0x1ce13b004, 0x1ce13b008, 0x1ce13b00c, 0x1ce13b010, 0x1ce13b014, 0x1ce13b018, 0x1ce13b01c, 0x1ce13b020, 0x1ce13b024, 0x1ce13b028
    let t_1ce13b02c = unread_0x1ce13b02c()
    // 0x1ce13b030, 0x1ce13b034, 0x1ce13b038, 0x1ce13b03c, 0x1ce13b040, 0x1ce13b044, 0x1ce13b048, 0x1ce13b04c, 0x1ce13b050, 0x1ce13b054, 0x1ce13b058
    let t_1ce13b060 = unread_0x1cdebcc50(0x1e790c238, 0x1e790c240, 0x1ce20f0a00, unread_0x1e0167a40())
    // 0x1ce13b064
    let t_1ce13b068 = unread_0x1cdeee668()
    // 0x1ce13b06c, 0x1ce13b070, 0x1ce13b074, 0x1ce13b078, 0x1ce13b07c, 0x1ce13b080, 0x1ce13b084, 0x1ce13b088, 0x1ce13b08c, 0x1ce13b090, 0x1ce13b094, 0x1ce13b098, 0x1ce13b09c, 0x1ce13b0a0, 0x1ce13b0a4, 0x1ce13b0a8, 0x1ce13b0ac, 0x1ce13b0b0, 0x1ce13b0b4, 0x1ce13b0b8, 0x1ce13b0bc, 0x1ce13b0c0, 0x1ce13b0c4, 0x1ce13b0c8, 0x1ce13b0cc, 0x1ce13b0d0
    return unread_0x1cdee8944(t_1ce13a894, unread_0x1ce13d210, ctx_1ce13a8c0, t_1ce13a928, t_1ce13b02c, t_1ce13b060, t_1ce13b068)
}

func unread_0x1ce20f0a08() -> Any { fatalError("UNREAD 0x1ce20f0a08") }
func unread_0x1cdeee930(_ a: Int, _ b: (Any, Any, Any, Any)) -> Any { fatalError("UNREAD 0x1cdeee930") }
func unread_0x1cdeb0b54(_ a: Int, _ b: Int) -> Any { fatalError("UNREAD 0x1cdeb0b54") }
func unread_0x1cdeb0ba8(_ a: Int, _ b: Int) -> Any { fatalError("UNREAD 0x1cdeb0ba8") }
func unread_0x1cdebcc50(_ a: Int, _ b: Int, _ c: Int, _ d: Any) -> Any { fatalError("UNREAD 0x1cdebcc50") }
func unread_0x1cdeee668() -> Any { fatalError("UNREAD 0x1cdeee668") }
func unread_0x1cdee8944(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any, _ f: Any, _ g: Any) -> Any { fatalError("UNREAD 0x1cdee8944") }
func unread_0x1ce13d210() -> Any { fatalError("UNREAD 0x1ce13d210") }
func unread_0x1ce13b02c() -> Any { fatalError("UNREAD 0x1ce13b02c") }
func unread_0x1e0108da0() -> Any { fatalError("UNREAD 0x1e0108da0") }
func unread_0x1e01098a0() -> Any { fatalError("UNREAD 0x1e01098a0") }
func unread_0x1e0167a40() -> Any { fatalError("UNREAD 0x1e0167a40") }

// 0x1ce13a7dc
// 0x1ce13a814
func fn_1ce13a814(_ capturedFirst: Any, _ capturedSecond: Any) -> Any {
    // 0x1cdeee930
    // 0x1cdec5608
    // 0x1cdee709c
    // 0x1cdedf9bc
    // 0x1cdee2878
    // 0x1cdee0c74
    // 0x1cdee8944
    return unread_1ce13a814_foreach()
}
// UNREAD 0x1ce13a814
func unread_1ce13a814_foreach() -> Any { fatalError("UNREAD 0x1ce13a814") }
// 0x1cdec5608
// 0x1cdee709c
// 0x1cdedf9bc
// 0x1cdee2878
func unread_0x1cdee2878(_ request: Int, _ a: Any, _ b: Any) -> Any { fatalError("UNREAD 0x1cdee2878") }
// 0x1cdee0c74
// 0x1cdee8944
// 0x1cdee8944
func fn_1cdee8944(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any) -> Any {
    // 0x1cdee8968
    _ = unread_1cdee8944_forEachCreate(a, b, c, d, e)
    // 0x1cdee8994
    return unread_1cdee8944_witness(a, e)
}

// UNREAD 0x1cdee8944
func unread_1cdee8944_forEachCreate(_ a: Any, _ b: Any, _ c: Any, _ d: Any, _ e: Any) -> Any { fatalError("UNREAD 0x1cdee8944") }

// UNREAD 0x1cdee8944
func unread_1cdee8944_witness(_ a: Any, _ e: Any) -> Any { fatalError("UNREAD 0x1cdee8944") }

// 0x1cdee8cd0
func fn_1cdee8cd0(_ a: Any) -> (Any, Any) {
    // 0x1cdec63ac
    _ = unread_1cdec63ac_metadata(0)
    // 0x1ce1b1dbc
    return (a, fn_1ce1b1dbc(false, 1))
}

// UNREAD 0x1cdec63ac
func unread_1cdec63ac_metadata(_ a: Int) -> Any { fatalError("UNREAD 0x1cdec63ac") }

// 0x1ce1b1dbc
func fn_1ce1b1dbc(_ a: Bool, _ b: Int) -> Any {
    if b == 1 {
        // 0x1cdeef2a8
        return LazyState(wrappedValue: unread_1cdeef2a8())
    }
    // 0x1cdeb0b54
    let flag = unread_1ce1b1dbc_flag(a, b)
    // 0x1ce1b1dbc
    let buffer = unread_1ce1b1dbc_buffer(flag)
    // 0x1ce09f878
    unread_1ce09f878(buffer)
    // 0x1ce09f8e0
    unread_1ce09f8e0(buffer)
    // 0x1cdf212d0
    return unread_1cdf212d0(a, b)
}

// UNREAD 0x1cdeef2a8
func unread_1cdeef2a8() -> Any { fatalError("UNREAD 0x1cdeef2a8") }

// UNREAD 0x1ce1b1dbc
func unread_1ce1b1dbc_flag(_ a: Bool, _ b: Int) -> Bool { fatalError("UNREAD 0x1ce1b1dbc") }

// UNREAD 0x1ce1b1dbc
func unread_1ce1b1dbc_buffer(_ flag: Bool) -> Any { fatalError("UNREAD 0x1ce1b1dbc") }

// UNREAD 0x1ce09f878
func unread_1ce09f878(_ buffer: Any) { fatalError("UNREAD 0x1ce09f878") }

// UNREAD 0x1ce09f8e0
func unread_1ce09f8e0(_ buffer: Any) { fatalError("UNREAD 0x1ce09f8e0") }

// UNREAD 0x1cdf212d0
func unread_1cdf212d0(_ a: Bool, _ b: Int) -> Any { fatalError("UNREAD 0x1cdf212d0") }


// 0x1ce13a8b8
func unread_1ce13a8b8() -> some View { fatalError("UNREAD 0x1ce13a8b8") }

func unread_1ce13a8c0() -> some View {
// 0x1ce13a8c0
// 0x1ce13a8f4
// 0x1ee6b4000
// 0x1d013fa40
// 0x1cdeb0b54
// 0x1cdec5608
// 0x1cdee709c
// 0x1d0149bb0
// 0x1cdedf9bc
// 0x1cdee2878
// 0x1d0148d90
// 0x1d013fe10
// 0x1cdeee7e4
// 0x1d0152fb0
// 0x1cdee0c74
// 0x1d0148ba0
// 0x1d013fcd0
// 0x1d013fcc0
// 0x1d013e280
// 0x1d014bf50
// 0x1d0152fa0
// 0x1cdeb0ba8
// 0x1cdebcc50
// 0x1cdeee668
// 0x1ce13d210
// UNREAD 0x1cdee8944
fatalError("UNREAD 0x1ce13a8c0")
}

// 0x1ce13a8f8, 0x1ce13a914

// 0x1ce13a918
// UNREAD 0x1ce13a944, 0x1e790c240, 0x1ce20f0a00, 0x1cdeb0b54
// 0x1ce13a948
func fn_1ce13a948() -> some View {
    // 0x1cdebcc50
    unread_0x1cdee8944(unread_0x1cdeee7e4(), unread_0x1ce13d210())
}

// UNREAD 0x1ce13a944
func unread_1ce13a944() -> some View { fatalError("UNREAD 0x1ce13a944") }

// 0x1ce13a960
func fn_1ce13a960(_ capturedFirst: Any, _ capturedSecond: Any) -> Any {
    // 0x1ce13a964, 0x1ce13a96c, 0x1ce13a974, 0x1ce13a978, 0x1ce13a990, 0x1ce13a9ac, 0x1ce13a9b8
    // 0x1ce13a9e0, 0x1ce13aa20, 0x1ce13aa5c, 0x1ce13aa6c, 0x1ce13aa80, 0x1ce13aa94, 0x1ce13aab0
    // 0x1ce13aae0, 0x1ce13ab00, 0x1ce13ab24, 0x1ce13ab34, 0x1ce13ab48, 0x1ce13ab64, 0x1ce13ab7c
    // 0x1ce13ab90, 0x1ce13aba8, 0x1ce13abc4, 0x1ce13abe0, 0x1ce13ac08, 0x1ce13ac2c, 0x1ce13ac58
    // 0x1ce13ac7c, 0x1ce13acb4, 0x1ce13acc8, 0x1ce13acdc, 0x1ce13ad00, 0x1ce13ad34, 0x1ce13ad58
    // 0x1ce13ad7c, 0x1ce13ad94, 0x1ce13adb4, 0x1ce13adcc, 0x1ce13adf4, 0x1ce13ae20, 0x1ce13ae4c
    // 0x1ce13ae7c, 0x1ce13aeac, 0x1ce13aecc, 0x1ce13aedc, 0x1ce13aef8, 0x1ce13af08, 0x1ce13af14
    // 0x1ce13af2c, 0x1ce13af58, 0x1ce13af78, 0x1ce13afa8, 0x1ce13afc8, 0x1ce13b000, 0x1ce13b02c
    // 0x1ce13b060, 0x1ce13b068, 0x1ce13b0b0
    return unread_0x1cdee8944(unread_1ce13a960_data(), unread_1ce13a960_key(), unread_1ce13a960_content(), unread_1ce13a960_metadata(), unread_1ce13a960_cached())
}
// UNREAD 0x1ce13a960
func unread_1ce13a960_data() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_key() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_content() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_metadata() -> Any { fatalError("UNREAD 0x1ce13a960") }
// UNREAD 0x1ce13a960
func unread_1ce13a960_cached() -> Any { fatalError("UNREAD 0x1ce13a960") }
// 0x1ce13a964, 0x1ce13a978
// 0x1ce13a97c, 0x1ce13a9b4, 0x1cdedf9bc, 0x1cdee2878
// 0x1ce13a9b8
// 0x1ce13aa1c
// 0x1cdeee7e4

// 0x1ce13aa24, 0x1ce13aa84
// 0x1ce13aa88, 0x1ce13aab0, 0x1cdee0c74, 0x1e0107000
// 0x1ce13aab4, 0x1ce13ab48
// 0x1ce13ab4c, 0x1ce13ab6c, 0x1e010b000
// 0x1ce13ab70, 0x1ce13ab90
// 0x1ce13ab94, 0x1ce13abc4, 0x1e0107000
// 0x1ce13abc8, 0x1ce13ac08, 0x1e0106000, 0x1ce20f000
// 0x1ce13ac0c
// 0x1ce13ac8c, 0x1ce1ff000, 0x1ce20f000, 0x1e0108000
// 0x1ce13ac90, 0x1ce13ad0c, 0x1e0107000
// 0x1ce13ad10
// 0x1ce13ad98
// 0x1ce13ad9c
// 0x1ce13adf8
func fn_1ce13adf8<Item: Hashable, Content: View>(_ values: [Item], _ content: @escaping (Item) -> Content) -> some View {
    ForEach(values, id: \.self) { id in
        content(id)
    }
}
// 0x1ce13adf8, 0x1ce13ae20
// UNREAD 0x1ce13ae24, 0x1ce13ae80, 0x1e0107000, 0x1e0106000
// 0x1ce13ae84, 0x1ce13af30, 0x1e010a000
// 0x1ce13af34, 0x1ce13afcc, 0x1e790c678, 0x1e790c680, 0x1e790c898, 0x1e0108000, 0x1cdeee7e4
// UNREAD 0x1ce13afd0, 0x1ce13b030, 0x1e010a000
// 0x1e0167000
// 0x1ce13b034, 0x1ce13b060, 0x1e790c238, 0x1ce20f000, 0x1cdebcc50
// 0x1ce13b068, 0x1ce13b070, 0x1cdeee668
// 0x1ce13b070, 0x1ce13b0b0, 0x1cdee8944, 0x1ce13d210
// 0x1cdee8944
// 0x1ce13b0b4, 0x1ce13b0d0

// 0x1ce13a7b8
// 0x1cdee8944
// 0x1e8d38a30

// 0x1cdee8944

// UNREAD 0x1ce13a8f8
func unread_1ce13a8f8() {
    fatalError("UNREAD 0x1ce13a8f8")
}

// 0x1cdfff154
func fn_1cdfff154<Value>(_ storedValue: Value, isInstalled: Bool) -> Value {
    if isInstalled { return storedValue }
    fn_1cdfff204()                                          // 0x1cdfff204
    let values = EnvironmentValues()                        // 0x1cdfff2c8
    return unread_1cdfff2d8(values, storedValue)
}

// 0x1cdfff204
func fn_1cdfff204() {
    os_log(.fault, log: unread_1cdfff20c(), "Accessing Environment<\("BackgroundArtwork", privacy: .public)>'s value outside of being installed on a View. This will always read the default value and will not update.")
}

// UNREAD 0x1cdfff20c
func unread_1cdfff20c() -> OSLog {
    fatalError("UNREAD 0x1cdfff20c")
}

// UNREAD 0x1ce13ae24
func unread_0x1ce13ae24() -> some View {
    fatalError("UNREAD 0x1ce13ae24")
}

// UNREAD 0x1ce13afd0
func unread_0x1ce13afd0() {
    fatalError("UNREAD 0x1ce13afd0")
}

// UNREAD 0x1cdfff2d8
func unread_1cdfff2d8<Value>(_ values: EnvironmentValues, _ keyPath: Value) -> Value {
    fatalError("UNREAD 0x1cdfff2d8")
}
#endif
