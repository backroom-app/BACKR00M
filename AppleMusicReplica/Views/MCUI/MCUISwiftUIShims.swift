import SwiftUI

@_silgen_name("$s7SwiftUI11TransactionV16_animationReasons6UInt32VSgvg")
private func swiftUIAnimationReasons(_ transaction: Transaction) -> UInt32?

@_silgen_name("$s7SwiftUI11TransactionV16_animationReasons6UInt32VSgvs")
private func swiftUISetAnimationReasons(_ value: UInt32?, _ transaction: inout Transaction)

@_silgen_name("$s7SwiftUI11TransactionV23_animationFrameIntervalSdSgvg")
private func swiftUIAnimationFrameInterval(_ transaction: Transaction) -> Double?

@_silgen_name("$s7SwiftUI11TransactionV23_animationFrameIntervalSdSgvs")
private func swiftUISetAnimationFrameInterval(_ value: Double?, _ transaction: inout Transaction)

extension MCUI {
    struct Unchecked<Value>: @unchecked Sendable {
        let value: Value
    }

    struct UncheckedWeak<Value: AnyObject>: @unchecked Sendable {
        weak var value: Value?
    }
}

extension Transaction {
    var animationFrameInterval: Double? {
        get { swiftUIAnimationFrameInterval(self) }
        set { swiftUISetAnimationFrameInterval(newValue, &self) }
    }

    var animationReasons: UInt32 {
        get { swiftUIAnimationReasons(self) ?? 0 }
        set { swiftUISetAnimationReasons(newValue, &self) }
    }
}

extension Text {
    struct Sizing {
        static var adjustsForOversizedCharacters: Text.Sizing { Text.Sizing() }
    }
}

extension View {
    func textSizing(_ sizing: Text.Sizing) -> some View { self }
}
