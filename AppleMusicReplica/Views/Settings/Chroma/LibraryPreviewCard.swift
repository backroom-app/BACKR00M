import SwiftUI
import UIKit

@MainActor
final class PreviewStage {
    private static var stages: [String: PreviewStage] = [:]

    static func stage(_ id: String, scene: UIWindowScene, scrollY: CGFloat, make: () -> AnyView) -> PreviewStage {
        if let stage = stages[id] { return stage }
        let stage = PreviewStage(scene: scene, scrollY: scrollY, root: make())
        stages[id] = stage
        return stage
    }

    let window: UIWindow
    private let scrollY: CGFloat

    private init(scene: UIWindowScene, scrollY: CGFloat, root: AnyView) {
        self.scrollY = scrollY
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: -2000.0, y: 0.0, width: 402.0, height: 874.0)
        window.windowLevel = UIWindow.Level(rawValue: UIWindow.Level.normal.rawValue - 1.0)
        window.isUserInteractionEnabled = false
        window.overrideUserInterfaceStyle = .dark
        window.rootViewController = UIHostingController(rootView: root)
        window.isHidden = false
    }

    func render(_ crop: CGRect) -> UIImage? {
        window.layoutIfNeeded()
        if scrollY > 0, let scroll = firstScrollView(in: window) {
            scroll.contentOffset.y = scrollY
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2.0
        return UIGraphicsImageRenderer(size: crop.size, format: format).image { _ in
            window.drawHierarchy(in: CGRect(x: -crop.minX, y: -crop.minY, width: 402.0, height: 874.0), afterScreenUpdates: true)
        }
    }

    private func firstScrollView(in view: UIView) -> UIScrollView? {
        for sub in view.subviews {
            if let scroll = sub as? UIScrollView { return scroll }
            if let found = firstScrollView(in: sub) { return found }
        }
        return nil
    }
}

final class ScreenPreviewCard: SGRSettingsPreview {
    private let stageID: String
    private let ownKey: String
    private let scrollY: CGFloat
    private let make: () -> AnyView
    private let focus: CGRect
    private let ringRect: CGRect
    private let image = UIImageView()
    private var stage: PreviewStage?

    init(stageID: String, key: String, focus: CGRect, ring: CGRect, scrollY: CGFloat, make: @escaping () -> AnyView) {
        self.stageID = stageID
        self.ownKey = key
        self.scrollY = scrollY
        self.make = make
        self.focus = focus
        self.ringRect = ring
        super.init(cardHeight: 201.0, screenHeight: 201.0, background: .black)!
        image.frame = CGRect(x: 0.0, y: 0.0, width: 402.0, height: 201.0)
        image.contentMode = .scaleToFill
        _screen.addSubview(image)
        watchKeys([key, ModSettings.Key.accentColor] as NSArray, changed: { [weak self] (changed: Any) in
            guard let self else { return }
            self.refresh()
            guard (changed as? String) == self.ownKey else { return }
            self.ringSoon({ [weak self] in
                guard let self else { return .null }
                let s = self.scale()
                let r = self.ringRect.offsetBy(dx: -self.focus.minX, dy: -self.focus.minY)
                return CGRect(x: r.minX * s, y: r.minY * s, width: r.width * s, height: r.height * s)
            }, in: self)
        } as (Any) -> Void)
    }

    required init?(coder: NSCoder) { nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard stage == nil, let scene = window?.windowScene else { return }
        stage = PreviewStage.stage(stageID, scene: scene, scrollY: scrollY, make: make)
        refresh()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.refresh() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.refresh() }
    }

    private func refresh() {
        guard let stage else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.image.image = stage.render(self.focus)
        }
    }
}

struct ScreenPreview: UIViewRepresentable {
    let stageID: String
    let key: String
    let focus: CGRect
    let ring: CGRect
    let scrollY: CGFloat
    let make: () -> AnyView

    func makeUIView(context: Context) -> UIView {
        let frame = UIView()
        frame.backgroundColor = .black
        frame.layer.cornerRadius = 16.0
        frame.layer.cornerCurve = .continuous
        frame.clipsToBounds = true
        let card = ScreenPreviewCard(stageID: stageID, key: key, focus: focus, ring: ring, scrollY: scrollY, make: make)
        card.translatesAutoresizingMaskIntoConstraints = false
        frame.addSubview(card)
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: frame.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: frame.trailingAnchor),
            card.topAnchor.constraint(equalTo: frame.topAnchor),
            card.bottomAnchor.constraint(equalTo: frame.bottomAnchor)
        ])
        return frame
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

enum LibraryPreviewPart {
    case toolbar, grid

    var focus: CGRect {
        switch self {
        case .toolbar: CGRect(x: 0.0, y: 0.0, width: 402.0, height: 201.0)
        case .grid: CGRect(x: 0.0, y: 380.0, width: 402.0, height: 201.0)
        }
    }

    var ring: CGRect {
        switch self {
        case .toolbar: CGRect(x: 6.0, y: 50.0, width: 390.0, height: 60.0)
        case .grid: CGRect(x: 8.0, y: 420.0, width: 386.0, height: 155.0)
        }
    }

    var key: String {
        switch self {
        case .toolbar: ModSettings.Key.hideToolbarBackground
        case .grid: ModSettings.Key.libraryGridColumns
        }
    }

    var stageID: String {
        switch self {
        case .toolbar: "library-scrolled"
        case .grid: "library"
        }
    }

    var scrollY: CGFloat {
        switch self {
        case .toolbar: 300.0
        case .grid: 0.0
        }
    }
}

struct LibrarySettingPreview: View {
    let part: LibraryPreviewPart

    var body: some View {
        ScreenPreview(stageID: part.stageID, key: part.key, focus: part.focus, ring: part.ring, scrollY: part.scrollY) {
            AnyView(PreviewLibraryScreen())
        }
        .aspectRatio(2.0, contentMode: .fit)
        .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
    }
}

struct PreviewLibraryScreen: View {
    @ObservedObject private var mod = ModSettings.shared

    var body: some View {
        LibraryView()
            .tint(mod.accentColor)
    }
}
