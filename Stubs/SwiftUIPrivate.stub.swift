// Declaration-only stand-ins for SwiftUI types that SwiftUICore exports but no SDK interface declares.
// @_originallyDefinedIn makes every symbol mangle as module SwiftUI, so uses link to the real
// SwiftUICore implementation (symbols listed in the SDK's SwiftUICore.tbd). Only the .swiftinterface ships.
import SwiftUI

/// SwiftUI.LazyState ($s7SwiftUI9LazyStateVMn). Surface = what MediaCoreUI 27.0.1 calls.
@available(iOS 13.0, macOS 10.15, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 13.0, macOS 10.15)
@propertyWrapper
public struct LazyState<Value>: DynamicProperty {
  public init(wrappedValue: @autoclosure @escaping () -> Value) { fatalError() }   // ...wrappedValueACyxGxyXA_tcfC
  public var wrappedValue: Value {                                                   // ...wrappedValuexvg / xvs
    get { fatalError() }
    nonmutating set { fatalError() }
  }
  public var projectedValue: Binding<Value> { fatalError() }                        // ...projectedValueAA7BindingVyxGvg
  public enum Storage {
    case thunk(() -> Value)
    case value(Value)
  }
}

@available(iOS 13.0, macOS 10.15, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 13.0, macOS 10.15)
@propertyWrapper
public struct LazyState2<Value>: DynamicProperty {
  public init(wrappedValue: @autoclosure @escaping () -> Value) { fatalError() }
  public var wrappedValue: Value {
    get { fatalError() }
  }
}

@available(iOS 13.0, macOS 10.15, *)
extension Transaction {
  public var animationFrameInterval: Double? {
    get { fatalError() }
    set { fatalError() }
  }
}

@available(iOS 13.0, macOS 10.15, *)
extension Text {
  public struct Sizing {
    public static var adjustsForOversizedCharacters: Text.Sizing { fatalError() }
  }
}

@available(iOS 13.0, macOS 10.15, *)
extension View {
  public func textSizing(_ sizing: Text.Sizing) -> some View { self }
}

@available(iOS 13.0, macOS 10.15, *)
extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
  @_silgen_name("$s7SwiftUI15ModifiedContentVA2A31AccessibilityAttachmentModifierVRs_rlE27accessibilityAutomationTypeyACyxAEGs6UInt64VF")
  public func accessibilityAutomationType(_ type: UInt64) -> ModifiedContent<Content, AccessibilityAttachmentModifier> { fatalError() }
  @_silgen_name("$s7SwiftUI15ModifiedContentVA2A31AccessibilityAttachmentModifierVRs_rlE28accessibilityCustomAttribute_5valueACyxAEGSS_SbtF")
  public func accessibilityCustomAttribute(_ name: String, value: Bool) -> ModifiedContent<Content, AccessibilityAttachmentModifier> { fatalError() }
}
