import SwiftUI
import UIKit

final class ScreenPreviewCard: SGRSettingsPreview {
    let host: UIHostingController<AnyView>
    let nav: UINavigationController

    init(keys: [String], screen: AnyView) {
        host = UIHostingController(rootView: screen)
        nav = UINavigationController(rootViewController: host)
        super.init(cardHeight: 402.0, screenHeight: 402.0, background: .black)!
        host.view.backgroundColor = .black
        nav.view.frame = CGRect(x: 0, y: 0, width: 402.0, height: 402.0)
        nav.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        _screen.addSubview(nav.view)
        watchKeys(keys as NSArray, changed: { [weak self] (_: Any) in
            guard let self else { return }
            self.ringSoon({ [weak self] in
                guard let self else { return .null }
                return self.bounds.insetBy(dx: 6.0, dy: 6.0)
            }, in: self)
        } as (Any) -> Void)
    }

    required init?(coder: NSCoder) { nil }
}

struct ScreenPreview<Screen: View>: UIViewControllerRepresentable {
    let keys: [String]
    @ViewBuilder var screen: Screen

    func makeUIViewController(context: Context) -> UIViewController {
        let container = UIViewController()
        let frame = container.view!
        frame.backgroundColor = .black
        frame.layer.cornerRadius = 20.0
        frame.layer.cornerCurve = .continuous
        frame.clipsToBounds = true
        let card = ScreenPreviewCard(keys: keys, screen: AnyView(screen))
        container.addChild(card.nav)
        card.translatesAutoresizingMaskIntoConstraints = false
        frame.addSubview(card)
        card.nav.didMove(toParent: container)
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: frame.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: frame.trailingAnchor),
            card.topAnchor.constraint(equalTo: frame.topAnchor),
            card.bottomAnchor.constraint(equalTo: frame.bottomAnchor)
        ])
        return container
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

struct SettingPreview<Screen: View>: View {
    let keys: [String]
    @ViewBuilder var screen: Screen

    var body: some View {
        ScreenPreview(keys: keys) { screen }
            .aspectRatio(1, contentMode: .fit)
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
