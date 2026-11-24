import SwiftUI
import UIKit

struct ZoomLabUIKit: UIViewControllerRepresentable {
    let colors: [Color]
    let close: () -> Void

    func makeUIViewController(context: Context) -> UINavigationController {
        let grid = ZoomLabGridController(colors: colors.map { UIColor($0) })
        grid.close = close
        let nav = UINavigationController(rootViewController: grid)
        nav.overrideUserInterfaceStyle = .dark
        return nav
    }

    func updateUIViewController(_ nav: UINavigationController, context: Context) {
        (nav.viewControllers.first as? ZoomLabGridController)?.close = close
    }
}

private final class ZoomLabGridController: UICollectionViewController {
    private let colors: [UIColor]
    var close: () -> Void = {}

    init(colors: [UIColor]) {
        self.colors = colors
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = MediaGrid.gap
        layout.minimumLineSpacing = MediaGrid.gap
        layout.sectionInset = UIEdgeInsets(top: 13, left: 20, bottom: 0, right: 20)
        super.init(collectionViewLayout: layout)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Zoom Lab UIKit"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "xmark"),
            primaryAction: UIAction { [weak self] _ in self?.close() }
        )
        collectionView.backgroundColor = .black
        collectionView.register(ZoomLabCell.self, forCellWithReuseIdentifier: ZoomLabCell.reuseID)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let layout = collectionViewLayout as? UICollectionViewFlowLayout else { return }
        let side = floor((collectionView.bounds.width - 40 - MediaGrid.gap) / 2)
        guard side > 0, layout.itemSize.width != side else { return }
        layout.itemSize = CGSize(width: side, height: side)
    }

    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        colors.count
    }

    override func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ZoomLabCell.reuseID, for: indexPath)
        (cell as? ZoomLabCell)?.configure(number: indexPath.item + 1, color: colors[indexPath.item])
        return cell
    }

    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let index = indexPath.item
        TouchLog.log("uikit lab tile tapped \(index + 1)")
        TouchLog.log("uikit lab push during transition=\(navigationController?.transitionCoordinator != nil)")
        let page = ZoomLabPageController(number: index + 1, color: colors[index])
        page.preferredTransition = .zoom { [weak collectionView] _ in
            collectionView?.cellForItem(at: IndexPath(item: index, section: 0))
        }
        navigationController?.pushViewController(page, animated: true)
    }
}

private final class ZoomLabCell: UICollectionViewCell {
    static let reuseID = "ZoomLabCell"
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = ZoomLabFont.number
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func configure(number: Int, color: UIColor) {
        contentView.backgroundColor = color
        label.text = "\(number)"
    }
}

private final class ZoomLabPageController: UIViewController {
    private let number: Int
    private let color: UIColor

    init(number: Int, color: UIColor) {
        self.number = number
        self.color = color
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = color
        let label = UILabel()
        label.font = ZoomLabFont.number
        label.textColor = .white
        label.text = "\(number)"
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        TouchLog.log("uikit lab page APPEAR \(number)")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        TouchLog.log("uikit lab page DISAPPEAR \(number)")
    }
}

private enum ZoomLabFont {
    static var number: UIFont {
        let base = UIFont.preferredFont(forTextStyle: .largeTitle)
        return UIFont.systemFont(ofSize: base.pointSize, weight: .bold)
    }
}
