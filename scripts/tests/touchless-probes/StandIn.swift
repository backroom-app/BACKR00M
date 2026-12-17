import Foundation
#if canImport(CoreGraphics)
import CoreGraphics // CGRect.zero lives here on macOS; Linux Foundation has it
#endif

open class UIEvent {}

open class UIView {
    private var interaction = true

    public init(frame: CGRect) {}

    public required init?(coder: NSCoder) {}

    open var isUserInteractionEnabled: Bool {
        get { interaction }
        set { interaction = newValue }
    }

    open func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        isUserInteractionEnabled ? self : nil
    }
}

public struct UIViewRepresentableContext<Representable> {}

public protocol UIViewRepresentable {
    associatedtype UIViewType: UIView
    typealias Context = UIViewRepresentableContext<Self>
    func makeUIView(context: Context) -> UIViewType
    func updateUIView(_ uiView: UIViewType, context: Context)
}

open class UIViewController {
    private var loaded: UIView?

    public init() {}

    open var view: UIView! {
        get {
            if loaded == nil { loadView() }
            return loaded
        }
        set { loaded = newValue }
    }

    open func loadView() { loaded = UIView(frame: .zero) }
}

public struct UIViewControllerRepresentableContext<Representable> {}

public protocol UIViewControllerRepresentable {
    associatedtype UIViewControllerType: UIViewController
    typealias Context = UIViewControllerRepresentableContext<Self>
    func makeUIViewController(context: Context) -> UIViewControllerType
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context)
}
