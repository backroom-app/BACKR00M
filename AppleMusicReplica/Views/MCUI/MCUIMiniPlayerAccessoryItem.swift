import SwiftUI

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce13d210
    // 0x1ce13b0d4
    struct MiniPlayerAccessoryItem: View {
        let element: UnsafeRawPointer
        let x2: UInt
        let x3: UInt
        let x4: UInt
        let x5: UInt

        init(element: UnsafeRawPointer, x2: UInt, x3: UInt, x4: UInt, x5: UInt) {
            self.element = element
            self.x2 = x2
            self.x3 = x3
            self.x4 = x4
            self.x5 = x5
        }

        var body: some View {
            let x21 = x2
            let x20 = x4
            let elementWords = [element.load(as: UInt.self), element.load(fromByteOffset: 8, as: UInt.self)]
            let elementFlags = element.load(fromByteOffset: 0x10, as: UInt16.self)
            // 0x1ce13b284
            let x22 = unread_1cdec5608(0xff, x21, x20)
            // 0x1ce13b29c
            let x2Second = unread_1cdee709c(0xff, x21, x20)
            // 0x1ce13b2c8
            let x24 = unread_1cdedf9bc(0xff, x21, x20)
            // 0x1ce13b2e0
            let x22Second = unread_1cdee2878(0xff, x21, x20)
            // 0x1ce13b3cc
            let x1Third = unread_1cdee0c74(0xff, x21, x20)
            // 0x1ce13bae4
            let x27 = unread_1cdeee930(0, [x2, x3])
            // 0x1ce13bafc
            let (elementAfterLookup, w1Frame0xc) = unread_1cdee2dac(elementWords, elementFlags, x27)
            // 0x1ce13bb3c
            unread_1cdee2d84([x2, x3], x2Second)
            // 0x1ce13bb64
            return unread_1ce13b0d4_base(x22, x22Second, x24, x1Third, x27, elementAfterLookup, w1Frame0xc)
                // UNREAD 0x1d014ba30
                .modifier(unread_1ce13b0d4_modifier())
                // UNREAD 0x1d014b8f0
                .frame(alignment: .center)
                // 0x1d014b250
                .dynamicTypeSize(unread_1ce13b0d4_dynamicTypeSize())
                // 0x1d014afa0
                .hoverEffect(unread_1ce13b0d4_hoverEffect(), isEnabled: true)
        }
    }
}

// UNREAD 0x1ce13b0d4
func unread_1ce13b0d4_base(
    _ x22: UInt, _ x22Second: UInt, _ x24: UInt, _ x1Third: UInt,
    _ x27: UInt, _ elementAfterLookup: UInt, _ w1Frame0xc: UInt32
) -> AnyView {
    fatalError("UNREAD 0x1ce13b0d4")
}

// UNREAD 0x1d014ba30
func unread_1ce13b0d4_modifier<M: ViewModifier>() -> M {
    fatalError("UNREAD 0x1d014ba30")
}

// UNREAD 0x1d014b250
func unread_1ce13b0d4_dynamicTypeSize() -> DynamicTypeSize {
    fatalError("UNREAD 0x1d014b250")
}

// UNREAD 0x1d014afa0
func unread_1ce13b0d4_hoverEffect<E: CustomHoverEffect>() -> E {
    fatalError("UNREAD 0x1d014afa0")
}

// UNREAD 0x1cdec5608
func unread_1cdec5608(_ w0: UInt32, _ x1: UInt, _ x2: UInt) -> UInt {
    fatalError("UNREAD 0x1cdec5608")
}

// UNREAD 0x1cdee709c
func unread_1cdee709c(_ w0: UInt32, _ x1: UInt, _ x2: UInt) -> UInt {
    fatalError("UNREAD 0x1cdee709c")
}

// UNREAD 0x1cdedf9bc
func unread_1cdedf9bc(_ w0: UInt32, _ x1: UInt, _ x2: UInt) -> UInt {
    fatalError("UNREAD 0x1cdedf9bc")
}

// UNREAD 0x1cdee2878
func unread_1cdee2878(_ w0: UInt32, _ x1: UInt, _ x2: UInt) -> UInt {
    fatalError("UNREAD 0x1cdee2878")
}

// UNREAD 0x1cdee0c74
func unread_1cdee0c74(_ w0: UInt32, _ x1: UInt, _ x2: UInt) -> UInt {
    fatalError("UNREAD 0x1cdee0c74")
}

// UNREAD 0x1cdeee930
func unread_1cdeee930(_ x0: UInt, _ words: [UInt]) -> UInt {
    fatalError("UNREAD 0x1cdeee930")
}

// UNREAD 0x1cdee2dac
func unread_1cdee2dac(_ words: [UInt], _ flags: UInt16, _ x1: UInt) -> (UInt, UInt32) {
    fatalError("UNREAD 0x1cdee2dac")
}

// UNREAD 0x1cdee2d84
func unread_1cdee2d84(_ frame190: [UInt], _ x2: UInt) {
    fatalError("UNREAD 0x1cdee2d84")
}

// 0x1cdeb0ba8
func fn_1cdeb0ba8(_ cell: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? {
    let word = cell.load(as: UInt.self)
    if word != 0 {
        return UnsafeMutableRawPointer(bitPattern: word & ~1)
    }
    return unread_1cdeb0bb8(cell)
}

// UNREAD 0x1cdeb0bb8
func unread_1cdeb0bb8(_ cell: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? {
    fatalError("UNREAD 0x1cdeb0bb8")
}

// 0x1cdeeea4c
func fn_1cdeeea4c() -> UnsafeMutableRawPointer? {
    if let value = unread_1e790c268() {
        return value
    }
    return unread_1cdeeea5c()
}

// UNREAD 0x1e790c268
func unread_1e790c268() -> UnsafeMutableRawPointer? {
    fatalError("UNREAD 0x1e790c268")
}

// UNREAD 0x1cdeeea5c
func unread_1cdeeea5c() -> UnsafeMutableRawPointer? {
    fatalError("UNREAD 0x1cdeeea5c")
}

// 0x1cdeef930
func fn_1cdeef930() -> UnsafeMutableRawPointer? {
    if let value = unread_1e790c3c0() {
        return value
    }
    return unread_1cdeef940()
}

// UNREAD 0x1e790c3c0
func unread_1e790c3c0() -> UnsafeMutableRawPointer? {
    fatalError("UNREAD 0x1e790c3c0")
}

// UNREAD 0x1cdeef940
func unread_1cdeef940() -> UnsafeMutableRawPointer? {
    fatalError("UNREAD 0x1cdeef940")
}
#endif
