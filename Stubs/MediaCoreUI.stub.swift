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
import MetalKit
public struct MetalContext {
  public static var shared: MetalContext? { fatalError() }
  public var device: any MTLDevice { fatalError() }
  public var supportsBGRA10: Bool { fatalError() }
}
public class SpectrumAnalysis {
  public var delayCount: Int { get { fatalError() } set {} }
}
@MainActor public protocol BackdropObserver: AnyObject {
  func didChangeState(renderer: Backdrop.CompositeRenderer)
}
public enum Backdrop {
  public struct ViewConfiguration {}
  public static var PerformanceConcessions: (preferredFramesPerSecond: Int, transitionFramesPerSecond: Int, blurDownsample: Int) { fatalError() }
  public class CompositeRenderer: NSObject, MTKViewDelegate {
    public init(context: MetalContext, configuration: ViewConfiguration?) { fatalError() }
    final public var context: MetalContext { fatalError() }
    public var isBehindLyrics: Bool { get { fatalError() } set {} }
    public var spectrumAnalysis: SpectrumAnalysis { fatalError() }
    public var crossfadeDuration: Float { get { fatalError() } set {} }
    public var framebufferPixelFormat: MTLPixelFormat { get { fatalError() } set {} }
    public var observer: (any BackdropObserver)? { get { fatalError() } set {} }
    public func preferredFramesPerSecond(for device: any MTLDevice) -> Int { fatalError() }
    final public func setPlaceholderColor(_ color: UIColor, animated: Bool) {}
    final public func setImage(_ image: UIImage?, animated: Bool) {}
    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
    public func draw(in view: MTKView) {}
  }
}
