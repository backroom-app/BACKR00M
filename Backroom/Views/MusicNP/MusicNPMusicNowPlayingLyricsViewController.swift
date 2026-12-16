import UIKit

@MainActor
protocol MusicNPLyricsSource: AnyObject {
    func lyrics(for song: MediaItem) async -> Lyrics?
    func supportsLyrics(for song: MediaItem) -> Bool
    func hasStoreLyrics(for song: MediaItem) -> Bool
    var isNetworkReachable: Bool { get }
    var translationButtonSide: CGFloat { get }
    var vocalSliderTop: CGFloat { get }
    var storeLyricsSpacing: CGFloat { get }
    var controlsBottomSpacing: CGFloat { get }
}

@MainActor
final class MusicNPBackroomLyricsSource: MusicNPLyricsSource {
    var isNetworkReachable = true
    var translationButtonSide: CGFloat = 44
    var vocalSliderTop: CGFloat = 0
    var storeLyricsSpacing: CGFloat = 0
    var controlsBottomSpacing: CGFloat = 0

    func lyrics(for song: MediaItem) async -> Lyrics? {
        let first = await LyricsService.lyrics(for: song)
        return await LyricsService.syncedLyrics(for: song, first: first) ?? first
    }

    func supportsLyrics(for song: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: song) != false || isNetworkReachable
    }

    func hasStoreLyrics(for song: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: song) == true
    }
}

@MainActor
protocol MusicNPMusicNowPlayingLyricsViewControllerDelegate: AnyObject {}

@MainActor
final class MusicNPMusicNowPlayingLyricsViewController: UIViewController, UIViewControllerTransitioningDelegate {

    enum State: Equatable {
        case none
        case loaded(isTimeSynced: Bool)
    }

    let lyricsSource: any MusicNPLyricsSource
    let player: PlaybackCoordinator?

    var nowPlaying: MediaItem? {
        didSet { syncNowPlaying() }
    }
    weak var delegate: (any MusicNPMusicNowPlayingLyricsViewControllerDelegate)?
    var layout = false
    var lyricsCompositingFilter: String?
    var state: State = .none
    var containerSize: CGSize = .zero
    var artworkFrame: CGRect = .zero
    var container: UIView?
    var syncedLyricsViewController: MusicNPSyncedLyricsViewController?
    private var __lazy_storage_staticLyricsTextView: UITextView?
    var activityIndicator: UIActivityIndicatorView?
    var gradientMaskLayer: CAGradientLayer?
    var translationButton: UIButton?
    var areControlsHidden = false
    var currentLyricsTask: (task: Task<Void, Never>, song: MediaItem?)?
    var song: MediaItem?
    var modelPlayEvent: String?
    var didAppearOnce = false
    var backgroundObserver: NSObjectProtocol?
    var isBackgrounded = false
    var didActivateObserver: NSObjectProtocol?
    var presentationObserver: NSObjectProtocol?
    var dismissalObserver: NSObjectProtocol?
    var optionsObserver: NSObjectProtocol?
    var lyrics: Lyrics?
    var activityIndicatorStartTask: Task<Void, Never>?
    var sharingTransitionView: UIView?
    var vocalAttenuationToggleSlider: UISlider?
    var vocalCommandsFilter: AnyObject?
    var tapToRadarButton: UIButton?
    var reportingController: AnyObject?
    var visibleDuration: TimeInterval = 0
    var lyricsVisibilityStart: Date?

    var staticLyricsTextView: UITextView {
        if let view = __lazy_storage_staticLyricsTextView { return view }
        let view = UITextView()
        view.isEditable = false
        view.backgroundColor = .clear
        __lazy_storage_staticLyricsTextView = view
        return view
    }

    var accessibilityVocalAttenuationToggleSlider: UISlider? { vocalAttenuationToggleSlider }

    init(lyricsSource: any MusicNPLyricsSource, player: PlaybackCoordinator?) {
        self.lyricsSource = lyricsSource
        self.player = player
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    isolated deinit {
        currentLyricsTask?.task.cancel()
        activityIndicatorStartTask?.cancel()
        let center = NotificationCenter.default
        for observer in [backgroundObserver, didActivateObserver, presentationObserver, dismissalObserver, optionsObserver] {
            if let observer { center.removeObserver(observer) }
        }
    }

    // 0x100284084
    override func viewDidLoad() {
        super.viewDidLoad()
        view.layer.allowsGroupBlending = false
        view.preservesSuperviewLayoutMargins = true
        viewRespectsSystemMinimumLayoutMargins = false
        view.insetsLayoutMarginsFromSafeArea = false

        let slider = UISlider()
        vocalAttenuationToggleSlider = slider

        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        activityIndicator = indicator
        view.addSubview(indicator)

        let container = UIView(frame: view.bounds)
        container.preservesSuperviewLayoutMargins = true
        container.layer.compositingFilter = lyricsCompositingFilter
        view.addSubview(container)
        self.container = container

        let synced = MusicNPSyncedLyricsViewController()
        synced.view.maximumContentSizeCategory = .large
        synced.view.accessibilityIdentifier = "lyricsSyncedView"
        synced.view.alpha = 0
        syncedLyricsViewController = synced
        container.addSubview(synced.view)
        addChild(synced)
        synced.didMove(toParent: self)

        let staticView = staticLyricsTextView
        staticView.accessibilityIdentifier = "lyricsStaticView"
        staticView.alpha = 0
        container.addSubview(staticView)

        view.addSubview(slider)

        let button = UIButton(type: .system)
        button.isHidden = true
        translationButton = button
        view.addSubview(button)

        let mask = CAGradientLayer()
        mask.colors = [UIColor.clear.cgColor, UIColor.white.cgColor, UIColor.white.cgColor, UIColor.clear.cgColor]
        mask.frame = container.bounds
        container.layer.mask = mask
        gradientMaskLayer = mask

        registerForTraitChanges([UITraitVerticalSizeClass.self, UITraitHorizontalSizeClass.self]) { (self: Self, _: UITraitCollection) in
            self.view.setNeedsLayout()
        }
        registerForTraitChanges([UITraitUserInterfaceIdiom.self]) { (self: Self, _: UITraitCollection) in
            self.view.setNeedsLayout()
        }

        let center = NotificationCenter.default
        backgroundObserver = center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.isBackgrounded = true
                self?.syncedLyricsViewController?.isBackgrounded = true
            }
        }
        didActivateObserver = center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.isBackgrounded = false
                self?.syncedLyricsViewController?.isBackgrounded = false
            }
        }
    }

    // 0x100288520
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        lyricsVisibilityStart = Date()
        didAppearOnce = true
    }

    // 0x100288700
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if let start = lyricsVisibilityStart {
            visibleDuration += Date().timeIntervalSince(start)
            lyricsVisibilityStart = nil
        }
        currentLyricsTask?.task.cancel()
        currentLyricsTask = nil
    }

    // 0x100288820
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let bounds = view.bounds
        let margins = view.layoutMargins
        container?.frame = bounds
        gradientMaskLayer?.frame = container?.bounds ?? bounds
        staticLyricsTextView.frame = bounds
        syncedLyricsViewController?.view.frame = bounds

        if let indicator = activityIndicator {
            let size = indicator.sizeThatFits(bounds.size)
            indicator.frame = CGRect(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2, width: size.width, height: size.height)
        }

        guard let slider = vocalAttenuationToggleSlider else { return }
        let sliderSize = slider.intrinsicContentSize
        let side = lyricsSource.translationButtonSide

        if !layout {
            let y = bounds.height - lyricsSource.controlsBottomSpacing - sliderSize.height
            slider.frame = CGRect(x: bounds.width - margins.right - sliderSize.width, y: y, width: sliderSize.width, height: sliderSize.height)
            translationButton?.frame = CGRect(x: margins.left, y: bounds.height - lyricsSource.controlsBottomSpacing - side, width: side, height: side)
            if let radar = tapToRadarButton {
                let size = radar.sizeThatFits(bounds.size)
                radar.frame = CGRect(x: bounds.width - margins.right - size.width, y: margins.top, width: size.width, height: size.height)
            }
            return
        }

        let sliderX = bounds.width - margins.right - sliderSize.width
        slider.frame = CGRect(x: sliderX, y: lyricsSource.vocalSliderTop, width: sliderSize.width, height: 0)

        var buttonY = lyricsSource.vocalSliderTop
        if let song, lyricsSource.hasStoreLyrics(for: song) {
            buttonY = slider.frame.maxY + lyricsSource.storeLyricsSpacing
        }
        translationButton?.frame = CGRect(x: slider.frame.minX, y: buttonY, width: side, height: side)

        if let radar = tapToRadarButton, let button = translationButton {
            let size = radar.sizeThatFits(bounds.size)
            radar.frame = CGRect(x: button.frame.minX, y: button.frame.maxY + lyricsSource.storeLyricsSpacing, width: size.width, height: size.height)
        }
    }

    // 0x100281dd0
    func syncNowPlaying() {
        guard let item = nowPlaying else {
            song = nil
            refreshLyrics(previousSong: nil)
            return
        }
        let previous = song
        song = item
        refreshLyrics(previousSong: previous)
        modelPlayEvent = item.id
        if let lyrics, let synced = syncedLyricsViewController,
           (synced.lyrics as? MusicNPBackroomSyncedLyrics)?.backroomLyrics != lyrics {
            synced.lyrics = MusicNPBackroomSyncedLyrics(lyrics)
        }
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    // 0x10028a69c
    func refreshLyrics(previousSong: MediaItem?) {
        guard let song, lyricsSource.supportsLyrics(for: song) else {
            currentLyricsTask?.task.cancel()
            currentLyricsTask = nil
            lyrics = nil
            state = .none
            syncedLyricsViewController?.lyrics = nil
            staticLyricsTextView.attributedText = nil
            activityIndicator?.stopAnimating()
            return
        }
        if let previousSong, previousSong.id == song.id, lyrics != nil { return }
        currentLyricsTask?.task.cancel()
        currentLyricsTask = (startLyricsTask(for: song), song)
    }

    // 0x10029db60
    func environmentMonitorDidChangeNetworkReachability(_ reachable: Bool) {
        guard let song, reachable, lyricsSource.isNetworkReachable else { return }
        guard state == .none, lyrics == nil, currentLyricsTask == nil else { return }
        guard lyricsSource.supportsLyrics(for: song) else { return }
        currentLyricsTask = (startLyricsTask(for: song), song)
    }

    private func startLyricsTask(for song: MediaItem) -> Task<Void, Never> {
        activityIndicator?.startAnimating()
        let source = lyricsSource
        return Task { @MainActor [weak self] in
            let found = await source.lyrics(for: song)
            guard !Task.isCancelled, let self, self.song?.id == song.id else { return }
            self.currentLyricsTask = nil
            self.activityIndicator?.stopAnimating()
            self.lyrics = found
            if let found {
                self.state = .loaded(isTimeSynced: found.isSynced)
                if found.isSynced {
                    self.syncedLyricsViewController?.lyrics = MusicNPBackroomSyncedLyrics(found)
                    self.syncedLyricsViewController?.view.alpha = 1
                    self.staticLyricsTextView.alpha = 0
                } else {
                    self.syncedLyricsViewController?.view.alpha = 0
                    self.staticLyricsTextView.text = found.lines.map(\.text).joined(separator: "\n")
                    self.staticLyricsTextView.alpha = 1
                }
            } else {
                self.state = .none
                self.staticLyricsTextView.attributedText = nil
            }
            self.view.setNeedsLayout()
        }
    }
}
