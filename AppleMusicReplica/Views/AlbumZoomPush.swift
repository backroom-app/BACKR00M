import SwiftUI
import UIKit

@MainActor
final class AlbumZoomGrid {
    private final class WeakView {
        weak var view: UIView?
        init(_ view: UIView) { self.view = view }
    }

    private var anchors: [String: WeakView] = [:]
    fileprivate weak var probe: UIViewController?

    fileprivate func register(_ view: UIView, for id: String) {
        if anchors[id]?.view !== view { anchors[id] = WeakView(view) }
    }

    func open(_ album: LocalAlbum) {
        #if DEBUG
        AlbumDrawClock.tileTapped()
        TouchLog.log("album tile tapped \(album.title)")
        #endif
        AlbumBackdropBlur.prepare(album.artworkURL)
        guard let nav = probe?.navigationController else {
            return TouchLog.log("album push nav found=false")
        }
        TouchLog.log("album push during transition=\(nav.transitionCoordinator != nil)")
        let id = album.id
        let title = album.title
        let page = LocalAlbumView(album: album)
            .onAppear { LaunchProbe.signposter.emitEvent("album push started") }
            .onAppear { TouchLog.log("album page APPEAR \(title)") }
            .onDisappear { TouchLog.log("album page DISAPPEAR \(title)") }
        AlbumPageNavigator(nav: nav).push(page) { [self] in
            let view = self.anchors[id]?.view
            noteAlbumDraw("zoom source asked")
            #if DEBUG
            TouchLog.log("zoom source \(title) found=\(view != nil) inWindow=\(view?.window != nil) size=\(Int(view?.bounds.width ?? -1))x\(Int(view?.bounds.height ?? -1)) subviews=\(view?.subviews.count ?? -1) anchors=\(self.anchors.count)")
            #endif
            return view
        }
        noteAlbumDraw("tap end")
    }
}

@MainActor
struct AlbumPageNavigator {
    weak var nav: UINavigationController?

    func push<Page: View>(_ page: Page, zoomSource: (@MainActor () -> UIView?)? = nil) {
        guard let nav else { return }
        noteAlbumDraw("push start")
        let ref = AlbumPageHostRef()
        let closer = AlbumPageCloser { [weak nav, ref] in
            guard let nav, let host = ref.host, let index = nav.viewControllers.firstIndex(of: host), index > 0 else { return }
            nav.popToViewController(nav.viewControllers[index - 1], animated: true)
        }
        let host = AlbumPageHost(rootView: AnyView(page
            .tint(nil)
            .environment(\.albumPageNavigator, self)
            .environment(\.albumPageCloser, closer)
            .environment(\.albumOpensWithZoom, zoomSource != nil)))
        ref.host = host
        noteAlbumDraw("host init")
        if let zoomSource {
            host.preferredTransition = .zoom { _ in zoomSource() }
        }
        nav.pushViewController(host, animated: true)
        noteAlbumDraw("push returned")
    }
}

@MainActor
private final class AlbumPageHostRef {
    weak var host: UIViewController?
}

final class AlbumPageHost: UIHostingController<AnyView> {
    #if DEBUG
    deinit {
        MainActor.assumeIsolated { noteAlbumDraw("old page freed") }
    }
    #endif

    override func viewDidLoad() {
        super.viewDidLoad()
        noteAlbumDraw("host viewDidLoad")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        noteAlbumDraw("host willAppear")
        setTakesTaps(true)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        noteAlbumDraw("host didAppear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        noteAlbumDraw("old page gone")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        guard isMovingFromParent else { return }
        noteAlbumDraw("old page closing")
        setTakesTaps(false)
        transitionCoordinator?.notifyWhenInteractionChanges { [weak self] context in
            if context.isCancelled { self?.setTakesTaps(true) }
        }
    }

    private func setTakesTaps(_ takes: Bool) {
        guard view.isUserInteractionEnabled != takes else { return }
        view.isUserInteractionEnabled = takes
        #if DEBUG
        TouchLog.log("album page takes taps=\(takes)")
        #endif
    }
}

struct AlbumPageCloser {
    let close: @MainActor () -> Void
}

extension EnvironmentValues {
    @Entry var albumPageNavigator: AlbumPageNavigator?
    @Entry var albumPageCloser: AlbumPageCloser?
    @Entry var albumOpensWithZoom = false
}

@propertyWrapper
struct AlbumPageDismiss: DynamicProperty {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.albumPageCloser) private var closer

    var wrappedValue: AlbumPageDismissAction { AlbumPageDismissAction(dismiss: dismiss, closer: closer) }
}

struct AlbumPageDismissAction {
    let dismiss: DismissAction
    let closer: AlbumPageCloser?

    @MainActor func callAsFunction() {
        if let closer { closer.close() } else { dismiss() }
    }
}

struct AlbumPageLink<Destination: View, Label: View>: View {
    @ViewBuilder let destination: () -> Destination
    @ViewBuilder let label: () -> Label
    @Environment(\.albumPageNavigator) private var navigator

    var body: some View {
        if let navigator {
            Button { navigator.push(destination()) } label: { label() }
        } else {
            NavigationLink(destination: destination, label: label)
        }
    }
}

extension View {
    @ViewBuilder
    func albumZoomSource(_ album: LocalAlbum, in grid: AlbumZoomGrid?, side: CGFloat) -> some View {
        if let grid {
            AlbumZoomSource(id: album.id, grid: grid, content: self)
                .frame(width: side, height: side)
                .overlay {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { grid.open(album) }
                }
        } else {
            self
        }
    }

    @ViewBuilder
    func albumZoomTap(_ album: LocalAlbum, in grid: AlbumZoomGrid?) -> some View {
        if let grid {
            contentShape(Rectangle())
                .onTapGesture { grid.open(album) }
        } else {
            self
        }
    }

    func albumZoomProbe(_ grid: AlbumZoomGrid) -> some View {
        background(AlbumZoomProbe(grid: grid).frame(width: 0, height: 0))
    }

    func albumPageDestination<Item: Hashable, Page: View>(
        item: Binding<Item?>,
        @ViewBuilder page: @escaping (Item) -> Page
    ) -> some View {
        modifier(AlbumPageDestination(item: item, page: page))
    }
}

private struct AlbumPageDestination<Item: Hashable, Page: View>: ViewModifier {
    @Binding var item: Item?
    let page: (Item) -> Page
    @Environment(\.albumPageNavigator) private var navigator

    func body(content: Content) -> some View {
        if let navigator {
            content.onChange(of: item) { _, next in
                guard let next else { return }
                item = nil
                navigator.push(page(next))
            }
        } else {
            content.navigationDestination(item: $item, destination: page)
        }
    }
}

private struct AlbumZoomSource<Content: View>: UIViewRepresentable {
    let id: String
    let grid: AlbumZoomGrid
    let content: Content

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        container.clipsToBounds = true
        let hosted = configuration(context).makeContentView()
        hosted.frame = container.bounds
        hosted.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(hosted)
        grid.register(container, for: id)
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        (container.subviews.first as? UIContentView)?.configuration = configuration(context)
        grid.register(container, for: id)
    }

    private func configuration(_ context: Context) -> UIHostingConfiguration<some View, EmptyView> {
        UIHostingConfiguration {
            content.environment(\.colorScheme, context.environment.colorScheme)
        }
        .margins(.all, 0)
    }
}

private struct AlbumZoomProbe: UIViewControllerRepresentable {
    let grid: AlbumZoomGrid

    func makeUIViewController(context: Context) -> ProbeController {
        let probe = ProbeController()
        grid.probe = probe
        return probe
    }

    func updateUIViewController(_ probe: ProbeController, context: Context) {
        grid.probe = probe
    }

    final class ProbeController: UIViewController {
        override func loadView() {
            let view = UIView()
            view.isUserInteractionEnabled = false
            self.view = view
        }
    }
}
