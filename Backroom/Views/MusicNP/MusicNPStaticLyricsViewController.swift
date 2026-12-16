import UIKit

@MainActor
final class MusicNPStaticLyricsContentViewController: UIViewController {
    var lyricsText: String?
    var lyrics: String? {
        didSet { lyricsText = lyrics; textView.text = lyrics }
    }
    var translation: String?
    var textColor: UIColor = .label {
        didSet { textView.textColor = textColor }
    }
    var shouldShowReportConcernButton = false
    var songIdentifier: String?
    var contentMargins: UIEdgeInsets?
    var lyricsFont: UIFont = MusicNPLyricsSpecs.preferredFont(forTextStyle: .title3, weight: .bold)
    var lyricsViewController: UIViewController?

    lazy var textView: UITextView = {
        let view = UITextView()
        view.isEditable = false
        view.font = lyricsFont
        view.textColor = textColor
        view.text = lyricsText
        return view
    }()

    // 0x10092bdd0
    override func viewDidLoad() {
        super.viewDidLoad()
        textView.backgroundColor = .clear
        textView.showsHorizontalScrollIndicator = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textView)
    }

    // 0x10092c060
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        applyInsets()
        lyricsViewController?.view.frame = view.bounds
        textView.frame = view.bounds
    }

    // 0x10092ce40
    override func viewLayoutMarginsDidChange() {
        super.viewLayoutMarginsDidChange()
        applyInsets()
    }

    private func applyInsets() {
        let margins = contentMargins ?? view.layoutMargins
        let bottom: CGFloat = shouldShowReportConcernButton ? 80 : 0
        textView.textContainerInset = UIEdgeInsets(top: 48 - margins.top, left: margins.left, bottom: bottom, right: margins.right)
    }
}

@MainActor
final class MusicNPStaticLyricsViewController: UIViewController {
    var playActivityFeature: String?
    var isInModal = false
    var song: MediaItem?
    let artworkImageView = UIImageView()
    let stackView = UIStackView()
    let activityIndicator = UIActivityIndicatorView(style: .medium)
    let contentViewController = MusicNPStaticLyricsContentViewController()
    var visibleDuration: TimeInterval = 0
    var lyricsVisibilityStart: Date?
    var isVisible = false
    var backgroundObserver: NSObjectProtocol?
    var foregroundObserver: NSObjectProtocol?
    var presentationObserver: NSObjectProtocol?
    var dismissalObserver: NSObjectProtocol?

    var lyrics: String? {
        didSet { showLyrics() }
    }

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x10032becc
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        contentViewController.view.alpha = 1
        contentViewController.view.isHidden = true
        activityIndicator.startAnimating()
        let separator = UIView()
        separator.backgroundColor = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        stackView.translatesAutoresizingMaskIntoConstraints = false
        artworkImageView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        contentViewController.view.translatesAutoresizingMaskIntoConstraints = false
        let inset: CGFloat = isInModal ? 32 : 20
        view.addSubview(stackView)
        view.addSubview(separator)
        view.addSubview(contentViewController.view)
        view.addSubview(activityIndicator)
        addChild(contentViewController)
        contentViewController.didMove(toParent: self)
        let content = contentViewController.view!
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: inset),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -inset),
            artworkImageView.heightAnchor.constraint(equalToConstant: 60),
            artworkImageView.widthAnchor.constraint(equalTo: artworkImageView.heightAnchor),
            separator.topAnchor.constraint(equalTo: stackView.bottomAnchor, constant: 16),
            separator.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: inset),
            separator.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1.0 / traitCollection.displayScale),
            content.topAnchor.constraint(equalTo: separator.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            activityIndicator.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])
        let center = NotificationCenter.default
        backgroundObserver = center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.stopVisibleTimer() }
        }
        foregroundObserver = center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.startVisibleTimer() }
        }
        showLyrics()
    }

    // 0x10032f9d8
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isVisible = true
        startVisibleTimer()
    }

    // 0x10032fa4c
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopVisibleTimer()
        isVisible = false
    }

    // 0x100330454
    private func stopVisibleTimer() {
        guard let start = lyricsVisibilityStart else { return }
        visibleDuration += Date().timeIntervalSince(start)
        lyricsVisibilityStart = nil
    }

    private func startVisibleTimer() {
        if isVisible, lyricsVisibilityStart == nil { lyricsVisibilityStart = Date() }
    }

    private func showLyrics() {
        guard isViewLoaded, let lyrics else { return }
        contentViewController.lyrics = lyrics
        contentViewController.view.isHidden = false
        activityIndicator.stopAnimating()
    }
}
