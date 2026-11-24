import SwiftUI
import UIKit

struct ZoomLabMixedGrid: View {
    let colors: [Color]
    let close: () -> Void
    @State private var registry = ZoomLabMixedRegistry()

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .leading),
        count: 2
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: MediaGrid.gap) {
                    ForEach(colors.indices, id: \.self) { index in
                        Button { push(index) } label: {
                            ZoomLabSquare(number: index + 1, color: colors[index])
                                .background(ZoomLabMixedAnchor(index: index, registry: registry))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 13.0)
                .padding(.horizontal, 20.0)
                .background(ZoomLabMixedProbe(registry: registry).frame(width: 0, height: 0))
            }
            .background(Color.black)
            .navigationTitle("Zoom Lab Mixed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { close() } label: { Image(systemName: "xmark") }
                }
            }
        }
        .tint(nil)
    }

    private func push(_ index: Int) {
        TouchLog.log("mixed lab tile tapped \(index + 1)")
        guard let nav = registry.navigationController else {
            TouchLog.log("mixed lab nav found=false class=nil")
            return
        }
        TouchLog.log("mixed lab push during transition=\(nav.transitionCoordinator != nil)")
        let page = ZoomLabMixedPageController(label: "mixed lab", number: index + 1, color: colors[index])
        page.preferredTransition = .zoom { [registry] _ in registry.view(for: index) }
        nav.pushViewController(page, animated: true)
    }
}

@MainActor
final class ZoomLabMixedRegistry {
    private final class WeakView {
        weak var view: UIView?
        init(_ view: UIView) { self.view = view }
    }

    private var anchors: [Int: WeakView] = [:]
    weak var probe: UIViewController?

    var navigationController: UINavigationController? { probe?.navigationController }

    func register(_ view: UIView, for index: Int) {
        anchors[index] = WeakView(view)
    }

    func view(for index: Int) -> UIView? {
        anchors[index]?.view
    }
}

private struct ZoomLabMixedAnchor: UIViewRepresentable {
    let index: Int
    let registry: ZoomLabMixedRegistry

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        registry.register(view, for: index)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        registry.register(view, for: index)
    }
}

struct ZoomLabMixedProbe: UIViewControllerRepresentable {
    let registry: ZoomLabMixedRegistry

    func makeUIViewController(context: Context) -> ProbeController {
        let probe = ProbeController()
        registry.probe = probe
        return probe
    }

    func updateUIViewController(_ probe: ProbeController, context: Context) {
        registry.probe = probe
    }

    final class ProbeController: UIViewController {
        override func loadView() {
            let view = UIView()
            view.isUserInteractionEnabled = false
            self.view = view
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            report()
        }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            report()
        }

        private func report() {
            let name = navigationController.map { String(describing: type(of: $0)) } ?? "nil"
            TouchLog.log("mixed lab nav found=\(navigationController != nil) class=\(name)")
        }
    }
}

final class ZoomLabMixedPageController: UIHostingController<ZoomLabMixedPage> {
    private let label: String
    private let number: Int

    init(label: String, number: Int, color: Color) {
        self.label = label
        self.number = number
        super.init(rootView: ZoomLabMixedPage(number: number, color: color))
    }

    @available(*, unavailable)
    @MainActor required dynamic init?(coder aDecoder: NSCoder) { nil }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        TouchLog.log("\(label) page APPEAR \(number)")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        TouchLog.log("\(label) page DISAPPEAR \(number)")
    }
}

struct ZoomLabMixedPage: View {
    let number: Int
    let color: Color

    var body: some View {
        color
            .ignoresSafeArea()
            .overlay {
                Text("\(number)")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
            }
    }
}

struct ZoomLabMixed2Grid: View {
    let colors: [Color]
    let close: () -> Void
    @State private var registry = ZoomLabMixedRegistry()

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .leading),
        count: 2
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: MediaGrid.gap) {
                    ForEach(colors.indices, id: \.self) { index in
                        ZoomLabHostedTile(index: index, color: colors[index], registry: registry)
                            .aspectRatio(1, contentMode: .fit)
                            .overlay {
                                Color.clear
                                    .contentShape(Rectangle())
                                    .onTapGesture { push(index) }
                            }
                    }
                }
                .padding(.top, 13.0)
                .padding(.horizontal, 20.0)
                .background(ZoomLabMixedProbe(registry: registry).frame(width: 0, height: 0))
            }
            .background(Color.black)
            .navigationTitle("Zoom Lab Mixed 2")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { close() } label: { Image(systemName: "xmark") }
                }
            }
        }
        .tint(nil)
    }

    private func push(_ index: Int) {
        TouchLog.log("mixed2 tile tapped \(index + 1)")
        guard let nav = registry.navigationController else {
            TouchLog.log("mixed2 nav found=false")
            return
        }
        TouchLog.log("mixed2 push during transition=\(nav.transitionCoordinator != nil)")
        let page = ZoomLabMixedPageController(label: "mixed2", number: index + 1, color: colors[index])
        page.preferredTransition = .zoom { [registry] _ in
            let source = registry.view(for: index)
            let size = source?.bounds.size ?? .zero
            TouchLog.log(
                "mixed2 source \(index + 1) size=\(Int(size.width))x\(Int(size.height)) "
                    + "subviews=\(source?.subviews.count ?? -1) inWindow=\(source?.window != nil)"
            )
            return source
        }
        nav.pushViewController(page, animated: true)
    }
}

private struct ZoomLabHostedTile: UIViewRepresentable {
    let index: Int
    let color: Color
    let registry: ZoomLabMixedRegistry

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        container.clipsToBounds = true
        let content = UIHostingConfiguration { ZoomLabSquare(number: index + 1, color: color) }
            .margins(.all, 0)
            .makeContentView()
        content.frame = container.bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(content)
        registry.register(container, for: index)
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        registry.register(container, for: index)
    }
}
