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
extension ModifiedContent where Modifier == AccessibilityAttachmentModifier {
  @_silgen_name("$s7SwiftUI15ModifiedContentVA2A31AccessibilityAttachmentModifierVRs_rlE27accessibilityAutomationTypeyACyxAEGs6UInt64VF")
  public func accessibilityAutomationType(_ type: UInt64) -> ModifiedContent<Content, AccessibilityAttachmentModifier> { fatalError() }
  @_silgen_name("$s7SwiftUI15ModifiedContentVA2A31AccessibilityAttachmentModifierVRs_rlE28accessibilityCustomAttribute_5valueACyxAEGSS_SbtF")
  public func accessibilityCustomAttribute(_ name: String, value: Bool) -> ModifiedContent<Content, AccessibilityAttachmentModifier> { fatalError() }
}

@available(iOS 13.0, macOS 10.15, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 13.0, macOS 10.15)
public struct PPTTestCase {
  public struct Name {
    public init(_ name: String) { fatalError() }
  }
  public func startTest() { fatalError() }
  public func finishTest() { fatalError() }
}

@available(iOS 13.0, macOS 10.15, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 13.0, macOS 10.15)
extension View {
  public func onTest(_ name: PPTTestCase.Name, handler: @escaping (PPTTestCase) -> Void) -> some View { self }
}

@available(iOS 15.0, macOS 12.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 15.0, macOS 12.0)
public struct _Glass {
  public static var regular: _Glass { fatalError() }
  public static func explicit(_ material: Material) -> _Glass { fatalError() }
}

@available(iOS 15.0, macOS 12.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 15.0, macOS 12.0)
extension Material {
  public struct _GlassVariant {
    public static var regular: Material._GlassVariant { fatalError() }
    public func adaptive(colorScheme: ColorScheme) -> Material._GlassVariant { fatalError() }
  }
  public static func _glass(_ variant: Material._GlassVariant) -> Material { fatalError() }
}

@available(iOS 15.0, macOS 12.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 15.0, macOS 12.0)
extension View {
  public func _glassEffect<S: Shape>(_ glass: _Glass, in shape: S) -> some View { self }
}

@available(iOS 14.0, macOS 11.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 14.0, macOS 11.0)
extension View {
  public func lineHeightMultiple(_ multiple: CGFloat) -> some View { self }
}

@available(iOS 13.0, macOS 10.15, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 13.0, macOS 10.15)
public protocol PPTTestHost {
  func runTest(_ name: String, options: [AnyHashable: Any])
}

@available(iOS 15.0, macOS 12.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 15.0, macOS 12.0)
extension EnvironmentValues {
  public var tintColor: Color? {
    get { fatalError() }
    set { fatalError() }
  }
}

@available(iOS 13.0, macOS 10.15, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 13.0, macOS 10.15)
extension EnvironmentValues {
  public var foregroundColor: Color? {
    get { fatalError() }
    set { fatalError() }
  }
}

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 26.0, macOS 26.0)
extension Text {
  public struct Measurements {
    public init() { fatalError() }
    public struct Context {
      public init(writingMode: Text.WritingMode?, textSuffix: Text.Suffix?) { fatalError() }
    }
    public func size(of text: Text, in size: CGSize, context: Text.Measurements.Context) -> CGSize { fatalError() }
  }
  public struct WritingMode {}
  public struct Suffix {}
}

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 26.0, macOS 26.0)
public struct ListAccessoryVisibility: Equatable {
  public static var automatic: ListAccessoryVisibility { fatalError() }
  public static var always: ListAccessoryVisibility { fatalError() }
  public static var never: ListAccessoryVisibility { fatalError() }
  public static var editing: ListAccessoryVisibility { fatalError() }
  public static func == (lhs: ListAccessoryVisibility, rhs: ListAccessoryVisibility) -> Bool { fatalError() }
}

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 26.0, macOS 26.0)
extension View {
  public func listReorderControlVisibility(_ visibility: ListAccessoryVisibility) -> some View { self }
  public func listPadding(_ edges: Edge.Set, _ length: CGFloat) -> some View { self }
}

@available(iOS 26.0, macOS 26.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 26.0, macOS 26.0)
extension ScrollViewProxy {
  public func scrollTo(rect: CGRect, anchor: UnitPoint?) { fatalError() }
}
