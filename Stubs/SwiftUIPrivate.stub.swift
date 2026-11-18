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
