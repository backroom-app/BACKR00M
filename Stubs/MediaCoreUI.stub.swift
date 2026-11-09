// Declaration-only stand-in for Apple's private MediaCoreUI.BackdropView. Only its
// .swiftinterface ships (Stubs/gen.sh), so every use links to the system's real framework.
import SwiftUI
public struct BackdropView: UIViewRepresentable {
  public init(image: UIImage?, useMask: Bool) { fatalError() }
  public func makeUIView(context: Context) -> UIView { fatalError() }
  public func updateUIView(_ v: UIView, context: Context) {}
}
public extension View {
  func backdropIntensity(_ intensity: Float) -> some View { self }
}
