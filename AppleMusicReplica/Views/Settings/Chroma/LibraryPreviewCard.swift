import SwiftUI
import UIKit

final class LibraryPreviewCard: SGRSettingsPreview {
    private let host = UIHostingController(rootView: NavigationStack { LibraryAlbumsView() })

    init() {
        super.init(cardHeight: 220.0, screenHeight: 280.0, background: .black)!
        host.view.backgroundColor = .black
        host.view.frame = CGRect(x: 0, y: 0, width: 402.0, height: 280.0)
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        _screen.addSubview(host.view)
        watchKeys([ModSettings.Key.libraryGridColumns] as NSArray, changed: { [weak self] (_: Any) in
            guard let self else { return }
            self.ringSoon({ [weak self] in
                guard let self else { return .null }
                let s = self.scale()
                return CGRect(x: 8.0 * s, y: 60.0 * s, width: self.bounds.width - 16.0 * s, height: self.bounds.height - 68.0 * s)
            }, in: self)
        } as (Any) -> Void)
    }

    required init?(coder: NSCoder) { nil }
}

struct LibraryPreviewCardView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let frame = UIView()
        frame.backgroundColor = .black
        frame.layer.cornerRadius = 20.0
        frame.layer.cornerCurve = .continuous
        frame.clipsToBounds = true
        let card = LibraryPreviewCard()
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
